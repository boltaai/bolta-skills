# Start: what setup answers, and what to do

Read from step 5 of [start-brand-setup.md](start-brand-setup.md) when `extract-business-dna` returns anything but a plain success.

- `social_accounts_connected: 0`: repeat the connect link; the setup still counts.
- Something they shared fills a `missing` item: `setup: true` again, same `url` and `preview_id`, with those fields; that only fills gaps.
- `preview_required`: no preview, another site, or over an hour old. Preview and show again.
- `already_running`: this call added nothing; follow it with `check: true`, then run `setup: true` again with the fields. `in_flight_other_site`: wait for that one, then start this.
- `failed`: say so; offer another address or the no-site setup.
- **A different site on a trained voice** answers `voice_would_be_replaced` (409): the voice has their edits or review learning. Ask: "Your voice was built from <old site> and has your edits. Set it up from <new site> instead? That replaces what the old site set up." Only on a yes, add `replace_voice: true`.
