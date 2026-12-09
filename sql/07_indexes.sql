-- 07_indexes.sql
-- Дополнительные индексы I01-I03 для оптимизации типовых запросов.

SET search_path TO service_center, public;

-- I01: Индекс по внешнему ключу order_items.order_id для соединения и расчёта стоимости заказов.
CREATE INDEX idx_order_items_order_id
    ON order_items (order_id);

-- I02: Индекс по дате приёма заказа repair_orders.accepted_at для выборок за период и сортировки.
CREATE INDEX idx_repair_orders_accepted_at
    ON repair_orders (accepted_at);

-- I03: Составной индекс по статусу и дате приёма заказа для фильтрации по статусу и периоду.
CREATE INDEX idx_repair_orders_status_accepted_at
    ON repair_orders (status_id, accepted_at);

ANALYZE;