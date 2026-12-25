# Prepare next week's posts

Use this for setup or returning publishers after a confirmed publication, or when they request weekly prep from past posts. Finish the user's request first. Skip a declined or repeated offer. Only use the current brand's unfiltered `list-accounts` result. Never infer eligibility from a connected account, a draft or a scheduled post. Honor the current app’s supported networks and formats.

- **review_weekly_prep**. Check `list-routines` and `get-routine`. Show the matching routine's actual status, any drafts waiting, and its next run when available. Offer to review or adjust that routine. Never create a duplicate or resume it on your own.
- **offer_weekly_prep** with `can_offer_routine` true. Check `list-routines` first, including saved and paused routines. Handle an existing match as above. Prioritize unfinished work or a full review queue. Otherwise ask once.

Use only this brand's `brand_intelligence.weekly_goal` for a personalized offer. Name its `label` and use `guidance` to give one example of a draft that would help. If `measure_label` is nonempty, describe what Bolta can learn from it. Tracked clicks indicate interest. Never count them as bookings, leads or sales. Explain that each run can favor past posts with stronger results on that measure when reliable data exists. Otherwise it draws on recent and rotating examples. Never claim a winner without evidence.

If the goal is missing, keep the offer general. Never infer a goal from a business type or save one during setup.

> Want three drafts ready for review by 9 a.m. each Friday, based on posts you've already published? Each run uses credits. Nothing goes out without your approval.

Only on interest, check `list-routine-templates` for an available `next_week_from_history` in this workspace. Use [the routine planner](routine-planner.md). Call `plan` with this `workspace_id`, kind `routine`, and the exact `ask` “Prepare next week’s posts from my published posts every week.” For a chosen destination, insert ` for LinkedIn` or ` for @handle` before the period using its actual platform or account label. If several could match, let the user pick from the returned choices. Never guess.

Use `revise-plan` on the returned proposal for changes. If the account lacks verified history, ask about another account or offer a single draft. If a different routine comes back or the feature is unavailable, explain the gap. Never substitute a generic weekly writer.

Use the current proposal's `display.weekly_goal` for the preview, including after revisions. If the goal differs from the offer, call it out before saving. Respect a custom brief. Only report drafts as ready when verified in the routine's results or review queue. A plan alone tells you when the work is due.

Show the plan in the brand's time zone. The default starts Friday at 8:30 a.m. for drafts due by 9 a.m. The routine uses verified posts from the selected accounts in the past 90 days. It skips weeks without eligible text and always requires review. Confirm the count and weekly timing shown in the plan.

Ask to save the reviewed plan. Only on yes, call `confirm-plan` with `switch_on: false`. Ask separately before `activate-routine`. Read back `next_run_at` after activation. Never run immediately, approve, schedule or publish as part of setup.
