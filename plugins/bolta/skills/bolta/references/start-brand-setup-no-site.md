# Start: a brand with no website

Read with [start-brand-setup.md](start-brand-setup.md) once they said there is no website.

## Without a website

They said there is none: Bolta's same setup, from their words.

1. **Preview** the findings and their notes as a brand (positioning, products, writing rules, topics, a sample post), in their words: products by the names they gave (a product file or more than 5: [catalog](start-brand-setup-catalog.md)), no descriptions or benefits they didn't say, no spelling or region guessed. Assumptions as statements, one question: "Save this?". Call `extract-business-dna` with `preview: true`, no `url`, and their `notes` or `writing_samples`: it saves nothing and returns `preview_id`.
2. **On their yes:** `extract-business-dna` with `setup: true`, that `preview_id` and no `url`, plus `notes` (their words about the business; `notes` or `writing_samples` is required), `writing_samples`, `audience`, `goals`, `products`, `favorite_creators`: only what they said or shared. It makes the business record from their words, the voice (a thin Starter Voice is filled, never a second), and assigns the accounts.
3. **Follow it** with `check: true` until done, then show what it made, the two scores and `setup.dashboard_url`. `setup.without_website` lists what a site would add: say it in a line and that sharing the site later only fills gaps; never ask again.

An older Bolta that refuses a setup with no `url`: `create-voice-profile` from the same words ([start-making-voice.md](start-making-voice.md)).

## Colours, fonts and logo

The brand's look is set in Bolta, not here. Never ask for it or send `colors`, `fonts`, `visual_aesthetics` or `logo_url`. They bring it up: "Add them under Brand > Business in Bolta."

## Always

- Never invent a fact.
- Never save colours, fonts or a logo from here.
