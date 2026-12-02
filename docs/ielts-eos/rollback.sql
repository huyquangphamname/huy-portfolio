-- ============================================================================
-- IELTS EOS ("Learn with Danielle") — Task 5 Safe Rollback Script (<1s)
-- Run inside a single transaction to revert sandbox schema cleanly.
-- ============================================================================

BEGIN;

DROP INDEX IF EXISTS idx_error_embeddings_hnsw;
DROP INDEX IF EXISTS idx_job_queue_pending_due;
DROP INDEX IF EXISTS idx_event_log_cohort_type;
DROP INDEX IF EXISTS idx_cohort_sessions_cycle_status;

DROP TABLE IF EXISTS error_embeddings CASCADE;
DROP TABLE IF EXISTS job_queue CASCADE;
DROP TABLE IF EXISTS event_log CASCADE;
DROP TABLE IF EXISTS cohort_sessions CASCADE;
DROP TABLE IF EXISTS teacher_roster CASCADE;

COMMIT;
