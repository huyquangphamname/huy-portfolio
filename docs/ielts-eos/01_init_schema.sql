-- ============================================================================
-- IELTS EOS ("Learn with Danielle") — Task 5 + Task 7 Lean DBRE Migration
-- Target Engine: PostgreSQL 17 + pgvector (Idempotent — Safe to Re-Run)
-- Privacy: 100% Pseudonymous IDs (TCH-### / LRN-####) per PDPL Decree 13
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS vector;

-- 1. Teacher Roster (Quota & Tier Contract)
CREATE TABLE IF NOT EXISTS teacher_roster (
    teacher_id              TEXT PRIMARY KEY,
    salary_tier             SMALLINT    NOT NULL CHECK (salary_tier BETWEEN 1 AND 4),
    tenure_months           SMALLINT    NOT NULL CHECK (tenure_months >= 0),
    max_reschedules_course  SMALLINT    NOT NULL DEFAULT 2 CHECK (max_reschedules_course = 2),
    is_active               BOOLEAN     NOT NULL DEFAULT TRUE,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Cohort Sessions (Reporting Agent — Eliminates 42.8% Mid-Course Blind Spot)
CREATE TABLE IF NOT EXISTS cohort_sessions (
    session_id              TEXT PRIMARY KEY,
    cohort_id               TEXT        NOT NULL,
    teacher_id              TEXT        NOT NULL REFERENCES teacher_roster(teacher_id),
    billing_cycle           TEXT        NOT NULL DEFAULT 'T10.2026',
    session_number          SMALLINT    NOT NULL CHECK (session_number >= 1),
    session_date            DATE        NOT NULL,
    cohort_status           TEXT        NOT NULL CHECK (cohort_status IN ('in_progress', 'completed', 'dropped')),
    enrolled_learners       INTEGER     NOT NULL CHECK (enrolled_learners > 0),
    band_up_pct             NUMERIC(5,2), -- NULL while cohort_status = 'in_progress' in legacy payroll
    mid_course_health_score NUMERIC(4,3) CHECK (mid_course_health_score BETWEEN 0 AND 1),
    drop_off_pct            NUMERIC(5,2) NOT NULL CHECK (drop_off_pct BETWEEN 0 AND 100),
    daily_completion_pct    NUMERIC(5,2) NOT NULL CHECK (daily_completion_pct BETWEEN 0 AND 100),
    reschedules_used        SMALLINT    NOT NULL DEFAULT 0 CHECK (reschedules_used BETWEEN 0 AND 2),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cohort_sessions_cycle_status
    ON cohort_sessions (billing_cycle, cohort_status, teacher_id);

-- 3. Event Log (Diagnosing Agent — Event-Level Cascade Telemetry)
CREATE TABLE IF NOT EXISTS event_log (
    event_id                BIGSERIAL PRIMARY KEY,
    cohort_id               TEXT        NOT NULL,
    teacher_id              TEXT        NOT NULL REFERENCES teacher_roster(teacher_id),
    learner_anon_id         TEXT        NOT NULL,
    event_type              TEXT        NOT NULL CHECK (
                                event_type IN (
                                    'session_start',
                                    'module_complete',
                                    'dc_submit',
                                    'grade_assigned',
                                    'reschedule_request'
                                )
                            ),
    skill_domain            TEXT        NOT NULL CHECK (skill_domain IN ('Listening', 'Reading', 'Writing', 'Speaking', 'Grammar')),
    time_on_task_min        SMALLINT    CHECK (time_on_task_min >= 0),
    dc_grading_lag_hours    NUMERIC(6,2),
    occurred_at             TIMESTAMPTZ NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_event_log_cohort_type
    ON event_log (cohort_id, event_type, occurred_at DESC);

-- 4. Teacher SLA Queue (Concurrent SELECT FOR UPDATE SKIP LOCKED Job Queue)
CREATE TABLE IF NOT EXISTS job_queue (
    job_id                  BIGSERIAL PRIMARY KEY,
    cohort_id               TEXT        NOT NULL,
    teacher_id              TEXT        NOT NULL REFERENCES teacher_roster(teacher_id),
    learner_anon_id         TEXT        NOT NULL,
    job_type                TEXT        NOT NULL CHECK (job_type IN ('dc_grading', 'reschedule_confirm')),
    submitted_at            TIMESTAMPTZ NOT NULL,
    due_at                  TIMESTAMPTZ NOT NULL,
    status                  TEXT        NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed')),
    reminder_level          SMALLINT    NOT NULL DEFAULT 0 CHECK (reminder_level BETWEEN 0 AND 3),
    locked_by               TEXT,
    locked_at               TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_job_queue_pending_due
    ON job_queue (due_at, submitted_at)
    WHERE status = 'pending';

-- 5. Learner Error Embeddings (Optimization Agent — pgvector HNSW Adaptive Drills)
-- NOTE: Sandbox uses 16-dim normalized pedagogical feature vectors for fast offline CI/EXPLAIN tests;
-- production swaps `vector(16)` -> `vector(1536)` with zero query signature changes.
CREATE TABLE IF NOT EXISTS error_embeddings (
    error_id                BIGSERIAL PRIMARY KEY,
    learner_anon_id         TEXT        NOT NULL,
    teacher_id              TEXT        NOT NULL REFERENCES teacher_roster(teacher_id),
    error_category          TEXT        NOT NULL CHECK (error_category IN ('Grammar', 'Lexical', 'Coherence', 'Phonetic')),
    current_band            NUMERIC(2,1) NOT NULL CHECK (current_band BETWEEN 0 AND 9),
    target_band             NUMERIC(2,1) NOT NULL CHECK (target_band BETWEEN 0 AND 9),
    error_pattern_summary   TEXT        NOT NULL,
    recommended_drill_code  TEXT        NOT NULL,
    embedding               vector(16)  NOT NULL,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_error_embeddings_hnsw
    ON error_embeddings USING hnsw (embedding vector_cosine_ops);
