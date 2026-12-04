BEGIN;
SET LOCAL search_path TO tutoring, public;

INSERT INTO teachers (display_name) VALUES ('Преподаватель 1'), ('Преподаватель 2'), ('Преподаватель 3');
INSERT INTO students (display_name)
SELECT 'Ученик ' || n FROM generate_series(1, 8) AS g(n) ORDER BY n;
INSERT INTO subjects (title) VALUES ('Математика'), ('Физика');
INSERT INTO groups (teacher_id, subject_id, title) VALUES
    (1, 1, 'Алгебра'), (1, 1, 'Геометрия'), (2, 2, 'Механика');

INSERT INTO enrollments (group_id, student_id, enrolled_on) VALUES
    (1, 1, '2026-01-05'), (1, 2, '2026-01-05'), (1, 3, '2026-01-05'),
    (2, 3, '2026-01-05'), (2, 4, '2026-01-05'), (2, 5, '2026-01-05'),
    (3, 6, '2026-01-05'), (3, 7, '2026-01-05'), (3, 8, '2026-02-02');

INSERT INTO lessons (group_id, starts_at, duration_min, status) VALUES
    (1, '2026-01-12 17:00', 60, 'held'),
    (2, '2026-01-14 17:00', 90, 'held'),
    (3, '2026-01-17 16:00', 60, 'held'),
    (1, '2026-01-19 17:00', 60, 'cancelled'),
    (1, '2026-02-09 17:00', 60, 'held'),
    (2, '2026-02-11 17:00', 90, 'held'),
    (3, '2026-02-14 16:00', 60, 'held'),
    (1, '2026-02-16 17:00', 60, 'held'),
    (3, '2026-03-14 16:00', 60, 'cancelled');

INSERT INTO attendance (lesson_id, group_id, student_id, status)
SELECT l.lesson_id, l.group_id, e.student_id,
       CASE WHEN (l.lesson_id + e.student_id) % 4 = 0 OR (l.lesson_id, e.student_id) = (7, 7) THEN 'absent' ELSE 'present' END
FROM lessons l
JOIN enrollments e ON e.group_id = l.group_id AND e.enrolled_on <= l.starts_at::date
WHERE l.status = 'held' AND (l.lesson_id, e.student_id) <> (7, 8);

INSERT INTO payments (group_id, student_id, paid_on, amount_rub, status) VALUES
    (1, 1, '2026-01-08', 2400, 'settled'),
    (1, 2, '2026-01-10', 2400, 'settled'),
    (2, 4, '2026-01-12', 3000, 'settled'),
    (3, 6, '2026-01-15', 1800, 'settled'),
    (3, 7, '2026-01-18', 1800, 'failed'),
    (1, 1, '2026-02-08', 2400, 'settled'),
    (1, 2, '2026-02-09', 2400, 'settled'),
    (2, 5, '2026-02-09', 3000, 'pending'),
    (3, 8, '2026-02-12', 2600, 'settled');

COMMIT;
