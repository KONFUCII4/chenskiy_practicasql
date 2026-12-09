-- 06_benchmark_data.sql
-- Нагрузочный набор данных: доводит число заказов до >= 10 000.

SET search_path TO service_center, public;

WITH existing_cnt AS (
    SELECT COUNT(*) AS cnt FROM repair_orders
),
to_add AS (
    SELECT GREATEST(10000 - cnt, 0) AS needed
    FROM existing_cnt
),
inserted_orders AS (
    INSERT INTO repair_orders (
        device_id, employee_id, status_id,
        accepted_at, planned_completion_at, completed_at, problem_description
    )
    SELECT
        ((g - 1) % 35) + 1,
        ((g - 1) % 4) + 1,
        st.status_id,
        acc_ts,
        acc_ts + INTERVAL '3 days',
        CASE WHEN st.code = 'completed' THEN acc_ts + INTERVAL '2 days' ELSE NULL END,
        'Нагрузочный заказ #' || g
    FROM to_add ta
    CROSS JOIN LATERAL generate_series(1, ta.needed) AS g
    CROSS JOIN LATERAL (
        SELECT
            TIMESTAMPTZ '2025-01-01 08:00:00+03' + ((g * 37) % 650 || ' days')::interval
                + ((g * 13) % 12 || ' hours')::interval AS acc_ts,
            CASE (g % 4)
                WHEN 0 THEN 'completed'
                WHEN 1 THEN 'in_progress'
                WHEN 2 THEN 'accepted'
                ELSE 'cancelled'
            END AS st_code
    ) AS calc
    JOIN service_statuses st ON st.code = calc.st_code
    RETURNING order_id
)
INSERT INTO order_items (order_id, service_id, quantity, unit_price)
SELECT
    io.order_id,
    ((io.order_id - 1) % 10) + 1,
    1,
    s.current_price
FROM inserted_orders io
JOIN services s ON s.service_id = ((io.order_id - 1) % 10) + 1;

ANALYZE;