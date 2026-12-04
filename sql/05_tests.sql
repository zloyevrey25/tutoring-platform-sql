DO $checks$
BEGIN
    IF (SELECT array_agg(revenue_rub ORDER BY month) FROM tutoring.monthly_revenue)
        IS DISTINCT FROM ARRAY[9600, 7400, 0]::numeric[] THEN
        RAISE EXCEPTION 'Monthly revenue mismatch';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM tutoring.group_attendance
        WHERE title = 'Механика' AND expected_marks = 5
          AND present = 3 AND absent = 1 AND unmarked = 1
          AND attendance_pct = 75 AND coverage_pct = 80
    ) THEN
        RAISE EXCEPTION 'Late enrollment or missing mark mismatch';
    END IF;
    IF (SELECT array_agg(minutes_taught ORDER BY teacher_id) FROM tutoring.teacher_workload)
        IS DISTINCT FROM ARRAY[360, 120, 0]::bigint[] THEN
        RAISE EXCEPTION 'Teacher workload mismatch';
    END IF;
    BEGIN
        INSERT INTO tutoring.attendance (lesson_id, group_id, student_id, status)
        VALUES (1, 2, 4, 'present');
        RAISE EXCEPTION 'Cross-group attendance was accepted';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;
    RAISE NOTICE 'All portfolio checks passed';
END
$checks$;
