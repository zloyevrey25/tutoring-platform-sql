SELECT * FROM tutoring.monthly_revenue ORDER BY month;
SELECT * FROM tutoring.group_attendance ORDER BY group_id;
SELECT * FROM tutoring.teacher_workload ORDER BY load_rank, teacher_id;

-- Дополнительный отчёт: выручка по предмету, без ожидающих и неуспешных платежей.
SELECT s.title AS subject, coalesce(sum(p.amount_rub), 0) AS revenue_rub
FROM tutoring.subjects s
LEFT JOIN tutoring.groups g ON g.subject_id = s.subject_id
LEFT JOIN tutoring.payments p ON p.group_id = g.group_id AND p.status = 'settled'
GROUP BY s.subject_id, s.title
ORDER BY revenue_rub DESC, subject;
