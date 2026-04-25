#!/usr/bin/env bash
# Meeting Intelligence Pipeline installer
# Copies the 7 skills into your Claude Code skills directory.

set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SKILLS_SOURCE="$SCRIPT_DIR/skills"

usage() {
  cat <<EOF
Meeting Intelligence Pipeline installer

Usage:
  ./install.sh [global|project] [target-dir]

Modes:
  global    Install to ~/.claude/skills/ (available in every project)
  project   Install to ./.claude/skills/ in the target directory
            Defaults target to current directory if omitted.

Examples:
  ./install.sh global
  ./install.sh project
  ./install.sh project /path/to/your/project

After install:
  1. Make sure Notion MCP is set up:
     claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp
  2. Run /meeting-setup once to provision Notion DBs and write workspace.json
  3. Run /meeting-doctor to verify
  4. Try it: /meeting-pipeline "your meeting title"
EOF
}

mode="${1:-}"
target="${2:-}"

case "$mode" in
  global)
    dest="$HOME/.claude/skills"
    ;;
  project)
    project_root="${target:-$PWD}"
    dest="$project_root/.claude/skills"
    ;;
  -h|--help|"")
    usage
    exit 0
    ;;
  *)
    echo "Unknown mode: $mode" >&2
    usage >&2
    exit 1
    ;;
esac

mkdir -p "$dest"

skills=(
  meeting-intelligence
  meeting-processor
  meeting-vault
  meeting-reporter
  meeting-pipeline
  meeting-setup
  meeting-doctor
)

echo "Installing 7 skills to: $dest"
for skill in "${skills[@]}"; do
  src="$SKILLS_SOURCE/$skill"
  dst="$dest/$skill"
  if [ -d "$dst" ]; then
    echo "  [skip] $skill (already present at $dst — remove it first if you want to overwrite)"
    continue
  fi
  cp -R "$src" "$dst"
  echo "  [installed] $skill"
done

echo ""
echo "Install complete."
echo ""
echo "Next steps:"
echo "  1. claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp"
echo "  2. /meeting-setup       (first run only — provisions DBs and writes workspace.json)"
echo "  3. /meeting-doctor      (verifies everything is wired up)"
echo "  4. /meeting-pipeline \"your meeting title\"   (run the pipeline)"
