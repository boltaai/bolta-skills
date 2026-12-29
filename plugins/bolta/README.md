# Bolta for Social Media

<!-- host-note -->

Bolta helps agencies, marketing teams, founders and creators plan content, write in each brand’s voice, manage client approvals, schedule posts and analyze performance in Claude.

Manage multiple brands, each with its own voice, accounts, content and approvals.

Bolta may add its own promotional invitation to optional email reminders after an answer. The invitation is optional. No email reminders are enabled unless you opt in on Bolta.

Ask Claude to

- Turn blog posts, meeting notes, documents and announcements into posts tailored to each platform.
- Set up Brand Intelligence from your website and writing samples to capture your voice, audience and products.
- Schedule posts for a specific time or publish approved content right away.
- Send drafts to clients or teammates for approval and see who still needs to respond.
- Set up Bolta routines to draft fresh content every week, even when Claude is closed.
- Plan and run campaigns for product launches, promotions and events.
- Compare engagement across posts and channels with social media analytics.
- Draft replies to comments and mentions in your brand’s voice on Premium or Team.

Try asking

- “Turn this blog into three LinkedIn posts, a Facebook Page update and an X thread.”
- “Every Monday, prepare a week of content for my client’s approval.”
- “Which posts still need client sign-off?”
- “Build a two-week campaign for our product launch.”
- “Which posts performed best last month, and what should we try next?”

Supported platforms

Facebook Pages, Instagram, LinkedIn, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress.

Use existing photos and videos for individual posts. Routines and campaigns in Claude use text.

Clients can approve posts or request changes in Bolta. Approval can schedule posts automatically, depending on the brand’s settings.

Pair Bolta for Social Media with Bolta for Social Media checks for a final review in chat before publishing.

<!-- /host-note -->

## A webinar launch in nine prompts

Campaigns last one to four weeks. This example uses two weeks to promote a webinar.

### Plan the campaign

- **Brand Intelligence.** “Use our website and writing samples to learn our voice, audience and products. Show a sample.”
- **Campaigns.** “Plan two weeks of posts for our webinar. Show me the plan first.”
- **Routines.** “Every Monday, draft three posts from our latest blog for review.”

### Draft posts and get client approval

- **Cross-posting.** “Turn these launch notes into a Facebook Page update, a LinkedIn post and an X thread.”
- **Instagram Reels.** “Write separate Instagram and TikTok captions for this video.”
- **Client approvals.** “Send drafts 1 and 3 to Maya for approval. Keep 2 with our team.”

### Schedule posts, reply and measure engagement

- **Scheduling.** “Schedule the approved LinkedIn post for Tuesday at 9 a.m. Chicago time.”
- **Replies.** “Draft a reply to this comment in our voice.” Share the comment link. Replies require Premium or Team.
- **Analytics.** “Which posts got the most engagement last month? What should we try next?”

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

## Media requirements

Instagram and Pinterest need media. TikTok and YouTube need video. Attach existing photos or videos to individual posts. This connection offers no way to make new ones.

## Approval settings

By default, Bolta requires approval before publishing. An owner can allow a brand to publish without review. Your app asks for confirmation. Bolta can't tell whether it asked. Apps without plugin hooks show no Bolta check dialog. Set your app to ask first before approving, scheduling, publishing or rejecting.

## Sent and stored

Your app sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and receives brand data, posts, voice and analytics. Account owners connect their own profiles. The plugin stores no passwords. [DISCLOSURE.md](DISCLOSURE.md) explains publishing, data sharing, credit use and media limits.

v0.6.7 (beta). [Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
