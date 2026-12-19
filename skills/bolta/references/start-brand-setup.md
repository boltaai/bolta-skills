# Start: setting up the brand and voice

Optional brand and voice setup from [start](start.md) and [voice](voice.md). It saves about your business, the voice, language, accounts, starter rules and the site's product.

## What you already know

For requested setup, use their supplied business, site, audience, products, goals and writing preferences. Show it; ask only gaps. Publishing needs an account; this setup and compatible review-only routines do not:

> From our chats: you run Harbor Physio in Leeds, for runners and desk workers, you sell sports massage and rehab plans, and you write short and plain. Right? What's your website? If you don't have one, I'll build it from what you've told me.

- Only what they said or shared; never stretch a finding. A correction replaces the finding.
- The site is in what you know: use it, show it as a finding, never ask again.
- No site known: ask once if they want setup; use their words without a site if they prefer. Do not detour a compatible routine request into brand setup.

## With a website

1. **The site:** from the findings or their answer.
2. **Preview:** `extract-business-dna` with `url` and `preview: true`. Nothing is saved; it returns `preview_id`. Show it in 3-4 lines as "what your site says", assumptions as statements ("I guessed..."), never questions; one question at the end: "Save this?". A `suggested_business_type` is one of those guesses. With `business_type_locked: true` they already chose the type (`business_type`): leave it.
3. **On their yes:** `extract-business-dna` with `url`, `setup: true`, `preview_id` and their findings:
   - `notes`: their words about the business (what it does, how it talks, what to avoid).
   - `writing_samples`: up to 10 pieces they wrote and shared, verbatim.
   - `audience`, `goals`: who they said they reach, what they want from social.
   - `products`: up to 5 they named, `{name, description, url}`; more: [catalog](start-brand-setup-catalog.md).
   - `favorite_creators`: creators they admire, `{platform, username}`.
   - `voice_name`: only if they named the voice (a founder's own name); left out, it's named after the brand.
4. **Follow it:** it starts in the background (`started`, about a minute). Say "Bolta is reading your site", then `check: true` about every 15 seconds until `succeeded`, `reused` or `failed`. No posts meanwhile.
5. **Show the result:** what it made (`setup`: the business record, the voice with its language, audience and topics, the products), the two scores (`setup.voice_setup` and `setup.business_setup`, with what each is `missing`), which accounts use the voice (`assigned_account_ids`, by network and name), and `setup.dashboard_url`. Then `get-voice-context` before writing. Setup never saves the business type: if you showed a `suggested_business_type` and they said yes, set it now with `update-business-dna` `business_type`.

- `social_accounts_connected: 0`: repeat the connect link; the setup still counts.
- Something they shared fills a `missing` item: `setup: true` again, same `url` and `preview_id`, with those fields; that only fills gaps.
- `preview_required`: no preview, another site, or over an hour old. Preview and show again.
- `already_running`: this call added nothing; follow it with `check: true`, then run `setup: true` again with the fields. `in_flight_other_site`: wait for that one, then start this.
- `failed`: say so; offer another address or the no-site setup.
- **A different site on a trained voice** answers `voice_would_be_replaced` (409): the voice has their edits or review learning. Ask: "Your voice was built from <old site> and has your edits. Set it up from <new site> instead? That replaces what the old site set up." Only on a yes, add `replace_voice: true`.

## Without a website

No site, or a brand set up without one: [start-brand-setup-no-site.md](start-brand-setup-no-site.md).

## Always

- Preview before setup; setup only after a yes in their latest message.
- A preview reply asks one question, "Save this?": assumptions and conflicts are statements of what you'll do ("I left Tom out; say if he should be in").
