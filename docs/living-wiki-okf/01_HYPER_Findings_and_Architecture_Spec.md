# Living Wiki OKF — HYPER Findings, Architecture & System Design Specification

**Document ID:** `OKF-SPEC-001`  
**Version:** `2.0` (HYPER Framework Edition)  
**Author:** Pham Quang Huy (`pqhuy.0127@gmail.com`)  
**Methodology:** HYPER Business Intelligence Framework (Gregory P. Steffine — *Align → Define → Deliver → Evolve*)  
**Scope:** Standalone Open-Source Product Architecture & First Production Deployment (`PostgreSQL-DBRE-Logistics-Vault`)

---

## 1. Overview

### 1.1 Purpose & Business Thesis
Engineering and data teams routinely pour hundreds of hours into Confluence, Notion, or scattered Slack threads only to suffer from **"Write-Only Wikis"**: runbooks go stale, AI copilots hallucinate against conflicting SQL snippets, and during a 2:00 AM production outage engineers still spend 15–30 minutes hunting for recovery steps.

Grounded in the **HYPER BI Value Chain** (*Right Information → Effective Decision-Making → Value Creation*), **Living Wiki OKF** treats operational documentation as a governed, testable **Data Product**:
- **Relevant Data:** Only durable operational knowledge, runbooks, architecture contracts, and verified lessons enter the graph (*"Not all data matters"*).
- **Meaningful Information:** Every note adheres to an explicit, non-destructive Open Knowledge Format (`okf_type`) paired with declarative views (`.base`).
- **Actionable Insight:** Knowledge is retrievable offline in `<30 seconds` during an incident, auditable via a read-only Python linter (*"Knowledge-on-Knowledge"*), and portable across open-source platforms with `0%` vendor lock-in.

### 1.2 Eliminating the Four Classic Traps (HYPER Chapter 4)

| HYPER Ch. 4 Trap | Legacy Failure Mode | Living Wiki OKF Countermeasure (HYPER Imperative) |
| :--- | :--- | :--- |
| **#1 Enamored with Tech, Blind to Business** | Reporting vanity counts (`+5 files`, `-79 links`) without tying them to operational outcomes. | **UNIFY:** Every technical metric maps to a business outcome — Incident MTTR (`<30s` retrieval), Onboarding Velocity, and Migration Safety. |
| **#2 Overcomplicating & Skipping Steps** | Building complex enterprise taxonomy before earning daily adoption; forcing heavy manual upkeep. | **SIMPLIFY:** Strict **Crawl → Walk → Run** rollout. Lightweight governance starts with a **Business Glossary** (Top-5 Evergreen Concept Hubs) + automated multimodal capture. |
| **#3 Failing to Evangelize (*The Understanding Gap*)** | Leaving the *"How it was documented"* panel blank; throwing dense jargon at non-technical stakeholders. | **AMPLIFY:** Dual visual storytelling using **`/eli5`** (progressive 2-box-to-full-system walkthrough) and **`/pr-lens`** (animated use-case sequence & data-model SVGs). |
| **#4 No Outcome Measurement (*No BI on BI*)** | Building a wiki once and walking away without tracking usage, decay, or retrieval friction. | **QUALIFY:** Automated **Read-Only Health Linter** (`living_wiki_okf_linter.py`) + **Knowledge-on-Knowledge** KPIs (clicks-to-answer, orphan rate, schema drift) driving continuous mid-course corrections. |

---

## 2. Aspirational Model (HYPER Step 1 — Time × Value Trajectory)

| Dimension | Definition for Living Wiki OKF |
| :--- | :--- |
| **Point A (T0 Baseline)** | 67 markdown notes; 1 empty owner stub (`0 bytes`); 2 completely unlinked reference notes (`0 incoming links`); 311 dangling wikilinks across 157 targets; manual-only text capture; high cognitive friction during incident lookup; risk of corrupting `.obsidian/types.json` (`type: multitext`). |
| **Point B (Target State)** | Automated multimodal ingestion (Voice/Video → Whisper STT → OKF Markdown draft); `0` empty stubs; `0` content orphans; `0` schema collisions; `<30s` offline incident runbook retrieval (`≤2 clicks`); verified staging DR/migration rehearsal loop; `100%` portable open-source GitHub repository. |
| **Movement (M)** | **Automate** repetitive capture, linting, and backup; **Synthesize** recurring questions into Glossary Hubs; **Verify** runbooks via sandbox drills; **Open-Source** the OKF standard. |
| **Internal Drivers (`iD`)** | High personal/team cost of searching fragmented notes; burnout risk from manual wiki maintenance; need for repeatable PostgreSQL DBRE & Logistics runbooks. |
| **External Drivers (`xD`)** | Rising AI-copilot hallucination when fed uncurated docs; SaaS wiki vendor lock-in & outages during incidents; international US/UK engineering standards for Documentation-as-Code. |
| **Big Plans (`BP` — 1–3 Years)** | Scale across IELTS LMS Production PostgreSQL, Quick Commerce Dark Store Capstone, and publish Living Wiki OKF as a community-maintained public GitHub toolkit. |
| **Critical Success Factors (`CSF`)** | (1) Zero destructive side effects on existing Obsidian vaults; (2) Sub-2-minute voice/video-to-OKF capture friction; (3) Read-only automated lint in CI/cron; (4) Proven migration export to MkDocs/Quartz/Backstage. |
| **Barriers (`iB`, `xB`)** | *Internal:* Maintenance tax kills manual note-taking habits within 3 weeks; risk of "Write-Only AI Slop" if automated 100% without human linking. *External:* Tool ecosystem fragmentation (Obsidian vs GitHub vs Notion). |
| **Constraints (`iC`, `xC`)** | Sustainable solo/small-team time cap (`10–14 hrs/week`); strict `.obsidian/types.json` compatibility (`type` is `multitext`); local-first privacy (PDPL Decree 13 — no raw PII in AI-indexed vaults). |

---

## 3. Key Question Analysis (HYPER Step 2)

Every design decision in Living Wiki OKF must answer three **mission-critical operational questions** (*"How does answering this help us spend less risk and work smarter?"*):

1. **KQ-1 (Incident Recovery Velocity):** *"When a production database incident strikes (e.g., accidental `DROP TABLE`, WAL disk exhaustion, or lock contention), how many clicks and seconds does it take an engineer to navigate from symptom to verified recovery command offline?"*
   - **Measures:** Retrieval Latency (seconds), Clicks-to-Runbook (count), Offline Availability (%).
   - **Dimensions:** Incident Domain (`WAL`, `MVCC`, `PostGIS`, `Replication`), Artifact Type (`Hub`, `Lab`, `Reference`), Time (`Daily`, `Incident Cycle`).
2. **KQ-2 (Knowledge Decay & Governance Health):** *"Which high-frequency operational concepts lack canonical glossary hubs, which runbooks are orphaned (`0` incoming links), and is any note violating the `okf_type` schema contract?"*
   - **Measures:** Empty Stub Count, Orphan Reference Count, Dangling Link Density, Schema Collision Count.
   - **Dimensions:** OKF Contract Type (`person`, `concept`, `architecture`, `lab`, `reference`), Vault Folder, Audit Timestamp.
3. **KQ-3 (Migration & Simulation Readiness):** *"Can the entire knowledge graph be backed up, migrated to a lower-risk open-source runtime (MkDocs, Quartz, Backstage, RAG), and exercised in a staging sandbox without vendor lock-in or Paper-DR drift?"*
   - **Measures:** Export Success Rate (%), Vendor Lock-In Score (0 = none), Rehearsed Runbook Ratio (%), Sandbox RTO/RPO Delta.
   - **Dimensions:** Target Platform (`Obsidian`, `MkDocs`, `Quartz`, `Backstage`, `Vector RAG`), Environment (`Local`, `Staging`, `Production`).

---

## 4. Information Universe & Model Transformation (HYPER Steps 3–5)

### 4.1 Logical Information Universe (Spider Diagram Model)
- **Central Fact Hub (Measures):** `retrieval_seconds`, `clicks_to_answer`, `incoming_link_count`, `dangling_link_count`, `empty_stub_count`, `schema_collision_count`, `rehearsal_rto_seconds`.
- **Surrounding Dimensions (Hierarchies):**
  - **Time:** `Year → Quarter → Week → Audit Run`
  - **Knowledge Domain:** `Pillar (DBRE / Quick Commerce / EdTech) → Evergreen Hub → Atomic Note`
  - **Artifact Lifecycle (Flat):** `Raw Capture (Voice/Video/Text) | Draft | Evergreen Hub | Executable Lab | Postmortem`
  - **OKF Contract Type:** `person | concept | architecture | lab | query_synthesis | metric_contract`
  - **Execution Environment:** `Local Vault | Git CI | Staging Sandbox | Target Migration Platform`

### 4.2 Model Transformation (Business Model → Technical Contract)
Just as HYPER Chapter 16 transforms a business Spider Diagram into a technical Star Schema, Living Wiki OKF transforms the logical Knowledge Universe into a **Non-Destructive File + YAML + Base Architecture**:
- **Fact/Telemetry Output:** Deterministic Markdown/JSON audit snapshots emitted by `living_wiki_okf_linter.py` (never mutating source notes).
- **Dimension Tables (Plaintext Files):**
  - `Notes/*.md` carrying scalar `okf_type` (isolated from Obsidian's `type: multitext` in `.obsidian/types.json`).
  - `Templates/Bases/*.base` acting as declarative materialized views (`Evergreen.base`, `Backlinks.base`, `All_Library.base`) — zero manual index tables.

---

## 5. Information Supply Chain & Source Data Analysis (HYPER Step 6)

**Action-Verb Supply Chain:**  
`CAPTURE (Voice/Video/Text)` → `TRANSCRIBE & CLASSIFY (Whisper + OKF Template)` → `LINK & SYNTHESIZE (Human Mental-Model Anchor)` → `AUDIT (Read-Only Linter)` → `BACKUP & PUBLISH (Git 3-2-1 + Static Site)` → `RETRIEVE & REHEARSE (Incident Lookup + Staging Sandbox)` → `EVOLVE (Postmortem Feedback)`

| Data Source | Available? | Accessible? | Quality Good Enough? | Mitigation / Automation |
| :--- | :---: | :---: | :---: | :--- |
| Spoken reflections / Incident walkthrough videos | Yes | Local mic / screen capture | Raw audio is unsearchable | **faster-whisper / Whisper.cpp** local STT → timestamped Markdown transcript |
| Vault Markdown & YAML frontmatter | Yes | 100% local POSIX files | Drift risk (0-byte stubs, scalar `type:` collisions) | `living_wiki_okf_linter.py` read-only audit + strict `okf_type` contract |
| Obsidian `.obsidian/types.json` | Yes | Local JSON | Read-only reference | Linter inspects `types.json` dynamically; never writes to it |
| Lab / Staging DR measurements (`RTO`, `RPO`) | Partial | Docker / VPS logs | Often left in terminal history | Standardized `Incident_Postmortem_Template.md` & Lab benchmark tables |

---

## 6. Chronological Execution Plan: Crawl → Walk → Run (HYPER Step 7)

| Stage | Timeline | Scope & Quick Wins | Target Outcome |
| :--- | :--- | :--- | :--- |
| **Phase 1: CRAWL** *(Completed — Quick Win #1)* | Week 1–2 (2026-11-30) | Deploy read-only `living_wiki_okf_linter.py`; eliminate 0-byte stub (`Notes/Pham Quang Huy.md`); connect 2 orphan references; launch Lightweight Governance via **Business Glossary** (Top-5 Evergreen Hubs: `PostgreSQL`, `Quick Commerce`, `Logistics`, `Performance Tuning`, `PostGIS`). | `0` empty stubs, `0` content orphans, `0` schema collisions, `-25.4%` dangling links (`311 → 232`). |
| **Phase 2: WALK** *(In Design — Automation & Multimodal)* | Month 1–2 | Add automated **Voice/Video → Text Ingest** (`faster-whisper` + OKF frontmatter scaffolder); wire linter into GitHub Actions CI pre-merge check; connect every critical Evergreen Hub to an executable Docker/Postgres Lab script to prevent "Paper DR". | Capture time `<2 min`; zero manual index maintenance; CI blocks orphan runbooks & schema drift. |
| **Phase 3: RUN** *(Open-Source Community & Multi-Platform)* | Quarter 2–3 | Publish open-source GitHub repo (`living-wiki-okf`); ship drop-in exporters for **MkDocs Material**, **Quartz v4**, **Backstage TechDocs**, and **pgvector RAG**; add Knowledge-on-Knowledge (`BI on BI`) longitudinal trend dashboard. | Public OKF community adoption; `0%` vendor lock-in; verified low-risk migration path to alternative environments. |
