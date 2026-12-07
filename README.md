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

## Example

A first draft of a release note:

> In today's fast-paced landscape, our new cache layer is not just faster, but also more robust. <!-- lint-ok -->
> It will seamlessly streamline how services handle reads — and unlock real gains — across the platform. <!-- lint-ok -->

Step 5 of the pipeline runs the linter on it (matched lines omitted here):

<pre>
$ scripts/lint.sh before.md
[word] 'fast-paced' <!-- lint-ok -->
[word] 'in today's' <!-- lint-ok -->
[word] 'landscape' <!-- lint-ok -->
[word] 'robust' <!-- lint-ok -->
[word] 'seamlessly' <!-- lint-ok -->
[word] 'streamline' <!-- lint-ok -->
[word] 'unlock' <!-- lint-ok -->
[pattern] contrast framing
[pattern] em dashes: 2 (max 1)
lint FAILED
</pre>

The rewrite cuts the filler and states what changed, with numbers:

> The new cache layer cuts p99 read latency on the orders service from 180 ms to 40 ms.
> On a cache miss it falls back to Postgres, so a Redis outage slows reads but does not fail them.

```
$ scripts/lint.sh after.md
lint clean
```

If the source material has no latency numbers, the skill writes `[NEEDS: p99 before/after]` in their place instead of making them up.

## Lint a file by hand

```bash
~/.claude/skills/write-doc/scripts/lint.sh draft.md
```

Lines containing `lint-ok` are skipped, for quotes or code identifiers that match a banned term.

## License

MIT. See `LICENSE`.
