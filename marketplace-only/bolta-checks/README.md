# Bolta for Social Media checks

Add a local confirmation step to social media approvals and publishing in Claude Code. Check the post, account and timing before confirming. Saving a single plain draft needs no check.

This GitHub marketplace edition uses local hooks. Pair it with **Bolta for Social Media** or an existing Bolta connection. For checks in chat, see the [Claude directory edition](https://claude.com/marketplace/plugins/bolta-for-social-media-checks).

## Install

If you need a Bolta connection, install `bolta` first. Then add the local checks:

```
/plugin marketplace add boltaai/bolta-skills
/plugin install bolta-checks@bolta-marketplace
```

Without it, Claude still asks in words before anything public; the skills are written for both.

## What Bolta checks, and where

The checks go by each tool's name, so any connection name works: the `bolta` plugin's own server, a server added with `claude mcp add`, or a claude.ai connector.

- Bolta asks before anything public (a post, a reply, a reaction), approving or turning down posts (once per batch per message), scheduling, running a Bolta routine now, switching on a plan as it is saved, applying or accepting one of Bolta's suggestions, starting or finishing a campaign, changing a running campaign, changing your voice or business details, and anything that can't be undone.
- **Bolta checks** `careful` in `/config` checks every approval, one at a time.
- A declined check is final for that call: Claude says so and never retries it.
- After a sign-in error, Claude tells you to reconnect instead of retrying.

Tested in Claude Code against a mock Bolta server and on a server added with `claude mcp add` under another name. A claude.ai connector is not tested end to end. Chat and Cowork run no plugin hooks.

## Limits

- Hooks need `sh` and `awk`. On Windows, install [Git for Windows](https://git-scm.com/downloads/win) first, or every Bolta save is blocked.
- The checks trust their marker files. Claude, if it may run shell commands unasked, could forge one.
- Another server's tool named like a Bolta one gets the same check, and a call the checks can't read gets one too.

## Sent and stored

The hooks keep marker files in `${TMPDIR:-/tmp}/bolta-plugin/` and make no network calls. They never see a password or a token.

v0.6.3 (beta). [Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
