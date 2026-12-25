# Bolta for Social Media

Bolta is a social media scheduler with client approvals. Turn a brief into a week of posts tailored to each channel. Keep each brand’s voice, accounts and review queue separate.

## Try these prompts

- **Brand Intelligence.** “Use our website and writing samples to learn our voice, audience and products. Show a sample.”
- **Cross-posting.** “Turn these launch notes into a Facebook Page update, a LinkedIn post and an X thread.”
- **Instagram Reels.** “Write separate Instagram and TikTok captions for this video.”
- **Client approvals.** “Send drafts 1 and 3 to Maya for approval. Keep 2 with our team.”
- **Scheduling.** “Schedule the approved LinkedIn post for Tuesday at 9 a.m. Chicago time.”
- **Routines.** “Every Monday, draft three posts from our latest blog for review.”
- **Campaigns.** “Plan two weeks of posts for our webinar. Show me the plan first.”
- **Analytics.** “Which posts got the most engagement last month? What should we try next?”
- **Replies.** “Draft a reply to this comment in our voice.” Share the comment link. Replies require Premium or Team.

Routines run even with the app closed. Campaigns last one to four weeks. Clients can approve posts or request changes in Bolta. Approval can schedule a post automatically.

## Supported channels

Facebook Pages, Instagram, LinkedIn, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress.

Instagram and Pinterest need media. TikTok and YouTube need video. Attach existing photos or videos to individual posts. This connection offers no way to make new ones. Routines and campaigns here use text.

## Connect Bolta

<!-- host-note -->
In Claude, open **Connectors**, sign in and choose your brands. Say “I just connected Bolta” to start. For a final review in chat, add [Bolta for Social Media checks](https://claude.com/marketplace/plugins/bolta-for-social-media-checks).

### Claude Code

```
/plugin marketplace add boltaai/bolta-skills
/plugin install bolta@bolta-marketplace
```

Sign in via `/mcp`. Run `/bolta:bolta`. For local checks, install `bolta-checks@bolta-marketplace`.
<!-- /host-note -->

### Already connected?

```
npx skills add boltaai/bolta-skills --skill bolta
```

## Approval settings

By default, Bolta requires approval before publishing. An owner can allow a brand to publish without review. Your app asks for confirmation. Bolta can't tell whether it asked. Apps without plugin hooks show no Bolta check dialog. Set your app to ask first before approving, scheduling, publishing or rejecting.

## Sent and stored

Your app sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and receives brand data, posts, voice and analytics. Account owners connect their own profiles. The plugin stores no passwords. [DISCLOSURE.md](DISCLOSURE.md) explains publishing, data sharing, credit use and media limits.

v0.6.1 (beta). [Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
