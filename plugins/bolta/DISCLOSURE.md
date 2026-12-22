# What this connection can do

Everything runs as you, on the brands you ticked. Read-only tools (listing, reading, analytics) are not listed.

## What stops something going out

- **Posts:** Bolta's approval rules refuse to publish or schedule a post that isn't approved, or send it to review. This depends on the brand's setting: an owner or admin can set a brand to publish without review (`auto` or `aggressive`), and then routines and campaigns can publish on their own, whatever this plugin asks.
- **Everything else (replies, reactions, starting a routine or campaign, spending credits, deleting):** the yes is your AI app asking you. Bolta does not check that it asked.
- **Apps without plugin hooks:** the optional `bolta-checks` hooks run only in apps that support plugin hooks. Elsewhere there is no extra Bolta check, so set approve, schedule, publish and reject to ask first in your app.

| Effect | Tools | Notes |
|-|-|-|
| Publish or schedule on your connected networks | `publish-post`, `approve-many-posts`, `bulk-create-posts`, `create-wordpress-blog-post`, `update-wordpress-article` | Approving schedules a post. The last three can also schedule or publish when asked. `update-wordpress-article` changes an article that is already live. |
| Reply, react or send in public | `send-outreach-reply`, `publish-engagement-reply`, `reply-to-social-content`, `react-to-social-content` | Replies, likes, upvotes and reposts from a connected account. |
| Start automation that can post | `activate-routine`, `run-routine-now`, `confirm-plan`, `set-content-campaign-status` | Whether a run schedules, publishes or sends depends on the brand's approval setting. |
| Delete or turn down | `delete-post`, `restore-deleted`, `archive-routine`, `reject-post` | A deleted post can be restored for 7 days. Archiving keeps a routine's history. Rejecting keeps the post. |
| Spend credits | `voice-generate`, `extract-business-dna`, `run-routine-now`, `confirm-plan`, `activate-routine` | `confirm-plan` and `activate-routine` spend credits when they switch on runs. No tool makes a payment or changes billing. |
| Change approval or visibility | `set-brand-approval`, `upload-library-image` | Loosening review needs an owner or admin and shows what would publish without review first. `upload-library-image` puts an image in your public Media Library. |

No tool adds or removes people, changes roles, or connects or disconnects an account. `get-connect-link` only gives a link you finish in your browser.

## Pictures and video

This connection is for text and the pictures or video you already have. Its tools offer no way to ask Bolta for new pictures or video, and the skill sends none. The Bolta server then:

- refuses (`media_generation_not_available_here`) to save, switch on, run or start a routine or campaign whose settings make pictures or video, or to accept a suggestion that would turn them on, and removes prompts, scripts and scenes from what it returns;
- plans text only: whatever the request says, a plan made here has no picture or video settings, and a network that needs a picture or video is left out or refused;
- also refuses planner and routine requests, and plan results, whose wording asks for a script, scene or image prompt. That wording check is a list of phrases, so a different wording can get through and end up as text in a draft. It still makes no picture or video.

What this does not promise:

- The standard Bolta address (`https://mcp.bolta.ai/mcp`) has no such limit, the same sign-in works on it, and connections made there earlier keep it.
- A brand's own default setting to add pictures, and Bolta's first-draft setup, can add a picture without a request from this connection. This connection refuses to start a campaign for a brand whose default is on; other paths are not checked.
- Media wording inside a post's own text is not checked.

A routine or campaign with pictures or video that you set up on bolta.ai can still be read, reviewed and paused here.

## Sent and stored

Bolta (mcp.bolta.ai) gets your requests and decisions, and sends back what your AI app asks to read: your brands, posts and drafts, voice, analytics and the text of mentions and replies. Your AI app sees all of it. When you publish, reply or react, Bolta sends that to the networks you connected, and to WordPress when you ask. The plugin makes no network calls of its own. Each social account is connected by its owner; the plugin never asks for or uses another person's login. The optional `bolta-checks` hooks run small shell scripts on your machine and send nothing.
