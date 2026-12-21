# Which Bolta routines fit which business

Read after [routine-templates.md](routine-templates.md) when someone asks "what should Bolta run for us?" and Bolta's planner isn't offered (with it, `plan` with `kind: "recommend"` picks and sizes the set: [routine-planner.md](routine-planner.md)). **Bolta** marks Bolta's own grouping; the starter sets are **advice**. Offer only rows `list-routine-templates` shows as creatable and available.

## The one routine to suggest after setup

When `list-routine-templates` marks an entry `suggested`, offer that one first: it comes from the brand's business type, and `suggested` carries its `goal`, `account_ids`, `output_config` and `approval_policy` (always review). No mark (no type set, or a routine from it already exists): don't pick one from the type yourself.

| Business type | Suggested | About |
|-|-|-|
| E-commerce | `weekly_social_posts`, rotating products when an account is connected and there are 2 or more | products and their real stories |
| SaaS | `weekly_social_posts` | feature and use-case education |
| Local services | `weekly_social_posts` | service questions and local education |
| Professional services | `linkedin_thought_leadership` with LinkedIn connected, else `weekly_social_posts` | expertise and approved case studies |
| Personal brand | `founder_story_series` | projects and point of view |
| General | `weekly_social_posts` | useful updates |

Pass `goal`, `output_config` and `approval_policy` to `create-routine` as they are, with `template_key`, a `name`, and each id in `account_ids` as a `source_bindings` entry `{"provider": "social_account", "ref": id}`. Say its `note` if it has one. It saves switched off; turning it on is its own yes.

## Bolta's own grouping (Bolta)

| Business | Kinds Bolta files under it (not the full list) |
|-|-|
| Salons, spas, gyms, pet and local services | `weekly_social_posts`, `customer_win_social_proof`, `repurpose_top_posts`, `thread_from_top_post`, the Square routines |
| Clinics, dental and law practices | `weekly_social_posts`, `customer_win_social_proof`, `deep_dive_series`, `weekly_blog_article`, `new_article_to_social`, the Square routines |
| Software and startup founders | `weekly_social_posts`, `founder_story_series`, `linkedin_thought_leadership`, `ship_log`, `weekly_blog_article`, `hubspot_customer_win`, reply routines |
| Consultants, coaches, agencies, creators | `founder_story_series`, `linkedin_thought_leadership`, `deep_dive_series`, `weekly_blog_article`, `repurpose_top_posts`, reply routines |

Reports fit every business. A business in none of these rows (a shop, a cafe): start from weekly posts.

## Starter sets (advice)

The 3-5 routine sets per kind of business, and how to choose within one: [routine-templates-starter-sets.md](routine-templates-starter-sets.md).

## Always

- Propose from what the business said and its site shows; never a set copied whole when one line doesn't fit.
- Say the weekly total: "About 5 drafts a week, each waiting for your yes."
