BEGIN;
SET LOCAL search_path TO tutoring, public;

CREATE VIEW monthly_revenue AS
WITH monthly AS (
    SELECT date_trunc('month', paid_on)::date AS month, sum(amount_rub) AS revenue_rub
    FROM payments
    WHERE status = 'settled'
    GROUP BY 1
), activity_dates AS (
    SELECT starts_at::date AS day FROM lessons
    UNION ALL
    SELECT paid_on FROM payments
), periods AS (
    SELECT date_trunc('month', min(day)) AS first_month,
           date_trunc('month', max(day)) AS last_month
    FROM activity_dates
), calendar AS (
    SELECT generate_series(first_month, last_month, interval '1 month')::date AS month
    FROM periods
), totals AS (
    SELECT c.month, coalesce(m.revenue_rub, 0) AS revenue_rub
    FROM calendar c LEFT JOIN monthly m USING (month)
), with_previous AS (
    SELECT *, lag(revenue_rub) OVER (ORDER BY month) AS previous_month_rub
    FROM totals
)
SELECT month, revenue_rub, revenue_rub - previous_month_rub AS change_rub,
       round(100 * (revenue_rub - previous_month_rub) / nullif(previous_month_rub, 0), 2) AS change_pct
FROM with_previous;

CREATE VIEW group_attendance AS
WITH expected AS (
    SELECT l.lesson_id, l.group_id, e.student_id
    FROM lessons l
    JOIN enrollments e ON e.group_id = l.group_id AND e.enrolled_on <= l.starts_at::date
    WHERE l.status = 'held'
), counts AS (
    SELECT g.group_id, g.title,
           count(e.lesson_id) AS expected_marks,
           count(*) FILTER (WHERE a.status = 'present') AS present,
           count(*) FILTER (WHERE a.status = 'absent') AS absent,
           count(e.lesson_id) FILTER (WHERE a.status IS NULL) AS unmarked
    FROM groups g
    LEFT JOIN expected e ON e.group_id = g.group_id
    LEFT JOIN attendance a ON a.lesson_id = e.lesson_id AND a.student_id = e.student_id
    GROUP BY g.group_id, g.title
)
SELECT *, round(100.0 * present / nullif(present + absent, 0), 2) AS attendance_pct,
       round(100.0 * (present + absent) / nullif(expected_marks, 0), 2) AS coverage_pct
FROM counts;

CREATE VIEW teacher_workload AS
WITH totals AS (
    SELECT t.teacher_id, t.display_name,
           count(l.lesson_id) FILTER (WHERE l.status = 'held') AS held_lessons,
           coalesce(sum(l.duration_min) FILTER (WHERE l.status = 'held'), 0) AS minutes_taught
    FROM teachers t
    LEFT JOIN groups g ON g.teacher_id = t.teacher_id
    LEFT JOIN lessons l ON l.group_id = g.group_id
    GROUP BY t.teacher_id, t.display_name
)
SELECT *, round(minutes_taught / 60.0, 2) AS hours_taught,
       dense_rank() OVER (ORDER BY minutes_taught DESC) AS load_rank
FROM totals;

COMMIT;
