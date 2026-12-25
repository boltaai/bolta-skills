# Bolta for Social Media

Plan a week of social media posts, get client approvals and schedule content in one conversation. Agencies and marketing teams can keep each brand's voice, accounts and review queue separate.

## Try these prompts

- **Brand voice.** “Use our website and these writing samples to set up Brand Intelligence. Show me a sample post first.”
- **Cross-posting.** “Turn these launch notes into a Facebook Page update, a LinkedIn post and an X thread.”
- **Client approvals.** “Send drafts 1 and 3 to Maya for approval. Keep 2 with our team.”
- **Scheduling.** “Schedule the approved LinkedIn post for Tuesday at 9 a.m. Chicago time.”
- **Routines.** “Every Monday, draft three posts from our latest blog for review.” Routines run even with the app closed.
- **Campaigns.** “Plan two weeks of posts leading up to our webinar.” Campaigns run for one to four weeks.
- **Analytics.** “Which posts earned the most engagement last month? What should we try next?”
- **Replies.** “Draft a reply to this comment in our voice.” Share the comment link. Replies require Premium or Team.

Clients approve individual posts or request changes in Bolta. See who still needs to respond. Approval can schedule a post automatically.

## Connect Bolta

<!-- host-note -->
In Claude, open **Connectors**, sign in to Bolta and choose your brands. Say “I just connected Bolta” to get started. For a final review in chat, add [Bolta for Social Media checks](https://claude.com/marketplace/plugins/bolta-for-social-media-checks).

For Claude Code:

```
/plugin marketplace add boltaai/bolta-skills
/plugin install bolta@bolta-marketplace
```

Sign in via `/mcp`. Run `/bolta:bolta` to start. For local checks, install `bolta-checks@bolta-marketplace`.
<!-- /host-note -->

Already connected? Install just the skill:

```
npx skills add boltaai/bolta-skills --skill bolta
```

## Supported channels

LinkedIn, Instagram, Facebook, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress.

Instagram and Pinterest require media. TikTok and YouTube require video. Use existing images or videos for individual posts. This connection offers no way to make new ones. Routines and campaigns here use text.

## Approval settings

By default, Bolta requires approval before publishing. An owner can allow a brand to publish without review. Your app asks for confirmation. Bolta can't tell whether it asked. Apps without plugin hooks show no Bolta check dialog. Set your app to ask first before approving, scheduling, publishing or rejecting.

## Sent and stored

Your app sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and receives brand data, posts, voice and analytics. Account owners connect their own profiles. The plugin stores no passwords. [DISCLOSURE.md](DISCLOSURE.md) explains publishing, data sharing, credit use and media limits.

v0.6.0 (beta). [Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
