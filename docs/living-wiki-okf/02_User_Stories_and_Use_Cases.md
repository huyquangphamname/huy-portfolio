# Living Wiki OKF — User Stories, Actors & Use-Case Specification

**Document ID:** `OKF-UC-002`  
**Version:** `1.0`  
**Companion Diagrams:** See animated interaction SVGs in `diagrams/` (`living-wiki-okf-system` & `living-wiki-okf-eli5`).

---

## 1. System Actors

| Actor | Role & Primary Motivation |
| :--- | :--- |
| **A1 — Knowledge Engineer / DBRE** | Captures daily architectural insights, postmortems, and lab benchmarks with minimum friction; relies on `<30s` offline runbook lookup during production incidents. |
| **A2 — On-Call Responder / Teammate** | Needs zero-jargon navigation from an alert symptom to the exact validated command, plus a safe staging rehearsal path before touching production. |
| **A3 — Automated Governance Engine** | Runs `living_wiki_okf_linter.py` (read-only), local Whisper STT transcription, Git 3-2-1 backup, and CI checks without mutating human-authored files. |
| **A4 — Open-Source Community Contributor** | Forks the public OKF repository, adopts the `okf_type` schema in their own vault/MkDocs/Backstage workspace, and contributes exporters or lint rules. |

---

## 2. End-to-End Use Cases & User Stories

### UC-01: Multimodal Capture (Voice / Video → Structured OKF Draft)
- **User Story:** *As a busy DBRE finishing a chaos drill or incident call, I want to record a 3-minute voice memo or screen-capture video and have it automatically transcribed into a typed OKF Markdown draft, so that I eliminate manual typing friction without losing critical context.*
- **Automation vs. Mental Model Boundary:**
  - **Automated:** Local `faster-whisper` / `whisper.cpp` transcribes audio/video (`MP4/M4A/WAV`) → extracts timestamped text → applies an OKF YAML header (`okf_type`, `created`, `status: [draft]`) → suggests candidate `[[Evergreen Hub]]` wikilinks.
  - **Human Mental-Model Step (<60 seconds):** Engineer reviews the 2-sentence *Core Principle* and confirms 1–3 explicit bidirectional links to existing labs/hubs before committing.
- **Acceptance Criteria:**
  1. No audio leaves the local machine (privacy-safe for internal architecture notes).
  2. Output file contains valid YAML frontmatter with scalar `okf_type` and zero scalar `type:` keys.
  3. Draft is automatically indexed into Obsidian `.base` views without manual table editing.

### UC-02: Lightweight Governance — Business Glossary (Evergreen Hub Synthesis)
- **User Story:** *As a Knowledge Architect applying HYPER's Simplify Imperative, I want high-frequency unresolved concepts flagged by the linter to be promoted into canonical Evergreen Hubs, so that team terminology and mental models stay unified without heavy enterprise bureaucracy.*
- **Trigger:** Linter surfaces top unresolved wikilinks (e.g., `[[PostgreSQL]]` referenced 47×, `[[Quick Commerce]]` 9×, `[[Logistics]]` 8×, `[[Performance Tuning]]` 8×, `[[PostGIS]]` 7×).
- **Acceptance Criteria:**
  1. Each Evergreen Hub carries `okf_type: concept`, `categories: ["[[Evergreen]]"]`, `tags: [0🌲, ...]`, and embeds `![[Backlinks.base]]`.
  2. Promoting the Top-5 hubs reduces total dangling link occurrences by `≥25%` (`311 → 232`) while introducing `0` new dangling links.

### UC-03: Automated Read-Only Health Lint ("Knowledge-on-Knowledge" / HYPER BI-on-BI)
- **User Story:** *As a System Owner, I want a deterministic, read-only Python linter that runs on demand or in CI to audit empty stubs, orphan references, dangling concepts, and `.obsidian/types.json` collisions, so that wiki decay is caught proactively like database health telemetry.*
- **Trigger:** Scheduled cron, pre-commit / GitHub Actions CI, or manual CLI invocation (`python3 living_wiki_okf_linter.py`).
- **Acceptance Criteria:**
  1. Strictly **read-only** on vault `.md` and `.obsidian/types.json` files (zero side-effect guarantee).
  2. Dynamically reads `.obsidian/types.json` and flags any scalar `type:` collision when `type` is registered as `multitext`.
  3. Produces a machine-readable & human-readable health snapshot tracking longitudinal decay/improvement trends.

### UC-04: High-Speed Offline Incident Retrieval (`<30s` MTTR Support)
- **User Story:** *As an On-Call Responder handling a database outage at 2:00 AM (even when Confluence or corporate internet is degraded), I want to jump from a single Evergreen Hub to the exact verified Lab runbook and official documentation chapter in `≤2 clicks`, so that I cut diagnostic cognitive load and reduce MTTR.*
- **Flow:** Symptom (`WAL disk full` / `DROP TABLE`) → `[[PostgreSQL]]` Hub → `[[WAL la xuong song cua Crash Recovery PITR va Replication]]` → `[[Lab_03_Backup_PITR_Disaster_Recovery_pgBackRest]]` + `[[Article - PostgreSQL Official Docs Internals & High Availability Reference]]`.
- **Acceptance Criteria:**
  1. 100% accessible offline from local Git checkout.
  2. Zero orphan reference docs (`0` unlinked references).
  3. Every critical runbook links directly to executable CLI commands and verification assertions.

### UC-05: Safe Staging Simulation & Anti-"Paper DR" Feedback Loop
- **User Story:** *As a DBRE preparing a risky production recovery or major-version upgrade (e.g., PG 15 → PG 17), I want every recovery/migration runbook in the Living Wiki to pair with a reproducible low-risk sandbox simulation (Docker / Database Lab Engine) and capture real RTO/RPO metrics back into the wiki, so that documentation is battle-tested rather than "Paper DR".*
- **Flow:** Pull runbook from OKF Vault → Spin up isolated local/staging replica → Execute disaster/upgrade drill (`pgBackRest PITR` or Logical Replication cutover) → Measure actual `RTO`, `RPO`, and edge-case errors → Commit postmortem back into the Vault & re-lint.
- **Acceptance Criteria:**
  1. No migration runbook is marked `status: [verified]` until executed in an isolated non-production environment.
  2. Measured `RTO/RPO` benchmarks are recorded inside the corresponding Lab/Postmortem markdown file.

### UC-06: 3-2-1 Backup & Zero-Lock-In Migration to Alternative Environments
- **User Story:** *As an Engineering Leader mitigating platform risk, I want our knowledge base stored in open plaintext Markdown + Git with isolated `okf_type` metadata, so that we can recover from accidental deletion via Git or migrate cleanly to MkDocs Material, Quartz, Backstage TechDocs, or a vector RAG index with zero data loss.*
- **Acceptance Criteria:**
  1. Complete vault restores in `<60 seconds` via `git clone` / `git revert` + encrypted cloud backup (3-2-1 rule).
  2. Export adapter renders standard Markdown + YAML frontmatter cleanly into static HTML documentation (`MkDocs` / `Quartz`) without proprietary app plugins.
  3. Community users on GitHub can adopt the OKF spec using 100% open-source tooling.

---

## 3. Traceability Matrix (HYPER Step 4 — Validation Matrix)

| Use Case | Primary HYPER Phase | Key Question Answered | Automated Component | Human Mental-Model Touchpoint |
| :--- | :--- | :--- | :--- | :--- |
| **UC-01 Multimodal Capture** | Define / Deliver | KQ-2 | Whisper STT + OKF Scaffolder | 60s principle synthesis & link check |
| **UC-02 Glossary Hubs** | Deliver (*Simplify*) | KQ-1, KQ-2 | Linter Top-N Dangling Ranker + `.base` | Authoring canonical domain definitions |
| **UC-03 Health Lint (BI-on-BI)** | Qualify (*Evolve*) | KQ-2 | `living_wiki_okf_linter.py` + CI | Triaging flagged stubs/orphans |
| **UC-04 Offline Retrieval** | Deliver / Qualify | KQ-1 | Local plaintext graph + `Backlinks.base` | Executing verified runbook steps |
| **UC-05 Staging Simulation** | Qualify / Evolve | KQ-1, KQ-3 | Docker / Postgres / pgBackRest sandbox | Logging real RTO/RPO & postmortem |
| **UC-06 Backup & Migration** | Evolve (*Future-Proof*) | KQ-3 | Git 3-2-1 + Open-Source Exporters | Validating target environment parity |
