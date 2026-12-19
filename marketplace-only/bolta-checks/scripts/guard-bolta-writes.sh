#!/bin/sh
# Bolta write guard v2 (PreToolUse hook).
#
# Reads the hook JSON on stdin. For a Bolta call that goes public, approves,
# schedules, deletes, says no on the user's behalf, spends credits right now,
# can't be undone, changes what drafts are written from, or switches on
# something that could post without the user, it prints an "ask" decision. Everything else
# exits silently, so Claude Code's own permission setting applies. It never
# allows and never denies: the only decision it can print is "ask". It never
# touches the network and never writes a file; it only reads the small marker
# files the other Bolta hooks keep.
#
# Plain POSIX shell plus awk. The JSON is parsed structurally by
# bolta-json.sh (next to this script), never pattern-matched. Decisions use
# allow-lists: a value is safe only if it is exactly a safe word. If the call
# cannot be read, the guard asks (fail closed).
#
# The confirm_level setting (CLAUDE_PLUGIN_OPTION_CONFIRM_LEVEL in the hook's
# environment, or the first argument):
#   standard (default)  drafts and sending for review pass; the first approval,
#                       schedule or delete in a reply asks, and later ones in
#                       the same reply on the same connection pass (see the
#                       two kinds of window below).
#   careful             every gated call asks, except pausing a campaign.
#   anything else       treated as careful.
#
# The batch window. bolta-new-turn.sh runs on every user message: it closes all
# windows and writes a fresh turn marker. bolta-mark.sh runs after a
# successful call and opens a window for that connection only, stamped with
# the current turn's token, the time it opened and the message's prompt_id
# (Claude Code puts the same prompt_id on every hook of one user message).
# There are two kinds, so an OK on a delete or a no never lets a post go public:
#   win-go-<connection>    opened by approve-post, approve-many-posts,
#                          approve-recurring-review or schedule-post. Covers
#                          approvals, schedules, no's (reject-post) and deletes.
#   win-del-<connection>   opened by delete-post or reject-post. Covers those
#                          two only.
# A window also lists the brands it was opened for (the workspace_id of each
# OK'd call, or "none" when a call had none). It covers only those brands, so
# an OK for brand A never lets a brand B call, or one without workspace_id,
# pass in the same message. A call whose workspace_id can't be read never
# passes on a window.
# Markers live in ${TMPDIR:-/tmp}/bolta-plugin/<session>/.
# A call passes silently on a window only when all of this holds; anything
# else asks:
#   - the call carries a prompt_id (hosts that send none ask every time);
#   - the marker directories are real directories (not symlinks), owned by
#     this user and not writable by anyone else;
#   - turn and the window are plain files that read cleanly;
#   - the window carries the current turn's token, so it was opened after the
#     latest user message, and the turn marker is not newer than it;
#   - the window was opened under this call's prompt_id, so it belongs to this
#     message even if the new-message hook never ran;
#   - the window opened 600 seconds ago or less.
# A Bolta routine created in this session as "ask me first" leaves a
# routine-<connection>-<id> marker ("<turn token> <epoch seconds>"). Only that
# routine may be switched on, or changed without a policy, with no check, and
# only for 24 hours after it was made. A campaign created in this session and
# still a draft leaves a campaign-<connection>-<id> marker of the same kind.
# Only that campaign may have its accounts, notes, sources or voice set with no
# check, and only for one hour, and only until it is switched on or ended
# through Bolta's tools. The hour is short on purpose: the person can also
# start the campaign on the dashboard, which no hook sees, and setting accounts
# on a running campaign can restart it and spend credits. Setting them on any
# other campaign may change a running one, so it asks.
#
# These checks trust their marker files. A process that can write files as
# this user (including Claude, if it may run shell commands without asking)
# could forge one; the plugin's README says so.

here=$(dirname "$0")
reader="$here/bolta-json.sh"

ok=0 tool="" server="" sid="" prompt="" conn="Bolta" brand=""
create="" update="" save="" ack="" reviewers="" targets="" policy="" rid="" action="" bulk="" cid="" items="" preview=0 replace=0 site=1 switchon="" decision=""
parsed=$(sh "$reader" guard 2>/dev/null) || parsed=""
oldifs=$IFS
IFS='
'
set -f
for kv in $parsed; do
  k=${kv%%=*} v=${kv#*=}
  case $k in
    OK) ok=$v ;;
    TOOL) tool=$v ;;
    SERVER) server=$v ;;
    SID) sid=$v ;;
    PROMPT) prompt=$v ;;
    CONN) conn=$v ;;
    BRAND) brand=$v ;;
    CREATE) create=$v ;;
    UPDATE) update=$v ;;
    SAVE) save=$v ;;
    TARGETS) targets=$v ;;
    POLICY) policy=$v ;;
    RID) rid=$v ;;
    ACTION) action=$v ;;
    BULK) bulk=$v ;;
    CID) cid=$v ;;
    ITEMS) items=$v ;;
    PREVIEW) preview=$v ;;
    REPLACE) replace=$v ;;
    SITE) site=$v ;;
    SWITCHON) switchon=$v ;;
    DECISION) decision=$v ;;
    ACK) ack=$v ;;
    REVIEWERS) reviewers=$v ;;
  esac
done
IFS=$oldifs
set +f

careful=1
# Claude Code refuses a hook whose shell command embeds ${user_config.*} (the
# value would be re-parsed by the shell) and blocks the call, so hooks.json no
# longer passes the setting. It arrives in the environment instead; $1 still
# wins, for the tests and for anyone calling the script by hand.
level=${1:-${CLAUDE_PLUGIN_OPTION_CONFIRM_LEVEL:-${CLAUDE_PLUGIN_OPTION_confirm_level:-standard}}}
if [ "$level" = standard ]; then careful=0; fi

base="${TMPDIR:-/tmp}/bolta-plugin"
dir="$base/$sid"

# $1 must contain no double quotes and no backslashes. Every sentence in it
# stays under 20 words (tools/test_hooks.sh checks).
ask() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}' "$1"
  exit 0
}

# A marker directory is usable only if it is a real directory owned by this
# user that nobody else can write to.
dir_ok() {
  [ -d "$1" ] && [ ! -L "$1" ] || return 1
  me=$(id -u 2>/dev/null) || return 1
  [ -n "$me" ] || return 1
  ls -nd "$1" 2>/dev/null | awk -v me="$me" '
    NR == 1 { m = $1; bad = ($3 != me) || substr(m, 6, 1) == "w" || substr(m, 9, 1) == "w" }
    END { exit (NR == 0 || bad) ? 1 : 0 }'
}

file_ok() { [ -f "$1" ] && [ ! -L "$1" ]; }

# Reads "<token> <epoch seconds> [prompt id]" from a marker file into m_tok,
# m_time and m_prompt ("-" or nothing means no prompt id).
read_marker() {
  m_tok="" m_time="" m_prompt=""
  IFS=' ' read -r m_tok m_time m_prompt m_rest 2>/dev/null < "$1" || [ -n "$m_tok" ] || return 1
  [ "$m_prompt" = "-" ] && m_prompt=""
  case $m_tok in ''|*[!A-Za-z0-9_-]*) return 1 ;; esac
  case $m_time in ''|*[!0-9]*) return 1 ;; esac
  [ "${#m_tok}" -le 128 ] && [ "${#m_time}" -le 12 ]
}

now() {
  t=$(date +%s 2>/dev/null)
  case $t in ''|*[!0-9]*) t=$(awk 'BEGIN { srand(); print srand() }' 2>/dev/null) ;; esac
  case $t in ''|*[!0-9]*) return 1 ;; esac
  [ "$t" -gt 1500000000 ] || return 1
  echo "$t"
}

# window_open <kind...>: true if a window of one of these kinds is open for
# this connection, this message and this prompt_id.
window_open() {
  [ -n "$sid" ] && [ -n "$server" ] && [ -n "$prompt" ] && [ -n "$brand" ] || return 1
  dir_ok "$base" && dir_ok "$dir" || return 1
  turn="$dir/turn"
  file_ok "$turn" || return 1
  read_marker "$turn" || return 1
  t_tok=$m_tok t_time=$m_time
  for kind in "$@"; do
    win="$dir/win-$kind-$server"
    file_ok "$win" || continue
    read_marker "$win" || continue
    [ "$m_tok" = "$t_tok" ] || continue
    [ "$m_prompt" = "$prompt" ] || continue
    case " $m_rest " in *" $brand "*) ;; *) continue ;; esac
    [ "$m_time" -ge "$t_time" ] || continue
    if [ "$turn" -nt "$win" ] 2>/dev/null; then continue; fi
    n=$(now) || continue
    age=$((n - m_time))
    [ "$age" -ge 0 ] && [ "$age" -le 600 ] && return 0
  done
  return 1
}

# The routine in this call was created in this session as "ask me first",
# within the last 24 hours.
routine_marked() {
  [ -n "$sid" ] && [ -n "$server" ] && [ -n "$rid" ] || return 1
  dir_ok "$base" && dir_ok "$dir" || return 1
  f="$dir/routine-$server-$rid"
  file_ok "$f" && read_marker "$f" || return 1
  n=$(now) || return 1
  age=$((n - m_time))
  [ "$age" -ge 0 ] && [ "$age" -le 86400 ]
}

# The campaign in this call was created in this session, within the last hour,
# and has not been switched on or ended through Bolta's tools since.
campaign_marked() {
  [ -n "$sid" ] && [ -n "$server" ] && [ -n "$cid" ] || return 1
  dir_ok "$base" && dir_ok "$dir" || return 1
  f="$dir/campaign-$server-$cid"
  file_ok "$f" && read_marker "$f" || return 1
  n=$(now) || return 1
  age=$((n - m_time))
  [ "$age" -ge 0 ] && [ "$age" -le 3600 ]
}

batch_ask() {
  if [ "$careful" = 1 ]; then
    go="Careful mode asks every time." del=$go
  else
    go="After you OK it, this reply's other approvals, no's, schedules and deletes skip this check."
    del="After you OK it, this reply's other no's and deletes skip this check."
  fi
  # "4 posts" when the batch call says how many, else "posts".
  many=""
  case $items in ''|*[!0-9]*) ;; *) [ "$items" -ge 2 ] && many="$items " ;; esac
  case $tool in
    schedule-post) ask "Check before it goes out ($conn): you are scheduling posts from the list above. $go" ;;
    delete-post) ask "Check before deleting ($conn): you are deleting posts from the list above. A deleted post can be restored for 7 days. Bolta keeps no reason for a delete; a DON'T rule in your voice does. $del" ;;
    reject-post) ask "Check before turning down ($conn): you are saying no to posts from the list above. They stay in your list as Rejected, with your reason. $del" ;;
    approve-many-posts) ask "Check before it goes out ($conn): you are approving ${many}posts from the list above, in one go. $go" ;;
    *) ask "Check before it goes out ($conn): you are approving posts from the list above. $go" ;;
  esac
}

campaign_ask() {
  case $action in
    activate) ask "Uses credits now ($conn): Bolta will start writing this campaign." ;;
    resume) ask "Check before switching on ($conn): the campaign starts again. Bolta goes back to writing the weeks still to come." ;;
    complete) ask "This can't be undone ($conn): a finished campaign can't be started again. Its results stay." ;;
    archive) ask "This can't be undone ($conn): a retired campaign can't be started again. Its posts stay." ;;
    *) ask "Bolta check ($conn): the plugin can't tell what this campaign change does. OK it only if you expected it." ;;
  esac
}

if [ "$ok" != 1 ] || [ -z "$tool" ]; then
  ask "Bolta check ($conn): the plugin could not read this request, so it can't tell what it does. OK it only if you expected it."
fi

case "$tool" in
  upload-library-image)
    ask "Check public hosting ($conn): this image becomes publicly retrievable and may be analyzed by a vision provider. OK only if you approved this specific image. This does not publish a social post." ;;
  publish-post)
    ask "Check before it goes out ($conn): this post goes public right now and can't be undone. OK only if the text and account match what you agreed." ;;
  update-wordpress-article)
    ask "Check before it changes ($conn): this changes an article already live on your site, its date or featured image. OK only if you saw what changes." ;;
  send-outreach-reply|publish-engagement-reply|reply-to-social-content)
    ask "Check before it goes out ($conn): this reply goes public right now, under your account. OK only if you have seen this exact text and where it goes." ;;
  react-to-social-content)
    ask "Check before it goes out ($conn): this reaction is public, under your account. OK only if the post and the account are right." ;;
  approve-post|approve-many-posts|approve-recurring-review|schedule-post)
    if [ "$careful" = 0 ] && window_open go; then exit 0; fi
    batch_ask ;;
  delete-post|reject-post)
    if [ "$careful" = 0 ] && window_open go del; then exit 0; fi
    batch_ask ;;
  reject-recurring-review)
    ask "This can't be undone ($conn): a no on this repeating post is final. OK only if you said no to it." ;;
  submit-for-review)
    # The team list passes (keys within workspace_id, post_ids, note). Sending
    # to named people emails someone outside this chat, so it asks every
    # time, in every mode, never on a window. Any other key asks too.
    if [ "$reviewers" = 0 ]; then exit 0; fi
    ask "Check before it is sent ($conn): the people named get these posts by email, with reminders. OK only if you saw the posts and who gets them." ;;
  set-brand-approval)
    # Without acknowledge it only previews a loosening (or applies a stricter
    # setting); acknowledge=true is what lets posts go out without review.
    if [ "$ack" = 0 ]; then exit 0; fi
    ask "Check before review is loosened ($conn): with this, posts on this brand can go out without anyone's yes. OK only if you saw what would publish without review and said yes." ;;
  bulk-create-posts)
    if [ "$bulk" = status ]; then exit 0; fi
    if [ "$careful" = 0 ] && [ "$bulk" = drafts ]; then exit 0; fi
    if [ "$careful" = 1 ]; then
      ask "Bolta check, careful mode ($conn): you are saving several posts at once. Check the posts, accounts and times above."
    fi
    ask "Check before saving ($conn): a post here has a time, a status other than Draft, or something unreadable. So it could be scheduled. Plain drafts save without a check." ;;
  create-post|create-wordpress-blog-post)
    if [ "$create" != safe ]; then
      ask "Check before it goes out ($conn): this may schedule or publish, not just save a draft. OK only if the text, account and time are right."
    fi ;;
  update-post)
    if [ "$update" = edit ]; then
      ask "Check before it changes ($conn): this edits a post, its text per network or its settings. An approved post goes back for a fresh yes. OK only if you have seen it."
    fi
    if [ "$update" != safe ]; then
      ask "Check before it changes ($conn): this edit changes when or whether a post goes out. An approved or scheduled post needs a fresh yes."
    fi ;;
  save-post)
    case $save in
      # A new post needs no check, even with per-network text or settings (platform_specific,
      # platform_details): save-post refuses a time, a status or an action, so it is always a
      # Draft, and drafts are free: nothing goes public. The check stays on edits to a saved post
      # (an approved or scheduled one goes back for a yes) and on publish-post.
      create) exit 0 ;;
      edit) ask "Check before it changes ($conn): this edits a post. An approved or scheduled post goes back for a fresh yes. OK only if you have seen it." ;;
      settings) ask "Check before it changes ($conn): this changes a post's network settings or its text per network. An approved post goes back for a fresh yes." ;;
      unschedule) ask "Check before it changes ($conn): this takes a scheduled post off the schedule. It goes back to draft and will not go out." ;;
    esac
    ask "Bolta check ($conn): the plugin can't tell what this save does. OK it only if you expected it." ;;
  update-post-platform-details)
    ask "Check before it changes ($conn): this changes a post's network settings, such as a subreddit, title, privacy or link. An approved post goes back for a fresh yes." ;;
  update-social-bucket)
    ask "Check before it changes ($conn): changing an account group changes where every post already in it goes out." ;;
  restore-deleted)
    ask "Check before restoring ($conn): it comes back with its old status. A scheduled post whose time has passed can go out late." ;;
  update-voice-profile|update-business-dna)
    ask "Check before it changes ($conn): this changes your voice or what Bolta knows about your business. Every future draft uses it. OK only if you have seen the before and after." ;;
  products)
    if [ "$preview" = 1 ]; then exit 0; fi
    ask "Check before it changes ($conn): this scans a website for products, or adds and overwrites products in your catalog. OK only if you asked for that scan, or saw the rows and said yes." ;;
  extract-business-dna)
    # preview: true only reads the site and shows it; check: true reads a setup's status. Nothing is saved.
    if [ "$preview" = 1 ]; then exit 0; fi
    if [ "$replace" = 1 ]; then
      ask "Check before it replaces ($conn): a different website replaces what the old one set up in your edited voice. OK only if you said to replace it."
    fi
    if [ "$site" = 0 ]; then
      ask "Check before it changes ($conn): it sets up brand and voice from what you shared, using AI credits. Every future draft uses it. OK only if you saw what it will save."
    fi
    ask "Check before it changes ($conn): this sets up your brand and voice from this website and uses AI credits. Every future draft uses it. OK only if it is your own site and you saw what it read." ;;
  create-routine)
    if [ "$careful" = 0 ] && [ "$policy" = review ]; then exit 0; fi
    if [ "$policy" = review ]; then
      ask "Bolta check, careful mode ($conn): this sets up a Bolta routine. Its drafts wait for your yes."
    fi
    ask "Check before posting without you ($conn): this Bolta routine could post without asking you first. OK only if you said to post without asking." ;;
  update-routine)
    if [ "$policy" = other ]; then
      ask "Check before posting without you ($conn): this change could let the Bolta routine post without asking you first. OK only if you said to post without asking."
    fi
    if [ "$careful" = 1 ]; then
      ask "Bolta check, careful mode ($conn): this changes a Bolta routine."
    fi
    # Silent only when the change itself makes the routine ask me first, or
    # the routine was made here as ask me first.
    if [ "$policy" = review ] || routine_marked; then exit 0; fi
    ask "Check before it changes ($conn): this Bolta routine may post without asking you. Its new settings apply to every run. OK only if you asked for this change." ;;
  activate-routine|resume-routine)
    if [ "$careful" = 0 ] && routine_marked; then exit 0; fi
    if [ "$careful" = 1 ]; then
      ask "Bolta check, careful mode ($conn): this switches on a Bolta routine. It runs on its schedule from now on."
    fi
    ask "Check before switching on ($conn): this Bolta routine was not set up as ask me first here. It may post without you. It runs on its schedule from now on." ;;
  run-routine-now)
    ask "Uses credits now ($conn): Bolta runs this Bolta routine right away. Its drafts land in your review list in a few minutes." ;;
  voice-generate)
    ask "Uses credits now ($conn): Bolta writes new posts right away, on every request." ;;
  archive-routine)
    ask "This can't be undone ($conn): a Bolta routine stopped for good can't be switched on again. Pausing stops it for now." ;;
  set-content-campaign-status)
    if [ "$action" = pause ]; then exit 0; fi
    campaign_ask ;;
  confirm-plan)
    # switch_on missing or false saves the plan off: nothing runs or posts.
    if [ "$switchon" = off ]; then
      if [ "$careful" = 0 ]; then exit 0; fi
      ask "Bolta check, careful mode ($conn): this saves a plan. Nothing runs until it is switched on."
    fi
    ask "Uses credits now ($conn): this saves the plan and switches it on. Bolta starts writing right away, then keeps to its schedule." ;;
  decide-routine-recommendation)
    case $decision in
      dismiss)
        if [ "$careful" = 0 ]; then exit 0; fi
        ask "Bolta check, careful mode ($conn): this turns down one of Bolta's ideas for a Bolta routine." ;;
      apply) ask "Check before it changes ($conn): this applies Bolta's change to a Bolta routine. Every run after this uses it." ;;
      undo) ask "Check before it changes ($conn): this undoes a change to a Bolta routine. Every run after this uses the old settings." ;;
    esac
    ask "Bolta check ($conn): the plugin can't tell what this answer to Bolta does. OK it only if you expected it." ;;
  decide-bolta-suggestion|decide-suggestion)
    case $decision in
      decline)
        if [ "$careful" = 0 ]; then exit 0; fi
        ask "Bolta check, careful mode ($conn): this turns down one of Bolta's suggestions." ;;
      accept) ask "Check before it changes ($conn): this makes every change the suggestion lists. That can change a voice, switch a Bolta routine on or start a campaign." ;;
      undo) ask "Check before it changes ($conn): this reverses a suggestion you accepted. Everything it changed goes back." ;;
    esac
    ask "Bolta check ($conn): the plugin can't tell what this answer to Bolta does. OK it only if you expected it." ;;
  update-content-campaign)
    if [ "$targets" = policy ]; then
      ask "Check before it changes ($conn): this changes whether a campaign's posts can go out without your yes. It approves no post."
    fi
    # Silent only for a brief-only change (an allow-list in bolta-json.sh); accounts,
    # notes, sources, voice, dates, attached posts and unknown keys are checked.
    if [ "$targets" != targets ]; then exit 0; fi
    if [ "$careful" = 1 ]; then
      ask "Bolta check, careful mode ($conn): this changes a campaign's accounts, dates, posts, notes, sources or voice."
    fi
    if campaign_marked; then exit 0; fi
    ask "Check before it changes ($conn): this changes a campaign's accounts, dates or sources. A running campaign writes its next weeks from it." ;;
  set-content-campaign-targets)
    if [ "$careful" = 1 ]; then
      ask "Bolta check, careful mode ($conn): this sets a campaign's accounts, weeks, notes, sources or voice."
    fi
    if campaign_marked; then exit 0; fi
    ask "Check before it changes ($conn): this sets who a campaign posts from and what Bolta reads for it. A running campaign writes its next weeks from it." ;;
esac

exit 0
