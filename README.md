# Инструкция по проверке учебного проекта «Сервисный центр»

Данная инструкция предназначена для проверки работоспособности базы данных, корректности ограничений, запросов, прав доступа и механизмов резервного копирования. 
Все команды выполняются в терминале (командной строке) с использованием утилиты `psql`.

---

## Подготовка окружения
1. Убедитесь, что сервер PostgreSQL запущен.
2. Откройте терминал и перейдите в корневую папку проекта (где находится папка `sql`).
3. Для корректного отображения кириллицы в Windows выполните команду:
   ```bash
   chcp 1251
## Шаг 1. Развертывание базы данных с нуля
Проверяем скрипты DDL и воспроизводимость.

Создаем базу данных и пользовательскую схему (выполняется в служебной базе postgres):

bash
psql -U postgres -d postgres -f sql/01_create_database.sql
psql -U postgres -d service_center_db -f sql/02_schema.sql

Проверяем, что схема и таблицы созданы:

bash
psql -U postgres -d service_center_db -c "\dt service_center.*"
(Ожидается: список из 7 таблиц)

Наполняем базу демонстрационными данными:

bash
psql -U postgres -d service_center_db -f sql/03_seed.sql
## Шаг 2. Проверка обязательных запросов (Q01–Q10)
Проверяем SELECT-запросы, JOIN, агрегации и сортировки.

Запускаем скрипт с запросами:

bash
psql -U postgres -d service_center_db -f sql/04_queries.sql
(В терминале поочередно выведутся результаты 10 запросов. Обратите внимание на Q04 — там должны быть клиенты с 0 заказов, и Q07 — CTE с поиском выше среднего).

## Шаг 3. Проверка транзакций (D01–D04)
Проверяем DML и работу COMMIT/ROLLBACK.

Запускаем скрипт транзакций:

bash
psql -U postgres -d service_center_db -f sql/05_dml_transactions.sql
(В конце скрипта выведется цена услуги SRV-01, она должна остаться 800.00, так как транзакция D04 была отменена через ROLLBACK).

## Шаг 4. Проверка нагрузочного набора и индексов
Проверяем производительность и планы выполнения.

Загружаем 10 000 заказов:

bash
psql -U postgres -d service_center_db -f sql/06_benchmark_data.sql
Создаем индексы:

bash
psql -U postgres -d service_center_db -f sql/07_indexes.sql
Для проверки эффективности индексов обратитесь к файлам evidence/plans_before.txt и evidence/plans_after.txt. В планах «после» должен использоваться Index Scan или Bitmap Heap Scan вместо Seq Scan.

## Шаг 5. Проверка ограничений целостности (Негативные тесты)
Проверяем, что база не дает вставить некорректные данные.

Запускаем скрипт с ошибками:

bash
psql -U postgres -d service_center_db -f test_negative_constraints.sql
(Ожидается: в терминале появятся красные сообщения ERROR: null value in column..., ERROR: duplicate key..., ERROR: new row violates check constraint... и т.д. Все транзакции откатятся, данные не изменятся).

## Шаг 6. Проверка ролей и разграничения прав
Проверяем безопасность и права доступа.

Создаем роли:

bash
psql -U postgres -d postgres -f sql/08_roles.sql
Обязательно задаем пароли для ролей (локально):

bash
psql -U postgres -d postgres -c "ALTER ROLE sc_operator WITH PASSWORD 'operator_pass';"
psql -U postgres -d postgres -c "ALTER ROLE sc_observer WITH PASSWORD 'observer_pass';"
Проверяем роль Наблюдателя (sc_observer):

Должен иметь доступ на чтение:

bash
PGPASSWORD=observer_pass psql -U sc_observer -d service_center_db -c "SELECT count(*) FROM service_center.clients;"
Не должен иметь доступ на запись (ожидаем ERROR: permission denied):

bash
PGPASSWORD=observer_pass psql -U sc_observer -d service_center_db -c "INSERT INTO service_center.services (code, name, current_price) VALUES ('T1', 'Test', 100);"
Проверяем роль Оператора (sc_operator):

Должен иметь доступ на вставку заказов:

bash
PGPASSWORD=operator_pass psql -U sc_operator -d service_center_db -c "INSERT INTO service_center.repair_orders (device_id, employee_id, status_id, problem_description) VALUES (1, 1, 1, 'Test order');"
Не должен иметь доступ на удаление (ожидаем ERROR: permission denied):

bash
PGPASSWORD=operator_pass psql -U sc_operator -d service_center_db -c "DELETE FROM service_center.repair_orders;"
## Шаг 7. Резервное копирование и восстановление
Проверяем сохранность данных.

Создаем дамп базы данных:

bash
pg_dump -U postgres -d service_center_db -F c -f backup/database.dump
Создаем тестовую базу и восстанавливаем в нее дамп:

bash
psql -U postgres -d postgres -c "CREATE DATABASE service_center_restore_test;"
pg_restore -U postgres -d service_center_restore_test backup/database.dump
Сверяем количество строк в оригинальной и восстановленной базе:

bash
psql -U postgres -d service_center_db -c "SELECT count(*) FROM service_center.repair_orders;"
psql -U postgres -d service_center_restore_test -c "SELECT count(*) FROM service_center.repair_orders;"
(Обе команды должны выдать одинаковое число — 10060, если нагрузочные данные были загружены).

## Итоговая структура проекта
text
UP_11_01_Фамилия/
├── README.md
├── design/
│   ├── erd.pdf (или erd.png)
│   └── data_dictionary.md
├── sql/
│   ├── 01_create_database.sql ... 08_roles.sql
│   └── test_negative_constraints.sql
├── evidence/
│   ├── plans_before.txt
│   ├── plans_after.txt
│   └── acceptance.md
├── backup/
│   └── database.dump
└── report/
    └── Отчет_по_практике.pdf