# Replies: a pasted link

Read from [joining conversations](replies-joining-conversations.md) when the user pastes a post's link.

Use `get-social-content(account_id, target_url)` once with a connected account on the same network. Reuse the result.

**Starter.** Five successful public post reads per brand per UTC month on X, Reddit, Threads, Bluesky or Mastodon. Show the original post only. Missing replies tell you nothing about the conversation. Never draft or send a reply or react on Starter. At the limit, give the returned reset date and offer to help preview an original post from a topic the user supplies. Stop there.

**Premium or Team.** Use the returned target id and type. For Bolta to write a reply, register the post first. `draft-engagement-reply` without `opportunity_id`, with `account_id`, `campaign_id`, `platform`, `target_id` and `target_type`, returns an `opportunity_id`; call it again with that id to draft. It needs a `campaign_id` for that account and network: from a search with it, or a past reply in `list-engagements`. A fresh X or LinkedIn account has none: offer to send the user's own words as written with `reply-to-social-content`, or skip. LinkedIn: pass the post text the user pastes as `content`, and say it's their paste.
