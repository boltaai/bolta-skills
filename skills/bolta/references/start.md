# Start

Use for a new connection, “what next?”, setup, or getting a posting routine going. An explicit task like “draft a post” goes straight to its playbook.

## Done when

They can continue in this chat from the first unfinished step. Say what changed and what still needs their attention.

## Know this

**New or returning.** Resolve the brand before scoped reads. Use `workspace_id` throughout. Client reviewers only review assigned posts. Check `list-accounts` and `brand_intelligence.next_action`. Follow `next_step` within the request. Refresh after changes.

- **connect_account** or **reconnect_account**. For setup, lead with the exact `get-connect-link` (use their network if named). Explain that connecting in the browser lets Bolta learn from their posts and gives drafts a destination. Recheck on return. If they skip, continue here. A known site can be previewed in the same reply.
- **setup_brand** or a requested setup with missing business or voice. Follow [Brand Intelligence](start-brand-setup.md). A starting voice alone does not mean setup is finished. **check_setup** means follow the running setup there.
- **review_brand** or **assign_voice**. Confirm the intended profile and verify account assignments. Never restart setup. For manual changes link to [Brand > Voices](https://bolta.ai/dashboard/knowledge-base?tab=voices). Preserve existing choices.
- **first_draft**. Offer one post about a real product or topic. Confirm the destination, check its assigned voice and `get-posting-rules`. Show it here and ask before [saving](post.md). **resume_draft**. Find the existing draft via `list-workspace-posts` (`status: "draft"`), ask which if unclear, then `get-post` and [review](review.md) it. Avoid duplicates.
- **offer_weekly_prep** or **review_weekly_prep**. Follow [weekly prep](start-weekly-prep.md). Skip completed or declined steps.
- **offer_routine**. For onboarding only, check `list-routines` after confirmed publication. If none exists, offer one fitting routine. For weekly prep use [its own plan](start-weekly-prep.md). **ready**. Show [what's waiting](today.md) and [what it knows](start-first-session-voice.md). **unavailable**. Respect access limits.

**For recurring work only.** Read `list-routines`, `list-content-campaigns`, `list-business-dna` and the pending `list-inbox-items` count. Compatible review-only drafts can start with their brief alone. Honor required sources, history and accounts.

1. Offer one fitting routine. Show several only for distinct requested jobs. Honor named networks. Routines made here write text: no pictures, video, Instagram, TikTok, YouTube or Pinterest in the plan; only those networks wanted, or none named and only those connected: save none ([start-matching.md](start-matching.md)).
   - Call `plan` with `kind: "routine"`, or `kind: "recommend"` for several. Use their goal as `ask` and [known facts](routine-planner-context.md) as `context`. Say what informed it. Show name, day, time, networks, drafts per run and why.
   - Only if unavailable, use `list-routine-templates` once. Preserve available defaults. Show choices for confirmation. Never invent bindings.
2. Advise 3-6 drafts weekly. Honor their cadence. With 10+ waiting, name the count and offer review first. Say "Every draft waits for your yes."
3. Ask once, "Which should I save switched off, and is a launch, sale or event coming up?" A date means a separate [campaign](campaign.md). Text only. Use `plan` with `kind: "campaign"`, `context` and `links`.

Ask at most two questions per reply. A yes saves the selected plan switched off ([start-saving.md](start-saving.md)). For routine examples see [first session](start-first-session.md).

## Tools

- `list-workspaces`, `list-accounts`, `get-voice-context`, `list-business-dna`, `list-routines`, `list-content-campaigns`, `list-inbox-items`, `list-workspace-posts`.
- `get-connect-link`, `extract-business-dna`, `products`: accounts, brand, voice.
- `plan`, `plan-routine`, `plan-campaign`, `recommend-routines`: planning. `revise-plan`: changes. `confirm-plan`: save.
- `list-routine-templates`, `create-routine`, `activate-routine`: without it, and switching on.

## Hand off

[review](review.md), [routine](routine.md) (drafts keep missing), [campaign](campaign.md), [voice](voice.md), [connect](connect.md), [today](today.md).

## Always

- Follow the house rules in the Bolta skill.
- Nothing runs, posts or switches on without its own yes.
- Claim learning only from the decision count.
