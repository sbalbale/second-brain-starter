# Second Brain Starter

A portable starter for the **LLM Wiki** pattern — an Obsidian-based personal knowledge base that an AI agent reads, compiles, and maintains for you over time. Drop these skills into a project, point an agent at it, and run `/second-brain` to scaffold a fresh vault.

This repo contains **only the skills** (and their bundled templates, scaffold script, and agent-config generators). It has no personal wiki content — the vault structure is created for you by the onboarding skill.

## What's inside

```
.agents/skills/          # canonical skill definitions (agent-agnostic / Codex)
  second-brain/          # onboarding wizard — scaffolds a new vault
    references/
      wiki-schema.md      #   canonical wiki rules (source of truth for all configs)
      agent-configs/      #   CLAUDE.md / AGENTS.md / Cursor / Gemini templates
      templates/          #   the 5 Obsidian note templates installed into each vault
      tooling.md          #   optional CLI tooling notes
    scripts/onboarding.sh #   creates dirs, index/log, installs templates
  second-brain-ingest/   # process raw sources → interlinked wiki pages
  second-brain-query/    # answer questions against the wiki
  second-brain-lint/     # health-check: aliases, broken links, orphans, MOC coverage
  second-brain-log/      # quick-capture into today's daily note
  second-brain-research/ # web research → raw file → ingest

.claude/skills/          # Claude Code skill locations — all symlinks
  second-brain*            → ../../.agents/skills/* (single source of truth)
```

`.agents/skills/` holds the one canonical copy of every skill. `.claude/skills/` contains only
**relative symlinks** back into `.agents/`, so Claude Code and agent-agnostic tooling run the
exact same definitions — edit a skill once, both see it. The symlinks are relative, so they keep
working wherever the repo is cloned (Unix/macOS).

## The six skills

| Skill | What it does |
|---|---|
| `/second-brain` | Interactive wizard: scaffolds the vault, installs templates, generates the agent config (`CLAUDE.md` etc.) |
| `/second-brain-ingest` | Reads a raw source and compiles it into source/entity/concept pages, updates MOCs + index + log |
| `/second-brain-query` | Answers questions against the wiki with cited `[[wikilinks]]` |
| `/second-brain-lint` | Audits the wiki for missing aliases, broken/bare links, orphans, stale claims, MOC coverage |
| `/second-brain-log` | Appends a timestamped note to today's daily note — no ingest |
| `/second-brain-research` | Multi-pass web research, writes a raw file, then ingests it |

## Usage

1. Clone this repo and open it in your agent of choice (Claude Code, Codex, Cursor, Gemini CLI).
2. Run `/second-brain` and answer the wizard (vault name, location, domain, agents, tooling).
   The onboarding script creates `raw/` (with `inbox/`, `research/`, `assets/`), `wiki/` (with
   `sources/`, `entities/`, `concepts/`, `synthesis/`, `mocs/`, `daily-notes/`), `templates/`
   (with the 5 note templates), and `output/`, then generates the agent config from `wiki-schema.md`.
   It also seeds `.obsidian/graph.json` so the graph view shows only `wiki/` pages.
3. In Obsidian, point the **Templates** plugin at the vault's `templates/` folder.
4. Clip a web article (or drop a file) into `raw/`, then run `/second-brain-ingest`.

## Conventions worth knowing

- **Wikilinks** use the filename slug with a display label: `[[kebab-basename|Display Name]]` —
  never bare `[[Display Name]]` (those break after CLI edits, before Obsidian re-scans aliases).
- **Only link to pages that exist.** Anything without a page stays plain text.
- **Every page** carries an `aliases` frontmatter field with its Title Case display name.
- **MOCs** (`wiki/mocs/`) are navigation hubs — they link pages, they never store facts.
- **raw/** is immutable; the agent reads it but never edits it.

## Requirements

- [Obsidian](https://obsidian.md/) (with the core Templates and Daily Notes plugins)
- An AI coding agent that supports skills (Claude Code, Codex, etc.)
- Optional CLI tools the onboarding script can install: `summarize`, `qmd`, `agent-browser`
