#!/bin/sh
# save-and-ship installer — installs the save_and_ship Claude Code skill AND the skills
# its gates call (shipit, awesome-readme, ripple), each with its own alias.
#
#   sh install.sh                     from a clone
#   curl -fsSL https://raw.githubusercontent.com/fire17/save-and-ship/main/install.sh | sh
#
# Why the extras: /sas's Phase 5 runs the shipit gate, the /awesome-readme battery and the
# /ripple check. Without them installed every one of those gates degrades to "not installed
# here" and the run silently does less than it says. A clone must bring the whole family.
#
# Promptless, idempotent, never destroys: existing installs are backed up, and a skill that
# is already present is only replaced when this bundle differs from it — a foreign directory
# of the same name is never touched.
set -e

SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
RAW_BASE="https://raw.githubusercontent.com/fire17/save-and-ship/main"
SRC_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || echo .)"
TS="$(date +%Y%m%d-%H%M%S)"
ONLY_CORE="${SAS_CORE_ONLY:-0}"     # set to 1 to install only save_and_ship

fetch() { # fetch <repo-path> <dest>  — from the clone if present, else from GitHub
  mkdir -p "$(dirname "$2")"
  if [ -f "$SRC_DIR/$1" ]; then
    cp "$SRC_DIR/$1" "$2"
  else
    curl -fsSL "$RAW_BASE/$1" -o "$2"
  fi
}

backup_if_present() { # backup_if_present <skill-name>
  if [ -e "$SKILLS_DIR/$1" ]; then
    cp -RL "$SKILLS_DIR/$1" "$SKILLS_DIR/$1.bak-$TS" 2>/dev/null || return 0
    echo "  backed up existing $1 -> $1.bak-$TS"
    echo "    undo: rm -rf '$SKILLS_DIR/$1' && mv '$SKILLS_DIR/$1.bak-$TS' '$SKILLS_DIR/$1'"
  fi
}

# A directory that exists but holds someone else's skill must never be overwritten.
# Compares the DECLARED name in the frontmatter, not a substring of the file: a skill
# called "someone-elses-ripple" contains "ripple" and would sail through a grep.
declared_name() { sed -n 's/^name:[[:space:]]*//p' "$1" 2>/dev/null | head -1 | tr -d '\r'; }
is_foreign() { # is_foreign <skill-name> <expected-declared-name>
  [ -f "$SKILLS_DIR/$1/SKILL.md" ] || return 1
  got="$(declared_name "$SKILLS_DIR/$1/SKILL.md")"
  [ -z "$got" ] && return 1                 # no frontmatter name — assume ours, back it up
  [ "$got" = "$2" ] && return 1             # same skill, ours to update
  return 0                                  # different skill declared -> foreign
}

link_alias() { # link_alias <alias> <target-skill>
  if [ -e "$SKILLS_DIR/$1" ] && [ ! -L "$SKILLS_DIR/$1/SKILL.md" ]; then
    echo "  note: $1 exists and is not an alias — left alone"
    return 0
  fi
  mkdir -p "$SKILLS_DIR/$1"
  ln -sf "../$2/SKILL.md" "$SKILLS_DIR/$1/SKILL.md"
}

mkdir -p "$SKILLS_DIR"
echo "installing into $SKILLS_DIR"

# ---- the skill itself -----------------------------------------------------------
if is_foreign save_and_ship "save_and_ship"; then
  echo "  refused: $SKILLS_DIR/save_and_ship holds a different skill — nothing written"
  exit 1
fi
# Unchanged? Touch nothing — repeated installs must not litter .bak- directories.
if [ -f "$SKILLS_DIR/save_and_ship/SKILL.md" ] && [ -f "$SRC_DIR/SKILL.md" ] \
   && cmp -s "$SRC_DIR/SKILL.md" "$SKILLS_DIR/save_and_ship/SKILL.md"; then
  link_alias sas save_and_ship
  echo "  save_and_ship already current (+ /sas)"
else
  backup_if_present save_and_ship
  fetch "SKILL.md" "$SKILLS_DIR/save_and_ship/SKILL.md"
  fetch "scripts/harvest.py" "$SKILLS_DIR/save_and_ship/scripts/harvest.py"
  chmod +x "$SKILLS_DIR/save_and_ship/scripts/harvest.py" 2>/dev/null || true
  link_alias sas save_and_ship
  echo "  save_and_ship (+ /sas)"
fi

# ---- the skills its gates call -------------------------------------------------
if [ "$ONLY_CORE" = "1" ]; then
  echo "  SAS_CORE_ONLY=1 — skipped shipit / awesome-readme / ripple"
  echo "  (Phase 5's ship, README and ripple gates will report 'not installed here')"
else
  install_dep() { # install_dep <name> <alias> <marker> <file...>
    name="$1"; alias="$2"; marker="$3"; shift 3
    if is_foreign "$name" "$marker"; then
      echo "  skipped $name — a different skill already owns that name"
      return 0
    fi
    # Already identical? Leave it completely alone (keeps a newer canonical install intact).
    if [ -f "$SKILLS_DIR/$name/SKILL.md" ] && [ -f "$SRC_DIR/bundled-skills/$name/SKILL.md" ] \
       && cmp -s "$SRC_DIR/bundled-skills/$name/SKILL.md" "$SKILLS_DIR/$name/SKILL.md"; then
      echo "  $name already current"
      link_alias "$alias" "$name"
      return 0
    fi
    backup_if_present "$name"
    for rel in "$@"; do fetch "bundled-skills/$name/$rel" "$SKILLS_DIR/$name/$rel"; done
    find "$SKILLS_DIR/$name" -name '*.py' -exec chmod +x {} \; 2>/dev/null || true
    link_alias "$alias" "$name"
    echo "  $name (+ /$alias)"
  }

  install_dep shipit         sota "shipit"         "SKILL.md" "references/github-pages-playbook.md"
  install_dep awesome-readme awr  "awesome-readme" "SKILL.md"
  install_dep ripple         rpl  "ripple"         "SKILL.md" "references/project-file.md" "scripts/ripple_graph.py"
fi

# ---- report -------------------------------------------------------------------
echo
echo "installed skills:"
for s in save_and_ship sas shipit sota awesome-readme awr ripple rpl; do
  if [ -f "$SKILLS_DIR/$s/SKILL.md" ]; then echo "  ✓ /$s"; else echo "  · /$s  (absent)"; fi
done
echo
echo "Start a NEW Claude Code session to pick them up, then run:  /sas <ProjectName>"
echo
echo "Note: the registry phases (Creations entry, three-surface sync, vault sync) only apply"
echo "on a machine that has ~/Creations. Elsewhere /sas records them as not applicable and"
echo "still does the snapshot + ship halves."
