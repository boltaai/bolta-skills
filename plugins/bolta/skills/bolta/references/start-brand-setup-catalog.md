# Start: a brand with a product catalog

Read with [start-brand-setup.md](start-brand-setup.md) when they sell more products than setup takes (over 5), or hand you a product file. A catalog is imported whole, never saved as one general product.

## When the `products` tool is offered

1. **Look first:** `products` with `action: "list"`. Reuse what is there; import only what is missing or out of date.
2. **Read the catalog**, from one source:
   - Their site: `action: "scan_site"` with `url`, then `action: "scan_status"` with the `scan_id` until `done` or `failed`. A scan charges no credits.
   - Their file: `action: "preview_import"` with `csv`, the file's text as they gave it, header row first. A name column is required; Shopify and WooCommerce exports work.
3. **Show it** with the rest of the setup preview: the counts, a few rows, the rows marked review and their choices. Nothing is written yet.
4. **On their yes:** `action: "apply_import"` with `proposal_id`, `rows` (every chosen row in one call; a proposal applies once) and `resolutions` for review rows.
5. **Then set up the brand** with `extract-business-dna`, leaving `products` out: the catalog is already in. Importing first also keeps setup from adding a general product.

- Stories and prices come from their source. Never write, complete or guess them.
- A scan that finds nothing or fails: say what it said and ask for a CSV.
- A scan with `can_resume`: ask before `scan_site` with `resume_scan_id`.
- A refusal (role, scope, credits): say why. Do not copy products in another way.

## When it is not offered

Say this connection cannot import a catalog. Set the brand up with up to 5 products they named, and point them to the brand's products in Bolta to import the rest by CSV or website. Do not call them a full catalog.

## A routine that rotates through it

On `create-routine` or `update-routine` (weekly posts only): `output_config.settings.editorial.productScope` as `{"mode": "all"}`, `{"mode": "ids", "ids": [...]}` or `{"mode": "category", "category": "..."}`, with `writing_mode: "custom"`, chosen accounts, text only, no set posting times and no other source. `count` (up to 10) is drafts per run across the accounts, each about a different product and always held for review. TikTok and YouTube drafts are video concepts to film.
