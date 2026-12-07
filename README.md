# write-doc

An agent skill for writing documents: specs, RFCs, PR descriptions, READMEs, runbooks, emails, Slack posts, reports.

It runs each draft through a fixed pipeline: brief, draft, strip AI-isms, red-pen, fix loop, ban-list lint, fact-check, final read. The goal is text that is specific, accurate and sounds like you.

## Install

**Claude Code plugin:**

```text
/plugin marketplace add me0den/write-doc
/plugin install write-doc@write-doc
```

**Codex and other agents** (uses the [Skills CLI](https://skills.sh)):

```bash
npx skills add me0den/write-doc --global --agent codex
npx skills add me0den/write-doc --global --agent '*'   # every supported agent
```

**By hand:** clone the repo into your agent's skill folder, for example:

```bash
git clone https://github.com/me0den/write-doc ~/.claude/skills/write-doc
```

To make it the default for all prose in Claude Code, add a line like this to `~/.claude/CLAUDE.md`:

```
For any request to write or polish a document, invoke the write-doc skill first.
```

## Files

| File | Purpose |
| --- | --- |
| `SKILL.md` | The pipeline Claude follows |
| `banned-words.md` | Words and phrases to avoid; the linter reads every backticked term |
| `banned-patterns.md` | Sentence and structure patterns to avoid |
| `voice.example.md` | Template voice profile and generic defaults; the fallback when you have no profile of your own |
| `.claude-plugin/` | Claude Code plugin and marketplace manifests |
| `scripts/lint.sh` | Scans a file for banned words and patterns, exits 1 on any hit |

## Set up your voice

Without a voice profile the skill uses the generic defaults in `voice.example.md`. To make the output sound like you:

```bash
mkdir -p ~/.config/write-doc
curl -o ~/.config/write-doc/voice.md https://raw.githubusercontent.com/me0den/write-doc/main/voice.example.md
```

Then fill in `~/.config/write-doc/voice.md`:

1. Paste 2-3 pieces you wrote yourself, of different types, under `## Samples`.
2. Ask Claude to read them and list your habits under `## Rules from samples`.
3. Each time you rewrite the skill's output, add one line under `## Corrections`. The skill offers to do this when you correct it. Over time this section matters most.
4. Add `## Per-doc-type notes` only where your style differs by document type.
5. Every few months, delete rules that contradict each other or that you no longer follow.

The profile lives outside the skill folder, so plugin updates and `git pull` never touch it, and it never ends up in a repo.

## Use it

| You ask | The skill |
| --- | --- |
| "Write a runbook for the cache failover" | Runs the full pipeline and writes a new doc |
| "Polish docs/runbook.md" | Edits the file in place: prose only, structure and claims kept, code and links untouched; then lists what changed |
| "Review docs/runbook.md with write-doc" | Reports lint hits, weak lines and unverifiable claims with line numbers; edits nothing |

## Example

A release-note draft, before and after the pipeline:

| | Before | After |
| --- | --- | --- |
| Text | In today's fast-paced landscape, our new cache layer is not just faster, but also more robust. It will seamlessly streamline how services handle reads — and unlock real gains — across the platform. <!-- lint-ok --> | The new cache layer cuts p99 read latency on the orders service from 180 ms to 40 ms. On a cache miss it falls back to Postgres, so a Redis outage slows reads but does not fail them. |
| `scripts/lint.sh` | `lint FAILED`: 7 banned words (`fast-paced`, `in today's`, `landscape`, `robust`, `seamlessly`, `streamline`, `unlock`), contrast framing, 2 em dashes <!-- lint-ok --> | `lint clean` |

If the source material has no latency numbers, the skill writes `[NEEDS: p99 before/after]` in their place instead of making them up.

## Lint a file by hand

From the skill's folder:

```bash
scripts/lint.sh draft.md
```

The linter skips fenced code blocks, inline code and lines containing `lint-ok`. Add `<!-- lint-ok -->` to a line where a banned word is a quote, a name or a technical term. Reported line numbers match the file.

## License

MIT. See `LICENSE`.
