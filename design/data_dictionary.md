# Словарь данных — схема `service_center`

База данных: `service_center_db`. Пользовательская схема: `service_center`. Модель приведена к третьей нормальной форме (3НФ): каждая таблица описывает одну сущность либо связь `M:N` (`order_items`), значения атрибутов атомарны, транзитивные и неключевые зависимости отсутствуют (цена в позиции заказа `unit_price` фиксирует стоимость услуги на момент оформления заказа)[cite: 6, 8, 9].

## 1. Таблица `clients` (Клиенты)

Назначение: хранение сведений о клиентах сервисного центра (используются только вымышленные данные)[cite: 6, 7, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `client_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Уникальный идентификатор клиента |
| `full_name` | `VARCHAR(150)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(full_name)) >= 2)` — ФИО/наименование клиента |
| `phone` | `VARCHAR(30)` | `NOT NULL` | `UNIQUE` | — | `CHECK (char_length(btrim(phone)) >= 5)` — контактный телефон |
| `email` | `VARCHAR(150)` | `NULL` | `UNIQUE` | — | Электронная почта клиента |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL` | — | `CURRENT_TIMESTAMP` | Дата и время регистрации клиента |

## 2. Таблица `devices` (Устройства)

Назначение: хранение сведений об устройствах, принадлежащих клиентам (у одного клиента может быть несколько устройств)[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `device_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Уникальный идентификатор устройства |
| `client_id` | `BIGINT` | `NOT NULL` | `FOREIGN KEY -> clients(client_id)` | — | `ON UPDATE CASCADE ON DELETE RESTRICT` — владелец устройства |
| `device_type` | `VARCHAR(60)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(device_type)) >= 2)` — тип устройства |
| `brand` | `VARCHAR(80)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(brand)) >= 1)` — бренд/производитель |
| `model` | `VARCHAR(100)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(model)) >= 1)` — модель устройства |
| `serial_number` | `VARCHAR(100)` | `NOT NULL` | `UNIQUE` | — | `CHECK (char_length(btrim(serial_number)) >= 3)` — серийный номер |
| `notes` | `TEXT` | `NULL` | — | — | Дополнительные заметки об устройстве |

## 3. Таблица `employees` (Сотрудники)

Назначение: хранение сведений о сотрудниках сервисного центра, назначаемых ответственными за заказы[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `employee_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Уникальный идентификатор сотрудника |
| `full_name` | `VARCHAR(150)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(full_name)) >= 2)` — ФИО сотрудника |
| `role_title` | `VARCHAR(80)` | `NOT NULL` | — | — | `CHECK (char_length(btrim(role_title)) >= 2)` — должность/роль в СЦ |
| `phone` | `VARCHAR(30)` | `NOT NULL` | `UNIQUE` | — | Служебный/контактный телефон |
| `is_active` | `BOOLEAN` | `NOT NULL` | — | `TRUE` | Признак активности сотрудника |
| `hired_at` | `DATE` | `NOT NULL` | — | `CURRENT_DATE` | Дата приёма на работу |

## 4. Таблица `service_statuses` (Статусы заказов)

Назначение: справочник допустимых статусов заказов на ремонт (`accepted` — принят, `in_progress` — в работе, `completed` — завершён, `cancelled` — отменён)[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `status_id` | `SMALLINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Идентификатор статуса |
| `code` | `VARCHAR(30)` | `NOT NULL` | `UNIQUE` | — | `CHECK (code IN ('accepted', 'in_progress', 'completed', 'cancelled'))` |
| `name` | `VARCHAR(60)` | `NOT NULL` | `UNIQUE` | — | Наименование статуса на русском языке |
| `is_final` | `BOOLEAN` | `NOT NULL` | — | `FALSE` | Признак завершающего статуса (`completed`, `cancelled`) |

## 5. Таблица `repair_orders` (Заказы на ремонт)

Назначение: учёт заказов на ремонт конкретных устройств с привязкой к ответственному сотруднику, статусу и датам[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `order_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Номер/идентификатор заказа |
| `device_id` | `BIGINT` | `NOT NULL` | `FOREIGN KEY -> devices(device_id)` | — | `ON UPDATE CASCADE ON DELETE RESTRICT` — ремонтируемое устройство |
| `employee_id` | `BIGINT` | `NOT NULL` | `FOREIGN KEY -> employees(employee_id)` | — | `ON UPDATE CASCADE ON DELETE RESTRICT` — ответственный сотрудник |
| `status_id` | `SMALLINT` | `NOT NULL` | `FOREIGN KEY -> service_statuses(status_id)` | — | `ON UPDATE CASCADE ON DELETE RESTRICT` — статус заказа |
| `accepted_at` | `TIMESTAMPTZ` | `NOT NULL` | — | `CURRENT_TIMESTAMP` | Дата и время приёма заказа |
| `planned_completion_at` | `TIMESTAMPTZ` | `NULL` | — | — | Плановая дата завершения (`>= accepted_at` при наличии) |
| `completed_at` | `TIMESTAMPTZ` | `NULL` | — | — | Фактическая дата завершения (`>= accepted_at` при наличии) |
| `problem_description` | `TEXT` | `NOT NULL` | — | — | `CHECK (char_length(btrim(problem_description)) >= 3)` — описание неисправности |

## 6. Таблица `services` (Каталог услуг)

Назначение: справочник выполняемых сервисных работ/услуг с кодом, наименованием и текущей стоимостью[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `service_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Идентификатор услуги |
| `code` | `VARCHAR(40)` | `NOT NULL` | `UNIQUE` | — | Уникальный код услуги |
| `name` | `VARCHAR(150)` | `NOT NULL` | `UNIQUE` | — | `CHECK (char_length(btrim(name)) >= 2)` — наименование услуги |
| `current_price` | `NUMERIC(12,2)` | `NOT NULL` | — | — | `CHECK (current_price >= 0)` — актуальная стоимость |
| `is_active` | `BOOLEAN` | `NOT NULL` | — | `TRUE` | Признак доступности услуги |

## 7. Таблица `order_items` (Позиции заказа — связь `M:N`)

Назначение: связывает заказы (`repair_orders`) и услуги (`services`) многие-ко-многим, фиксируя количество и цену на момент оформления заказа[cite: 6, 8].

| Поле | Тип данных | Обязательность | Ключ / Уникальность | По умолчанию | Ограничения и описание |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `order_item_id` | `BIGINT` | `NOT NULL` | `PRIMARY KEY` | `GENERATED ALWAYS AS IDENTITY` | Идентификатор позиции заказа |
| `order_id` | `BIGINT` | `NOT NULL` | `FOREIGN KEY -> repair_orders(order_id)` | — | `ON UPDATE CASCADE ON DELETE CASCADE` — родительский заказ |
| `service_id` | `BIGINT` | `NOT NULL` | `FOREIGN KEY -> services(service_id)` | — | `ON UPDATE CASCADE ON DELETE RESTRICT` — услуга |
| `quantity` | `INTEGER` | `NOT NULL` | — | `1` | `CHECK (quantity > 0)` — количество единиц услуги |
| `unit_price` | `NUMERIC(12,2)` | `NOT NULL` | — | — | `CHECK (unit_price >= 0)` — стоимость единицы на момент заказа |
| — | — | — | `UNIQUE (order_id, service_id)` | — | Запрет дублирования одной и той же услуги в одном заказе |