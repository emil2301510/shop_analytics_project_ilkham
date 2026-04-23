-- ===== БЛОК 1: ПРОСТЫЕ SELECT + WHERE (5 шт) =====

-- 1. Все сотрудники
SELECT * FROM employees ORDER BY hire_date;

-- 2. Активные сотрудники
SELECT full_name, email, hire_date FROM employees
WHERE status = 'active' ORDER BY hire_date;

-- 3. Записи с переработкой
SELECT e.full_name, t.work_date, t.hours_worked, t.overtime_hours
FROM time_logs t
JOIN employees e ON t.employee_id = e.employee_id
WHERE t.overtime_hours > 0
ORDER BY t.overtime_hours DESC;

-- 4. Заявки на больничный
SELECT e.full_name, l.start_date, l.end_date, l.days_count, l.status
FROM leave_requests l
JOIN employees e ON l.employee_id = e.employee_id
WHERE l.leave_type = 'Больничный'
ORDER BY l.start_date;

-- 5. Сотрудники отдела разработки
SELECT e.full_name, p.title, e.hire_date
FROM employees e
JOIN positions p ON e.position_id = p.position_id
JOIN departments d ON e.department_id = d.department_id
WHERE d.name = 'Разработка';

-- ===== БЛОК 2: АГРЕГАЦИИ GROUP BY + HAVING (5 шт) =====

-- 6. Среднее рабочее время по сотрудникам
SELECT e.full_name, ROUND(AVG(t.hours_worked),2) AS avg_hours
FROM employees e
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY e.full_name ORDER BY avg_hours DESC;

-- 7. Общее количество переработок по отделам
SELECT d.name, ROUND(SUM(t.overtime_hours),2) AS total_overtime
FROM departments d
JOIN employees e ON d.department_id = e.department_id
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY d.name ORDER BY total_overtime DESC;

-- 8. Количество больничных по сотрудникам
SELECT e.full_name, COUNT(*) AS sick_days
FROM employees e
JOIN leave_requests l ON e.employee_id = l.employee_id
WHERE l.leave_type = 'Больничный'
GROUP BY e.full_name ORDER BY sick_days DESC;

-- 9. Сотрудники с более чем 5 переработками
SELECT e.full_name, COUNT(*) AS overtime_count
FROM employees e
JOIN time_logs t ON e.employee_id = t.employee_id
WHERE t.overtime_hours > 0
GROUP BY e.full_name
HAVING COUNT(*) > 5
ORDER BY overtime_count DESC;

-- 10. Количество заявок по типу
SELECT leave_type, COUNT(*) AS count,
       SUM(days_count) AS total_days
FROM leave_requests
GROUP BY leave_type ORDER BY count DESC;

-- ===== БЛОК 3: JOIN (10 шт) =====

-- 11. Полная информация о сотрудниках
SELECT e.full_name, d.name AS department,
       p.title AS position, p.hourly_rate,
       e.hire_date, e.status
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN positions p ON e.position_id = p.position_id
ORDER BY d.name;

-- 12. Рабочее время с именем сотрудника и отделом
SELECT e.full_name, d.name AS department,
       t.work_date, t.hours_worked, t.overtime_hours, t.log_type
FROM time_logs t
JOIN employees e ON t.employee_id = e.employee_id
JOIN departments d ON e.department_id = d.department_id
ORDER BY t.work_date DESC LIMIT 20;

-- 13. Зарплата сотрудников за апрель 2026
SELECT e.full_name, p.hourly_rate,
       SUM(t.hours_worked) AS total_hours,
       ROUND(SUM(t.hours_worked) * p.hourly_rate, 2) AS salary
FROM employees e
JOIN positions p ON e.position_id = p.position_id
JOIN time_logs t ON e.employee_id = t.employee_id
WHERE t.work_date BETWEEN '2026-04-01' AND '2026-04-30'
GROUP BY e.full_name, p.hourly_rate
ORDER BY salary DESC;

-- 14. Отделы с бюджетом и количеством сотрудников
SELECT d.name, d.budget, d.location,
       COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.name, d.budget, d.location
ORDER BY d.budget DESC;

-- 15. Заявки на отпуск с именем сотрудника
SELECT e.full_name, d.name AS department,
       l.leave_type, l.start_date, l.end_date,
       l.days_count, l.status
FROM leave_requests l
JOIN employees e ON l.employee_id = e.employee_id
JOIN departments d ON e.department_id = d.department_id
ORDER BY l.start_date;

-- 16. Топ сотрудников по переработкам
SELECT e.full_name, d.name AS department,
       ROUND(SUM(t.overtime_hours),2) AS total_overtime
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY e.full_name, d.name
ORDER BY total_overtime DESC LIMIT 5;

-- 17. Удалённая работа по сотрудникам
SELECT e.full_name, COUNT(*) AS remote_days
FROM time_logs t
JOIN employees e ON t.employee_id = e.employee_id
WHERE t.log_type = 'remote'
GROUP BY e.full_name ORDER BY remote_days DESC;

-- 18. Средняя часовая ставка по отделам
SELECT d.name, ROUND(AVG(p.hourly_rate),2) AS avg_rate
FROM departments d
JOIN employees e ON d.department_id = e.department_id
JOIN positions p ON e.position_id = p.position_id
GROUP BY d.name ORDER BY avg_rate DESC;

-- 19. Сотрудники со стажем более 3 лет
SELECT full_name, hire_date,
       EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date))::int AS years
FROM employees
WHERE hire_date < CURRENT_DATE - INTERVAL '3 years'
ORDER BY hire_date;

-- 20. Одобренные заявки на отпуск
SELECT e.full_name, l.leave_type,
       l.start_date, l.end_date, l.days_count
FROM leave_requests l
JOIN employees e ON l.employee_id = e.employee_id
WHERE l.status = 'approved'
ORDER BY l.start_date;

-- ===== БЛОК 4: ОКОННЫЕ ФУНКЦИИ (5 шт) =====

-- 21. Ранг сотрудников по переработкам
SELECT e.full_name,
       ROUND(SUM(t.overtime_hours),2) AS total_overtime,
       RANK() OVER (ORDER BY SUM(t.overtime_hours) DESC) AS rank
FROM employees e
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY e.full_name;

-- 22. Накопительные часы по дням
SELECT work_date,
       SUM(hours_worked) AS daily_hours,
       SUM(SUM(hours_worked)) OVER (ORDER BY work_date) AS cumulative_hours
FROM time_logs GROUP BY work_date ORDER BY work_date;

-- 23. % изменение рабочих часов по месяцам
SELECT DATE_TRUNC('month', work_date) AS month,
       ROUND(SUM(hours_worked),2) AS hours,
       LAG(ROUND(SUM(hours_worked),2)) OVER (
           ORDER BY DATE_TRUNC('month', work_date)
       ) AS prev_month,
       ROUND((SUM(hours_worked) - LAG(SUM(hours_worked)) OVER (
           ORDER BY DATE_TRUNC('month', work_date))) * 100.0
           / NULLIF(LAG(SUM(hours_worked)) OVER (
           ORDER BY DATE_TRUNC('month', work_date)),0), 2) AS pct_change
FROM time_logs GROUP BY month ORDER BY month;

-- 24. Ранг сотрудников по часам внутри отдела
SELECT e.full_name, d.name AS department,
       ROUND(SUM(t.hours_worked),2) AS total_hours,
       RANK() OVER (
           PARTITION BY d.department_id
           ORDER BY SUM(t.hours_worked) DESC
       ) AS dept_rank
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY e.full_name, d.name, d.department_id;

-- 25. Скользящее среднее рабочих часов за 7 дней
SELECT work_date,
       ROUND(AVG(hours_worked),2) AS avg_hours,
       ROUND(AVG(AVG(hours_worked)) OVER (
           ORDER BY work_date
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ),2) AS rolling_7d
FROM time_logs GROUP BY work_date ORDER BY work_date;

-- ===== БЛОК 5: ПОДЗАПРОСЫ И CTE (5 шт) =====

-- 26. Сотрудники с часами выше среднего
SELECT e.full_name, ROUND(SUM(t.hours_worked),2) AS total_hours
FROM employees e
JOIN time_logs t ON e.employee_id = t.employee_id
GROUP BY e.full_name
HAVING SUM(t.hours_worked) > (
    SELECT AVG(total) FROM (
        SELECT SUM(hours_worked) AS total
        FROM time_logs GROUP BY employee_id
    ) sub
);

-- 27. CTE: Топ-3 сотрудника по часам
WITH hours_ranked AS (
    SELECT e.full_name, ROUND(SUM(t.hours_worked),2) AS total_hours
    FROM employees e
    JOIN time_logs t ON e.employee_id = t.employee_id
    GROUP BY e.full_name
)
SELECT * FROM hours_ranked ORDER BY total_hours DESC LIMIT 3;

-- 28. CTE: Статистика по отделам
WITH dept_stats AS (
    SELECT d.name AS department,
           COUNT(DISTINCT e.employee_id) AS employees,
           ROUND(SUM(t.hours_worked),2) AS total_hours,
           ROUND(SUM(t.overtime_hours),2) AS total_overtime
    FROM departments d
    JOIN employees e ON d.department_id = e.department_id
    JOIN time_logs t ON e.employee_id = t.employee_id
    GROUP BY d.name
)
SELECT * FROM dept_stats ORDER BY total_hours DESC;

-- 29. Сотрудники без больничных
SELECT full_name FROM employees
WHERE employee_id NOT IN (
    SELECT employee_id FROM leave_requests
    WHERE leave_type = 'Больничный'
);

-- 30. CTE: Полный отчёт по сотрудникам
WITH full_report AS (
    SELECT e.full_name, d.name AS department,
           p.title AS position,
           ROUND(SUM(t.hours_worked),2) AS total_hours,
           ROUND(SUM(t.overtime_hours),2) AS overtime,
           ROUND(SUM(t.hours_worked) * p.hourly_rate,2) AS total_salary
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    JOIN positions p ON e.position_id = p.position_id
    JOIN time_logs t ON e.employee_id = t.employee_id
    GROUP BY e.full_name, d.name, p.title, p.hourly_rate
)
SELECT * FROM full_report ORDER BY total_salary DESC;