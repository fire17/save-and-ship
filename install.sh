#!/bin/sh
# save-and-ship installer — installs the save_and_ship Claude Code skill (+ /sas alias)
# and its harvest script. Promptless, idempotent, never destroys: an existing install is
# backed up, a foreign 'sas' dir is never clobbered. Works from a clone or via curl|sh.
set -e

SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
RAW_BASE="https://raw.githubusercontent.com/fire17/save-and-ship/main"
SRC_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || echo .)"
TS="$(date +%Y%m%d-%H%M%S)"

fetch() { # fetch <repo-path> <dest>
  if [ -f "$SRC_DIR/$1" ]; then
    cp "$SRC_DIR/$1" "$2"
  else
    curl -fsSL "$RAW_BASE/$1" -o "$2"
  fi
}

mkdir -p "$SKILLS_DIR"

if [ -d "$SKILLS_DIR/save_and_ship" ]; then
  cp -R "$SKILLS_DIR/save_and_ship" "$SKILLS_DIR/save_and_ship.bak-$TS"
  echo "backed up existing skill -> $SKILLS_DIR/save_and_ship.bak-$TS"
  echo "  undo: rm -rf '$SKILLS_DIR/save_and_ship' && mv '$SKILLS_DIR/save_and_ship.bak-$TS' '$SKILLS_DIR/save_and_ship'"
fi

mkdir -p "$SKILLS_DIR/save_and_ship/scripts"
fetch "SKILL.md" "$SKILLS_DIR/save_and_ship/SKILL.md"
fetch "scripts/harvest.py" "$SKILLS_DIR/save_and_ship/scripts/harvest.py"

# alias: real dir + symlinked SKILL.md; skip if a foreign 'sas' occupies the name
if [ -e "$SKILLS_DIR/sas" ] && [ ! -L "$SKILLS_DIR/sas/SKILL.md" ]; then
  echo "note: $SKILLS_DIR/sas exists and is not our alias — skipped (create manually if wanted)"
else
  mkdir -p "$SKILLS_DIR/sas"
  ln -sf ../save_and_ship/SKILL.md "$SKILLS_DIR/sas/SKILL.md"
fi

echo "installed: save_and_ship (+ /sas alias) -> $SKILLS_DIR"
echo "note:      the registry phase (Phase 4) self-gates on ~/Creations existing; the"
echo "           snapshot + ship halves work everywhere Claude Code does"
echo "uninstall: rm -rf '$SKILLS_DIR/save_and_ship' '$SKILLS_DIR/sas'"
