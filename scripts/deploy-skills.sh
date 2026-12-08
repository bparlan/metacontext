#!/bin/bash
# deploy-skills.sh
# Copies skills from this repo into ~/.omp/agent/skills/
# Usage: bash scripts/deploy-skills.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_DIR="$REPO_DIR/skills"
DEST_DIR="$HOME/.omp/agent/skills"

echo "Source: $SOURCE_DIR"
echo "Dest:   $DEST_DIR"

mkdir -p "$DEST_DIR"

for skill in "$SOURCE_DIR"/*/; do
  skill_name="$(basename "$skill")"
  if [ -d "$skill" ]; then
    echo "  Deploying: $skill_name"
    cp -r "$skill" "$DEST_DIR/"
  else
    echo "  Skipping (not a directory): $skill_name"
  fi
done

echo "Skills deployment complete."
