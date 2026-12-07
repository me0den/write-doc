# write-doc

A Claude Code skill for writing documents: specs, RFCs, PR descriptions, READMEs, runbooks, emails, Slack posts, reports.

It runs each draft through a fixed pipeline: brief, draft, strip AI-isms, red-pen, fix loop, ban-list lint, fact-check, final read. The goal is text that is specific, accurate and sounds like you.

## Install

```bash
git clone https://github.com/me0den/write-doc ~/.claude/skills/write-doc
```

Claude Code picks it up on the next session. To make it the default for all prose, add a line like this to `~/.claude/CLAUDE.md`:

```
For any request to write or polish a document, invoke the write-doc skill first.
```

## Files

| File | Purpose |
| --- | --- |
| `SKILL.md` | The pipeline Claude follows |
| `banned-words.md` | Words and phrases to avoid; the linter reads every backticked term |
| `banned-patterns.md` | Sentence and structure patterns to avoid |
| `voice.example.md` | Template voice profile and generic defaults; the fallback when you have no `voice.local.md` |
| `voice.local.md` | Your own voice profile (you create it; gitignored) |
| `scripts/lint.sh` | Scans a file for banned words and patterns, exits 1 on any hit |

## Set up your voice

Without a voice profile the skill uses the generic defaults in `voice.example.md`. To make the output sound like you:

```bash
cd ~/.claude/skills/write-doc
cp voice.example.md voice.local.md
```

Then fill in `voice.local.md`:

1. Paste 2-3 pieces you wrote yourself, of different types, under `## Samples`.
2. Ask Claude to read them and list your habits under `## Rules from samples`.
3. Each time you rewrite the skill's output, add one line under `## Corrections`. The skill offers to do this when you correct it. Over time this section matters most.
4. Add `## Per-doc-type notes` only where your style differs by document type.
5. Every few months, delete rules that contradict each other or that you no longer follow.

`voice.local.md` is gitignored, so `git pull` updates the skill without touching your profile.

## Example

A release-note draft, before and after the pipeline:

| | Before | After |
| --- | --- | --- |
| Text | In today's fast-paced landscape, our new cache layer is not just faster, but also more robust. It will seamlessly streamline how services handle reads — and unlock real gains — across the platform. <!-- lint-ok --> | The new cache layer cuts p99 read latency on the orders service from 180 ms to 40 ms. On a cache miss it falls back to Postgres, so a Redis outage slows reads but does not fail them. |
| `scripts/lint.sh` | `lint FAILED`: 7 banned words (`fast-paced`, `in today's`, `landscape`, `robust`, `seamlessly`, `streamline`, `unlock`), contrast framing, 2 em dashes <!-- lint-ok --> | `lint clean` |

If the source material has no latency numbers, the skill writes `[NEEDS: p99 before/after]` in their place instead of making them up.

## Lint a file by hand

```bash
~/.claude/skills/write-doc/scripts/lint.sh draft.md
```

Lines containing `lint-ok` are skipped, for quotes or code identifiers that match a banned term.

## License

MIT. See `LICENSE`.
