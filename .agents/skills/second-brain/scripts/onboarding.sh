#!/bin/bash
set -e

# Second Brain — Onboarding Script
# Scaffolds vault directory structure and verifies CLI tooling.
#
# Usage: bash onboarding.sh <vault-path>
# Output: JSON summary to stdout. Progress messages to stderr.

VAULT_ROOT="${1:-.}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_SRC="$SCRIPT_DIR/../references/templates"

echo "=== Second Brain Onboarding ===" >&2

# 1. Create directory structure
echo "Creating directory structure..." >&2
mkdir -p "$VAULT_ROOT/raw/inbox"
mkdir -p "$VAULT_ROOT/raw/research"
mkdir -p "$VAULT_ROOT/raw/assets"
mkdir -p "$VAULT_ROOT/wiki/sources"
mkdir -p "$VAULT_ROOT/wiki/entities"
mkdir -p "$VAULT_ROOT/wiki/concepts"
mkdir -p "$VAULT_ROOT/wiki/synthesis"
mkdir -p "$VAULT_ROOT/wiki/mocs"
mkdir -p "$VAULT_ROOT/wiki/daily-notes"
mkdir -p "$VAULT_ROOT/templates"
mkdir -p "$VAULT_ROOT/output"

# 1b. Install note templates (don't clobber existing ones)
if [ -d "$TEMPLATE_SRC" ]; then
  echo "Installing note templates..." >&2
  for tpl in "$TEMPLATE_SRC"/*.md; do
    [ -e "$tpl" ] || continue
    dest="$VAULT_ROOT/templates/$(basename "$tpl")"
    if [ ! -f "$dest" ]; then
      cp "$tpl" "$dest"
      echo "  + templates/$(basename "$tpl")" >&2
    else
      echo "  templates/$(basename "$tpl") exists, skipping" >&2
    fi
  done
else
  echo "Template source not found at $TEMPLATE_SRC, skipping" >&2
fi

# 2. Create wiki/index.md if it doesn't exist
if [ ! -f "$VAULT_ROOT/wiki/index.md" ]; then
  cat > "$VAULT_ROOT/wiki/index.md" << 'EOF'
# Index

Master catalog of all wiki pages. Updated on every ingest.

## Sources

## Entities

## Concepts

## Synthesis

## MOCs
EOF
  echo "Created wiki/index.md" >&2
else
  echo "wiki/index.md already exists, skipping" >&2
fi

# 3. Create wiki/log.md if it doesn't exist
if [ ! -f "$VAULT_ROOT/wiki/log.md" ]; then
  cat > "$VAULT_ROOT/wiki/log.md" << 'EOF'
# Log

Chronological record of all operations.

EOF
  echo "Created wiki/log.md" >&2
else
  echo "wiki/log.md already exists, skipping" >&2
fi

# 3b. Seed Obsidian graph config — restrict the graph to wiki/ pages only
if [ ! -f "$VAULT_ROOT/.obsidian/graph.json" ]; then
  mkdir -p "$VAULT_ROOT/.obsidian"
  cat > "$VAULT_ROOT/.obsidian/graph.json" << 'EOF'
{
  "collapse-filter": true,
  "search": "path:/^wiki\\//",
  "showTags": false,
  "showAttachments": false,
  "hideUnresolved": true,
  "showOrphans": true,
  "collapse-color-groups": true,
  "colorGroups": [],
  "collapse-display": true,
  "showArrow": false,
  "textFadeMultiplier": 0,
  "nodeSizeMultiplier": 1,
  "lineSizeMultiplier": 1,
  "collapse-forces": true,
  "centerStrength": 0.518713248970312,
  "repelStrength": 10,
  "linkStrength": 1,
  "linkDistance": 250,
  "scale": 1,
  "close": true
}
EOF
  echo "Created .obsidian/graph.json (graph scoped to wiki/)" >&2
else
  echo ".obsidian/graph.json already exists, skipping" >&2
fi

# 4. Check tooling
echo "" >&2
echo "Checking tooling..." >&2

TOOLS_JSON="[]"

check_tool() {
  local name="$1"
  local cmd="$2"
  local install_cmd="$3"
  local status="missing"

  if command -v "$cmd" &> /dev/null; then
    status="installed"
    echo "  [ok] $name" >&2
  else
    echo "  [missing] $name — install with: $install_cmd" >&2
  fi

  TOOLS_JSON=$(echo "$TOOLS_JSON" | python3 -c "
import sys, json
tools = json.load(sys.stdin)
tools.append({'name': '$name', 'status': '$status', 'install': '$install_cmd'})
print(json.dumps(tools))
" 2>/dev/null || echo "$TOOLS_JSON")
}

check_tool "summarize" "summarize" "npm i -g @steipete/summarize"
check_tool "qmd" "qmd" "npm i -g @tobilu/qmd"
check_tool "agent-browser" "agent-browser" "npm i -g agent-browser && agent-browser install"

echo "" >&2
echo "Onboarding complete." >&2

# 5. Output JSON result to stdout
VAULT_ABS=$(cd "$VAULT_ROOT" && pwd)
cat << JSONEOF
{
  "status": "complete",
  "vault_root": "$VAULT_ABS",
  "directories": [
    "raw/",
    "raw/inbox/",
    "raw/research/",
    "raw/assets/",
    "wiki/",
    "wiki/sources/",
    "wiki/entities/",
    "wiki/concepts/",
    "wiki/synthesis/",
    "wiki/mocs/",
    "wiki/daily-notes/",
    "templates/",
    "output/"
  ],
  "files": [
    "wiki/index.md",
    "wiki/log.md",
    "templates/Source.md",
    "templates/Entity.md",
    "templates/Concept.md",
    "templates/MOC.md",
    "templates/Daily Note.md",
    ".obsidian/graph.json"
  ],
  "tools": $TOOLS_JSON
}
JSONEOF
