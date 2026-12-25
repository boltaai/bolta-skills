# bolta-skills

One skill that lets an AI assistant run a brand's social media in [Bolta](https://bolta.ai): write posts in your voice, decide what goes out from one review list, keep posting every week with Bolta routines, run campaigns for launches, answer comments and read the results. Drafts save freely. Nothing is approved, scheduled or published until you say yes.

New to Bolta? See [what Bolta's social media agents do](https://bolta.ai/ai-social-media-agent) and the [Bolta MCP server for social media](https://bolta.ai/mcp).

For review and approval in Claude, [Bolta for Social Media checks](https://claude.com/marketplace/plugins/bolta-for-social-media-checks) includes its own Bolta connection. Pair it with [Bolta for Social Media](https://claude.com/marketplace/plugins/bolta-for-social-media) for weekly drafts, planning and campaigns.

The full workflow has two parts:

- **The Bolta connection**: a hosted server at `https://mcp.bolta.ai/mcp`. You sign in to Bolta in the browser the first time; there is no key to paste.
- **The Bolta skill**: [`skills/bolta/`](skills/bolta/SKILL.md). One entry point, twelve playbooks and [worked examples](skills/bolta/examples/README.md) with the exact calls.

<!-- host-note -->
## Choose your client

| Client | Connection | Skill | Status |
|-|-|-|-|
| [Claude Code](https://bolta.ai/integrations/claude-code) | the plugin brings it | the plugin brings it | Checked in CI; behavioural evals run against a mock Bolta |
| [claude.ai, Claude desktop, Cowork](https://bolta.ai/integrations/claude) | Customize > Connectors | install the plugin, or upload the skill | Not tested end to end |
| [Cursor](https://bolta.ai/integrations/cursor) | `mcp.json` in this repository | `skills/bolta` | Manifest follows Cursor's plugin docs; not tested |
| Gemini CLI | `gemini-extension.json` | `skills/bolta` | Manifest follows the extension docs; not tested |
| Codex CLI | `~/.codex/config.toml` | `npx skills add` | Not tested |
| Grok Build | `grok mcp add` | reads this repository as a Claude Code marketplace | Not tested |
| VS Code, Windsurf, anything else | its own config file | `npx skills add` | Not tested |

"Not tested" means nobody has run a full draft, review and schedule there yet. Clients differ in what Bolta offers them: the batch approval, the "no" with a reason and campaign set-up from chat reach Claude and Cursor today. Elsewhere the skill falls back to one approval at a time and a link to Bolta, and says so.

### Claude Code

```
/plugin marketplace add boltaai/bolta-skills
/plugin install bolta@bolta-marketplace
```

Then `/mcp`, sign in, tick your brands, and say "set me up". Already connected Bolta yourself (a connector, or `claude mcp add`)? Keep that connection and add only the skill: `npx skills add boltaai/bolta-skills --skill bolta`. Add `bolta-checks@bolta-marketplace` for a check you answer before anything public or final. More in [`plugins/bolta/README.md`](plugins/bolta/README.md).
<!-- /host-note -->

### Cursor

Add the server to `.cursor/mcp.json` (or `~/.cursor/mcp.json`), then install the skill:

```json
{ "mcpServers": { "bolta": { "url": "https://mcp.bolta.ai/mcp" } } }
```

```
npx skills add boltaai/bolta-skills --skill bolta
```

This repository is also a Cursor plugin (`.cursor-plugin/plugin.json`, `mcp.json`, `skills/`) for a team marketplace import.

### Gemini CLI

```
gemini extensions install https://github.com/boltaai/bolta-skills
```

`gemini-extension.json` carries the connection (`httpUrl`) and the extension ships `skills/bolta`. Sign in with `/mcp auth bolta`.

### Codex CLI

```toml
# ~/.codex/config.toml
[mcp_servers.bolta]
url = "https://mcp.bolta.ai/mcp"
```

```
codex mcp login bolta
npx skills add boltaai/bolta-skills --skill bolta
```

### Grok Build

```
grok mcp add --transport http bolta https://mcp.bolta.ai/mcp
```

<!-- host-note -->
Grok Build reads Claude Code marketplaces and skills as they are, so the plugin above installs there too.
<!-- /host-note -->

### VS Code and others

```json
{ "servers": { "bolta": { "type": "http", "url": "https://mcp.bolta.ai/mcp" } } }
```

That is `.vscode/mcp.json`. Any other client: point it at the same address over HTTP, then `npx skills add boltaai/bolta-skills --skill bolta`, or copy `skills/bolta` into the folder your client reads skills from.

<!-- host-note -->
## What is in this repository

| Path | What it is |
|-|-|
| `plugins/bolta/` | The Claude plugin and **the source of truth**: the skill (`skills/bolta/`: `SKILL.md`, `references/`, `examples/`), two read-only subagents and the Bolta connection (`.mcp.json`). Edit the skill here and nowhere else. |
| `skills/bolta/` | The skill on its own, for every other client. **Generated**; never edit it by hand. |
| `marketplace-only/bolta-checks/` | The hooks behind the Bolta checks, for Claude Code, served by this marketplace as `bolta-checks`. Kept out of `plugins/` because Anthropic's directory accepts command hooks only from Verified organizations. |
| `plugins/bolta-checks/` | The Claude directory version of Checks. It asks in chat and includes the same `.mcp.json` as `plugins/bolta/`. The GitHub marketplace uses the separate local hooks above. |
| `.claude-plugin/marketplace.json` | Makes this repository a Claude marketplace listing the two plugins. |
| `.cursor-plugin/plugin.json`, `mcp.json`, `gemini-extension.json` | The same skill and connection for Cursor and Gemini CLI. |
| `tools/` | The checker, the generator, the hook tests, the eval runner and the saved tool list. |
| `evals/claude-plugin/` | Behavioural evals, kept outside the shipped folders. |
<!-- /host-note -->

## How the skill is laid out

```
skills/bolta/
  SKILL.md          house rules, how Bolta is built, the look-once reads, which playbook an ask goes to
  references/
    today.md  start.md  post.md  review.md  routine.md  campaign.md
    results.md  voice.md  replies.md  connect.md  fix.md  my-workflow.md      the twelve playbooks
    <playbook>-<topic>.md                                                     detail a playbook sends you to
  examples/
    README.md       the index
    *.json          one ask each: the calls in order, why, what to say, what never to do
```

An assistant reads `SKILL.md`, picks one playbook, and reads it before acting. The examples are checked against Bolta's tool list on every pull request, so an argument that does not exist fails the build.

<!-- host-note -->
## Maintaining it

```
python3 -I tools/sync_skill.py      # regenerate skills/bolta after any change under plugins/bolta
python3 -I tools/check_claude_plugin.py      # both plugins: tool names and arguments vs the live tool list, skill shape and word budgets, plain words, hook wiring, directory file rules, skills/bolta in sync
python3 -I tools/sync_skill.py --check   # skills/bolta is what the generator writes now (also part of the checker)
sh tools/test_hooks.sh                       # the hook scripts, 800+ cases, under every awk found (3 minutes)
claude plugin validate plugins/bolta --strict
claude plugin validate marketplace-only/bolta-checks --strict
claude plugin validate plugins/bolta-checks --strict
claude plugin validate . --strict            # the marketplace
sh tools/run_plugin_evals.sh safety          # live behavioural checks against mocks; costs a few dollars (also: smoke, quiet, newtools, all)
```

- The checker fetches Bolta's public tool list and fails when the skill names a tool or argument the server does not have. The list depends on the caller's User-Agent: some assistants see fewer tools, and only a Claude or Cursor one sees `approve-many-posts`, `reject-post`, `set-content-campaign-targets` and `analyze-content-campaign-source`. The checker sends a Claude Code-like one (`--user-agent` changes it). Production lists all four now (checked live on Nov 11, 2026 with `--no-pending`). `PENDING_TOOLS` now holds the cascade, workspace-member, routine-recommendation and Bolta-suggestion tools, and `PENDING_UPDATES` the new arguments of `create-routine`, `update-routine`, `extract-business-dna` and `voice-generate`; both take their schemas from `tools/fixtures/claude_tools_list.json`, the offline list CI uses (`--tools-json`), until the server change is deployed.
- Bolta is a verified publisher. The checker reports the total non-image size of `plugins/bolta` as information, even in strict mode. Other listed plugin directories still have a 500 KiB total limit excluding images. Each non-image file must fit within 256 KiB in every package.
- The listed plugin (`bolta`) carries no `hooks/` or `scripts/`. The checker allows only Markdown, text, JSON, YAML, PNG, JPEG, GIF, WebP, ICO and the license and notice files. `userConfig` lives in `bolta-checks` with the guard that reads it.
- The checks' hook matchers cover Bolta under any server name: the plugin's own (`mcp__plugin_bolta_bolta__<tool>`), a claude.ai connector (`mcp__claude_ai_<name>__<tool>`) and a server added with `claude mcp add` (`mcp__<name>__<tool>`), without matching tools Bolta does not have. A matcher that only fit names with "bolta" in them would leave a Bolta added as "social" with no check while the session start line says checks are on. A tool of another server that shares a Bolta tool's name gets the same check, by design. The reconnect-notice matcher lists tools by name; `python3 -I tools/sync_skill.py --sync-hooks` rewrites it from the skills.
- `skills/bolta` is byte for byte what the generator writes now. The session-start hook in `bolta-checks` ends with "Bolta checks are on in this session"; a skill that sees it lets a check stand in for asking in words, and otherwise asks in words first.
- Skills use the tools made for Claude when they are offered and fall back when they are not (`approve-post` one at a time; a "no" and campaign accounts go to the dashboard). The evals run both ways: the suite offers the production tools, and the `newtools` cases opt in to the new ones.
- The checker also holds the house style: one skill, `bolta`. Its `SKILL.md` has eight fixed sections and 1,600 words or fewer (`LC_ALL=C wc -w`, frontmatter excluded), holds the ten house rules word for word as the session-start hook prints them, and links every playbook. The twelve playbooks (`references/<name>.md`) keep five sections (Done when, Know this, Tools, Hand off, Always); every reference is 600 words or fewer and belongs to a playbook (`<playbook>-<topic>.md`). Every `examples/<name>.json` is checked against the tool list: real tools, real argument names, every required argument, no draft saved with a time or an action. The description starts with a verb and says "Use when" once; no internal words in descriptions or quoted lines, no citations of server code, and a guard whose tool list matches the hook matcher.
- Claude Code pins a plugin to its `version`. Bump `version` in `plugins/bolta/.claude-plugin/plugin.json` and in `marketplace-only/bolta-checks/.claude-plugin/plugin.json` for every change that should reach users; `tools/test_hooks.sh` keeps the two equal.
- The directory version of Checks has its own release number in `plugins/bolta-checks/.claude-plugin/plugin.json`. When the Claude connection changes, update both directory plugins together.
- Skills state facts about the Bolta server (what a tool really does, which errors it returns). When the server changes, re-verify the affected skill; the checker only catches names and arguments. The shipped files cite no server paths: this repository is public.
- The plugin folder must contain only what users need. Test fixtures live in `evals/`.
<!-- /host-note -->

## Learn more

- [Bolta MCP server documentation](https://bolta.ai/docs/mcp): every tool, sign-in and limits
- [MCP social media server](https://bolta.ai/mcp): what the connection does for LinkedIn, X and other networks
- [Social media agents](https://bolta.ai/ai-social-media-agent): what the agents draft, and how approval works
- [Social media approval workflow](https://bolta.ai/social-media-approval-workflow): client and team sign-off before anything posts
- Setup guides: [Claude](https://bolta.ai/integrations/claude), [Claude Code](https://bolta.ai/integrations/claude-code), [Cursor](https://bolta.ai/integrations/cursor), [ChatGPT](https://bolta.ai/integrations/chatgpt), [all AI agents and plugins](https://bolta.ai/integrations/ai-agents)

## Licence

MIT. See `LICENSE`.
