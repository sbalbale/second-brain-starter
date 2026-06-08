---
name: second-brain-ingest
description: >
  Process raw source documents into wiki pages. Use when the user adds
  files to raw/ and wants them ingested, says "process this source",
  "ingest this article", "I added something to raw/", or wants to
  incorporate new material into their knowledge base.
allowed-tools: Bash Read Write Edit Glob Grep
---

# Second Brain — Ingest

Process raw source documents into structured, interlinked wiki pages.

## Identify Sources to Process

Determine which files need ingestion:

1. If the user specifies a file or files, use those
2. If the user says "process new sources" or similar, detect unprocessed files:
   - List all files in `raw/` (excluding `raw/assets/`)
   - Read `wiki/log.md` and extract all previously ingested source filenames from `ingest` entries
   - Any file in `raw/` not listed in the log is unprocessed
3. If no unprocessed files are found, tell the user

## Process Each Source

For each source file, follow this workflow:

### 1. Read the source completely

Read the entire file. If the file contains image references, note them — read the images separately if they contain important information.

### 2. Discuss key takeaways with the user

Before writing anything, share the 3-5 most important takeaways from the source. Ask the user if they want to emphasize any particular aspects or skip any topics. Wait for confirmation before proceeding.

### 3. Create source summary page

Create a new file in `wiki/sources/` named after the source (slugified, prefixed `YYYY-MM-DD-`). Follow the **Source template** (`templates/Source.md`). Include:

    ---
    aliases: ["Source Title"]
    tags: [relevant, tags]
    sources: [original-filename.md]
    created: YYYY-MM-DD
    updated: YYYY-MM-DD
    ---

    # Source Title

    **Source:** original-filename.md
    **Date ingested:** YYYY-MM-DD
    **Type:** article | paper | transcript | notes | etc.

    ## Summary

    Structured summary of the source content.

    ## Key Claims

    - Claim 1
    - Claim 2
    - ...

    ## Entities Mentioned

    - [[entity-slug|Entity Name]] — brief context
    - ...

    ## Concepts Covered

    - [[concept-slug|Concept Name]] — brief context
    - ...

### 4. Update entity and concept pages

For each entity (person, organization, product, tool) and concept (idea, framework, theory, pattern) mentioned in the source:

**If a wiki page already exists:**
- Read the existing page
- Add new information from this source
- Add the source to the `sources:` frontmatter list
- Update the `updated:` date
- Note any contradictions with existing content, citing both sources

**If no wiki page exists:**
- Create a new page in the appropriate subdirectory, following the matching template:
  - `wiki/entities/` for people, organizations, products, tools (`templates/Entity.md`)
  - `wiki/concepts/` for ideas, frameworks, theories, patterns (`templates/Concept.md`)
- Include YAML frontmatter with `aliases`, tags, sources, created, and updated fields
- Write a focused summary based on what this source says about the topic

### 5. Add wikilinks

Ensure all related pages link to each other. Every mention of an entity or concept that has its own page should be linked — but **only to pages that exist**. Anything without a page stays plain text (a `[[wikilink]]` to a non-existent page shows broken in Obsidian and spawns a phantom file).

**Link by filename slug with a display label.** Link by the target's **filename slug** (basename, no `.md`) with a `|` display label. This resolves reliably even for files created/edited outside Obsidian (the alias index does not update until Obsidian re-scans, so bare alias links like `[[Display Name]]` show as broken after CLI edits).

- ✅ `[[acme-engine|Acme Engine]]`
- ❌ `[[Acme Engine]]` (depends on the alias cache; breaks after CLI edits)

Rules:
- **Wiki pages:** `[[kebab-basename|Display Name]]` (e.g. `[[user-auth-service|User Auth Service]]`).
- **Raw source files:** link by **full vault path** because raw and wiki files can share basenames — `[[raw/inbox/2026-05-25-session-sync.md]]` (optionally `|label`).
- Still keep the `aliases` frontmatter on every page (it powers search/autocomplete and catches any stray alias links).

### 6. Update relevant MOCs

For each new entity/concept page, check whether it falls in the domain of an existing Map of Content in `wiki/mocs/`. If so, add a link to it from that MOC and add the MOC to the page's `## See Also` section. MOCs are navigation hubs — never move facts into them. If a new domain emerges with several pages and no MOC yet, mention it in your report rather than creating one unprompted.

### 7. Update wiki/index.md

For each new page created, add an entry under the appropriate category header (Sources, Entities, Concepts, Synthesis, MOCs):

    - [[page-slug|Page Name]] — one-line summary (under 120 characters)

### 8. Update wiki/log.md

Append:

    ## [YYYY-MM-DD] ingest | Source Title
    Processed source-filename.md. Created N new pages, updated M existing pages.
    New entities: [[entity1-slug|Entity1]], [[entity2-slug|Entity2]]. New concepts: [[concept1-slug|Concept1]].

### 9. Version Control (Git)

Use Bash to stage and commit the new and updated wiki files. Do not commit changes to the `output/` directory.

1. Run `git add wiki/` 
2. Run `git commit -m "ingest: [Source Title]"`
3. Run `git push` to push changes to remote

### 10. Report results

Tell the user what was done:
- Pages created (with links)
- Pages updated (with what changed)
- New entities and concepts identified
- MOCs touched, or new domains that may warrant a MOC
- Any contradictions found with existing content

> **Note:** every wiki page (sources, entities, concepts, MOCs included) must carry an `aliases` field with its Title Case display name, and should be created from the matching template in `templates/`.

## Conventions

- Source summary pages are **factual only**. Save interpretation and synthesis for concept and synthesis pages.
- A single source typically touches **10-15 wiki pages**. This is normal and expected.
- When new information contradicts existing wiki content, **update the wiki page and note the contradiction** with both sources cited.
- **Prefer updating existing pages** over creating new ones. Only create a new page when the topic is distinct enough to warrant its own page.
- Use `[[kebab-basename|Display Name]]` wikilinks for all internal references (see step 5) — only to pages that exist. Raw source files link by full vault path: `[[raw/inbox/2026-05-25-session-sync.md]]`.

## What's Next

After ingesting sources, the user can:
- **Ask questions** with `/second-brain-query` to explore what was ingested
- **Ingest more sources** — clip another article and run `/second-brain-ingest` again
- **Health-check** with `/second-brain-lint` after every 10 ingests to catch gaps
