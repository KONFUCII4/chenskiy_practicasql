-- 04_queries.sql
-- Обязательные SQL-запросы выборки Q01-Q10.
\encoding UTF8
SET search_path TO service_center, public;

-- Q01: Получить активные заказы за заданный период с сортировкой по дате.
SELECT
    ro.order_id,
    ro.accepted_at,
    ro.planned_completion_at,
    ss.name AS status_name,
    ro.problem_description
FROM repair_orders ro
JOIN service_statuses ss ON ss.status_id = ro.status_id
WHERE ss.is_final = FALSE
  AND ro.accepted_at >= TIMESTAMPTZ '2026-10-01 00:00:00+03'
  AND ro.accepted_at <  TIMESTAMPTZ '2026-12-01 00:00:00+03'
ORDER BY ro.accepted_at ASC, ro.order_id ASC;

-- Q02: Найти клиента или устройство по части наименования/имени.
SELECT
    c.client_id,
    c.full_name AS client_name,
    c.phone,
    d.device_id,
    d.device_type,
    d.brand,
    d.model,
    d.serial_number
FROM clients c
LEFT JOIN devices d ON d.client_id = c.client_id
WHERE c.full_name ILIKE '%Клиент Тестовый 1%'
   OR d.model ILIKE '%Model-1%'
   OR d.brand ILIKE '%Lenovo%'
ORDER BY c.client_id, d.device_id;

-- Q03: Вывести заказы с данными клиента, устройства и ответственного сотрудника.
SELECT
    ro.order_id,
    ro.accepted_at,
    ss.name AS status_name,
    c.full_name AS client_name,
    c.phone AS client_phone,
    d.device_type,
    d.brand,
    d.model,
    e.full_name AS employee_name
FROM repair_orders ro
JOIN devices d          ON d.device_id = ro.device_id
JOIN clients c          ON c.client_id = d.client_id
JOIN employees e        ON e.employee_id = ro.employee_id
JOIN service_statuses ss ON ss.status_id = ro.status_id
ORDER BY ro.order_id;

-- Q04: Вывести всех клиентов, включая тех, у кого нет заказов, с количеством заказов.
SELECT
    c.client_id,
    c.full_name,
    c.phone,
    COUNT(ro.order_id) AS orders_count
FROM clients c
LEFT JOIN devices d       ON d.client_id = c.client_id
LEFT JOIN repair_orders ro ON ro.device_id = d.device_id
GROUP BY c.client_id, c.full_name, c.phone
ORDER BY orders_count DESC, c.client_id ASC;

-- Q05: Рассчитать стоимость каждого заказа с учётом количества и цены позиций.
SELECT
    ro.order_id,
    ss.name AS status_name,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0.00) AS total_amount
FROM repair_orders ro
JOIN service_statuses ss ON ss.status_id = ro.status_id
LEFT JOIN order_items oi    ON oi.order_id = ro.order_id
GROUP BY ro.order_id, ss.name
ORDER BY ro.order_id;

-- Q06: Найти сотрудников, обработавших не менее заданного количества завершённых заказов.
SELECT
    e.employee_id,
    e.full_name,
    e.role_title,
    COUNT(ro.order_id) AS completed_orders_count
FROM employees e
JOIN repair_orders ro   ON ro.employee_id = e.employee_id
JOIN service_statuses ss ON ss.status_id = ro.status_id
WHERE ss.code = 'completed'
GROUP BY e.employee_id, e.full_name, e.role_title
HAVING COUNT(ro.order_id) >= 5
ORDER BY completed_orders_count DESC, e.employee_id;

-- Q07: Найти заказы, стоимость которых превышает среднюю стоимость заказов с позициями.
WITH order_totals AS (
    SELECT
        oi.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM order_items oi
    GROUP BY oi.order_id
),
avg_total AS (
    SELECT AVG(order_total) AS avg_order_total
    FROM order_totals
)
SELECT
    ot.order_id,
    ot.order_total,
    ROUND(at.avg_order_total, 2) AS avg_order_total
FROM order_totals ot
CROSS JOIN avg_total at
WHERE ot.order_total > at.avg_order_total
ORDER BY ot.order_total DESC, ot.order_id;

-- Q08: Вывести просроченные незавершённые заказы.
SELECT
    ro.order_id,
    ro.accepted_at,
    ro.planned_completion_at,
    ss.name AS status_name,
    ro.problem_description
FROM repair_orders ro
JOIN service_statuses ss ON ss.status_id = ro.status_id
WHERE ss.is_final = FALSE
  AND ro.planned_completion_at IS NOT NULL
  AND ro.planned_completion_at < CURRENT_TIMESTAMP
ORDER BY ro.planned_completion_at ASC, ro.order_id;

-- Q09: Сформировать список наиболее востребованных услуг с ограничением количества строк.
SELECT
    s.service_id,
    s.code,
    s.name,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity
FROM services s
LEFT JOIN order_items oi ON oi.service_id = s.service_id
GROUP BY s.service_id, s.code, s.name
ORDER BY total_quantity DESC, s.service_id ASC
LIMIT 5;

-- Q10: Сформировать сводку по заказам за выбранный месяц: количество по статусам и стоимость завершённых заказов.
SELECT
    COUNT(*) FILTER (WHERE ss.code = 'accepted')    AS accepted_count,
    COUNT(*) FILTER (WHERE ss.code = 'in_progress') AS in_progress_count,
    COUNT(*) FILTER (WHERE ss.code = 'completed')   AS completed_count,
    COUNT(*) FILTER (WHERE ss.code = 'cancelled')   AS cancelled_count,
    COALESCE(
        SUM(oi.quantity * oi.unit_price) FILTER (WHERE ss.code = 'completed'),
        0.00
    ) AS completed_revenue
FROM repair_orders ro
JOIN service_statuses ss ON ss.status_id = ro.status_id
LEFT JOIN order_items oi    ON oi.order_id = ro.order_id
WHERE ro.accepted_at >= TIMESTAMPTZ '2026-11-01 00:00:00+03'
  AND ro.accepted_at <  TIMESTAMPTZ '2026-12-01 00:00:00+03';