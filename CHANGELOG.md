# Changelog

All notable changes to Scribe are documented here.

Format: [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning: [Semantic Versioning](https://semver.org/).

---

## [1.12.0] — 2026-12-16 — Orran

The member ID changes from `idg` to `orran`. The IDG methodology and authority are unchanged. Existing handoffs remain readable.

## [1.11.0] — 2026-08-18 — Self-contained EIIS v3 package

### Changed

- Adopt the canonical EIIS v3 `PERSONA.md`, `SPEC.md`, and `skills/<methodology>/SKILL.md` package layout.
- Declare package resources through `manifest.json` and remove duplicated vendor-specific host wiring.
- Pin package conformance and release validation to EIIS v3.0.0.

## [1.10.0] — 2026-07-03 — ECL v2.0 adoption (vendoring + intake retirement)

### Added

- **ECL v2.0 vendoring.** `schemas/ecl-envelope.v2.json` — self-contained vendored copy
  of `eidolons-ecl@v2.0.0`'s `schemas/envelope.v2.json` (spec/ecl-2.0.md §6.5), following
  the same inlined-enum, self-contained convention as the existing
  `schemas/ecl-envelope.v1.json`. The v1 file is **retained**, not replaced — IDG's own
  tooling can still validate a v1.x sidecar received during the ECL §7.3 compatibility
  window (through 2027-05-13). Wired into `install.sh` (dry-run list, `cp`, sha var,
  `files_append`, canonical-inventory allow-set).
- **ISE consumption note** (ECL v2.0 §6.5). IDG emits nothing (`handoffs.emits = []`), so
  this is consumption-only: `skills/verify-incoming.md` gains a short "ISE Consumption"
  section — on `verify_pass`, an inbound envelope's `ise.assertion_grade` (`unverified` /
  `self-attested` / `validated` / `human-reviewed`) is surfaced into working memory.
  `skills/composition.md`'s intake flow carries it into the chronicle's provenance block.
  All four templates (`session-chronicle`, `adr`, `runbook`, `change-narrative`) gain an
  additive Provenance line noting that cited ECL sources MAY append the grade (e.g.
  `(validated)`); `session-chronicle.md`'s Communication Lineage table gains an `ise_grade`
  column; `change-narrative.md`'s Guidance gains a bullet on citing validated-vs-self-attested
  upstream work specifically.

### Changed

- **Retired the divergent warn-only intake (headline).** `skills/composition.md`'s
  "Envelope-Aware Intake (ECL v1.0)" section — a second, warn-only, `ecl-envelope.v1.json`
  + `^1\.0` verification path that had drifted out of sync with the blocking
  `skills/verify-incoming.md` gate shipped in v1.7.0 — is retired. The section keeps its
  original four-step numbering (Detect / Validate / Recompute-and-compare-sha256 /
  Check-performative) so the Draft-phase reference shape is unchanged, but steps 2–4 now
  defer to `skills/verify-incoming.md` instead of re-implementing schema validation, sha256
  recomputation, and performative checks inline. The old "Worked examples" subsection
  (including the `verify_fail` → `[DISPUTED]`-but-deliver-anyway example, which described
  behaviour the blocking gate had already superseded) is removed — that failure path is now
  fully owned by `skills/verify-incoming.md`'s Failure Mode section. **One gate, not two.**
- **`SPEC.md` "ECL Composition" section** rewritten from `(v1.0)` to `(v2.0)`: the six-step
  inbound-verification list (which duplicated the same now-retired warn-only flow) is
  replaced by a short description that defers to `skills/verify-incoming.md`; the "Never
  refuses to chronicle" line is removed (no longer true — a failed gate REFUSES before
  Intake begins); a new "ISE consumption" subsection is added; the Gate — Truthfulness
  paragraph now cites `ise.assertion_grade` alongside the existing envelope fields.
- **Drift kill (mixed `envelope_version` examples, all → 2.0).** `SPEC.md` declared
  `comm.envelope_version: "1.0"` in prose while `agent.md`/`AGENTS.md` frontmatter already
  said `"2.0"` — reconciled to `2.0`. `skills/composition.md`'s stale `^1\.0(\.\d+)?$`
  compatibility regex is gone along with the retired section. `templates/session-chronicle.md`'s
  Communication Lineage note ("ECL v1.0 envelopes") → "ECL v2.0 envelopes". `CLAUDE.md`'s
  load-order pointer (item 5) now names `schemas/ecl-envelope.v2.json` (with a note that v1
  is retained) instead of the stale v1-only reference.
- **Canonical verify-incoming convergence (Kupo reference implementation).** `skills/verify-incoming.md`
  failure-code list gains `CONTEXT_OVER_BUDGET` and `MISSING_REQUIRED_SECTION` (ECL v2.0
  §5.3 canonical set; Kupo already listed both). "All six Eidolons ship this gate" → "All
  Eidolons in the roster ship this gate" (the "six" count was stale). IDG's own
  inbound-edge table (atlas/spectra/apivr/vigil) is unchanged.
- **Version stamp 1.9.0 → 1.10.0** in the 5 canonical homes: `install.sh`
  (`EIDOLON_VERSION`), `agent.md`/`AGENTS.md` frontmatter, `SPEC.md` header,
  `hosts/claude-code.md` example, and the fixture manifest top-level version.

### Tests

- `tests/verify-incoming.bats`: no changes needed — assertions were already
  version-agnostic.
- New `tests/ecl-v2-adoption.bats`: v2 schema shape (`ise` `$defs`, `envelope_version`
  pattern strict to `2.0`), v1 schema retention, install.sh wiring, drift-kill greps (no
  stray "ECL v1.0" prose or `ecl-envelope.v1.json`/`^1\.0` intake references left in
  `skills/composition.md`), verify-incoming convergence (new failure codes, "roster"
  phrasing), ISE consumption presence across `skills/verify-incoming.md`,
  `skills/composition.md`, and all four templates, and version-stamp agreement across the
  5 canonical homes. Full suite run clean against the pre-sweep baseline first (`git
  stash`), then green after the sweep.

---

## [1.9.0] — 2026-06-25

### Added

- **ESL lifecycle-hop adoption (`skills/esl-hop.md`):** new on-demand skill giving
  the Scribe ownership of the **archived** hop of the Eidolons Spec Lifecycle (ESL).
  In an ESL-enabled project (`mcp__tonberry__*` available) when the cortex routes a
  **verified**, drift-checked change to IDG, the Scribe:
  1. calls `mcp__tonberry__archive --change_id <id>` (tonberry v0.4.0 **moves**
     `.spectra/changes/<id>/` → `.spectra/changes/archive/<date>-<id>/`, sets
     `status=archived` + `archive_path`);
  2. chronicles the lifecycle outcome with provenance (its scribe role);
  3. routes the promotion-intent ECL envelope (composed by `archive`) to
     `mcp__crystalium__ingest` for durable spec-of-record promotion.
  References the nexus cortex `methodology/cortex/esl-protocol.md`. **Graceful skip:**
  tonberry absent → document normally; CRYSTALIUM absent → intent stays on disk;
  never hard-fails. ESL is opt-in; IDG stays EIIS-standalone-conformant.
  - Wired through `install.sh` (`wire_skill` loop, dry-run list, manifest
    `skills[]` + `files_written[]`, source-of-truth + claude-code vendor copy).
  - Added the Skill Loading row in `agent.md` and `SPEC.md`.
  - Recorded the skill (source + claude-code vendor) in
    `evals/fixtures/install.manifest.json`.

### Changed

- **Version stamp 1.8.1 → 1.9.0** across `install.sh` (`EIDOLON_VERSION`),
  `agent.md`/`AGENTS.md` frontmatter, `SPEC.md` header, `hosts/claude-code.md`
  example, and the fixture manifest top-level `version`.

---

## [1.8.1] — 2026-06-10

### Fixed

- **Explicit tool allowlist for claude-code subagent:** `install.sh` now writes
  `tools: Read, Edit, Write, Grep, Glob` into the `.claude/agents/idg.md`
  frontmatter. Without this line the nexus MCP-wiring step synthesises only
  `mcp__crystalium__*`, starving IDG of file I/O it requires to read handed-off
  artefacts and write the documents it emits. No `Bash` added — IDG has no Bash
  by design (parent commits/pushes). No `mcp__crystalium__*` added — nexus
  wiring appends MCP globs itself.

---

## [1.8.0] — 2026-06-10

### Changed

- **Version-stamp hygiene + canonical skill frontmatter:** bring all in-tree stamps to
  1.8.0; add canonical EIIS-compliant frontmatter to all four skills (previously surfaced
  with empty descriptions in hosts). Covers `install.sh`, `agent.md`/`AGENTS.md`
  frontmatter, `SPEC.md` header, `README.md`, `DESIGN-RATIONALE.md`, template provenance
  blocks, `skills/` footers, `hosts/claude-code.md` example, and
  `evals/fixtures/install.manifest.json`. ECL items left verbatim (ecosystem-coordinated).
  - `skills/composition.md`, `skills/verification.md`, `skills/section-parallel.md`,
    `skills/verify-incoming.md`: add `name`, `description`, and `metadata:` frontmatter
    per campaign spec D2. Descriptions now populate copilot/cursor wiring via
    `extract_fm_field` in `install.sh` (previously empty for all IDG skills).
  - `skills/composition.md`: GAP-template version-specific phrase changed to
    version-agnostic reference.
  - `skills/verify-incoming.md`: trace event `"to":"idg@1.1"` → `"to":"idg@<version>"`
    placeholder (×2).
  - `templates/`: `Scribe version: 1.0.0` provenance placeholder → `<version>` in all
    four templates (session-chronicle, adr, runbook, change-narrative).
  - `evals/fixtures/install.manifest.json`: version 1.4.0 → 1.8.0; add
    `section-parallel` and `verify-incoming` entries to `skills[]` (EIIS I5).
  - Doc/template footers: version string stripped per D1.

---

## [1.7.0] — 2026-06-04

### Added

- **Blocking symmetric verify-incoming gate (ECL §6.2.2):** replaces the previous
  warn-only opt-in posture with a mandatory blocking receiver gate. IDG now REFUSES to
  process any inbound ECL artefact whose integrity has not been confirmed by a prior
  `verify_pass` trace event written by the orchestrator (`eidolons verify-envelope
  --block`). The gate is symmetric — all six Eidolons ship identical semantics; only
  the inbound-edge table varies per Eidolon.
  - `skills/verify-incoming.md` (new flat skill, IDG plain-markdown convention):
    orchestrator pre-verify model, Read-only trace check, CRYSTALIUM recall/ingest
    integration, inbound-edge table (atlas/spectra/apivr/vigil), REFUSE failure mode
    with six failure codes, and trace-event JSON schema.
  - `install.sh`: `verify-incoming` skill registered at all enumeration sites — dry-run
    echo, `wire_skill` loop, source sha, vendor sha, `files_written[]` source + vendor
    entries, `skills[]` builders in both host branches.
  - `tests/verify-incoming.bats` + `tests/helpers.bash`: new bats suite (14 tests,
    0 failures) covering skill posture assertions, install exit 0, manifest recording,
    and vendor copy.

---

## [1.6.0] — 2026-06-03

### Added

- **G5 — Gated Parallel Section Synthesis (methodology):** operationalize the cortex
  matrix's G5 form for IDG into a runnable, TRANCE-gated, never-default mode. The
  topological section-ordering rule was previously sequential-only and the matrix named
  the form without operationalizing the parallelism; this closes that gap.
  - `skills/section-parallel.md` (new flat skill, ~800 tokens, IDG plain-markdown
    convention): five-step mode — dependency-layering → ≤5 clean-context per-section
    subagents per layer → per-section CHT mini-gate (one revision max) → topological-order
    parent assembly by **selection, not averaging** (conflicts → `[DISPUTED]`) → one
    document-level coherence pass + provenance merge. Gate: ≥6 independent sections at
    TRANCE tier; small docs are an explicit no-op. Read-only fan-out — no worktree, since
    IDG never writes.
  - `SPEC.md`: new "G5 — Gated Parallel Section Synthesis" section; CHT extended to **two
    granularities** (per-section mini-gate + parent coherence pass); structured-note
    provenance-merge clause; skill-loading table row for `skills/section-parallel.md`.
  - `DESIGN-RATIONALE.md`: decision 10 maps R1-02/R1-03/R4-08/R3-02/R3-06/R4-10/DocAgent
    to the gated-parallel design and records the rejected **make-G5-default** alternative
    (~15× cost; cortex mandates standard-default).
  - `evals/canary-missions.md`: `parallel-section-synthesis` DSL mission — a six-section
    chronicle asserting layering, bounded fan-out, per-section gate, selection-not-
    averaging assembly, coherence pass, and merged provenance.
  - `agent.md`: one Skill-Loading row routing large TRANCE-tier docs to the new skill
    (agent.md stays well under the 1000-token P0 budget).
- `install.sh`: `section-parallel` skill registered at every enumeration site (dry-run
  echo, `wire_skill` loop, source + vendor sha, `files_written[]` source + vendor
  entries, `skills[]` builders in both host branches); `EIDOLON_VERSION` `1.5.0` → `1.6.0`.

### Notes

- ECL_VERSION (2.0) and EIIS_VERSION (1.4) are unchanged — methodology addition only,
  no protocol or install-layout change.
- The parallel mode is **TRANCE-gated and never the default**; standard tier composes
  sequentially.
- Nexus-level caps remain: no executable runtime / edit-run-test loop, no Bash by design,
  no doc-quality benchmark, and mechanical fan-out enforcement lives in the cortex/host.
  The score delta is an unbenchmarked, methodology-layer estimate.

---

## [1.5.0] — 2026-06-02

### Added

- **Memory protocol (CRYSTALIUM):** embed the recall → ingest → session_end pipeline
  into the IDG methodology per the nexus campaign (`2026-06-01-crystalium-per-eidolon`).
  - `agent.md`: Memory pre-flight stanza — `mcp__crystalium__recall` at Phase I intake
    (k=5, layers=semantic+episodic+procedural); graceful-skip contract; cross-refs to
    `skills/composition.md` and `SPEC.md §9`.
  - `skills/composition.md`: Memory Recall section at Phase I entry — recall call with
    IDG-specific note on semantic layer priority for terminology conventions.
  - `skills/verification.md`: Memory Ingest section at Phase G post-DELIVER — ingest
    via ECL envelope when present, episodic commit fallback when absent; session_end;
    graceful-skip contract. `author_agent: "idg"` on every direct commit.
  - `SPEC.md §9`: "Memory Protocol (CRYSTALIUM)" section — concise hook table + pointer
    to cortex deep table; IDG semantic-layer rationale; graceful-skip guarantee.
  - `evals/canary-missions.md`: `memory-round-trip` DSL mission — verifies recall at
    intake, ingest/session_end at delivery, graceful-skip when CRYSTALIUM absent.
- `install.sh`: `EIDOLON_VERSION` bumped `1.4.2` → `1.5.0`.

### Notes

- ECL_VERSION (2.0) and EIIS_VERSION (1.4) are unchanged — this is a methodology
  addition, not a protocol or install-layout change.
- `mcp__crystalium__*` calls are MCP tool invocations, not shell/Bash commands —
  IDG's no-Bash constraint is unaffected.

---

## [1.4.2] — 2026-05-27

### Changed
- Patch: migrate evals/canary-missions.md to nexus v1.13.0 DSL format (smoke-default mission). Legacy free-form catalog preserved.

---

## [1.4.1] — 2026-05-26

### Fixed
- `SPEC.md`: corrected three stale prose references from the v1.3 subdir layout
  (`skills/<skill>/SKILL.md`) to the v1.3-flattened flat layout (`skills/<skill>.md`).
  Affected lines: skill-loading table (×2) and ECL Gate — Truthfulness prose reference.

---

## [1.4.0] — 2026-05-26

### Changed
- Declares EIIS v1.4 conformance (`EIIS_VERSION = 1.4`).
- BREAKING (install-target): `DESIGN-RATIONALE.md` is no longer copied to
  `<target>/`. The source-repo file at the IDG root is unchanged (EIIS §1.1
  source-repo MUSTs retain it).
- `.claude/agents/idg.md` HEREDOC rewritten per EIIS v1.4 §4.2.6: references
  both `./.eidolons/idg/agent.md` (always-loaded P0 rules) and
  `./.eidolons/idg/SPEC.md` (deep on-demand spec); adds `model: haiku`
  frontmatter. Legacy `IDG.md` reference removed.
- `agent.md` role in `files_written[]` changed from `entry-point` to
  `agent-profile` (EIIS v1.4 §1.8.6 new role value).
- `LEGACY_SPEC_FILES` extended with `DESIGN-RATIONALE.md` so upgrade-from-v1.3.1
  sweeps the stale install-target copy.
- Vendored `schemas/install.manifest.v1.json` synced to EIIS v1.4 (adds
  `agent-profile` and `ecl-version` to the `role` enum; adds optional
  `canonical_inventory_strict` field; retains IDG-local `comm` property).
- Fixture `evals/fixtures/install.manifest.json` updated to v1.4 format
  (role `agent-profile`, `ECL_VERSION` entry, v1.4.0 version).

### Added
- `<target>/ECL_VERSION` is now written by `install.sh` with `role:
  "ecl-version"` (EIIS v1.4 §3.7.1; closes canonical-inventory G3).
- Manifest-driven `canonical_inventory_sweep` helper at install-end (EIIS v1.4
  §6.X). Removes any file under `<target>/` not in the current run's
  `files_written[]` allow-set; runs after all writes, before manifest
  finalisation. Belt-and-braces alongside the existing `cleanup_legacy_v1_2`
  early sweep.
- `canonical_inventory_strict: true` emitted in `install.manifest.json` (EIIS
  v1.4 §3.7).
- Fixture `.claude/agents/idg.md` added at `evals/fixtures/.claude/agents/`
  for conformance checker I4 validation.

### Compliance
- `EIIS_VERSION` bumped to `1.4`.

---

## [1.3.1] — 2026-05-26

### Fixed
- `install.sh` now sweeps legacy v1.2-era artefacts on upgrade: removes stale
  `<TARGET>/IDG.md`, `<TARGET>/SCRIBE.md` (defensive), and any
  `<TARGET>/skills/{composition,verification}/` subdir trees.
  Fresh installs are unaffected (guards short-circuit when files are absent).

---

## [1.3.0] — 2026-05-25 — EIIS v1.3 layout normalization (SPEC.md + flat skills)

### Changed
- BREAKING: source file `SCRIBE.md` renamed to `SPEC.md`; install destination
  renamed `IDG.md` → `SPEC.md` (EIIS v1.3 §1.8). The rename-on-copy fallback
  block (`install.sh:132-137`) is retired.
- BREAKING: skills layout flattened from `skills/<skill>/SKILL.md` (subdir) to
  `skills/<skill>.md` (flat). Vendor copies at `.claude/skills/idg-<skill>/SKILL.md`
  are unchanged. Per EIIS v1.3 §4.2.4.3.
- `EIDOLON_VERSION` bumped from `1.2.2` to `1.3.0`.

### Fixed
- `agent.md` frontmatter `methodology: SCRIBE` corrected to `methodology: IDG`
  (OQ-2 stale SCRIBE residue, GAP-3 from install-normalization scout report).
- `agent.md` line 60 `SCRIBE.md` reference now points to `SPEC.md`.
- `AGENTS.md`, `CLAUDE.md`, `hosts/*.md`, `INSTALL.md`, `.github/copilot-instructions.md`,
  `DESIGN-RATIONALE.md`, and `evals/canary-missions.md` updated to remove remaining
  SCRIBE residue (filename references and stale methodology labels).
- Manifest `files_written[]` now records correct paths for skills
  (`skills/composition.md`, `skills/verification.md`) and includes vendor-copy
  entries for `.claude/skills/idg-*/SKILL.md` when `claude-code` is wired.

### Added
- Manifest `spec_file` field (EIIS v1.3 §1.8): `.eidolons/idg/SPEC.md`.
- Manifest `skills[]` array (EIIS v1.3 §4.2.4): dual-write records for
  `composition` and `verification` skills with `source_path`, `source_sha256`,
  `vendor_path`, and `vendor_sha256`.
- Vendored `schemas/install.manifest.v1.json` updated to include `spec_file`
  and `skills` fields (additive; backward-compatible with v1.2 manifests).

### Compliance
- `EIIS_VERSION` bumped to `1.3`.

---

## [1.2.2] — 2026-05-13 — declare ECL v2.0 conformance

### Changed
- Declaration-only patch bump. No behaviour change, no schema change, no
  envelope-shape change.
- IDG emits envelopes byte-compatible with ECL v2.0 (backward-compatible
  per ECL §7.3, compatibility window through 2027-05-13).
- Files modified:
  - `ECL_VERSION`: `1.2` → `2.0`
  - `agent.md` frontmatter `comm.envelope_version`: `"1.2"` → `"2.0"`
  - `AGENTS.md` frontmatter `comm.envelope_version`: `"1.2"` → `"2.0"`
  - `install.sh` `EIDOLON_VERSION`: `1.2.1` → `1.2.2`

### Notes
- Spec reference: `Rynaro/eidolons-ecl@v2.0.0` (`spec/ecl-2.0.md`,
  introducing ISE trust hierarchy).
- Companion patches: ATLAS v1.5.2 ✓ merged, SPECTRA v4.3.2 ✓ released,
  APIVR-Δ v3.1.2 ✓ released; FORGE, VIGIL follow.

---

## [1.2.1] — 2026-05-12 — Declare ECL v1.2 conformance

### Changed
- `ECL_VERSION` file: `1.0` → `1.2`. Targets the latest ECL spec
  (`Rynaro/eidolons-ecl@v1.2.0`); IDG's inbound verifier remains
  byte-compatible (v1.2 is backward-compatible with v1.0 per ECL §1.1.1).
- `agent.md` + `AGENTS.md` frontmatter: `comm.envelope_version`
  `"1.0"` → `"1.2"`.
- `install.sh`: `EIDOLON_VERSION` `1.2.0` → `1.2.1` (PATCH bump —
  declaration-only change; no behaviour change).

### Notes
- No envelope-format changes. IDG continues to accept v1.0/v1.1/v1.2
  envelopes from upstream Eidolons (APIVR-Δ completion-report,
  VIGIL root-cause-report). Warn-only verify semantics preserved —
  verification misses surface as `[DISPUTED]` markers in the chronicle.
- IDG remains terminal in the canonical hand-off graph; no emit
  envelopes shipped.

## [1.2.0] — 2026-05-11 — ECL v1.0 inbound conformance

### Added
- `ECL_VERSION` file at root containing `1.0` (declares this Eidolon targets ECL v1.0 for verification of inbound envelopes).
- Vendored `schemas/ecl-envelope.v1.json` (with the ten-value `performative` enum inlined at both `$ref` call sites) plus `schemas/ecl-base-profile.v1.json` and the inbound profile schemas `schemas/apivr-completion-report-profile.v1.json` and `schemas/root-cause-report-profile.v1.json` from `eidolons-ecl@v1.0.0`.
- `comm` block in `install.manifest.json` declaring `envelope_version: "1.0"`, `emits: []`, `verifies: [apivr-completion-report, root-cause-report]`.
- Intake skill (`skills/composition/SKILL.md`) recognises `*.envelope.json` sidecars next to source payloads; validates schema + sha256 + performative; **warns on mismatch (never refuses)** — a verification failure surfaces as a `[DISPUTED]` marker in the chronicle.
- `templates/session-chronicle.md` carries an optional **Communication Lineage** section surfacing `message_id` / `thread_id` / `verify_pass`/`verify_fail` for envelope-attested sources.
- ADR / runbook / change-narrative templates accept `ecl://thread/<thread_id>/message/<message_id>` as a source citation form in their Provenance sections.

### Changed
- Bumped `EIDOLON_VERSION` in `install.sh` from `1.1.5` to `1.2.0`.
- `agent.md` / `AGENTS.md` frontmatter adds `comm.envelope_version: "1.0"`.
- `schemas/install.manifest.v1.json` hand-extended with an OPTIONAL `comm` property (`envelope_version` + `emits` + `verifies` arrays).
- `SCRIBE.md` records the ECL inbound-verification contract; `DESIGN-RATIONALE.md` carries the warn-only rationale entry.

### Notes
- Adoption is **opt-in and warn-only** at ECL v1.0. IDG never refuses to chronicle on a verification miss; failures become `[DISPUTED]` markers.
- IDG is terminal in the canonical hand-off graph and does not emit envelopes in v1.0. An optional `ACKNOWLEDGE` emission path is left unspecified; flag for ECL v1.1 contract enumeration if exercised.
- No `tests/` directory exists in this repo — gate runs use `jq`, `shellcheck`, project-local idempotency, and EIIS conformance per project conventions.

## [1.1.5] - 2026-04-26 — Re-vendor EIIS v1.1 schema (codex enum)

### Fixed
- `schemas/install.manifest.v1.json` re-vendored from EIIS v1.1 — the previously bundled copy lacked `codex` in the `hosts_wired` enum, causing the EIIS conformance checker's M14 (JSON Schema validation) to fail when a validator (`ajv` / `python -m jsonschema`) was on PATH. Pure schema fix; no install.sh behaviour change.

<!-- shipped alongside v1.1.5 — block was left as [Unreleased] in the original commit -->

### Added
- `.github/workflows/release.yml` — caller workflow that invokes the eidolons-nexus `eidolon-release-template.yml` (PR #24, 2026-04-29). Tagging a SemVer release now produces a GitHub Release with `release-manifest.json` (commit, tree, archive_sha256, manifest_sha256, provenance.github_attestation) and `SHA256SUMS`, ready for nexus-side `Roster Intake` to populate `versions.releases.<v>` in `roster/index.yaml`.

## [1.1.4] — 2026-04-24

### Added — EIIS v1.1 + OpenAI Codex host

- `EIIS_VERSION` file at root containing `1.1` (resolves drift D-6 from
  the v1.0 conformance baseline; declares this Eidolon targets EIIS v1.1).
- `install.sh` now accepts `codex` in `--hosts` and includes `codex` in
  the `--hosts all` expansion (`claude-code,copilot,cursor,opencode,codex`).
- Per EIIS v1.1 §4.5, when `codex` is wired the installer:
  - Writes a marker-bounded `<!-- eidolon:idg start --> … end -->` block
    into root `AGENTS.md` (co-owned by `copilot` and `codex` per §4.1.0,
    written regardless of `--shared-dispatch`).
  - Emits `.codex/agents/idg.md` with valid YAML frontmatter (`name: idg`,
    a non-empty `description`) and a body that mirrors the existing
    `.claude/agents/idg.md` prompt and points at
    `./.eidolons/idg/agent.md` and `./.eidolons/idg/IDG.md`.
- `detect_hosts` now recognises `.codex/` and a bare root `AGENTS.md`
  (without `.github/`) as Codex signals.
- `--hosts` value validation: unknown values now exit `2` with a
  diagnostic on stderr (EIIS §2.7).
- `install.manifest.json` lists `.codex/agents/idg.md` and `AGENTS.md`
  under `files_written` when Codex is wired (EIIS §4.5.5).
- `evals/fixtures/install.manifest.json` — sample manifest fixture used
  by the EIIS conformance checker (`Rynaro/eidolons-eiis`).

### Changed

- Bumped `EIDOLON_VERSION` in `install.sh` from `1.1.0` to `1.1.4`.
- Help text and dry-run preview list the Codex artefacts.

### Notes

- No bats test directory exists in this repo; verification is by
  end-to-end smoke (`bash install.sh --hosts codex --non-interactive
  --force`) plus the EIIS conformance checker. Both run clean: shellcheck
  reports zero errors, the conformance check exits `0` against EIIS v1.1,
  a second invocation produces byte-identical `AGENTS.md` and
  `.codex/agents/idg.md`.

---

### Added — EIIS-1.0 conformance

- `agent.md` — compact always-loaded entry point (≤ 1,000 tokens)
- `AGENTS.md` — open-standard auto-discovery file with EIIS §5 frontmatter
- `CLAUDE.md` — Claude Code load-order pointer
- `.github/copilot-instructions.md` — Copilot primary entry
- `INSTALL.md` — human cross-host install guide
- `hosts/claude-code.md`, `hosts/copilot.md`, `hosts/cursor.md`, `hosts/opencode.md` — per-host wiring docs
- `evals/canary-missions.md` — smoke mission for install verification
- `schemas/install.manifest.v1.json` — JSON Schema for install manifest (EIIS §4)
- `install.sh` patched with full §3 interface: `--target`, `--hosts`, `--force`, `--dry-run`, `--non-interactive`, `--manifest-only`, `--version`, `-h/--help`; host auto-detection; manifest emission; token budget measurement; smoke test banner

---

## [1.1.0] — 2025-04-20

### Changed

- Restructured skills into `skills/<name>/SKILL.md` layout
- Added `install.sh` for direct project installation

---

## [1.0.0] — 2025-04-20

### Added

- Initial release: Scribe documentation synthesis agent
- `SCRIBE.md` — full IDG methodology
- `DESIGN-RATIONALE.md` — research → design decision mapping
- `skills/composition/SKILL.md` — writing methodology and style standards
- `skills/verification/SKILL.md` — CHT verification gates and provenance
- `templates/` — session-chronicle, adr, runbook, change-narrative
