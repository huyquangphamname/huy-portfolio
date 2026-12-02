# Living Wiki OKF — Open-Source GitHub Product Blueprint

**Target Repository:** `github.com/huyquangphamname/living-wiki-okf` *(Public Open-Source Initiative)*  
**License Model:** MIT License (code & linter) + CC BY-SA 4.0 (OKF Schema Specification & Templates)  
**Mission:** Make **Open Knowledge Format (OKF)** a widely adopted, vendor-neutral standard for building living, auditable, incident-ready engineering wikis.

---

## 1. Product Vision & Community Problem Statement

Most technical knowledge bases die in one of two ways:
1. **Manual Burnout:** Proprietary wikis (Confluence, Notion) require heavy manual organization, break offline, and lock teams into closed formats.
2. **AI Slop:** Uncurated LLM pipelines dump hundreds of unlinked files that nobody reads, trusts, or uses during real incidents.

**Living Wiki OKF** introduces an open, lightweight, automation-first toolkit that combines:
- **Multimodal Local Capture:** Drop a voice note or screen-recorded troubleshooting video → local open-source STT (**Whisper / faster-whisper**) drafts a structured OKF Markdown file.
- **Non-Destructive Schema Contract (`okf_type`):** Coexists cleanly with Obsidian/Kepano `.obsidian/types.json` and declarative `.base` views.
- **Read-Only Health Linter (`BI on BI`):** Deterministic Python CLI checking empty stubs, orphan references, dangling hubs, and schema drift in `<1s` (ready for GitHub Actions).
- **Zero-Lock-In Multi-Target Publishing:** One Git repo deploys simultaneously to local Obsidian, static web portals (**Quartz / MkDocs Material / Backstage**), and curated **pgvector RAG** indexes.

---

## 2. Proposed Public Repository Structure

```text
living-wiki-okf/
├── README.md                          # Quickstart, ELI5 tour, & HYPER methodology overview
├── LICENSE                            # MIT License
├── CONTRIBUTING.md                    # Open contribution flow & OKF RFC process
├── spec/
│   ├── okf-schema-v1.json             # JSON Schema for okf_type YAML contracts
│   └── types-isolation-guide.md       # Avoiding Obsidian types.json collisions
├── cli/
│   ├── living_wiki_okf_linter.py      # Read-only health diagnostic & CI gate
│   ├── voice_to_okf.py                # Local faster-whisper -> OKF draft scaffolder
│   └── export_adapters/
│       ├── to_quartz.py               # Wikilink-native static site export
│       ├── to_mkdocs.py               # Enterprise runbook portal export
│       └── to_pgvector_chunks.py      # Curated RAG chunker (excludes stubs/orphans)
├── templates/
│   ├── Evergreen_Hub_Template.md
│   ├── Incident_Postmortem_Template.md
│   └── Bases/                         # Declarative .base views (no manual tables)
├── sandbox/
│   └── docker-compose.rehearsal.yml   # Safe local sandbox for anti-"Paper DR" drills
└── .github/
    └── workflows/
        └── okf-health-lint.yml        # Automated CI lint on every PR
```

---

## 3. Open-Source Attribution & Ecosystem Stack

Living Wiki OKF intentionally builds on transparent, battle-tested open-source foundations rather than proprietary black boxes:

| Capability | Open-Source Project | License | Role in Living Wiki OKF |
| :--- | :--- | :--- | :--- |
| **Voice / Video → Text** | **OpenAI Whisper / `faster-whisper` / `whisper.cpp`** | MIT | Local, privacy-preserving speech-to-text transcription for frictionless capture |
| **Vault Methodology** | **Kepano Obsidian Starter & Bases** (Steph Ango) | MIT / Open | Flat folder structure, typed YAML properties, and live declarative `.base` views |
| **Linter & Automation** | **Python 3 Standard Library** | PSF | Zero-dependency read-only vault scanner & CI health reporter |
| **Version Control & Backup** | **Git** + **`restic`** | GPL-2.0 / BSD-2 | Immutable history, instant rollback, and encrypted 3-2-1 offsite archives |
| **Migration / Static Publishing** | **Quartz v4** / **MkDocs Material** / **Backstage TechDocs** | MIT / Apache-2.0 | Drop-in alternative environments guaranteeing `0%` vendor lock-in |
| **Interactive Architecture Diagrams** | **PR Lens (`@coldtea/pr-lens-cli`)** | Open CLI | Self-contained animated SVGs & ELI5 walkthrough canvases for visual alignment |
| **Staging Rehearsal Sandbox** | **Docker** + **PostgreSQL 17** + **`pgBackRest`** | Apache-2.0 / PG / MIT | Isolated environment to rehearse recovery & migrations before touching production |

---

## 4. Open Community Contribution Flow

1. **Adopt in 60 Seconds:** Clone `living-wiki-okf`, point `living_wiki_okf_linter.py --vault <your-vault>` in read-only mode, and inspect your first baseline health report.
2. **Propose New OKF Contracts (RFC):** Open a GitHub Discussion/PR adding domain templates (e.g., `okf_type: incident_postmortem`, `okf_type: migration_runbook`).
3. **Contribute Exporters & Adapters:** Extend `cli/export_adapters/` for additional platforms (Notion API bridge, Hugo, Docusaurus, Confluence mirror) while preserving the single plaintext Git source of truth.
4. **Share Anonymized Benchmarks:** Publish real before/after *Knowledge-on-Knowledge* telemetry (retrieval latency, orphan rate, rehearsal RTO) to refine community best practices.
