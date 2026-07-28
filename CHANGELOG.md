# Changelog

## v1.2.0 — 2026-07-28

**A clone now works out of the box on a new machine.** Reported from a real second
machine: every Phase-5 gate came back *"those skills are not installed here"*, so the run
silently did less than the playbook promises.

- `install.sh` installs the whole family — `save_and_ship` (`/sas`), `shipit` (`/sota`),
  `awesome-readme` (`/awr`), `ripple` (`/rpl`) — with their references and scripts.
  `SAS_CORE_ONLY=1` restores the old core-only behaviour.
- Bundled dependency skills live in `skills/`, with `skills/BUNDLED.json` recording each
  file's sha256 and its canonical upstream so drift is detectable.
- Never clobbers: an identical install is reported `already current` and touched not at
  all; a directory holding a different skill of the same name is refused. Re-running is
  now genuinely idempotent — previously the core skill rewrote itself and left a
  `.bak-<ts>` directory behind on every single run.
- `SKILL.md` gains a **Portability** section: on a machine without `~/Creations` the
  registry and vault phases are *not applicable* (a correct outcome to record, not a
  failure), while snapshot and ship still apply in full — and a gate whose skill is
  missing must be reported as not run, never as passed.

Verified on a simulated fresh machine (empty skills dir): 8/8 skills+aliases installed,
every path `SKILL.md` references resolves, `harvest.py` and `ripple_graph.py` both
execute, and a second run creates zero backup directories.

## v1.1.0 — 2026-07-28

A **minor** bump, not a patch: the ripple law adds a mandatory gate to the workflow's
contract, so a run that satisfied v1.0.x can now be incomplete. (Tagged `v1.0.2` first
and corrected minutes later: identical `SKILL.md`, `scripts/`, and `README.md` — only
this file differs between the two tags. `v1.1.0` is the one to use.)

The published copy had drifted behind the live skill — found by running `/sas` on
itself, which is precisely the failure the shipped playbook now forbids:

- Phase 5 gains the **`.project` marker (ripple gate)** and the **ripple law**:
  when anything shipped-before changes, every affected reference is updated in the
  same pass and the republish wave of all affected published projects is staged
  behind one batched confirmation.
- New anti-pattern: finishing a run that changed something shipped-before without
  the ripple check — a missing check is an unfinished run.
- README: Phase 5 row, the laws section (two → **three**), the safety table and the
  provenance note updated to match the shipped behavior.

These sections were written into the live skill on 2026-07-06, three hours after
v1.0.1 released, and never republished — a 22-day drift.

## v1.0.1 — 2026-07-06

Two catches by its own gates, released:

- retrospect window: dropped a committed `scripts/__pycache__` from the repo;
  bytecode now gitignored.
- /awesome-readme battery: the ⚖️ heading's rendered id keeps the invisible
  U+FE0F variation selector — the two links to it now encode it explicitly
  (verified against GitHub's rendered ids).

## v1.0.0 — 2026-07-06

First publication — the skill shipped itself (this repo is a /sas run's output).

- The six-phase checkpoint→registry→publish playbook (SKILL.md), including the
  delta gate ("never ship for nothing"), nonce-proven transcript identity,
  cmp-verified SACRED transcripts, and CONTINUE.md briefings
- Hardened same day: the /awesome-readme README gate + the close-with-the-links
  law (every report ends with every repo created & updated — zero exceptions)
- scripts/harvest.py — deterministic transcript harvester (stdlib-only)
- Promptless dual-mode backup-first installer (+ /sas alias); CI on ubuntu+macos
