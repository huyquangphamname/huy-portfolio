# IELTS EOS PostgreSQL 17 + pgvector Sandbox Verification Report

- **Verified At:** `2026-12-02T21:29:07`
- **Engine:** `pgvector/pgvector:pg17` (`127.0.0.1:5432/ielts_eos`)
- **Migration Idempotency (`01_init_schema.sql` x2 + `rollback.sql`):** PASS
- **Concurrent 2-Worker `FOR UPDATE SKIP LOCKED`:** PASS (`W1=[18, 17, 16, 15, 14]`, `W2=[13, 12, 11, 10, 9]`, overlap=`0`)

## 1. Seeded Row Counts
```
teachers | cohort_sessions | events | jobs | error_vectors 
----------+-----------------+--------+------+---------------
      100 |             100 |    240 |   24 |            32
(1 row)
```

## 2. Query A — Reporting (Mid-Course Blind Spot + Tier Band-Up)
```
salary_tier | teachers | blind_spot_cnt | pct_no_finished | avg_band_up_pct | avg_health_score 
-------------+----------+----------------+-----------------+-----------------+------------------
           1 |       14 |              7 |            50.0 |            48.0 |            0.835
           2 |       13 |              6 |            46.2 |            67.6 |            0.842
           3 |       53 |             22 |            41.5 |            80.4 |            0.842
           4 |       20 |              8 |            40.0 |            93.8 |            0.836
(4 rows)
```

## 3. Query B — Diagnosing (DC Grading Lag & Reschedule Events)
```
skill_domain | graded_cnt | avg_lag_h | warn_20_24h | breach_gt_24h | reschedules 
--------------+------------+-----------+-------------+---------------+-------------
 Speaking     |         10 |     16.40 |           2 |             2 |          10
 Grammar      |         10 |     15.52 |           1 |             2 |          10
 Listening    |         10 |     14.62 |           1 |             2 |           9
 Reading      |          8 |     16.10 |           2 |             1 |          10
 Writing      |         10 |     13.48 |           2 |             1 |           9
(5 rows)
```

## 4. Query D — pgvector HNSW Top-5 Adaptive Drills
```
error_id | learner_anon_id | error_category | current_band | target_band | recommended_drill_code | cosine_dist 
----------+-----------------+----------------+--------------+-------------+------------------------+-------------
        8 | LRN-1009        | Grammar        |          5.0 |         6.5 | DRILL-GRAM-08          |      0.0176
       28 | LRN-1029        | Grammar        |          5.0 |         6.5 | DRILL-GRAM-28          |      0.0176
       20 | LRN-1021        | Grammar        |          5.0 |         6.5 | DRILL-GRAM-20          |      0.0176
       12 | LRN-1013        | Grammar        |          5.0 |         6.5 | DRILL-GRAM-12          |      0.0176
       16 | LRN-1017        | Grammar        |          5.0 |         6.5 | DRILL-GRAM-16          |      0.0176
(5 rows)
```

## 5. Live Core Drills (Drill 1 BVH Quota + Drill 2 Atomic SKIP LOCKED)
```
=== DRILL 1: BVH Reschedule Quota & Mid-Course At-Risk Detector (in_progress blind spot) ===
 session_id  | teacher_id | salary_tier |  cohort_id   | reschedules_used | drop_off_pct | mid_course_health_score |          intervention_reason           
-------------+------------+-------------+--------------+------------------+--------------+-------------------------+----------------------------------------
 SES-T10-021 | TCH-021    |           2 | COH-2026-021 |                2 |        12.50 |                   0.800 | QUOTA_CAP_2/2
 SES-T10-098 | TCH-098    |           4 | COH-2026-098 |                2 |        12.50 |                   0.940 | QUOTA_CAP_2/2
 SES-T10-063 | TCH-063    |           3 | COH-2026-063 |                2 |        10.50 |                   0.840 | QUOTA_CAP_2/2
 SES-T10-028 | TCH-028    |           3 | COH-2026-028 |                2 |         8.50 |                   0.940 | QUOTA_CAP_2/2
 SES-T10-091 | TCH-091    |           4 | COH-2026-091 |                2 |         5.50 |                   0.800 | QUOTA_CAP_2/2
 SES-T10-056 | TCH-056    |           3 | COH-2026-056 |                2 |         3.50 |                   0.900 | QUOTA_CAP_2/2
 SES-T10-055 | TCH-055    |           3 | COH-2026-055 |                0 |        25.00 |                   0.635 | HIGH_DROPOFF(>15%) + LOW_HEALTH(<0.70)
 SES-T10-005 | TCH-005    |           1 | COH-2026-005 |                0 |        23.00 |                   0.695 | HIGH_DROPOFF(>15%) + LOW_HEALTH(<0.70)
 SES-T10-025 | TCH-025    |           2 | COH-2026-025 |                0 |        19.00 |                   0.725 | HIGH_DROPOFF(>15%)
(9 rows)


=== DRILL 2 (BEFORE): job_queue status distribution ===
  status   | job_count 
-----------+-----------
 completed |         6
 pending   |        18
(2 rows)


=== DRILL 2: Atomic FOR UPDATE SKIP LOCKED Claim (>= 20h SLA threshold -> processing) ===
BEGIN
 job_id | teacher_id |  cohort_id   |      job_type      | hours_waiting | reminder_level |   status   |     locked_by     |    locked_at_ict    
--------+------------+--------------+--------------------+---------------+----------------+------------+-------------------+---------------------
     18 | TCH-018    | COH-2026-018 | dc_grading         |         26.00 |              2 | processing | worker-bvh-sla-01 | 2026-12-02 21:43:23
     17 | TCH-017    | COH-2026-017 | dc_grading         |         25.00 |              2 | processing | worker-bvh-sla-01 | 2026-12-02 21:43:23
     16 | TCH-016    | COH-2026-016 | reschedule_confirm |         24.00 |              2 | processing | worker-bvh-sla-01 | 2026-12-02 21:43:23
     15 | TCH-015    | COH-2026-015 | dc_grading         |         23.00 |              2 | processing | worker-bvh-sla-01 | 2026-12-02 21:43:23
     14 | TCH-014    | COH-2026-014 | dc_grading         |         22.00 |              1 | processing | worker-bvh-sla-01 | 2026-12-02 21:43:23
(5 rows)

UPDATE 5
COMMIT

=== DRILL 2 (AFTER): job_queue status distribution ===
   status   | job_count 
------------+-----------
 completed  |         6
 pending    |        13
 processing |         5
(3 rows)
```
