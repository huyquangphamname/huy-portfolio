-- ============================================================================
-- IELTS EOS ("Learn with Danielle") — Task 7 Live Verification Query Pack
-- Exercises Reporting, Diagnosing, Concurrent SKIP LOCKED SLA & pgvector HNSW
-- ============================================================================

-- QUERY A: Reporting — Eliminate the 43% Mid-Course Payroll Blind Spot & Show Tier Split
SELECT
    tr.salary_tier,
    COUNT(*) AS teachers_in_sample,
    COUNT(*) FILTER (WHERE cs.cohort_status = 'in_progress') AS mid_course_blind_spot_cnt,
    ROUND(100.0 * COUNT(*) FILTER (WHERE cs.cohort_status = 'in_progress') / COUNT(*), 1) AS pct_no_finished_cohort,
    ROUND(AVG(cs.band_up_pct), 1) AS avg_finished_band_up_pct,
    ROUND(AVG(cs.mid_course_health_score), 3) AS avg_live_health_score,
    COUNT(*) FILTER (WHERE cs.drop_off_pct > 15.0) AS high_dropoff_cohorts
FROM cohort_sessions cs
JOIN teacher_roster tr ON tr.teacher_id = cs.teacher_id
WHERE cs.billing_cycle = 'T10.2026'
GROUP BY tr.salary_tier
ORDER BY tr.salary_tier;

-- QUERY B: Diagnosing — 24h Daily Challenge Grading Lag & Reschedule Quota Pressure
SELECT
    el.skill_domain,
    COUNT(*) FILTER (WHERE el.event_type = 'grade_assigned') AS graded_events,
    ROUND(AVG(el.dc_grading_lag_hours) FILTER (WHERE el.event_type = 'grade_assigned'), 2) AS avg_dc_lag_hours,
    COUNT(*) FILTER (WHERE el.dc_grading_lag_hours > 20.0 AND el.dc_grading_lag_hours <= 24.0) AS near_sla_warning_20_24h,
    COUNT(*) FILTER (WHERE el.dc_grading_lag_hours > 24.0) AS sla_breaches_over_24h,
    COUNT(*) FILTER (WHERE el.event_type = 'reschedule_request') AS reschedule_events
FROM event_log el
GROUP BY el.skill_domain
ORDER BY sla_breaches_over_24h DESC, avg_dc_lag_hours DESC NULLS LAST;

-- QUERY C: Teacher SLA Queue — Concurrent Non-Blocking Claim (SKIP LOCKED Preview)
SELECT
    job_id,
    teacher_id,
    cohort_id,
    job_type,
    ROUND(EXTRACT(EPOCH FROM (NOW() - submitted_at)) / 3600.0, 1) AS hours_waiting,
    CASE
        WHEN NOW() - submitted_at >= INTERVAL '23 hours' THEN 'L3_ESCALATE_FLOOR_5'
        WHEN NOW() - submitted_at >= INTERVAL '20 hours' THEN 'L2_ZALO_EMAIL_GRACE_3D'
        ELSE 'L1_PREVENTIVE_REMINDER'
    END AS bvh_sla_action
FROM job_queue
WHERE status = 'pending'
ORDER BY due_at ASC
LIMIT 10
FOR UPDATE SKIP LOCKED;

-- QUERY D: Optimization Agent — pgvector HNSW Cosine Distance Lookup + Plan Check
EXPLAIN ANALYZE
SELECT
    error_id,
    learner_anon_id,
    error_category,
    current_band,
    target_band,
    recommended_drill_code,
    ROUND((embedding <=> '[0.85,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08]'::vector(16))::numeric, 4) AS cosine_distance
FROM error_embeddings
ORDER BY embedding <=> '[0.85,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08,0.08]'::vector(16) ASC
LIMIT 5;
