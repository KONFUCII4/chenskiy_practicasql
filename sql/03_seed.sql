-- 03_seed.sql
-- Демонстрационный набор данных (вымышленные данные).
\encoding UTF8
SET search_path TO service_center, public;

INSERT INTO service_statuses (code, name, is_final) VALUES
    ('accepted',    'Принят',      FALSE),
    ('in_progress', 'В работе',    FALSE),
    ('completed',   'Завершён',  TRUE),
    ('cancelled',   'Отменён',     TRUE);

-- 22 клиента (включая клиента без устройств и заказов)
INSERT INTO clients (full_name, phone, email, created_at)
SELECT
    'Клиент Тестовый ' || g,
    '+7900100' || lpad(g::text, 4, '0'),
    'client' || g || '@example.test',
    TIMESTAMPTZ '2026-09-01 10:00:00+03' + (g || ' days')::interval
FROM generate_series(1, 22) AS g;

-- 5 сотрудников (5-й сотрудник намеренно остаётся без назначенных заказов)
INSERT INTO employees (full_name, role_title, phone, is_active, hired_at) VALUES
    ('Иванов Алексей Петрович',   'Старший инженер', '+79002000001', TRUE,  DATE '2024-03-10'),
    ('Смирнова Мария Игоревна',   'Инженер по ремонту','+79002000002', TRUE,  DATE '2024-07-01'),
    ('Кузнецов Дмитрий Сергеевич','Мастер-диагност', '+79002000003', TRUE,  DATE '2025-01-15'),
    ('Попова Елена Викторовна',   'Инженер по ремонту','+79002000004', TRUE,  DATE '2025-05-20'),
    ('Соколов Артём Олегович',    'Стажёр-техник',   '+79002000005', TRUE,  DATE '2026-10-01');

-- 10 услуг с разными ценами
INSERT INTO services (code, name, current_price, is_active) VALUES
    ('SRV-01', 'Диагностика устройства',        800.00,  TRUE),
    ('SRV-02', 'Чистка от пыли и термопаста',  1800.00,  TRUE),
    ('SRV-03', 'Замена дисплейного модуля',   6500.00,  TRUE),
    ('SRV-04', 'Замена аккумулятора',           2900.00,  TRUE),
    ('SRV-05', 'Переустановка ОС и драйверов',  2200.00,  TRUE),
    ('SRV-06', 'Ремонт разъёма питания',        2400.00,  TRUE),
    ('SRV-07', 'Восстановление данных',         4500.00,  TRUE),
    ('SRV-08', 'Пайка элементов платы',         5200.00,  TRUE),
    ('SRV-09', 'Замена клавиатуры ноутбука',    3100.00,  TRUE),
    ('SRV-10', 'Настройка ПО и антивируса',     1500.00,  TRUE);

-- 35 устройств у клиентов 1..20 (у части клиентов по несколько устройств; клиент 21 и 22 без устройств)
INSERT INTO devices (client_id, device_type, brand, model, serial_number, notes)
SELECT
    ((g - 1) % 20) + 1,
    CASE (g % 4)
        WHEN 0 THEN 'Ноутбук'
        WHEN 1 THEN 'Смартфон'
        WHEN 2 THEN 'Планшет'
        ELSE 'Моноблок'
    END,
    CASE (g % 5)
        WHEN 0 THEN 'Lenovo'
        WHEN 1 THEN 'Apple'
        WHEN 2 THEN 'ASUS'
        WHEN 3 THEN 'Samsung'
        ELSE 'Xiaomi'
    END,
    'Model-' || g,
    'SN-DEMO-' || lpad(g::text, 5, '0'),
    'Устройство для демонстрации #' || g
FROM generate_series(1, 35) AS g;

-- 60 заказов на устройства 1..30 (с разными статусами, датами и сотрудниками 1..4)
INSERT INTO repair_orders (
    device_id, employee_id, status_id,
    accepted_at, planned_completion_at, completed_at, problem_description
)
SELECT
    ((g - 1) % 30) + 1,
    ((g - 1) % 4) + 1,
    st.status_id,
    acc_ts,
    acc_ts + INTERVAL '3 days',
    CASE WHEN st.code = 'completed' THEN acc_ts + INTERVAL '2 days' ELSE NULL END,
    'Неисправность по заказу #' || g
FROM generate_series(1, 60) AS g
CROSS JOIN LATERAL (
    SELECT
        TIMESTAMPTZ '2026-10-01 09:00:00+03' + (g * 18 || ' hours')::interval AS acc_ts,
        CASE
            WHEN g <= 25 THEN 'completed'
            WHEN g <= 40 THEN 'in_progress'
            WHEN g <= 52 THEN 'accepted'
            ELSE 'cancelled'
        END AS st_code
) AS calc
JOIN service_statuses st ON st.code = calc.st_code;

-- Сделаем часть активных заказов заведомо просроченными (плановая дата в прошлом, статус не финальный)
UPDATE repair_orders
SET
    accepted_at = TIMESTAMPTZ '2026-11-01 10:00:00+03',
    planned_completion_at = TIMESTAMPTZ '2026-11-05 18:00:00+03',
    completed_at = NULL
WHERE order_id IN (26, 27, 28, 41, 42);

-- 120 позиций заказов (по 2 позиции на каждый из 60 заказов)
INSERT INTO order_items (order_id, service_id, quantity, unit_price)
SELECT
    o.order_id,
    s.service_id,
    ((o.order_id + idx) % 2) + 1,
    s.current_price
FROM repair_orders o
CROSS JOIN LATERAL (VALUES (1), (2)) AS t(idx)
JOIN services s ON s.service_id = (((o.order_id * 2 + idx) - 1) % 10) + 1;