-- test_negative_constraints.sql
-- Негативные проверки ограничений целостности A01-A04 (каждая в отдельной транзакции с ROLLBACK).
\encoding UTF8
SET search_path TO service_center, public;

-- A01: нарушение NOT NULL
BEGIN;
INSERT INTO clients (full_name, phone) VALUES (NULL, '+79990000001');
ROLLBACK;

-- A02: нарушение UNIQUE (дубликат телефона существующего клиента)
BEGIN;
INSERT INTO clients (full_name, phone) VALUES ('Дубль Тест', '+79001000001');
ROLLBACK;

-- A03: нарушение CHECK (отрицательная цена услуги)
BEGIN;
INSERT INTO services (code, name, current_price) VALUES ('SRV-ERR', 'Ошибка цены', -100.00);
ROLLBACK;

-- A04: нарушение FK (несуществующий client_id)
BEGIN;
INSERT INTO devices (client_id, device_type, brand, model, serial_number)
VALUES (999999, 'Смартфон', 'Test', 'X1', 'SN-ERR-001');
ROLLBACK;

-- A04: запрет удаления клиента при наличии связанных устройств (ON DELETE RESTRICT)
BEGIN;
DELETE FROM clients WHERE client_id = 1;
ROLLBACK;