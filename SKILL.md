---
name: write-doc
description: Use whenever asked to write, draft, rewrite, edit or polish ANY document or prose - design docs, specs, RFCs, PR descriptions, READMEs, runbooks, emails, Slack posts, Confluence/Quip/Google Docs pages, blog posts, reports, release notes. Runs a draft -> humanize -> red-pen -> self-critique -> ban-list lint -> fact-check pipeline so the output reads as human-written, specific and accurate, not AI-flavored.
---

# write-doc: document writing pipeline

Applies to every document-writing request. Skip only for code, commit messages under one line, or chat replies.

Reference files sit in this skill's folder, the folder that holds this SKILL.md (read them when the step needs them):
- `banned-words.md` - words never to use
- `banned-patterns.md` - sentence/structure patterns never to use
- Voice file: `~/.config/write-doc/voice.md` (the user's own rules and samples, kept outside the skill folder so updates never touch it). If it does not exist, use `voice.example.md` (generic defaults)
- `scripts/lint.sh <file>` - mechanical scan for banned words/patterns

## Modes

Pick one from the request:

- **New document:** run Steps 0-7.
- **Edit an existing document** ("polish", "fix", "clean up" a file or pasted text):
  - Read the whole document before editing, even one you wrote earlier in the session.
  - Step 0: take audience and purpose from the document itself. Ask only if it gives no clue.
  - Skip Step 1. Keep the structure, headings, order, decisions and every claim. Change a line only when a step flags it; leave lines that pass.
  - Never change code blocks, inline code, commands, paths, URLs and link targets, quotations, data tables, frontmatter or generated sections.
  - Edit the file in place, so `git diff` shows the changes. For pasted text, return the edited text.
  - Deliver: what changed in a few lines (kinds of edits, roughly how many lines), then unverified claims and `[NEEDS]` gaps. Do not paste a whole edited file back.
- **Review only** ("review", "check", "what is wrong with"): run the lint, Step 3 red-pen and Step 6 fact-check, then list findings with line numbers, worst first. Do not edit.

## Step 0: Brief (do not skip)

Settle, from context first, ask only if truly missing:
- **Audience (required).** Who reads it (roles, not "everyone") and what they do after: decide, build, operate, approve. If unclear from context, ask before drafting. Never start Step 1 without it. If readers differ (leads vs engineers vs SRE), write a skim path.
- Purpose in one sentence
- Format and length
- Source material for facts (code, tickets, docs). Never invent facts; list what you do not know.
- Voice: load the voice file. If it has samples or rules, match them. If you fell back to `voice.example.md`, say so once in the Deliver note.

## Step 1: Draft with constraints loaded

Docs longer than one page open with an audience block right under the title, 2-3 lines:
`**Audience:** ...` / `**Read this for:** ...` / `**Skim path:** <role> reads <section>` (only if readers differ). Short items (Slack, email) skip the block but still obey Step 0.

Read `banned-words.md`, `banned-patterns.md` and the voice file BEFORE drafting. Write the draft already avoiding them. Lead with the point. Concrete nouns, numbers, names over abstractions. Short sentences, varied length. Write to a file when the doc is more than a few paragraphs.

## Step 2: Humanize pass 1 (strip AI-isms)

Rewrite to remove: filler openers, hedging stacks, throat-clearing, forced rule-of-three lists, "not just X but Y" framings, restating summaries, uniform sentence rhythm, decorative bold/emoji/headers. Keep meaning identical.

## Step 3: Red-pen (flag, do not fix yet)

List every weak line with a one-line reason. Weak = vague claim, no evidence, generic advice, passive dodge, filler, repeated point, sentence the reader would skim, claim that sounds good but says nothing. Output as a short numbered list with quoted line + reason.

## Step 4: Self-critique loop

Fix each red-pen flag (cut, make specific, or add the missing evidence). Re-run red-pen on the result. Repeat until no flags or 3 rounds, whichever first. If a flag needs a fact you lack, mark `[NEEDS: ...]` instead of guessing.

## Step 5: Humanize pass 2 + ban-list lint

Edits in step 4 reintroduce AI-isms. Run humanize again, then:

```
<skill folder>/scripts/lint.sh <file>
```

`<skill folder>` is the folder that holds this SKILL.md. Use its absolute path; do not assume `~/.claude/skills`.

Fix every hit (rewrite the sentence, do not swap in a synonym from the same family). Re-run until clean. The lint skips fenced code blocks, inline code and lines containing `lint-ok`. A hit on a proper noun, a term of art or a verbatim quote (a team called Beacon, an agent harness, the owner's own words) is not a fix: leave the text and add `<!-- lint-ok -->` to that line. For docs not in a file, lint by writing to the scratchpad first.

## Step 6: Fact-check

Extract every checkable claim: numbers, dates, names, versions, file paths, API/flag names, links, quotes, causal statements. Verify each against source (code via grep/read, tickets, docs, web). Mark result per claim: verified / corrected / unverified. Fix errors in the doc. Anything unverified gets removed or flagged `[UNVERIFIED]` visibly. Do not claim verified without having looked.

## Step 7: Anti-AI final read

Read once as the target reader, cold. Check: does every section serve the stated audience, and does the audience block appear if required? Also: does it sound like the user's voice (the voice file)? Any paragraph that could appear in any other doc (generic)? Any sentence you would cut if paid per word? Fix, re-lint if edited.

## Deliver

For a new document, return it, then a 3-line note max: unverified items, `[NEEDS]` gaps, assumptions made. No pipeline narration, no "here is your polished doc" fluff.

## Rules

- Never skip steps 5-6 for docs others will rely on (specs, runbooks, RFCs, reports).
- Light mode for short items (Slack post, short email): steps 0,1,2,5,6 inline, no loop output shown.
- Do not tell the user the text is "AI-free". Just make it good.
- Do not add content to dodge the lint. Cutting beats rewording.
- When the user corrects the style of your output, offer to add a one-line rule under `## Corrections` in `~/.config/write-doc/voice.md` (create it from `voice.example.md` if missing). Never edit `voice.example.md` for one user's preferences.
