# Orran — Documentation Synthesis Agent

Orran uses the **IDG** methodology. Use `orran` for new installations. The compatible nexus also accepts `idg`.

A standalone specialist agent that transforms context into structured, grounded, actionable documents.

Give it session logs, code diffs, decision notes, or any raw material — it produces documentation you'd actually want to read.

## Architecture

```
orran/
├── install.sh                  # Install into any project
├── SPEC.md                     # Full methodology specification
├── DESIGN-RATIONALE.md         # Research → design decision mapping
├── skills/                     # Loaded on-demand per phase (flat layout)
│   ├── composition.md          # Writing methodology + style standards
│   └── verification.md         # CHT verification gates + provenance
└── templates/                  # Document skeletons per type
    ├── session-chronicle.md    # Long coding session documentation
    ├── adr.md                  # Architecture Decision Record
    ├── runbook.md              # Operational procedure
    └── change-narrative.md     # Release notes / changelog
```

## Quick Start

### Install into a project

In a project managed by the Eidolons nexus, run:

```bash
eidolons add orran
eidolons sync
```

For a standalone install from [Rynaro/Orran](https://github.com/Rynaro/Orran), follow [INSTALL.md](INSTALL.md).
The default package lives at `.eidolons/orran/`. Pinned `idg` releases retain their original paths.

## Document Types

| Type | Use When |
|------|----------|
| **session-chronicle** | Documenting what happened during a coding session |
| **adr** | Recording an architecture or design decision |
| **runbook** | Capturing an operational procedure |
| **change-narrative** | Writing release notes or changelogs |

Custom document types are supported — Orran builds a skeleton from context when no template matches.

## Design Principles

**Minimal entry point**: `PERSONA.md` is the only file loaded at start. Skills and templates load on-demand per phase — do not pre-load them.

**Token-efficient**: Typical working set is ~2,200 tokens (entry point + one skill + one template). Leaves maximum context budget for source material.

**Synthesis, not research**: Orran writes from provided context. It does not retrieve, analyze code, or gather information. If it needs something, it asks.

**Bounded verification**: One CHT gate + one revision max. No unbounded reflection loops. Research shows these degrade prose quality.

**Structural markers**: Four markers (`[DECISION]`, `[ACTION]`, `[DISPUTED]`, `[GAP]`) transform passive documentation into actionable intelligence.

## IDG Cycle

```
I ──▶ D ──▶ G ──┬──▶ DELIVER
                └──▶ REVISE (one pass) ──▶ DELIVER
```

- **Intake**: Classify document type, validate context, build skeleton from template
- **Draft**: Compose section by section with grounding and structural markers
- **Gate**: CHT verification (Completeness, Helpfulness, Truthfulness)

## Research Foundation

See [DESIGN-RATIONALE.md](DESIGN-RATIONALE.md) for the full mapping of research findings to design decisions. Key influences:

- **DocAgent** (Meta/FAIR, arXiv 2504.08725): CHT verification framework, topological ordering evidence
- **CorrectBench** (2025): Evidence for bounding self-correction in open-ended tasks
- **Anthropic Context Engineering** (Sept 2025): Context budget discipline
- **APIVR-Δ v3.0**: Layered loading architecture, on-demand skills, token budget methodology

---

*Orran*

<!-- eiis-v3-package:start -->
## EIIS v3 package

This repository has the same self-contained package shape as every roster Eidolon:

- `PERSONA.md` — bounded identity, triggers, authority, refusals, and handoffs.
- `SPEC.md` — the authoritative methodology.
- `skills/<methodology>/SKILL.md` — unique skill discovery entrypoints.
- `manifest.json` — immutable package metadata and resource inventory.
- `install.sh` — package-only installer; the nexus owns vendor adapters.

See [INSTALL.md](INSTALL.md) for nexus and standalone installation.
<!-- eiis-v3-package:end -->
