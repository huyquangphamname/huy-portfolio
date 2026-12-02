# Living Wiki OKF — Data Contract, Governance & Low-Risk Migration SOP

**Document ID:** `OKF-SOP-003`  
**Version:** `1.0`  
**Core Invariant:** Strict Read-Only Diagnostics + Non-Destructive Schema Isolation (`okf_type` ≠ Obsidian `type`).

---

## 1. OKF Physical Data Contract (Side-Effect Isolation)

### 1.1 Why `okf_type` Instead of `type`?
In Kepano-architecture Obsidian vaults, `.obsidian/types.json` declares:

```json
{
  "types": {
    "type": "multitext",
    "categories": "multitext",
    "status": "multitext",
    "topics": "multitext",
    "created": "date",
    "last_reviewed": "date"
  }
}
```

Writing a scalar `type: concept` into YAML frontmatter collides with Obsidian's global property registry (`multitext`), causing UI type warnings or corrupting `.obsidian/types.json` across the entire vault.

**The OKF Contract Solution:**
- Keep Obsidian/Kepano properties untouched (`categories`, `topics`, `status` as YAML arrays; dates as `YYYY-MM-DD`).
- Isolate Open Knowledge Format classification under a dedicated scalar key:

```yaml
okf_type: concept   # Allowed: person | concept | architecture | lab | query_synthesis | metric_contract | reference
```

### 1.2 Architectural Decision Record (ADR-01): Automation-First vs. Manual Curation

| Operation | Execution Mode | Rationale |
| :--- | :--- | :--- |
| Voice/Video → Text Transcription | **100% Automated** (`faster-whisper`) | Eliminates typing friction; prevents undocumented tribal knowledge. |
| Index / Backlink Tables | **100% Automated** (`.base` queries) | Manual index tables rot immediately; declarative queries never drift. |
| Graph & Schema Auditing | **100% Automated** (`living_wiki_okf_linter.py`) | Deterministic, read-only scan of 100% of files in `<1 second`. |
| Backup & Static Site Build | **100% Automated** (Git + CI/CD) | Removes human forgetfulness from 3-2-1 backup hygiene. |
| Core Principle Synthesis & Hub Linking | **Human-in-the-Loop (<60s/note)** | **Critical Guardrail:** Fully autonomous AI writing creates unverified "Write-Only Slop." Lightweight human review builds the engineer's **mental model** so they actually trust and navigate the graph during an outage. |

---

## 2. Backup, Recovery & Maintenance SOP

### 2.1 3-2-1 Knowledge Backup Strategy
1. **Copy 1 (Local Working Copy):** Plaintext Markdown directory on engineer's workstation (100% offline-readable during ISP/cloud outages).
2. **Copy 2 (Versioned Git Remote):** Private/Public Git repository preserving full commit history (`git log`, `git diff`, instant `git revert` on accidental deletion or bad bulk edits).
3. **Copy 3 (Encrypted Offsite Archive):** Scheduled encrypted snapshot (e.g., `restic` / `rclone` → Cloudflare R2 / S3) independent of Git provider availability.

### 2.2 Preventive Maintenance Loop (Weekly / CI Check)
```bash
# 1. Run strict read-only diagnostic audit
python3 living_wiki_okf_linter.py --vault /path/to/vault --out health_report.md

# 2. Enforce zero-regression thresholds in CI
#    - Empty stubs == 0
#    - True content orphans == 0
#    - Schema collisions (scalar type vs multitext) == 0
#    - Track dangling wikilink trend (promote Top-N to Evergreen Glossary Hubs)
```

---

## 3. Staging Simulation & Anti-"Paper DR" Protocol

> **Critical Engineering Boundary:** Markdown runbooks **do not** migrate or recover databases by themselves. Treating static documentation as disaster recovery creates **"Paper DR"** — plans that look spotless on screen and fail under real load.

Living Wiki OKF bridges documentation to real infrastructure through a **Closed-Loop Rehearsal Cycle**:
1. **Retrieve Runbook:** Engineer opens canonical Hub → Lab Runbook (e.g., `Lab_03_Backup_PITR_Disaster_Recovery_pgBackRest.md` or `Lab_05_Zero_Downtime_Major_Upgrade_PG15_to_PG17.md`).
2. **Provision Low-Risk Sandbox:** Spin up an isolated container/clone (Docker Compose or Postgres.ai Database Lab Engine) mirroring production topology without risking live traffic.
3. **Execute & Measure:** Run the exact disaster recovery or migration cutover commands; time `RTO` (Recovery Time Objective) and verify `RPO` (Recovery Point Objective / row integrity).
4. **Feed Back to Vault:** Record actual command output, failure modes (e.g., timeline ID mismatch, replication slot WAL growth), and measured timings back into the note, then run `living_wiki_okf_linter.py` to confirm graph integrity.

---

## 4. Zero-Lock-In Migration Matrix (Alternative Environments)

Because Living Wiki OKF stores everything as **UTF-8 Plaintext Markdown + Standard YAML Frontmatter + Relative Wikilinks**, migrating away from Obsidian (or publishing simultaneously to another environment with lower operational risk) requires **zero proprietary conversion**:

| Target Platform (Open Source) | Migration Effort | Primary Use Case | Open-Source Tooling |
| :--- | :--- | :--- | :--- |
| **Quartz v4** | `<10 min` | Public static digital garden supporting `[[wikilinks]]` & graph view natively | `jackyzha0/quartz` (MIT) |
| **MkDocs Material** | `<15 min` | Enterprise engineering docs & runbook portal with full-text offline search | `squidfunk/mkdocs-material` (MIT) |
| **Backstage TechDocs** | `<30 min` | Organization-wide developer portal integrated alongside service catalogs | `backstage/backstage` (Apache-2.0) |
| **Docusaurus** | `<20 min` | Versioned open-source product documentation & community site | `facebook/docusaurus` (MIT) |
| **PostgreSQL + `pgvector` RAG** | `<30 min` | Governed internal AI assistant querying strictly curated, zero-orphan chunks | `pgvector` + Python YAML parser |
