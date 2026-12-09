-- 01_create_database.sql
-- Создание отдельной базы данных для учебного проекта "Сервисный центр".
-- Выполнять в подключении к служебной базе (например, postgres) вне транзакции.

CREATE DATABASE service_center_db
    ENCODING = 'UTF8'
    LC_COLLATE = 'ru_RU.UTF-8'
    LC_CTYPE = 'ru_RU.UTF-8'
    TEMPLATE = template0;