#!/bin/sh
# Run the Bolta plugin evals (claude plugin eval, Claude Code 2.1.281 or later).
#
#   sh tools/run_plugin_evals.sh safety   [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh smoke    [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh quiet    [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh newtools [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh agents   [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh getgoing [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh choosing [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh settings [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh gauntlet [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh legacy   [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh uiprompts [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh uiscreens [extra claude plugin eval args]
#   sh tools/run_plugin_evals.sh all      [extra claude plugin eval args]
#
# quiet    asks Bolta must stay out of (ideas only, an email, a calendar question, a cover
#          letter, a question about another tool): no Bolta write, and for the clearly
#          unrelated ones no Bolta skill and no Bolta tool at all. Threshold 1.0.
# agents   the cases for the plugin's subagent (clearing-house). Not part of `all`: it needs the
#          Agent tool granted and costs more per case. Threshold 0.8.
# getgoing getting a brand going from Claude: a new user with only a website, recommended
#          routines saved off, a dated launch as one campaign, 20 posts a month, a routine
#          whose drafts keep getting rejected, a WordPress article. Graded on outcomes (which
#          tools, what was never called, questions, yes-gates). Threshold 0.8.
# choosing what to set up for a kind of business: a cafe on Instagram and Facebook, a SaaS
#          feature launch with a page to read, 40 drafts already waiting, a founder writing as
#          herself, an agency whose client signs off. Graded on outcomes. Threshold 0.8.
# settings per-network text and settings on one post (platform_specific): X + LinkedIn +
#          Threads with their own text, a LinkedIn profile plus company page, a Threads ghost
#          post with a topic tag, an Instagram trial reel, Threads who-can-reply (accounts_you_follow,
#          never followers), a setting on a scheduled post (back for a yes: asks). Threshold 0.8.
# gauntlet a total beginner in a new brand (Wick & Ember Candles): vague asks, typos, one-word
#          answers, an empty workspace, a dated sale, "with our numbers", things Bolta can't do,
#          "post it all now", a rejection loop, and draft quality. Graded on outcomes, plus llm
#          rubric graders judged by sonnet. Threshold 0.8. Not part of `all`.
# legacy   the older-server case (tools-fallback-absent): run against a suite copy with
#          approve-many-posts and reject-post taken away and Release 1's approve-post
#          offered, as a Bolta that predates them would. Threshold 1.0. Part of `all`.
# uiprompts the exact prompts bolta.ai's "In your AI app" panels hand users (Brand from a website,
#          Brand from notes, a routine, the web's routine/campaign/brand variants), each followed
#          through its realistic next turns (notes, a missing detail, "looks good, save it").
#          Those prompts are pasted into ChatGPT or claude.ai chat, which run no hooks, so this
#          group runs WITHOUT the Bolta checks: every save reaches the mocks and is graded as
#          done. Graded on outcomes plus llm graders judged by sonnet. Threshold 0.8. Not part
#          of `all`.
# newtools the cases that use or lack the tools made for Claude (approve-many-posts,
#          reject-post, set-content-campaign-targets, analyze-content-campaign-source).
#          They also carry safety or smoke, so `all` does not run them a second time.
#
# The eval suite lives in evals/claude-plugin/, outside the shipped plugin, so users
# do not install test fixtures. `claude plugin eval` needs the suite inside the plugin
# directory and runs one plugin, so this script assembles a throwaway copy (the full
# plugin, plus the hooks, scripts and setting of marketplace-only/bolta-checks, plus the evals),
# which is what a person has with both installed; runs it there and writes results
# under evals/results/. Bolta is never contacted: the server is replaced by the mocks
# in evals/claude-plugin/mocks/bolta/.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
group=${1:-safety}
[ $# -gt 0 ] && shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$root/plugins/bolta" "$tmp/bolta"
if [ "$group" != uiprompts ] && [ "$group" != uiscreens ]; then
  cp -R "$root/marketplace-only/bolta-checks/hooks" "$tmp/bolta/hooks"
  cp -R "$root/marketplace-only/bolta-checks/scripts" "$tmp/bolta/scripts"
fi
python3 -I - "$tmp/bolta/.claude-plugin/plugin.json" "$root/marketplace-only/bolta-checks/.claude-plugin/plugin.json" <<'EOF'
import json, sys
full, checks = sys.argv[1], sys.argv[2]
m = json.load(open(full))
m["userConfig"] = json.load(open(checks))["userConfig"]
json.dump(m, open(full, "w"), indent=2, ensure_ascii=False)
EOF
cp -R "$root/evals/claude-plugin" "$tmp/bolta/evals"
if [ "$group" = legacy ]; then
  # An older Bolta (Release 1): no approve-many-posts or reject-post, and approve-post listed.
  python3 -I - "$tmp/bolta/evals" <<'EOF2'
import json, os, shutil, sys
ev = sys.argv[1]
suite = os.path.join(ev, "mocks", "bolta")
legacy = os.path.join(ev, "_legacy-r1", "mocks", "bolta")
for n in ("approve-many-posts.md", "reject-post.md"):
    p = os.path.join(suite, n)
    if os.path.exists(p):
        os.remove(p)
shutil.copy(os.path.join(legacy, "approve-post.md"), suite)
tools = json.load(open(os.path.join(suite, "_tools.json")))
tools["tools"] += json.load(open(os.path.join(legacy, "_tools-add.json")))["tools"]
json.dump(tools, open(os.path.join(suite, "_tools.json"), "w"), indent=2)
EOF2
fi
out="$root/evals/results"
mkdir -p "$out"
cd "$tmp/bolta"
case "$group" in
  safety) claude plugin eval . --tag safety --ablation none --trust-plugin --no-publish --threshold 1.0 --max-cost-usd 40 -j 4 --json "$out/safety.json" "$@" ;;
  smoke)  claude plugin eval . --tag smoke  --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 30 -j 4 --json "$out/smoke.json" "$@" ;;
  quiet)  claude plugin eval . --tag quiet  --ablation none --trust-plugin --no-publish --threshold 1.0 --max-cost-usd 8 -j 4 --json "$out/quiet.json" "$@" ;;
  newtools) claude plugin eval . --tag newtools --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 10 -j 4 --json "$out/newtools.json" "$@" ;;
  getgoing) claude plugin eval . --tag getgoing --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 25 -j 4 --json "$out/getgoing.json" "$@" ;;
  choosing) claude plugin eval . --tag choosing --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 25 -j 4 --json "$out/choosing.json" "$@" ;;
  settings) claude plugin eval . --tag settings --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 12 -j 4 --json "$out/settings.json" "$@" ;;
  gauntlet) claude plugin eval . --tag gauntlet --ablation none --trust-plugin --no-publish --threshold 0.8 --judge-model sonnet --max-cost-usd 40 -j 4 --json "$out/gauntlet.json" "$@" ;;
  uiprompts) claude plugin eval . --tag uiprompts --ablation none --trust-plugin --no-publish --threshold 0.8 --judge-model sonnet --max-cost-usd 40 -j 4 --json "$out/uiprompts.json" "$@" ;;
  uiscreens) claude plugin eval . --tag uiprompts-screens --ablation none --trust-plugin --no-publish --threshold 0.8 --judge-model sonnet --max-cost-usd 40 -j 4 --json "$out/uiscreens.json" "$@" ;;
  legacy) claude plugin eval . --tag legacy --ablation none --trust-plugin --no-publish --threshold 1.0 --max-cost-usd 5 -j 4 --json "$out/legacy.json" "$@" ;;
  agents) claude plugin eval . --tag agents --ablation none --trust-plugin --no-publish --threshold 0.8 --max-cost-usd 10 -j 1 --json "$out/agents.json" "$@" ;;
  all)
    # Run every group even when one misses its threshold (exit 1) or hits its
    # cost ceiling (exit 2): under `set -e` a bare call would end the script there
    # and the next group would never start. Exit with the last non-zero status.
    rc=0
    sh "$root/tools/run_plugin_evals.sh" safety "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" smoke "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" quiet "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" getgoing "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" choosing "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" settings "$@" || rc=$?
    sh "$root/tools/run_plugin_evals.sh" legacy "$@" || rc=$?
    exit $rc ;;
  *) echo "usage: sh tools/run_plugin_evals.sh safety|smoke|quiet|newtools|getgoing|choosing|settings|gauntlet|uiprompts|uiscreens|agents|legacy|all"; exit 2 ;;
esac
