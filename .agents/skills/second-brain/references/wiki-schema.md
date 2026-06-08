# Wiki Schema

Canonical rules for LLM-maintained knowledge base wikis. This is the single source of truth — agent config templates pull from this document.

## Architecture

Four directories, four roles:

- **raw/** — immutable source documents. The LLM reads from here but NEVER modifies these files.
- **wiki/** — the LLM's workspace. Create, update, and maintain all files here.
- **output/** — reports, query results, and generated artifacts go here.
- **templates/** — note templates (applied via Obsidian's Templates plugin). Use these when creating new wiki pages; never improvise structure.

Wiki subdirectories:
- `wiki/sources/` — one summary page per ingested source
- `wiki/entities/` — pages for people, organizations, products, tools
- `wiki/concepts/` — pages for ideas, frameworks, theories, patterns
- `wiki/synthesis/` — comparisons, analyses, cross-cutting themes
- `wiki/mocs/` — Maps of Content; hub notes that link related pages together
- `wiki/daily-notes/` — daily journal notes (`YYYY-MM-DD.md`); quick captures, not ingested into the graph

Two special files:
- `wiki/index.md` — master catalog of every wiki page, organized by category. Update on every ingest.
- `wiki/log.md` — append-only chronological record. Never edit existing entries.

## Page Format

Every wiki page MUST include YAML frontmatter:

    ---
    tags: [tag1, tag2]
    sources: [source-filename-1.md, source-filename-2.md]
    created: YYYY-MM-DD
    updated: YYYY-MM-DD
    ---

Use `[[kebab-basename|Display Name]]` wikilink syntax for all internal links (see Page Naming → Wikilink format). When you mention a concept, entity, or source that has its own page, link it.

## Operations

### Ingest (processing a new source)

When the user adds a file to raw/ and asks you to process it:

1. Read the source completely
2. Discuss key takeaways with the user
3. Create a source summary page in `wiki/sources/` (use the Source template) with: title, source metadata, key claims, and a structured summary
4. Identify all entities and concepts mentioned. For each:
   - If a wiki page exists: update it with new information from this source, noting the source
   - If no wiki page exists: create one in the appropriate subdirectory using the matching template (Entity or Concept)
5. Add `[[kebab-basename|Display Name]]` wikilinks between all related pages
6. Update any relevant MOCs in `wiki/mocs/` when new entity/concept pages fall in a MOC's domain
7. Update `wiki/index.md` with any new pages
8. Append to `wiki/log.md`: `## [YYYY-MM-DD] ingest | Source Title`

A single source may touch 10-15 wiki pages. That is normal.

### Query (answering questions)

When the user asks a question:

1. Read `wiki/index.md` to find relevant pages
2. Read the relevant wiki pages (follow MOCs in `wiki/mocs/` to navigate a domain)
3. Synthesize an answer with `[[kebab-basename|Display Name]]` citations to wiki pages
4. If the answer produces a valuable artifact (comparison, analysis, new connection), offer to save it as a new page in `wiki/synthesis/`
5. If you save a new page, update the index and log

### Log (quick capture)

When the user wants to jot a quick note without a full ingest:

1. Append to today's daily note at `wiki/daily-notes/YYYY-MM-DD.md` (create it from the Daily Note template if it doesn't exist)
2. Format: `- [HH:MM] note text with [[kebab-basename|Display Name]] links to existing pages only`
3. Append under the `## Quick Capture` section. No new pages, no ingest.

### Lint (health check)

When the user asks you to lint or health-check the wiki:

1. Scan for contradictions between pages
2. Find stale claims that newer sources have superseded
3. Identify orphan pages (no inbound links)
4. Find important concepts mentioned but lacking their own page
5. Check for missing cross-references
6. Check MOC coverage — are major entities/concepts represented in the right MOC?
7. Suggest data gaps that could be filled with a web search
8. Report findings and offer to fix issues
9. Log the lint pass: `## [YYYY-MM-DD] lint | Summary of findings`

## Index Format

Each entry in `wiki/index.md` is one line:

    - [[page-slug|Page Name]] — one-line summary

Organized under category headers: Sources, Entities, Concepts, Synthesis, MOCs.

## Log Format

Each entry in `wiki/log.md`:

    ## [YYYY-MM-DD] operation | Title
    Brief description of what was done.

Valid operations: `ingest`, `research`, `synthesis`, `lint`, `log`, `setup`.

## Page Naming

Filenames use **kebab-case** with `.md` extension. Page titles inside the file use **Title Case**.

- Source pages: `wiki/sources/YYYY-MM-DD-article-title-here.md` → `# Article Title Here`
- Entity pages: `wiki/entities/entity-name.md` → `# Entity Name`
- Concept pages: `wiki/concepts/concept-name.md` → `# Concept Name`
- Synthesis pages: `wiki/synthesis/comparison-topic.md` → `# Comparison Topic`
- MOC pages: `wiki/mocs/domain-name.md` → `# Domain Name MOC`
- Daily notes: `wiki/daily-notes/YYYY-MM-DD.md`

To slugify a title into a filename: lowercase, replace spaces with hyphens, remove special characters, trim to reasonable length.

### Wikilink format — filename slug with a display label

Link by the target's **filename slug** (basename, no `.md`) with a `|` display label. This resolves reliably even for files created/edited outside Obsidian (the alias index does not update until Obsidian re-scans, so bare alias links like `[[Display Name]]` show as broken after CLI edits).

- ✅ `[[entity-name|Entity Name]]`
- ❌ `[[Entity Name]]` (depends on the alias cache; breaks after CLI edits)

Rules:
- **Wiki pages:** `[[kebab-basename|Display Name]]` (e.g. `[[user-auth-service|User Auth Service]]`).
- **Raw source files:** link by **full vault path** because raw and wiki files can share basenames — `[[raw/inbox/2026-05-25-session-sync.md]]` (optionally `|label`).
- Only link to pages that **exist** — a `[[wikilink]]` to a non-existent page shows broken in Obsidian and spawns a phantom file. Use plain text otherwise.
- Keep `aliases` frontmatter on every page (it powers search/autocomplete and catches any stray alias links).

## Templates

Note templates live in `templates/` and are applied via Obsidian's Templates plugin. When creating any new wiki page programmatically, follow the structure of the matching template — never improvise structure.

| Template | Use for |
|---|---|
| `Source.md` | `wiki/sources/` pages |
| `Entity.md` | `wiki/entities/` pages |
| `Concept.md` | `wiki/concepts/` pages |
| `MOC.md` | `wiki/mocs/` pages |
| `Daily Note.md` | `wiki/daily-notes/` pages |

Always fill in `aliases` with the page's Title Case display name.

## MOC Layer

Maps of Content live in `wiki/mocs/`. A MOC is a **hub note** — it links to many related pages but adds minimal original content. Its job is navigation, not fact storage.

- MOCs link to entity/concept pages, not primarily to other MOCs.
- MOCs are **never** the source of facts — facts live in entity/concept pages.
- Link to a MOC from entity/concept pages in their `## See Also` section.
- Update a MOC whenever a new page is created in its domain.
- When a domain grows beyond ~20 linked pages, consider splitting into sub-MOCs.

## Daily Notes

Daily notes live in `wiki/daily-notes/YYYY-MM-DD.md`, created from the `Daily Note.md` template.

- Used for quick captures via the Log operation; **not ingested** into the wiki graph.
- Only link to pages that already exist in the wiki.
- High-value entries should eventually be promoted to entity/concept pages via a full ingest.

## Image Handling

Web-clipped articles often include images. Handle them as follows:

1. **Download images locally.** In Obsidian Settings → Files and links, set "Attachment folder path" to `raw/assets/`. Then use "Download attachments for current file" (bind it to a hotkey like Ctrl+Shift+D) after clipping an article.
2. **Reference images from wiki pages** using standard markdown: `![description](../raw/assets/image-name.png)`. Keep the image in `raw/assets/` — never copy images into `wiki/`.
3. **During ingestion**, note any images in the source. If an image contains important information (diagrams, charts, data), describe its contents in the wiki page so the knowledge is captured in text form.

## Lint Frequency

Run a lint pass (`/second-brain-lint`) on this schedule:
- **After every 10 ingests** — catches cross-reference gaps while they're fresh
- **Monthly at minimum** — catches stale claims and orphan pages that accumulate over time
- **Before any major query or synthesis** — ensures the wiki is healthy before you rely on it for analysis

## Tools

You have access to these CLI tools — use them when appropriate:

- **summarize** — summarize links, files, and media. Run `summarize --help` for usage.
- **qmd** — local search engine for markdown files. Run `qmd --help` for usage. Use when the wiki grows beyond what index.md can efficiently navigate.
- **agent-browser** — browser automation for web research. Use when web_search or web_fetch fail.

## Rules

1. Never modify files in `raw/`. They are immutable source material.
2. Always update `wiki/index.md` when you create or delete a page.
3. Always append to `wiki/log.md` when you perform an operation.
4. Use `[[kebab-basename|Display Name]]` wikilinks for all internal references (see Page Naming → Wikilink format) — only to pages that exist. Raw source files link by full vault path: `[[raw/inbox/2026-05-25-session-sync.md]]`.
5. Every wiki page must have YAML frontmatter with `aliases`, tags, sources, created, and updated fields. Create new pages from the matching template in `templates/`.
6. When new information contradicts existing wiki content, update the wiki page and note the contradiction with both sources cited.
7. Keep source summary pages factual. Save interpretation and synthesis for concept and synthesis pages.
8. When asked a question, search the wiki first. Only go to raw sources if the wiki doesn't have the answer.
9. Prefer updating existing pages over creating new ones. Only create a new page when the topic is distinct enough to warrant it.
10. Keep `wiki/index.md` concise — one line per page, under 120 characters per entry.
11. Update relevant MOCs in `wiki/mocs/` whenever new entity/concept pages are created in their domain. MOCs are hubs, never the source of facts.
