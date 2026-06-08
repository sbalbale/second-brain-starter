
# Second Brain — Research

Research any topic using web search, synthesize findings into a raw source file, then ingest it into the wiki as fully interlinked pages.

This skill bridges the gap between your existing knowledge and the open web. It is the right tool when:
- A topic comes up that isn't covered in the wiki yet
- You want current, sourced information on a subject before adding it to the vault
- You're starting a new domain and want to bootstrap several wiki pages at once

---

## Step 1: Check What You Already Know

Before going to the web, search the vault first.

1. Read `wiki/index.md` — identify any existing pages on or near this topic
2. Read the most relevant existing pages (2–4 max) using `vault_read`
3. Note what's already covered and what's missing — this shapes what to search for

If the wiki already has thorough, recent coverage of the topic, tell the user and offer to run `/second-brain-query` instead.

---

## Step 2: Clarify Research Scope (if needed)

If the topic is broad or ambiguous, ask ONE clarifying question before searching. Examples:

- "Are you looking for a technical deep-dive, a conceptual overview, or recent news?"
- "Should I focus on practical applications, theory, or both?"
- "Is there a specific angle or subtopic you care most about?"

For focused, specific topics (e.g. "the causes of the French Revolution"), skip clarification and proceed directly.

---

## Step 3: Web Research

Conduct a multi-pass search to build comprehensive coverage.

### Pass 1 — Broad overview (2–3 searches)
Get the landscape: definitions, key concepts, major names, and subfields.

### Pass 2 — Depth (2–4 searches)
Drill into the specific aspects that are most relevant to the existing wiki context. Prioritize:
- Primary sources (papers, official docs, original research)
- Technically authoritative sources (not just explainer blogs)
- Recent information when recency matters

### Pass 3 — Connections (1–2 searches)
Search for intersections with topics already in the wiki. Examples:
- If researching "the French Revolution", also search for connections to [[the-enlightenment|The Enlightenment]] and [[napoleon|Napoleon]]
- If researching "photosynthesis", check for links to [[cellular-respiration|Cellular Respiration]] and [[chloroplast|Chloroplast]]

**Target:** 5–10 high-quality sources. Depth over breadth. Fetch full pages (not just snippets) for the 3–4 most important sources.

---

## Step 4: Synthesize Research Notes

Before writing anything to the vault, internally synthesize what you found:

- What are the 5–10 core facts or claims?
- What entities (people, organizations, tools, products) appeared?
- What concepts (ideas, frameworks, methods, theories) appeared?
- What connects to the existing wiki?
- Are there any contradictions between sources?

---

## Step 5: Write the Raw Research File

Write a structured research file to `raw/research/YYYY-MM-DD-[topic-slug].md` using `vault_write`.

```markdown
---
date: YYYY-MM-DD
type: research
topic: [Topic Name]
sources:
  - [Source 1 title — URL]
  - [Source 2 title — URL]
  - ...
tags: [research, web]
---

# Research: [Topic Name]

## Overview

[2–3 sentence summary of the topic]

## Key Facts & Claims

- [Specific, sourced claim] — ([source])
- [Specific, sourced claim] — ([source])
- ...

## Core Concepts

### [Concept 1]
[Concise explanation, 2–5 bullets]

### [Concept 2]
...

## Key Entities

- **[Person/Org/Tool]** — [role or relevance]
- ...

## Connections to Existing Wiki

- Relates to [[existing-concept|Existing Concept]] because [reason]
- Contradicts/updates [[existing-page|Existing Page]] — [what changed]
- Extends [[existing-entity|Existing Entity]] — [what's new]

## Sources

1. [Title] — [URL] — [one-line summary of what this source contributed]
2. ...

## Open Questions

- [Things the research didn't fully resolve]
- [Follow-up searches worth doing later]
```

Be specific and dense. Fragments are fine. Dates, figures, names, and concrete claims are more valuable than vague summaries.

---

## Step 6: Ingest the Research File

Run the full ingest workflow on the raw file just written. Follow the same process as `/second-brain-ingest`:

### 6a. Create Source Summary Page

Create `wiki/sources/YYYY-MM-DD-research-[topic-slug].md` following the **Source template** (`templates/Source.md`):

```markdown
---
aliases: ["Research: [Topic Name]"]
tags: [research, web-research, [topic-tag]]
sources: [raw/research/YYYY-MM-DD-[topic-slug].md]
created: YYYY-MM-DD
updated: YYYY-MM-DD
---

# Research: [Topic Name]

**Source:** raw/research/YYYY-MM-DD-[topic-slug].md
**Date researched:** YYYY-MM-DD
**Type:** web-research

## Summary

[2–3 sentence synthesis of what was found]

## Key Claims

- [Claim 1]
- [Claim 2]
...

## Entities Mentioned

- [[entity-slug|Entity Name]] — brief context
...

## Concepts Covered

- [[concept-slug|Concept Name]] — brief context
...
```

### 6b. Update Entity and Concept Pages

For each entity and concept found in the research:

**If a page exists** (`wiki/entities/` or `wiki/concepts/`):
- Read it with `vault_read`
- Merge new information using `vault_write` with `mode: merge-frontmatter`
- Add the source to `sources:` frontmatter
- Update the `updated:` date
- Note any contradictions with existing content

**If no page exists:**
- Create `wiki/entities/[slug].md` or `wiki/concepts/[slug].md` from the matching template (`templates/Entity.md` or `templates/Concept.md`)
- Include YAML frontmatter with `aliases`, `tags`, `sources`, `created`, `updated`
- Write a focused summary from the research

### 6c. Add Wikilinks

Ensure all new and updated pages link to each other. Every mention of an entity or concept that has its own page must be linked — but **only to pages that exist** (a `[[wikilink]]` to a non-existent page shows broken in Obsidian and spawns a phantom file).

**Link by filename slug with a display label.** Link by the target's **filename slug** (basename, no `.md`) with a `|` display label. This resolves reliably even for files created/edited outside Obsidian (the alias index does not update until Obsidian re-scans, so bare alias links like `[[Display Name]]` show as broken after CLI edits).

- ✅ `[[acme-engine|Acme Engine]]`
- ❌ `[[Acme Engine]]` (depends on the alias cache; breaks after CLI edits)

Rules:
- **Wiki pages:** `[[kebab-basename|Display Name]]` (e.g. `[[user-auth-service|User Auth Service]]`).
- **Raw source files:** link by **full vault path** because raw and wiki files can share basenames — `[[raw/inbox/2026-05-25-session-sync.md]]` (optionally `|label`).
- Still keep the `aliases` frontmatter on every page (it powers search/autocomplete and catches any stray alias links).

### 6d. Update Relevant MOCs

For each new entity/concept page, check whether it falls in the domain of an existing Map of Content in `wiki/mocs/`. If so, link it from that MOC and add the MOC to the page's `## See Also` section. MOCs are navigation hubs — never move facts into them. If the research opens a new domain with several pages and no MOC yet, flag it in your report rather than creating one unprompted.

### 6e. Update wiki/index.md

Add each new page under the appropriate category header (Sources, Entities, Concepts, Synthesis, MOCs):

```markdown
- [[page-slug|Page Name]] — one-line summary (under 120 characters)
```

### 6f. Update wiki/log.md

Append via `wiki_log_append`:

```markdown
## [YYYY-MM-DD] research | [Topic Name]
Researched [topic] using [N] web sources. Created N new pages, updated M existing pages.
Raw file: raw/research/YYYY-MM-DD-[topic-slug].md
New entities: [[entity1-slug|Entity1]], [[entity2-slug|Entity2]]. New concepts: [[concept1-slug|Concept1]].
```

---

## Step 7: Sync to Remote

Run `wiki_sync` to push everything to the remote git repository.

---

## Step 8: Report to User

Reply with a concise summary:

```
✅ Research complete and ingested.

**Topic:** [Topic Name]
**Sources consulted:** N

**Raw file:** raw/research/YYYY-MM-DD-[topic-slug].md
**Wiki source page:** wiki/sources/YYYY-MM-DD-research-[topic-slug].md

**Wiki pages created/updated:**
- [[page1-slug|Concept/Entity 1]] — new / updated with [what changed]
- [[page2-slug|Concept/Entity 2]] — new / updated with [what changed]
- ... (list all)

**Connected to existing wiki:**
- [[existing-page-1-slug|Existing Page 1]] — [how it relates]
- [[existing-page-2-slug|Existing Page 2]] — [how it relates]

**Open questions worth following up:**
- [Question 1]
- [Question 2]
```

---

## Guiding Principles

- **Wiki first.** Always check what you already know before going to the web. Don't re-research what's already well-covered.
- **Raw file is the source of truth.** The raw research file captures everything — the wiki pages distill it. If something is uncertain, put it in the raw file and note the uncertainty.
- **Connections are the point.** A research session that adds 2 new pages but updates 8 existing ones is more valuable than one that creates 10 isolated stubs. Always look for where new knowledge intersects the existing graph.
- **Open questions are first-class.** Capture what the research didn't resolve. These become future research prompts.
- **Specificity over coverage.** A focused deep-dive on one subtopic is more valuable than a shallow survey of a broad domain. When in doubt, go deeper.
- **A typical research session touches 8–15 wiki pages.** That's normal. Don't be stingy with updates.
