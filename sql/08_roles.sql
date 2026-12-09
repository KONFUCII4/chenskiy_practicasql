-- 08_roles.sql
-- Настройка ролей оператора и наблюдателя и разграничение прав доступа.
-- Пароли ролям задаются отдельно локально после выполнения скрипта (не хранить пароли в коде).

-- Создание прикладных ролей с запретом повышенных полномочий
CREATE ROLE sc_operator LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
CREATE ROLE sc_observer LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;

-- Переключаемся в целевую базу данных
\connect service_center_db

-- Ограничиваем права PUBLIC на схему и таблицы в рамках БД
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

-- Наблюдатель: только подключение, USAGE схемы и SELECT всех рабочих таблиц
GRANT CONNECT ON DATABASE service_center_db TO sc_observer;
GRANT USAGE ON SCHEMA service_center TO sc_observer;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_observer;

-- Оператор: подключение, USAGE схемы, SELECT рабочих таблиц,
-- INSERT и UPDATE на заказы и их позиции + доступ к последовательностям (IDENTITY)
GRANT CONNECT ON DATABASE service_center_db TO sc_operator;
GRANT USAGE ON SCHEMA service_center TO sc_operator;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_operator;
GRANT INSERT, UPDATE ON TABLE service_center.repair_orders, service_center.order_items TO sc_operator;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA service_center TO sc_operator;

-- Явно фиксируем отсутствие DELETE и лишних прав на справочники/клиентов/сотрудников
REVOKE INSERT, UPDATE, DELETE ON TABLE
    service_center.clients,
    service_center.devices,
    service_center.employees,
    service_center.services,
    service_center.service_statuses
FROM sc_operator;
REVOKE DELETE ON TABLE service_center.repair_orders, service_center.order_items FROM sc_operator;
```[cite: 4, 13]

### Повторный запуск проверки ролей

После сохранения `sql/08_roles.sql` выполни в терминале:

```bash
export PGCLIENTENCODING=UTF8
psql -U postgres -d postgres -f sql/08_roles.sql

read -s -p "Пароль для sc_operator: " OP_PASS && echo
read -s -p "Пароль для sc_observer: " OB_PASS && echo

psql -U postgres -d postgres -c "ALTER ROLE sc_operator WITH PASSWORD '$OP_PASS';"
psql -U postgres -d postgres -c "ALTER ROLE sc_observer WITH PASSWORD '$OB_PASS';"

psql -U postgres -d postgres -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolcanlogin
FROM pg_roles
WHERE rolname IN ('sc_operator', 'sc_observer')
ORDER BY rolname;
"

PGPASSWORD="$OB_PASS" psql -U sc_observer -d service_center_db -c "
SET search_path TO service_center, public;
SELECT COUNT(*) AS clients_cnt FROM clients;
"
PGPASSWORD="$OB_PASS" psql -U sc_observer -d service_center_db -c "
SET search_path TO service_center, public;
INSERT INTO services (code, name, current_price) VALUES ('SRV-TEST', 'Тест', 100.00);
"

PGPASSWORD="$OP_PASS" psql -U sc_operator -d service_center_db -c "
SET search_path TO service_center, public;
SELECT COUNT(*) AS orders_cnt FROM repair_orders;
BEGIN;
INSERT INTO repair_orders (device_id, employee_id, status_id, problem_description)
SELECT 1, 1, status_id, 'Проверка прав оператора'
FROM service_statuses WHERE code = 'accepted';
ROLLBACK;
"
PGPASSWORD="$OP_PASS" psql -U sc_operator -d service_center_db -c "
SET search_path TO service_center, public;
DELETE FROM repair_orders WHERE order_id = -1;
"

unset OP_PASS OB_PASS
```[cite: 4, 13, 14]

При проверках `sc_observer` на `INSERT` и `sc_operator` на `DELETE` должен вернуться отказ в доступе (`permission denied`), а `SELECT` и разрешённые `INSERT`/`UPDATE` у оператора — пройти.