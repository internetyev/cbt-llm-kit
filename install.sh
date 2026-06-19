#!/bin/bash
set -e

REPO="https://github.com/internetyev/cbt-llm-kit.git"
BRANCH="obsidian"
TMP_DIR=$(mktemp -d)

echo ""
echo "  cbt-llm-kit"
echo "  Guided CBT thought records for any AI assistant"
echo ""
echo "  Which AI do you use?"
echo ""
echo "    1) Claude Code"
echo "    2) Gemini CLI"
echo "    3) Cursor"
echo ""
printf "  Choose [1-3]: "
read -r choice </dev/tty

echo ""
printf "  Language (e.g. en, pt-br, es, fr): "
read -r lang </dev/tty

lang="${lang:-en}"

# Download to temp
echo ""
echo "  Downloading..."
git clone --quiet --branch "$BRANCH" "$REPO" "$TMP_DIR"

# Copy data files (schema, questions, cheat-sheet, config.json, storage.md) to current dir
cp -r "$TMP_DIR/data" .
mkdir -p records

# Save language preference into config.json (portable, no -i)
tmpcfg=$(mktemp)
sed "s/\"language\": \"en\"/\"language\": \"$lang\"/" data/config.json > "$tmpcfg" && mv "$tmpcfg" data/config.json

install_gemini_command() {
  local dir="$1"
  local name="$2"
  local src="$TMP_DIR/commands/$name.md"

  mkdir -p "$dir"

  local desc
  desc=$(sed -n 's/^description: *"\(.*\)"/\1/p' "$src")

  local body
  body=$(sed '1,/^---$/d; 1,/^---$/d' "$src" | sed "s|\\\$ARGUMENTS|{{args}}|g")

  cat > "$dir/cbt_$name.toml" <<TOMLEOF
[command]
description = "$desc"

[command.prompt]
content = """
$body
"""
TOMLEOF
}

install_claude_skill() {
  # Portable CBT Skill for Claude Code / Claude Desktop (also uploadable to claude.ai)
  local skill_dst="$HOME/.claude/skills/cbt-thought-record"
  mkdir -p "$skill_dst"
  cp -r "$TMP_DIR/skills/cbt-thought-record/." "$skill_dst/"
  echo "  Skill installed: $skill_dst"
}

case $choice in
  1)
    CMD_DIR=".claude/commands/cbt"
    mkdir -p "$CMD_DIR"
    for cmd in record checkin analyze; do
      cp "$TMP_DIR/commands/$cmd.md" "$CMD_DIR/$cmd.md"
    done
    install_claude_skill
    ;;
  2)
    CMD_DIR=".gemini/commands"
    for cmd in record checkin analyze; do
      install_gemini_command "$CMD_DIR" "$cmd"
    done
    ;;
  3)
    CMD_DIR=".cursor/commands/cbt"
    mkdir -p "$CMD_DIR"
    for cmd in record checkin analyze; do
      cp "$TMP_DIR/commands/$cmd.md" "$CMD_DIR/$cmd.md"
    done
    ;;
  *)
    echo "  Invalid choice"
    rm -rf "$TMP_DIR"
    exit 1
    ;;
esac

rm -rf "$TMP_DIR"

echo ""
echo "  Done! Installed in $(pwd)"
echo ""
echo "  Usage:"
echo "    /cbt:record   - Create a new thought record"
echo "    /cbt:checkin  - Daily reflection"
echo "    /cbt:analyze  - Analyze patterns over time"
echo ""
echo "  Config: data/config.json  (save_format: json | md | both, storage: local | obsidian | dropbox)"
echo "  Records saved in: records/ (or your Obsidian vault, per config)"
echo ""
if [ "$choice" = "1" ]; then
  echo "  Skill 'cbt-thought-record' installed for Claude."
  echo "  - Claude Code / Desktop: available automatically (restart the session)."
  echo "  - claude.ai (web/Android): upload ~/.claude/skills/cbt-thought-record"
  echo "    via Settings > Capabilities > Skills to use it online."
  echo ""
fi
