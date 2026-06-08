---
allowed-tools: Bash Read Write Edit Glob Grep
description: >
  Health-check the wiki for contradictions, orphan pages, stale claims, missing
  cross-references, and missing aliases. Use when the user says "audit", "health
  check", "lint", "find problems", or wants to improve wiki quality.
name: second-brain-lint
---

# Second Brain — Lint

Health-check the wiki and report issues with actionable fixes.

## Audit Steps

Run all checks below, then present a consolidated report.

### 1. Missing aliases (CRITICAL — run first)

Every wiki page requires an `aliases` field in YAML frontmatter containing at minimum the Title Case display name. Without it, `[[wikilinks]]` cannot resolve to their kebab-case filenames — clicking them creates new blank files.

Scan all `.md` files in `wiki/entities/`, `wiki/concepts/`, `wiki/sources/`, `wiki/synthesis/`, and `wiki/mocs/`:
- Flag any file where `aliases` is missing or empty
- Auto-fix: derive alias from the `# Title` header, run `vault_write` with `mode: merge-frontmatter`

### 2. Broken wikilinks

Scan for `[[wikilink]]` references where no file or alias matches. Report broken links.

### 3. Orphan pages

Find pages with no inbound `[[wikilinks]]` from any other page.

### 4. Contradictions

Flag conflicting claims between pages that share entities or concepts.

### 5. Stale claims

Flag pages citing only old sources when newer sources on the same topic exist.

### 6. Missing pages

Flag `[[wikilinks]]` pointing to non-existent pages (and not matching any alias).

### 7. Missing cross-references

Find pages discussing the same topics that don't link each other.

### 8. Index consistency

Verify every wiki page has an index entry and no index entries point to deleted pages.

### 9. Data gaps

Suggest topics mentioned frequently but lacking depth or coverage.

### 10. MOC coverage

Check that major entities/concepts are represented in the right Map of Content (`wiki/mocs/`).
- Flag domains with many pages but no MOC, or MOCs missing pages that clearly belong to them
- Flag entity/concept pages whose `## See Also` doesn't link back to their domain MOC
- Verify MOCs stay hubs — flag any MOC that has accumulated original facts instead of links

### 11. Filename-based links

Scan all wiki pages for bare `[[Display Name]]` links — those without a `|` pipe separator. These depend on the Obsidian alias cache and silently break after any CLI edit.

- Flag any `[[SomeName]]` that is NOT in the form `[[kebab-basename|Display Name]]` or a full vault path like `[[raw/inbox/2026-05-25-session-sync.md]]`
- Auto-fix: resolve the display name to its kebab filename via `wiki/index.md` or alias lookup, rewrite as `[[kebab-basename|Display Name]]`
- Leave plain text and code-block references alone

## Report Format

**Errors (must fix):** missing aliases, missing sources/links, bare alias links, broken wikilinks, contradictions, bad index entries  
**Warnings (should fix):** orphan pages, stale claims, missing pages  
**Info (nice to fix):** potential cross-references, data gaps

For each finding: What / Where / Fix.

## After the Report

Ask: "Found N errors, N warnings, N info items. Want me to fix any of these?"

## Log + Git

```
## [YYYY-MM-DD] lint | Health check
Found N errors, N warnings, N info items. Fixed: [list].
```

```bash
git add wiki/ && git commit -m "lint: [summary]" && git push
```

## Related Skills

- `/second-brain-ingest` — process new sources
- `/second-brain-query` — ask questions against the wiki
