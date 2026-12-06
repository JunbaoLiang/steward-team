#!/usr/bin/env bash
# Install the steward-team skills for Antigravity (as used by T3 Code) and set up the HQ folder.
#   SKILLS_DIR  where Antigravity looks for global skills (default: ~/.gemini/config/skills)
#   HQ_DIR      the HQ steward's folder                    (default: ~/Documents/hq)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${SKILLS_DIR:-$HOME/.gemini/config/skills}"
HQ_DIR="${HQ_DIR:-$HOME/Documents/hq}"
STAMP="$(date +%Y%m%d-%H%M%S)"

mkdir -p "$SKILLS_DIR"
for skill in hq-steward project-steward personal-assistant; do
  target="$SKILLS_DIR/$skill"
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    mv "$target" "$target.backup-$STAMP"
    echo "Backed up existing $target -> $target.backup-$STAMP"
  fi
  ln -s "$REPO_DIR/skills/$skill" "$target"
  echo "Linked $target -> $REPO_DIR/skills/$skill"
done

mkdir -p "$HQ_DIR/projects" "$HQ_DIR/reports"
for f in AGENTS.md projects.md; do
  if [ ! -e "$HQ_DIR/$f" ]; then
    cp "$REPO_DIR/templates/hq/$f" "$HQ_DIR/$f"
    echo "Created $HQ_DIR/$f"
  else
    echo "Kept existing $HQ_DIR/$f"
  fi
done

if [ "$HQ_DIR" != "$HOME/Documents/hq" ]; then
  echo
  echo "NOTE: HQ_DIR is not the default. Edit the 'HQ folder:' line in both SKILL.md files to: $HQ_DIR"
fi

cat <<EOF

Next steps:
  1. Open the T3 Code desktop app.
  2. Register HQ as a T3 project:
       ~/.t3/bin/t3 project add --title "HQ" "$HQ_DIR"
  3. Start the HQ steward thread:
       cd "$HQ_DIR" && ~/.t3/bin/t3 thread start . "You are my HQ steward. Read projects.md and tell me what you see." \\
         --title "🏛️ HQ" --provider antigravity --model gemini-4-neon --option thought_level=high
  4. In that thread, say: "onboard project <name> at <path>".
EOF
