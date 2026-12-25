# Bolta for Social Media checks

Pair Checks with [Bolta for Social Media](https://claude.com/marketplace/plugins/bolta-for-social-media) to manage client approvals in Claude. The main plugin turns a campaign brief into posts in each brand’s voice. With Checks, review the exact copy, account and posting time before you approve.

Use Checks on its own with the included Bolta connector. Agencies and social media teams can select multiple brands in one organization and see which posts need team or client approval.

## Ask Claude to

- Separate drafts waiting on your team from posts waiting on clients. See who still needs to respond.
- Check whether a LinkedIn post is going to a company page or a personal profile.
- Review a batch of drafts, approve selected posts by number and leave the rest in review.
- Show the revised caption and list the attached media before sending a post back to a client.
- Identify who receives drafts from a weekly routine and which accounts a launch campaign will use.
- Confirm which posts Bolta scheduled and flag any that still need a time.

## How client approval works

Clients can approve individual posts or request changes in Bolta. While a post waits for the client, your team can review other drafts but can’t approve that post on the client’s behalf.

When multiple reviewers are required, each must approve the same version. Changing the copy, media or destination account after sign-off means the client needs to review the new version.

Approval can schedule a post automatically. If Bolta will choose a time, Checks asks you to confirm that choice. If you set a time, you can review it in the brand’s time zone.

## Supported channels

Review posts for Facebook Pages, Instagram, LinkedIn, X (Twitter), TikTok, YouTube, Threads, Bluesky, Pinterest, Reddit, Mastodon, Discord and WordPress. Publishing options vary by channel.

## Seven prompts to try

- **Client approvals.** “Which Facebook and Instagram posts are waiting on our team? Which still need client sign-off?”
- **Reviewers.** “Who still needs to approve the launch post?”
- **Scheduling.** “Show me tomorrow’s LinkedIn post, the company page, time and time zone.”
- **Batch approvals.** “Approve posts 1 and 3 for the times you showed me. Leave 2 in review.”
- **Revisions.** “Rewrite the opening of draft 2 and show me the new version before scheduling.”
- **Weekly routines.** “Will Monday’s drafts go to our team or straight to the client?”
- **Campaigns.** “Which accounts will this launch campaign use? Show me before starting it.”

## Agency walkthrough for a three-post launch

Harbor Coffee is opening a second location. Maya is the client reviewer.

1. **Choose Harbor Coffee.** If needed, invite Maya as a reviewer under **People & access** in Bolta.
2. **Check the drafts.** Verify the opening date, accounts and local times for Facebook, Instagram and LinkedIn.
3. **Request approval.** Review the full Facebook and Instagram posts and confirm that Maya should receive them. Keep LinkedIn as a draft.
4. **Fix one caption.** Maya approves Facebook and requests an address correction on Instagram. Update that caption and resend it through **Approvals** in Bolta.
5. **Verify the schedule.** After Maya approves the revision, check both posting times and confirm LinkedIn is still a draft.

## Connect Bolta

Under **Connectors**, sign in to Bolta and choose your brands, or reuse an existing connection. Asking “What’s waiting for my approval?” changes nothing.

After installation or an update, Checks may suggest adding Bolta for Social Media on first use. It's optional.

## What Checks confirms

Claude asks before approving, scheduling, publishing, replying, rejecting, deleting, starting routines or campaigns, changing brand settings or spending credits immediately. Saving a plain draft needs no confirmation.

These checks run in chat without local hooks or scripts. Bolta can’t verify that Claude asked. Set Claude to ask first for approvals, scheduling, publishing and rejection. Brand owners can allow publishing without review.

## Sent and stored

Claude sends requests and decisions to `https://mcp.bolta.ai/mcp/claude` and receives requested brand data, including drafts, accounts and analytics. Publishing sends content to the connected network. The plugin stores no passwords. It uses text and existing media. [Review actions and credit use](https://github.com/boltaai/bolta-skills/blob/main/plugins/bolta/DISCLOSURE.md).

[Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
