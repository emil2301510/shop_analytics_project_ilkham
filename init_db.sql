-- ===== ЧАСТЬ 1: СОЗДАНИЕ ТАБЛИЦ =====

DROP TABLE IF EXISTS time_logs CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS positions CASCADE;
DROP TABLE IF EXISTS leave_requests CASCADE;

-- Таблица отделов
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(100),
    budget NUMERIC(12,2)
);

-- Таблица должностей
CREATE TABLE positions (
    position_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    salary_grade INT,
    hourly_rate NUMERIC(8,2)
);

-- Таблица сотрудников
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    department_id INTEGER REFERENCES departments(department_id),
    position_id INTEGER REFERENCES positions(position_id),
    full_name VARCHAR(255) NOT NULL,
    hire_date DATE NOT NULL,
    email VARCHAR(255),
    status VARCHAR(50) DEFAULT 'active'
);

-- Таблица учёта рабочего времени
CREATE TABLE time_logs (
    log_id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employees(employee_id) ON DELETE CASCADE,
    work_date DATE NOT NULL,
    check_in TIME,
    check_out TIME,
    hours_worked NUMERIC(5,2),
    overtime_hours NUMERIC(5,2) DEFAULT 0,
    log_type VARCHAR(50) DEFAULT 'work'
);

-- Таблица заявок на отпуск/больничный
CREATE TABLE leave_requests (
    leave_id SERIAL PRIMARY KEY,
    employee_id INTEGER REFERENCES employees(employee_id) ON DELETE CASCADE,
    leave_type VARCHAR(50),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    days_count INT,
    status VARCHAR(50) DEFAULT 'pending',
    approved_by VARCHAR(255)
);

-- ===== ЧАСТЬ 2: ВСТАВКА ДАННЫХ =====

INSERT INTO departments (name, location, budget) VALUES
('Разработка', 'Алматы', 5000000.00),
('Маркетинг', 'Алматы', 2000000.00),
('HR', 'Астана', 1500000.00),
('Финансы', 'Алматы', 3000000.00),
('Продажи', 'Шымкент', 2500000.00),
('Поддержка', 'Алматы', 1800000.00);

INSERT INTO positions (title, salary_grade, hourly_rate) VALUES
('Junior Developer', 1, 2500.00),
('Middle Developer', 2, 4000.00),
('Senior Developer', 3, 6000.00),
('Team Lead', 4, 8000.00),
('Marketing Manager', 3, 5000.00),
('HR Specialist', 2, 3500.00),
('Financial Analyst', 3, 5500.00),
('Sales Manager', 2, 4500.00),
('Support Agent', 1, 2000.00),
('Director', 5, 12000.00);

INSERT INTO employees (department_id, position_id, full_name, hire_date, email, status) VALUES
(1, 3, 'Ильхам Рахимов', '2022-03-15', 'ilkham@company.kz', 'active'),
(1, 2, 'Алия Сейткали', '2023-01-10', 'aliya@company.kz', 'active'),
(1, 1, 'Данияр Ахметов', '2024-06-01', 'daniyar@company.kz', 'active'),
(2, 5, 'Мария Козлова', '2021-09-20', 'maria@company.kz', 'active'),
(3, 6, 'Айгерим Бекова', '2023-04-15', 'aigеrim@company.kz', 'active'),
(4, 7, 'Нурлан Асанов', '2020-11-30', 'nurlan@company.kz', 'active'),
(5, 8, 'Бауыржан Ержан', '2022-07-12', 'bauyr@company.kz', 'active'),
(6, 9, 'Анна Петрова', '2024-01-15', 'anna@company.kz', 'active'),
(1, 4, 'Санжар Ибрагимов', '2019-05-20', 'sanzhar@company.kz', 'active'),
(1, 1, 'Азиз Каримов', '2025-02-01', 'aziz@company.kz', 'active');

-- ===== ГЕНЕРАЦИЯ 1000 ЗАПИСЕЙ РАБОЧЕГО ВРЕМЕНИ =====

DO $$
DECLARE
    i INT;
    eid INT;
    wdate DATE;
    checkin TIME;
    hours NUMERIC;
    overtime NUMERIC;
    log_types VARCHAR[] := ARRAY['work','work','work','work','remote'];
BEGIN
    FOR i IN 1..1000 LOOP
        eid := floor(random() * 10 + 1)::int;
        wdate := date '2026-01-01' + floor(random() * 110)::int;
        checkin := TIME '08:00' + (floor(random() * 60) || ' minutes')::interval;
        hours := round((random() * 4 + 6)::numeric, 2);
        overtime := CASE WHEN hours > 8 THEN round((hours - 8)::numeric, 2) ELSE 0 END;

        INSERT INTO time_logs (employee_id, work_date, check_in, check_out, hours_worked, overtime_hours, log_type)
        VALUES (
            eid, wdate, checkin,
            checkin + (hours || ' hours')::interval,
            hours, overtime,
            log_types[floor(random() * 5 + 1)::int]
        );
    END LOOP;
END $$;

-- Генерация 200 заявок на отпуск/больничный
DO $$
DECLARE
    i INT;
    eid INT;
    sdate DATE;
    days INT;
    ltypes VARCHAR[] := ARRAY['Отпуск','Больничный','Отгул','Учебный отпуск'];
    statuses VARCHAR[] := ARRAY['approved','pending','rejected','approved'];
BEGIN
    FOR i IN 1..200 LOOP
        eid := floor(random() * 10 + 1)::int;
        sdate := date '2026-01-01' + floor(random() * 100)::int;
        days := floor(random() * 14 + 1)::int;

        INSERT INTO leave_requests (employee_id, leave_type, start_date, end_date, days_count, status)
        VALUES (
            eid,
            ltypes[floor(random() * 4 + 1)::int],
            sdate, sdate + days,
            days,
            statuses[floor(random() * 4 + 1)::int]
        );
    END LOOP;
END $$;