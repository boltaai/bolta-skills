# Bolta for Social Media

Say “I just connected Bolta.” Review Brand Intelligence, then try a draft in your voice.

## Ask for

- "Plan a week of LinkedIn posts about our new pricing." Drafts in your voice; "yes to 1, 3 and 4" schedules them.
- "Keep me posting every week." A **Bolta routine** writes drafts every Monday, even with this app closed.
- "We launch on Nov 3." A **campaign**: 1 to 4 weeks, a strategy, a verdict.
- "What's waiting?" or "Any mentions?" With 8+ drafts or 10+ mentions, read-only helpers sort them first. You decide.

Start with `/bolta:bolta` or "set me up".

## Install

Connect Bolta (`https://mcp.bolta.ai/mcp/claude`) in your AI app, sign in, tick the brands, then add the skill: `npx skills add boltaai/bolta-skills --skill bolta`.

<!-- host-note -->
In apps with plugin marketplaces (for example Claude Code 2.1.295+):

```
/plugin marketplace add boltaai/bolta-skills
/plugin install bolta@bolta-marketplace
```

`/mcp`, pick `bolta`, sign in. `/plugin install bolta-checks@bolta-marketplace` adds the Bolta checks.

claude.ai and Cowork (untested): add this repository as a marketplace, install Bolta for Social Media, connect Bolta under Customize > Connectors; keep approve, schedule, publish and reject on "Needs approval".
<!-- /host-note -->

## What Bolta checks

By default Bolta refuses to publish a post that isn't approved. Your yes is your AI app asking you; Bolta can't tell whether it asked. An owner can let a brand publish without review. Apps without plugin hooks show no Bolta check: set approve, schedule, publish and reject to ask first.

<!-- host-note -->
In apps with plugin hooks (for example Claude Code), `bolta-checks` shows a Bolta check before anything public, approving, turning down or scheduling, spending credits now, changing your voice, business details or a running campaign, and anything that can't be undone. Saving drafts needs none. **Bolta checks** `careful` in `/config` checks every approval.
<!-- /host-note -->

## Limits

- Text, and pictures or video you already have (public link or upload). This connection offers no way to make new ones; DISCLOSURE.md lists what can slip through. Instagram and Pinterest need an image or video; TikTok and YouTube, a video.
- One connection reaches the brands you tick; for a new brand, reconnect and tick it.

## Sent and stored

Bolta (mcp.bolta.ai) gets your requests and decisions and sends back your posts, voice and analytics; your AI app sees them. Owners connect their own accounts. Sign-in is your AI app's: the plugin never sees a password and makes no network calls of its own. What each tool can send, publish, delete, spend or change: [DISCLOSURE.md](DISCLOSURE.md).

v0.6.0 (beta). [Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
