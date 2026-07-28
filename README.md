<div align="center">

<img src="assets/banner.svg" alt="SAVE AND SHIP — your session's work, immortal" width="100%"/>

[![CI](https://github.com/fire17/save-and-ship/actions/workflows/ci.yml/badge.svg)](https://github.com/fire17/save-and-ship/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/fire17/save-and-ship?color=3fc9a5&label=release)](https://github.com/fire17/save-and-ship/releases)
[![Transcripts](https://img.shields.io/badge/transcripts-verbatim%20%2B%20cmp--verified-3fc9a5)](#-safety-design)
[![Ships](https://img.shields.io/badge/ships-delta--gated%2C%20never%20for%20nothing-8fd0ff)](#-the-six-phases)
[![Ends with](https://img.shields.io/badge/every%20report%20ends%20with-the%20repo%20links-e8b84a)](#%EF%B8%8F-the-laws-it-ends-on)
[![License](https://img.shields.io/github/license/fire17/save-and-ship?color=blue)](LICENSE)
[![Stars](https://img.shields.io/github/stars/fire17/save-and-ship?style=social)](https://github.com/fire17/save-and-ship/stargazers)

### *Context dies. Work shouldn't.*

**[⚡ Install](#-install-30-seconds)** · **[🔁 The six phases](#-the-six-phases)** · **[⚖️ The laws it ends on](#%EF%B8%8F-the-laws-it-ends-on)** · **[🧪 Provenance](#-provenance--the-skill-that-ships-itself)**

</div>

---

## 🤯 The part that should stop you

Every long AI-agent session ends the same way: the context window fills, the session dies, and everything it built — the files, the skills, the *reasons* — survives only if someone remembered to save it. Usually nobody did.

**`/sas` is one move that makes a session immortal**: it identifies its own transcript **cryptographically, by nonce** (never "newest file" — parallel sessions cross-map, a real observed bug), copies it **verbatim and `cmp`-verified** with everything the session produced, writes a briefing a zero-context future agent can resume from, registers the project, and — only when something actually changed — chains into a full state-of-the-art release pipeline. Run it twice, nothing double-ships: **the delta gate never publishes for nothing.**

> [!IMPORTANT]
> **The one-line pitch:** checkpoint + registry + publish, idempotent, honest, and it *legally cannot end* without printing where your work lives.

```mermaid
flowchart LR
    S["🧠 live session"] -->|nonce-proven identity| T["📼 verbatim transcript<br/><i>cmp-verified, SACRED</i>"]
    S -->|harvest + judgment| F["📦 files & skills produced"]
    T --> SNAP["🗃 snapshot<br/><i>+ CONTINUE.md briefing</i>"]
    F --> SNAP
    SNAP -->|three surfaces, atomically| R["🗂 registry entry"]
    SNAP -->|delta gate:<br/>only if something changed| SHIP["🚢 /shipit<br/><i>repo · release · install gate · CI</i>"]
    SHIP --> L["🔗 the report ENDS with<br/>every repo created & updated"]
    style S fill:#0c2230,stroke:#3fc9a5,color:#9fe0cc
    style SNAP fill:#0c2230,stroke:#8fd0ff,color:#c6e6db
    style L fill:#102a1e,stroke:#e8b84a,color:#f5d67b
```

---

## ⚡ Install (30 seconds)

```sh
curl -fsSL https://raw.githubusercontent.com/fire17/save-and-ship/main/install.sh | sh
```

That installs **four skills and four aliases**, because `/sas`'s own gates call three of
them — install only the first and every gate downgrades to *"not installed here"*:

| skill | alias | what it does for a `/sas` run |
|---|---|---|
| `save_and_ship` | `/sas` | the snapshot + delta-gated ship itself |
| `shipit` | `/sota` | Phase 5's release gates (repo, install-from-channel, CI) |
| `awesome-readme` | `/awr` | the README battery run before any public push |
| `ripple` | `/rpl` | the `.project` marker and the republish-wave check |

Already have a newer copy of one of them? It is left untouched (`already current`), and a
directory holding a *different* skill of the same name is never overwritten. Re-running is
idempotent — it writes nothing and creates no backups when everything matches.
Want just the core skill: `SAS_CORE_ONLY=1 sh install.sh`.

Start a **new** Claude Code session afterwards so the skills are picked up.

> The registry phases (Creations entry, three-surface sync, vault sync) only apply on a
> machine that has `~/Creations`. Elsewhere `/sas` records them as not applicable and still
> does the snapshot and ship halves — see *Portability* in `SKILL.md`.


Then in Claude Code: **`/sas`** (or `/save_and_ship`) — or just say *"save this session"* or *"snapshot and ship our work."* Re-runs sync deltas and propose an update-publish; they never re-ship an unchanged project.

---

## 🔁 The six phases

| Phase | What happens | The rule that guards it |
|---|---|---|
| **0 — Mode & name** | UPDATE vs FRESH detected from the manifest | a wrong name haunts the registry forever |
| **1 — Locate the transcript** | a nonce is echoed and grepped back | **session-exact, never newest-file** — parallel sessions cross-map |
| **2 — Harvest** | every file Written/Edited + skills created, plus judgment for what tooling can't see | copy, **never move**; secrets never copied |
| **3 — Snapshot** | `conversation/` + `files/` + `skills/` + `CONTINUE.md` + a sha256 manifest | transcripts are **SACRED verbatim**, `cmp`-verified, point-in-time |
| **4 — Register** | project entry in the machine's creations registry (three surfaces, atomically) | quiescence-checked, validator-bracketed; *self-gates on the registry existing* |
| **5 — Ship** | **delta gate**, then chain into [`/shipit`](https://github.com/fire17/shipit) + the [`/awesome-readme`](https://github.com/fire17/awesome-readme) gate, then the **ripple check** | never ships for nothing; asks before new outward surfaces; published work never left stale |

<details>
<summary><b>🗃 What a snapshot looks like on disk</b></summary>

```
~/Creations/<ProjectName>/
├── CONTINUE.md                    # the fresh-space briefing — the point of it all
├── conversation/<sid>.jsonl       # verbatim transcript copy (+ cship provenance)
├── files/…                        # everything the session produced, structure preserved
├── skills/<name>/…                # skills born or reshaped in the session
└── .save_and_ship/manifest.json   # source→dest map, sha256s, sessions, last_shipped
```

`CONTINUE.md` is written for a fresh Claude with zero context: what this is, honest current state, exact original paths, how to resume (`claude --resume <sid>`), next steps. Without it a snapshot is a pile of files; with it, the directory IS the project.

</details>

---

## ⚖️ The laws it ends on

Three hard laws close every run — each hardened after a real failure:

1. **The README gate.** If the run touched a public repo, [`/awesome-readme`](https://github.com/fire17/awesome-readme)'s 13-element checklist + live verification battery run before true completion (banner serves, badges resolve, anchors matched against GitHub's *rendered* ids, every number observed). Skips must be recorded with a reason.
2. **The ripple law.** Anything shipped once carries a `.project` marker, so every later change to it — or to anything a published project references — must update every affected reference (vault copies, aliases, snapshots, registry entries) *in the same pass* and stage the republish wave of all affected published projects behind **one** batched confirmation. Nobody should ever have to ask "did you update the places that depend on this?"
3. **Close with the links — zero exceptions.** The report **ends** with a repo-link block: every repo **created** and every repo **updated** by the run, labeled, a table when multiple, *nothing after it*. This law exists because a run once ended without the link and the human had to ask "where is it?" — never again.

---

## 🛡 Safety design

| Concern | Behavior |
|---|---|
| Your live world | **copy, never move** — the checkpoint never disturbs what it preserves |
| Transcripts | verbatim, `cmp`-verified immediately, never edited/trimmed — SACRED |
| Wrong session (parallel work) | nonce-proven transcript identity; multiple hits = stop, never guess |
| Secrets (`.env`, keys, tokens) | never copied — original paths listed in CONTINUE.md instead |
| Shared registry surfaces | quiescence-checked (≥3 min), re-read fresh, validator-bracketed |
| Snapshot hand-edits | never clobbered on re-runs — conflicts saved as `<file>.new-<date>` |
| Work published before | `.project` marker + ripple check — dependents are found and staged, never silently left stale |
| Existing install | backed up to timestamped `.bak`; undo printed at the side-effect moment |
| Uninstall | `rm -rf ~/.claude/skills/{save_and_ship,sas}` (add `{shipit,sota,awesome-readme,awr,ripple,rpl}` to remove the family) |
| Bundled copies | `bundled-skills/` carries the dependency skills with sha256 provenance in `bundled-skills/BUNDLED.json`; canonical sources are linked there |

---

## 🧪 Provenance — the skill that ships itself

Born 2026-07-06 in a Claude Code workspace where multiple AI sessions build and publish in parallel. Written by **Claude Fable 5**, dogfooded the same day on the sessions that produced [fable-a-fable](https://github.com/fire17/fable-a-fable) and [fable-masterclass](https://github.com/fire17/fable-masterclass) — and **this very repo is its own output**: the skill you're reading was snapshotted, registered, and published by running `/sas` on itself, laws and gates included. Its playbook encodes only failures that actually happened: the newest-file transcript cross-map, the source==dest hash that fails by design on live transcripts, the run that ended without printing its repo link, and — caught by running `/sas` on itself again weeks later — a skill whose own published copy had drifted behind the live one, which is exactly what the ripple law now prevents.

Sibling tools: [`shipit`](https://github.com/fire17/shipit) (the release pipeline it chains into) · [`awesome-readme`](https://github.com/fire17/awesome-readme) (the README gate) · [`the Fable Masterclass`](https://github.com/fire17/fable-masterclass) (the 16 laws this workflow practices).

<div align="center">

**Found a failure mode this playbook misses? [Open an issue](https://github.com/fire17/save-and-ship/issues) — anti-patterns are how it grows.**

[![Star History Chart](https://api.star-history.com/svg?repos=fire17/save-and-ship&type=Date)](https://star-history.com/#fire17/save-and-ship&Date)

</div>

## 📄 License

MIT — see [LICENSE](LICENSE).

<div align="center">
<sub><i>The flame is mortal. The ledger is the fire.</i></sub>
</div>
