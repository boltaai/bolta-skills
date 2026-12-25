# Bolta for Social Media checks

Manage social media approvals for multiple clients without losing track of which version goes to which account. Ask for a numbered list of pending posts, check the copy and posting time, then decide which drafts are ready.

Checks includes the Bolta connector. Use it on its own or pair it with [Bolta for Social Media](https://claude.com/marketplace/plugins/bolta-for-social-media) for content planning, writing in each brand's voice, weekly routines, launch campaigns and analytics.

## Try these prompts

- **Client review.** “Which Facebook and Instagram posts are waiting on our team, and which still need the client's approval?”
- **Account check.** “Show me the exact text, LinkedIn page and time zone for tomorrow's post.”
- **Batch approvals.** “Approve posts 1 and 3 for the times you showed me. Leave 2 in review.”
- **Revisions.** “Rewrite the opening of post 2. Show me the new draft before scheduling it.”
- **Campaigns.** “Which accounts will this launch campaign use? Show me before starting it.”

Approval can schedule a post automatically. If Bolta will choose a time, Checks asks you to confirm that choice. A changed draft needs fresh approval. Posts waiting on a client stay with that client.

## Supported channels

Review posts for Facebook Pages, Instagram, LinkedIn, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress. Publishing options vary by channel.

## Connect Bolta

In Claude, open **Connectors** on this plugin's page, select **Bolta**, sign in and choose your brands. If the correct brands are already connected, use that connection. To start, ask “What's waiting for my approval?” Reading the list changes nothing.

## When to expect a check

Claude asks in chat before approving, scheduling, publishing, replying, rejecting or deleting. It also asks before starting a routine or campaign, changing brand settings or spending credits right away. Saving a plain draft needs no confirmation.

This plugin runs no local hooks or scripts. Bolta cannot tell whether Claude asked. Set Claude to ask first for approvals, scheduling, publishing and rejection. A brand owner can allow publishing without review.

## Sent and stored

Claude sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and sees the requested brand data, such as drafts, accounts and analytics. Publishing sends content to the connected network. The plugin stores no passwords. It works with text and existing media. [See which actions spend credits or change your account](https://github.com/boltaai/bolta-skills/blob/main/plugins/bolta/DISCLOSURE.md).

[Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
