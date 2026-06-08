---
name: second-brain-log
description: >
  Quick-capture a note into today's daily note in wiki/daily-notes/. Use when the user
  says "/log", "quick note", "log this", "add to today", "capture this", or wants to
  append a short thought, decision, or event without a full ingest. Creates today's
  daily note from the template if it doesn't exist yet.
---

# Second Brain — Log

Quick-capture a note to today's daily note. Fast, no-interruption, no full ingest.

---

## When to Use

- User types `/log "met with Alex about the new-project onboarding"`
- User says "quick note: ..." or "add this to today"
- Short capture that doesn't need its own wiki page yet
- Links to existing pages should be added, but no new pages created

---

## Step 1: Resolve Today's Daily Note

Today's path: `wiki/daily-notes/YYYY-MM-DD.md` (use the actual current date).

Check if the file exists using `vault_read`. Two cases:

**File exists** → proceed to Step 2.

**File does not exist** → create it from the template:

```markdown
---
date: YYYY-MM-DD
tags: [daily]
---

# YYYY-MM-DD

## Today's Focus
- 

## Notes & Thoughts
- 

## Ideas & Insights
- 

## Connections

## Quick Capture
- 
```

---

## Step 2: Format the Log Entry

Take the user's raw note and format it as a single bullet:

```
- [HH:MM] [note text with wikilinks to existing pages only]
```

Use the current time if determinable; omit if not.

### Aggressive Linking — Existing Pages Only

Before writing any `[[wikilink]]`, verify the target exists in the wiki. Check against `wiki/index.md` or known entity/concept paths.

**If the page exists** → write `[[kebab-basename|Display Name]]` — link by the target's filename slug (basename, no `.md`) with a `|` display label. This resolves reliably even for files edited outside Obsidian, where bare alias links like `[[Display Name]]` show as broken until Obsidian re-scans.
**If the page does NOT exist** → write the name as plain text, no brackets

- ✅ `[[acme-engine|Acme Engine]]`
- ❌ `[[Acme Engine]]` (depends on the alias cache; breaks after CLI edits)

Never create a wikilink to a page that doesn't exist. The user can run `/second-brain-ingest` later if the topic warrants its own page.

Examples:
- "met with Alex about the new-project onboarding" → "met with Alex about [[summer-internship|Summer Internship]] onboarding" (Summer Internship exists; Alex does not have a page → plain text)
- "worked on Acme Engine login bug" → "worked on [[acme-engine|Acme Engine]] login bug" (page exists)
- "read about quantum computing" → "read about quantum computing" (no page exists → plain text)

---

## Step 3: Append to Quick Capture Section

Read the current daily note content. Find the `## Quick Capture` section. Append the formatted bullet to it.

If `## Quick Capture` doesn't exist, append it at the end of the file.

Use `vault_write` with `mode: merge-frontmatter` to avoid overwriting the rest of the note.

---

## Step 4: Confirm

Reply with a single line:

```
✅ Logged to wiki/daily-notes/YYYY-MM-DD.md
```

No further explanation needed. Keep it fast.

---

## Guiding Principles

- **Speed over completeness.** The whole point is fast capture. Don't ask clarifying questions.
- **Existing links only.** Never write a `[[wikilink]]` to a page that doesn't exist. Link by filename slug with a display label: `[[kebab-basename|Display Name]]`.
- **Don't ingest.** Log entries are raw captures. If something warrants a wiki page, the user will run `/second-brain-ingest` separately.
- **One note per call.** If the user gives multiple items, create one bullet per item and append all at once.
