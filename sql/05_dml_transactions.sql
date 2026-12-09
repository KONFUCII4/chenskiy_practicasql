-- 05_dml_transactions.sql
-- Операции изменения данных и транзакции D01-D04.
\encoding UTF8
SET search_path TO service_center, public;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT.
BEGIN;

WITH new_order AS (
    INSERT INTO repair_orders (
        device_id, employee_id, status_id,
        accepted_at, planned_completion_at, completed_at, problem_description
    )
    SELECT
        1,
        1,
        status_id,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP + INTERVAL '2 days',
        NULL,
        'Тестовый заказ D01: не включается'
    FROM service_statuses
    WHERE code = 'accepted'
    RETURNING order_id
)
INSERT INTO order_items (order_id, service_id, quantity, unit_price)
SELECT
    no.order_id,
    s.service_id,
    1,
    s.current_price
FROM new_order no
JOIN services s ON s.code IN ('SRV-01', 'SRV-05');

COMMIT;

-- D02: Изменить статус тестового заказа на "Завершён" и проставить фактическую дату завершения.
BEGIN;

UPDATE repair_orders
SET
    status_id = (SELECT status_id FROM service_statuses WHERE code = 'completed'),
    completed_at = CURRENT_TIMESTAMP
WHERE problem_description = 'Тестовый заказ D01: не включается';

COMMIT;

-- D03: Удалить тестовую запись с соблюдением ссылочной целостности (ON DELETE CASCADE на order_items).
BEGIN;

DELETE FROM repair_orders
WHERE problem_description = 'Тестовый заказ D01: не включается';

COMMIT;

-- D04: Выполнить изменение в транзакции с ROLLBACK и убедиться, что исходные данные сохранены.
BEGIN;

UPDATE services
SET current_price = current_price * 2
WHERE code = 'SRV-01';

-- Внутри транзакции цена изменена, но после ROLLBACK изменения отменяются:
ROLLBACK;

-- Проверка сохранения исходной цены услуги SRV-01:
SELECT code, name, current_price FROM services WHERE code = 'SRV-01';