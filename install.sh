#!/bin/bash
SKILLS_DIR="$HOME/.claude/commands"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$SKILLS_DIR"

if [ -z "$1" ]; then
  DIRS=("$REPO_DIR"/*)
else
  DIRS=("$REPO_DIR/$1")
fi

count=0
for dir in "${DIRS[@]}"; do
  [ -d "$dir" ] || continue
  for f in "$dir"/*.md; do
    [ -f "$f" ] || continue
    ln -sf "$f" "$SKILLS_DIR/$(basename "$f")"
    ((count++))
  done
done
echo "Linked $count skills to $SKILLS_DIR"
