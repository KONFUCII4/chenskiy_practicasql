# Учебный проект: База данных «Сервисный центр»

## 1. О чём этот проект
Данный репозиторий содержит итоговую работу по учебной практике УП.11.01 (ПМ.11 «Разработка, администрирование и защита баз данных»). 
Проект представляет собой полноценную реляционную базу данных для сервисного центра по ремонту техники, спроектированную и реализованную средствами СУБД **PostgreSQL**.

**Основные возможности и реализованные задачи:**
*   Проектирование логической модели данных (7 взаимосвязанных таблиц) и приведение её к третьей нормальной форме (3НФ).
*   Создание физической структуры БД (таблицы, первичные/внешние ключи, ограничения `CHECK`, `UNIQUE`, `NOT NULL`).
*   Наполнение базы демонстрационными (для проверки логики) и нагрузочными (10 000 заказов для тестов) данными.
*   Разработка 10 обязательных SQL-запросов (Q01–Q10) с использованием `JOIN`, `GROUP BY`, `CTE` и агрегатных функций.
*   Написание транзакций DML (D01–D04) с проверкой `COMMIT` и `ROLLBACK`.
*   Оптимизация запросов с помощью 3 индексов и анализ планов выполнения (`EXPLAIN ANALYZE`).
*   Настройка ролевой модели безопасности (разграничение прав для оператора и наблюдателя).
*   Отработка процедур резервного копирования и восстановления (`pg_dump` / `pg_restore`).

**Структура проекта:**
*   `sql/` — скрипты развертывания и работы с БД.
*   `design/` — ER-диаграмма и словарь данных.
*   `evidence/` — планы выполнения запросов (до и после индексации) и протокол приемки (`acceptance.md`).
*   `backup/` — резервная копия базы данных.
*   `report/` — текстовый отчет по практике.

---

## 2. Инструкция по проверке работы (для преподавателя)
Все команды выполняются в командной строке (терминале) с использованием утилиты `psql`. 
Для корректного отображения кириллицы в Windows перед началом работы выполните: `chcp 65001` (или `chcp 1251`).

### Шаг 1. Развертывание базы данных с нуля
Убедитесь, что сервер PostgreSQL запущен. Перейдите в корневую папку проекта.
1. Создаем БД (выполняется в служебной базе `postgres`):
   ```bash
   psql -U postgres -d postgres -f sql/01_create_database.sql
Создаем схему, таблицы и ограничения:

bash
psql -U postgres -d service_center_db -f sql/02_schema.sql
Наполняем базу демонстрационными данными:

bash
psql -U postgres -d service_center_db -f sql/03_seed.sql
Шаг 2. Проверка обязательных запросов (Q01–Q10)
Запуск скрипта выборки:

bash
psql -U postgres -d service_center_db -f sql/04_queries.sql
Обратите внимание на Q04 (выводит клиентов с нулевым количеством заказов) и Q07 (поиск заказов дороже среднего с помощью CTE).

Шаг 3. Проверка транзакций (D01–D04)
bash
psql -U postgres -d service_center_db -f sql/05_dml_transactions.sql
В конце скрипта (после D04) выводится цена услуги SRV-01. Она должна остаться равной 800.00, так как транзакция была отменена через ROLLBACK.

Шаг 4. Проверка нагрузочного набора и индексов
Загружаем 10 000 заказов:

bash
psql -U postgres -d service_center_db -f sql/06_benchmark_data.sql
Создаем индексы:

bash
psql -U postgres -d service_center_db -f sql/07_indexes.sql
Откройте файлы evidence/plans_before.txt и evidence/plans_after.txt. В планах «до» использовалось Seq Scan (время дольше), в планах «после» — Index Scan или Bitmap Heap Scan (время в разы меньше).

Шаг 5. Проверка ограничений целостности (Негативные тесты)
bash
psql -U postgres -d service_center_db -f test_negative_constraints.sql
Скрипт попытается вставить некорректные данные (NULL, дубликаты, отрицательные цены). Ожидается вывод сообщений об ошибках ERROR: ... violates constraint. Все транзакции откатятся, база не изменится.

Шаг 6. Проверка ролей и безопасности
Создаем роли:

bash
psql -U postgres -d postgres -f sql/08_roles.sql
Задаем пароли (локально):

bash
psql -U postgres -d postgres -c "ALTER ROLE sc_operator WITH PASSWORD 'operator_pass';"
psql -U postgres -d postgres -c "ALTER ROLE sc_observer WITH PASSWORD 'observer_pass';"
Проверка наблюдателя (должен иметь доступ только на чтение):

Успешный SELECT: PGPASSWORD=observer_pass psql -U sc_observer -d service_center_db -c "SELECT count(*) FROM service_center.clients;"

Отказ INSERT: PGPASSWORD=observer_pass psql -U sc_observer -d service_center_db -c "INSERT INTO service_center.services (code, name, current_price) VALUES ('T1', 'Test', 100);"

Проверка оператора (должен уметь добавлять заказы, но не удалять):

Успешный INSERT: PGPASSWORD=operator_pass psql -U sc_operator -d service_center_db -c "INSERT INTO service_center.repair_orders (device_id, employee_id, status_id, problem_description) VALUES (1, 1, 1, 'Test order');"

Отказ DELETE: PGPASSWORD=operator_pass psql -U sc_operator -d service_center_db -c "DELETE FROM service_center.repair_orders;"

Шаг 7. Резервное копирование и восстановление
Создаем дамп:

bash
pg_dump -U postgres -d service_center_db -F c -f backup/database.dump
Создаем тестовую БД и восстанавливаем:

bash
psql -U postgres -d postgres -c "CREATE DATABASE service_center_restore_test;"
pg_restore -U postgres -d service_center_restore_test backup/database.dump
Сверяем количество строк (должно совпадать):

bash
psql -U postgres -d service_center_db -c "SELECT count(*) FROM service_center.repair_orders;"
psql -U postgres -d service_center_restore_test -c "SELECT count(*) FROM service_center.repair_orders;"