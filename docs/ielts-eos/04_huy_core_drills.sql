-- ============================================================================
-- IELTS EOS ("Learn with Danielle") — Verified Core SQL Drills (PG17 Sandbox)
-- Matches REAL schema in sql/01_init_schema.sql (0 hallucinated columns!)
-- Run live:
--   docker exec -i ielts-eos-pg17-sandbox psql -U ielts_eos -d ielts_eos -f /sql/04_huy_core_drills.sql
-- ============================================================================

\echo '=== DRILL 1: BVH Reschedule Quota & Mid-Course At-Risk Detector (in_progress blind spot) ==='
SELECT
    cs.session_id,
    cs.teacher_id,
    tr.salary_tier,
    cs.cohort_id,
    cs.reschedules_used,
    cs.drop_off_pct,
    cs.mid_course_health_score,
    TRIM(BOTH ' + ' FROM
        (CASE WHEN cs.reschedules_used >= 2 THEN 'QUOTA_CAP_2/2 + ' ELSE '' END) ||
        (CASE WHEN cs.drop_off_pct > 15.0 THEN 'HIGH_DROPOFF(>15%) + ' ELSE '' END) ||
        (CASE WHEN cs.mid_course_health_score < 0.70 THEN 'LOW_HEALTH(<0.70)' ELSE '' END)
    ) AS intervention_reason
FROM cohort_sessions cs
JOIN teacher_roster tr ON tr.teacher_id = cs.teacher_id
WHERE cs.cohort_status = 'in_progress'
  AND (
      cs.reschedules_used >= 2
      OR cs.drop_off_pct > 15.0
      OR cs.mid_course_health_score < 0.70
  )
ORDER BY cs.reschedules_used DESC, cs.drop_off_pct DESC, cs.mid_course_health_score ASC;

\echo ''
\echo '=== DRILL 2 (BEFORE): job_queue status distribution ==='
SELECT status, COUNT(*) AS job_count
FROM job_queue
GROUP BY status
ORDER BY status;

\echo ''
\echo '=== DRILL 2: Atomic FOR UPDATE SKIP LOCKED Claim (>= 20h SLA threshold -> processing) ==='
BEGIN;

WITH next_jobs AS (
    SELECT job_id
    FROM job_queue
    WHERE status = 'pending'
      AND (NOW() - submitted_at) >= INTERVAL '20 hours'
    ORDER BY submitted_at ASC, job_id ASC
    LIMIT 5
    FOR UPDATE SKIP LOCKED
)
UPDATE job_queue jq
SET
    status = 'processing',
    locked_by = 'worker-bvh-sla-01',
    locked_at = NOW(),
    reminder_level = CASE
        WHEN (NOW() - jq.submitted_at) >= INTERVAL '23 hours' THEN 2
        ELSE GREATEST(jq.reminder_level, 1)
    END
FROM next_jobs nj
WHERE jq.job_id = nj.job_id
RETURNING
    jq.job_id,
    jq.teacher_id,
    jq.cohort_id,
    jq.job_type,
    ROUND(EXTRACT(EPOCH FROM (NOW() - jq.submitted_at)) / 3600.0, 2) AS hours_waiting,
    jq.reminder_level,
    jq.status,
    jq.locked_by,
    TO_CHAR(jq.locked_at AT TIME ZONE 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD HH24:MI:SS') AS locked_at_ict;

COMMIT;

\echo ''
\echo '=== DRILL 2 (AFTER): job_queue status distribution ==='
SELECT status, COUNT(*) AS job_count
FROM job_queue
GROUP BY status
ORDER BY status;
