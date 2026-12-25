# Bolta for Social Media checks

Review social media posts and manage client approvals in Claude. See which drafts your team can approve, which need a client’s sign-off and which account will publish each post.

Checks includes the Bolta connector. Use it on its own or pair it with [Bolta for Social Media](https://claude.com/marketplace/plugins/bolta-for-social-media) to plan content, write in each brand’s voice and track results.

## Ask Claude

- **Client approvals.** “Which Facebook and Instagram posts are waiting on our team? Which still need client sign-off?”
- **Reviewers.** “Who still needs to approve the launch post?”
- **Scheduling.** “Show me tomorrow’s LinkedIn post, the company page, time and time zone.”
- **Batch approvals.** “Approve posts 1 and 3 for the times you showed me. Leave 2 in review.”
- **Revisions.** “Rewrite the opening of draft 2 and show me the new version before scheduling.”
- **Weekly routines.** “Will Monday’s drafts go to our team or straight to the client?”
- **Campaigns.** “Which accounts will this launch campaign use? Show me before starting it.”

## How approval works

Clients can approve individual posts or request changes in Bolta. Your team can’t approve on a client’s behalf. Changing the copy after sign-off requires a new review.

Approval can schedule a post automatically. If Bolta will choose a time, Checks asks you to confirm that choice.

## Supported channels

Review posts for Facebook Pages, Instagram, LinkedIn, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress. Publishing options vary by channel.

## Connect Bolta

Under **Connectors**, sign in to **Bolta** and choose your brands, or reuse your existing connection. Ask “What’s waiting for my approval?” to read the list without changing anything.

## When to expect a check

Claude asks in chat before approving, scheduling, publishing, replying, rejecting or deleting. It also asks before starting a routine or campaign, changing brand settings or spending credits right away. Saving a plain draft needs no confirmation.

This plugin runs no local hooks or scripts. Bolta cannot tell whether Claude asked. Set Claude to ask first for approvals, scheduling, publishing and rejection. A brand owner can allow publishing without review.

## Sent and stored

Claude sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and sees the requested brand data, such as drafts, accounts and analytics. Publishing sends content to the connected network. The plugin stores no passwords. It works with text and existing media. [See which actions spend credits or change your account](https://github.com/boltaai/bolta-skills/blob/main/plugins/bolta/DISCLOSURE.md).

[Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
