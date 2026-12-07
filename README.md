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
| `voice.md` | Your voice rules; paste 2-3 of your own writing samples here |
| `scripts/lint.sh` | Scans a file for banned words and patterns, exits 1 on any hit |

## Lint a file by hand

```bash
~/.claude/skills/write-doc/scripts/lint.sh draft.md
```

Lines containing `lint-ok` are skipped, for quotes or code identifiers that match a banned term.

## License

MIT. See `LICENSE`.
