-- 02_schema.sql
-- Создание пользовательской схемы, таблиц, ключей и ограничений целостности (3НФ).
-- Выполнять в базе данных service_center_db.
\encoding UTF8
CREATE SCHEMA service_center;
SET search_path TO service_center, public;

CREATE TABLE clients (
    client_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name     VARCHAR(150) NOT NULL CHECK (char_length(btrim(full_name)) >= 2),
    phone         VARCHAR(30)  NOT NULL UNIQUE CHECK (char_length(btrim(phone)) >= 5),
    email         VARCHAR(150) UNIQUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE devices (
    device_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id     BIGINT       NOT NULL REFERENCES clients (client_id)
                  ON UPDATE CASCADE ON DELETE RESTRICT,
    device_type   VARCHAR(60)  NOT NULL CHECK (char_length(btrim(device_type)) >= 2),
    brand         VARCHAR(80)  NOT NULL CHECK (char_length(btrim(brand)) >= 1),
    model         VARCHAR(100) NOT NULL CHECK (char_length(btrim(model)) >= 1),
    serial_number VARCHAR(100) NOT NULL UNIQUE CHECK (char_length(btrim(serial_number)) >= 3),
    notes         TEXT
);

CREATE TABLE employees (
    employee_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name     VARCHAR(150) NOT NULL CHECK (char_length(btrim(full_name)) >= 2),
    role_title    VARCHAR(80)  NOT NULL CHECK (char_length(btrim(role_title)) >= 2),
    phone         VARCHAR(30)  NOT NULL UNIQUE,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    hired_at      DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE service_statuses (
    status_id     SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code          VARCHAR(30)  NOT NULL UNIQUE CHECK (code IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    name          VARCHAR(60)  NOT NULL UNIQUE,
    is_final      BOOLEAN      NOT NULL DEFAULT FALSE
);

CREATE TABLE repair_orders (
    order_id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id            BIGINT         NOT NULL REFERENCES devices (device_id)
                         ON UPDATE CASCADE ON DELETE RESTRICT,
    employee_id          BIGINT         NOT NULL REFERENCES employees (employee_id)
                         ON UPDATE CASCADE ON DELETE RESTRICT,
    status_id            SMALLINT       NOT NULL REFERENCES service_statuses (status_id)
                         ON UPDATE CASCADE ON DELETE RESTRICT,
    accepted_at          TIMESTAMPTZ    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    planned_completion_at TIMESTAMPTZ,
    completed_at         TIMESTAMPTZ,
    problem_description  TEXT           NOT NULL CHECK (char_length(btrim(problem_description)) >= 3),

    CONSTRAINT chk_order_planned_after_accepted
        CHECK (planned_completion_at IS NULL OR planned_completion_at >= accepted_at),
    CONSTRAINT chk_order_completed_after_accepted
        CHECK (completed_at IS NULL OR completed_at >= accepted_at)
);

CREATE TABLE services (
    service_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code          VARCHAR(40)    NOT NULL UNIQUE,
    name          VARCHAR(150)   NOT NULL UNIQUE CHECK (char_length(btrim(name)) >= 2),
    current_price NUMERIC(12, 2) NOT NULL CHECK (current_price >= 0),
    is_active     BOOLEAN        NOT NULL DEFAULT TRUE
);

CREATE TABLE order_items (
    order_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id      BIGINT         NOT NULL REFERENCES repair_orders (order_id)
                  ON UPDATE CASCADE ON DELETE CASCADE,
    service_id    BIGINT         NOT NULL REFERENCES services (service_id)
                  ON UPDATE CASCADE ON DELETE RESTRICT,
    quantity      INTEGER        NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price    NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),

    CONSTRAINT uq_order_service UNIQUE (order_id, service_id)
);