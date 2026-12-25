# Bolta for Social Media checks

See the exact post, account and time before you say yes. The Bolta connector is included, so you can use Checks on its own.

For weekly drafts in your voice, content planning and launch campaigns, pair Checks with [Bolta for Social Media](https://claude.com/marketplace/plugins/bolta-for-social-media). Both plugins use the same Bolta connection.

## Get started

1. Open **Connectors** on this plugin's page and select **Bolta**. If you already connected the right brands, use that connection. Otherwise, sign in to Bolta and choose your brands.
2. Ask “What's waiting for my approval? Show me the posts without changing anything.”
3. Check the account, text and time. Approval can schedule a post automatically. Ask for an edit, approve a specific post or leave it waiting.

## What Bolta checks

- Publishing posts and articles, updating live articles, replying and reacting.
- Approving, scheduling, turning down, deleting or restoring posts.
- Running or switching on a Bolta routine, and starting, changing or finishing a campaign.
- Changing approval settings, your voice or business details, and anything that spends credits right away.

Saving a plain draft needs no confirmation. A changed post needs a fresh yes. If you say no, Claude stops. After a sign-in error, reconnect Bolta before continuing.

## Limits

Claude asks for confirmation in the conversation. This plugin runs no local hooks or scripts. Bolta cannot tell whether Claude asked. Set Claude to ask first before approving, scheduling, publishing or rejecting. A brand owner can allow routines or campaigns to publish without review.

The connector works with text and existing pictures or video. See [what the connector can do](https://github.com/boltaai/bolta-skills/blob/main/plugins/bolta/DISCLOSURE.md) for limits and which actions spend credits.

## Sent and stored

Claude sends requests and decisions to Bolta at `https://mcp.bolta.ai/mcp/claude`. Bolta returns the requested brand data, such as drafts, account details and analytics. Claude sees those results. Publishing sends content to the connected network. You sign in through Bolta. Checks stores no passwords or files locally.

[Privacy](https://bolta.ai/privacy-policy) · [Terms](https://bolta.ai/tos) · [Support](https://bolta.ai/support) · MIT licence
