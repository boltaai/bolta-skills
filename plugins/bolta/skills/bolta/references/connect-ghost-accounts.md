# Accounts added without connecting

For drafts in someone's voice when their social account isn't being connected. The user gives a name and pastes a few posts that person wrote; Bolta learns the voice from those posts. Nobody signs in to anything, and Bolta never reads the person's account. In `list-accounts` its `token_status` is `ghost`. Worked: [ghost-account-add](../examples/ghost-account-add.json).

## Adding one

It happens in Bolta only; nothing here creates one. Say:

> In Bolta, open Brand > Accounts (bolta.ai/dashboard/knowledge-base?tab=accounts), open the arrow next to "Connect account" and pick "Add without connecting". Choose the network, type their name, paste 3 to 5 posts they wrote, and press "Add account".

- Up to 10 posts, one per box, 3,000 characters each. Learning takes up to 30 seconds.
- Networks: LinkedIn, X, Threads, Bluesky, Reddit, Mastodon, Instagram, TikTok, Facebook.
- "Paste posts" on its row replaces the posts Bolta learned from. "Remove" on the row takes it away.
- On "done", read `list-accounts` again: a `ghost` row with their name means it was added.

## What it does and doesn't

- Bolta writes drafts for it. That is the whole job: it is finished as it is, and connecting is not a missing step.
- It never posts. Its drafts can be approved, but an approved one stays in Bolta.
- It is not disconnected. Never call it that and never offer a "reconnect".

## Only if they later want posts to go out

Raise this only when the user asks to publish for that person.

- Only the account's owner connects it, signing in on the network's own page. For someone else's account, an owner or admin sends that person a connect-only link ([team-and-integrations](connect-team-and-integrations.md)). The user's own account: "Connect <network>" on its row.
- Connecting alone leaves the voice and drafts with the added one. On its row, "Already connected?" moves them to the real account, and the added row disappears. After "Connect <network>" on the row, Bolta offers the same move.
- Then read `list-accounts` again: the `ghost` row gone and a valid one there means it moved. Approved drafts go out at their chosen time if still ahead, else the next free slot; a draft still waiting for a yes keeps waiting. Read the times with `list-workspace-posts` and the account's id in `account_ids` before saying them.

## Always

- Follow the house rules in the Bolta skill.
- Never ask for, accept or use another person's password, and never tell anyone to sign in as someone else.
- The pasted posts must be the person's own, never ones you or Bolta wrote.
- Never say drafts will post because the account was connected; only the move releases them.
