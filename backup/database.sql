--
-- PostgreSQL database dump
--

\restrict dvvvIxBgzkj9RS0DS3rmwaMMfxKfa0aXCvZqRPre3pxFKpdp4rtP47oMdOGGhGo

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: service_center; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA service_center;


ALTER SCHEMA service_center OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: clients; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.clients (
    client_id bigint NOT NULL,
    full_name character varying(150) NOT NULL,
    phone character varying(30) NOT NULL,
    email character varying(150),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT clients_full_name_check CHECK ((char_length(btrim((full_name)::text)) >= 2)),
    CONSTRAINT clients_phone_check CHECK ((char_length(btrim((phone)::text)) >= 5))
);


ALTER TABLE service_center.clients OWNER TO postgres;

--
-- Name: clients_client_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.clients ALTER COLUMN client_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.clients_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: devices; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.devices (
    device_id bigint NOT NULL,
    client_id bigint NOT NULL,
    device_type character varying(60) NOT NULL,
    brand character varying(80) NOT NULL,
    model character varying(100) NOT NULL,
    serial_number character varying(100) NOT NULL,
    notes text,
    CONSTRAINT devices_brand_check CHECK ((char_length(btrim((brand)::text)) >= 1)),
    CONSTRAINT devices_device_type_check CHECK ((char_length(btrim((device_type)::text)) >= 2)),
    CONSTRAINT devices_model_check CHECK ((char_length(btrim((model)::text)) >= 1)),
    CONSTRAINT devices_serial_number_check CHECK ((char_length(btrim((serial_number)::text)) >= 3))
);


ALTER TABLE service_center.devices OWNER TO postgres;

--
-- Name: devices_device_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.devices ALTER COLUMN device_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.devices_device_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: employees; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.employees (
    employee_id bigint NOT NULL,
    full_name character varying(150) NOT NULL,
    role_title character varying(80) NOT NULL,
    phone character varying(30) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    hired_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT employees_full_name_check CHECK ((char_length(btrim((full_name)::text)) >= 2)),
    CONSTRAINT employees_role_title_check CHECK ((char_length(btrim((role_title)::text)) >= 2))
);


ALTER TABLE service_center.employees OWNER TO postgres;

--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.employees ALTER COLUMN employee_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.employees_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: order_items; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.order_items (
    order_item_id bigint NOT NULL,
    order_id bigint NOT NULL,
    service_id bigint NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE service_center.order_items OWNER TO postgres;

--
-- Name: order_items_order_item_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.order_items ALTER COLUMN order_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.order_items_order_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: repair_orders; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.repair_orders (
    order_id bigint NOT NULL,
    device_id bigint NOT NULL,
    employee_id bigint NOT NULL,
    status_id smallint NOT NULL,
    accepted_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    planned_completion_at timestamp with time zone,
    completed_at timestamp with time zone,
    problem_description text NOT NULL,
    CONSTRAINT chk_order_completed_after_accepted CHECK (((completed_at IS NULL) OR (completed_at >= accepted_at))),
    CONSTRAINT chk_order_planned_after_accepted CHECK (((planned_completion_at IS NULL) OR (planned_completion_at >= accepted_at))),
    CONSTRAINT repair_orders_problem_description_check CHECK ((char_length(btrim(problem_description)) >= 3))
);


ALTER TABLE service_center.repair_orders OWNER TO postgres;

--
-- Name: repair_orders_order_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.repair_orders ALTER COLUMN order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.repair_orders_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: service_statuses; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.service_statuses (
    status_id smallint NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(60) NOT NULL,
    is_final boolean DEFAULT false NOT NULL,
    CONSTRAINT service_statuses_code_check CHECK (((code)::text = ANY ((ARRAY['accepted'::character varying, 'in_progress'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE service_center.service_statuses OWNER TO postgres;

--
-- Name: service_statuses_status_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.service_statuses ALTER COLUMN status_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.service_statuses_status_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: services; Type: TABLE; Schema: service_center; Owner: postgres
--

CREATE TABLE service_center.services (
    service_id bigint NOT NULL,
    code character varying(40) NOT NULL,
    name character varying(150) NOT NULL,
    current_price numeric(12,2) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT services_current_price_check CHECK ((current_price >= (0)::numeric)),
    CONSTRAINT services_name_check CHECK ((char_length(btrim((name)::text)) >= 2))
);


ALTER TABLE service_center.services OWNER TO postgres;

--
-- Name: services_service_id_seq; Type: SEQUENCE; Schema: service_center; Owner: postgres
--

ALTER TABLE service_center.services ALTER COLUMN service_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME service_center.services_service_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: clients; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.clients (client_id, full_name, phone, email, created_at) FROM stdin;
1	Клиент Тестовый 1	+79001000001	client1@example.test	2026-09-02 12:00:00+05
2	Клиент Тестовый 2	+79001000002	client2@example.test	2026-09-03 12:00:00+05
3	Клиент Тестовый 3	+79001000003	client3@example.test	2026-09-04 12:00:00+05
4	Клиент Тестовый 4	+79001000004	client4@example.test	2026-09-05 12:00:00+05
5	Клиент Тестовый 5	+79001000005	client5@example.test	2026-09-06 12:00:00+05
6	Клиент Тестовый 6	+79001000006	client6@example.test	2026-09-07 12:00:00+05
7	Клиент Тестовый 7	+79001000007	client7@example.test	2026-09-08 12:00:00+05
8	Клиент Тестовый 8	+79001000008	client8@example.test	2026-09-09 12:00:00+05
9	Клиент Тестовый 9	+79001000009	client9@example.test	2026-09-10 12:00:00+05
10	Клиент Тестовый 10	+79001000010	client10@example.test	2026-09-11 12:00:00+05
11	Клиент Тестовый 11	+79001000011	client11@example.test	2026-09-12 12:00:00+05
12	Клиент Тестовый 12	+79001000012	client12@example.test	2026-09-13 12:00:00+05
13	Клиент Тестовый 13	+79001000013	client13@example.test	2026-09-14 12:00:00+05
14	Клиент Тестовый 14	+79001000014	client14@example.test	2026-09-15 12:00:00+05
15	Клиент Тестовый 15	+79001000015	client15@example.test	2026-09-16 12:00:00+05
16	Клиент Тестовый 16	+79001000016	client16@example.test	2026-09-17 12:00:00+05
17	Клиент Тестовый 17	+79001000017	client17@example.test	2026-09-18 12:00:00+05
18	Клиент Тестовый 18	+79001000018	client18@example.test	2026-09-19 12:00:00+05
19	Клиент Тестовый 19	+79001000019	client19@example.test	2026-09-20 12:00:00+05
20	Клиент Тестовый 20	+79001000020	client20@example.test	2026-09-21 12:00:00+05
21	Клиент Тестовый 21	+79001000021	client21@example.test	2026-09-22 12:00:00+05
22	Клиент Тестовый 22	+79001000022	client22@example.test	2026-09-23 12:00:00+05
\.


--
-- Data for Name: devices; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.devices (device_id, client_id, device_type, brand, model, serial_number, notes) FROM stdin;
1	1	Смартфон	Apple	Model-1	SN-DEMO-00001	Устройство для демонстрации #1
2	2	Планшет	ASUS	Model-2	SN-DEMO-00002	Устройство для демонстрации #2
3	3	Моноблок	Samsung	Model-3	SN-DEMO-00003	Устройство для демонстрации #3
4	4	Ноутбук	Xiaomi	Model-4	SN-DEMO-00004	Устройство для демонстрации #4
5	5	Смартфон	Lenovo	Model-5	SN-DEMO-00005	Устройство для демонстрации #5
6	6	Планшет	Apple	Model-6	SN-DEMO-00006	Устройство для демонстрации #6
7	7	Моноблок	ASUS	Model-7	SN-DEMO-00007	Устройство для демонстрации #7
8	8	Ноутбук	Samsung	Model-8	SN-DEMO-00008	Устройство для демонстрации #8
9	9	Смартфон	Xiaomi	Model-9	SN-DEMO-00009	Устройство для демонстрации #9
10	10	Планшет	Lenovo	Model-10	SN-DEMO-00010	Устройство для демонстрации #10
11	11	Моноблок	Apple	Model-11	SN-DEMO-00011	Устройство для демонстрации #11
12	12	Ноутбук	ASUS	Model-12	SN-DEMO-00012	Устройство для демонстрации #12
13	13	Смартфон	Samsung	Model-13	SN-DEMO-00013	Устройство для демонстрации #13
14	14	Планшет	Xiaomi	Model-14	SN-DEMO-00014	Устройство для демонстрации #14
15	15	Моноблок	Lenovo	Model-15	SN-DEMO-00015	Устройство для демонстрации #15
16	16	Ноутбук	Apple	Model-16	SN-DEMO-00016	Устройство для демонстрации #16
17	17	Смартфон	ASUS	Model-17	SN-DEMO-00017	Устройство для демонстрации #17
18	18	Планшет	Samsung	Model-18	SN-DEMO-00018	Устройство для демонстрации #18
19	19	Моноблок	Xiaomi	Model-19	SN-DEMO-00019	Устройство для демонстрации #19
20	20	Ноутбук	Lenovo	Model-20	SN-DEMO-00020	Устройство для демонстрации #20
21	1	Смартфон	Apple	Model-21	SN-DEMO-00021	Устройство для демонстрации #21
22	2	Планшет	ASUS	Model-22	SN-DEMO-00022	Устройство для демонстрации #22
23	3	Моноблок	Samsung	Model-23	SN-DEMO-00023	Устройство для демонстрации #23
24	4	Ноутбук	Xiaomi	Model-24	SN-DEMO-00024	Устройство для демонстрации #24
25	5	Смартфон	Lenovo	Model-25	SN-DEMO-00025	Устройство для демонстрации #25
26	6	Планшет	Apple	Model-26	SN-DEMO-00026	Устройство для демонстрации #26
27	7	Моноблок	ASUS	Model-27	SN-DEMO-00027	Устройство для демонстрации #27
28	8	Ноутбук	Samsung	Model-28	SN-DEMO-00028	Устройство для демонстрации #28
29	9	Смартфон	Xiaomi	Model-29	SN-DEMO-00029	Устройство для демонстрации #29
30	10	Планшет	Lenovo	Model-30	SN-DEMO-00030	Устройство для демонстрации #30
31	11	Моноблок	Apple	Model-31	SN-DEMO-00031	Устройство для демонстрации #31
32	12	Ноутбук	ASUS	Model-32	SN-DEMO-00032	Устройство для демонстрации #32
33	13	Смартфон	Samsung	Model-33	SN-DEMO-00033	Устройство для демонстрации #33
34	14	Планшет	Xiaomi	Model-34	SN-DEMO-00034	Устройство для демонстрации #34
35	15	Моноблок	Lenovo	Model-35	SN-DEMO-00035	Устройство для демонстрации #35
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.employees (employee_id, full_name, role_title, phone, is_active, hired_at) FROM stdin;
1	Иванов Алексей Петрович	Старший инженер	+79002000001	t	2024-03-10
2	Смирнова Мария Игоревна	Инженер по ремонту	+79002000002	t	2024-07-01
3	Кузнецов Дмитрий Сергеевич	Мастер-диагност	+79002000003	t	2025-01-15
4	Попова Елена Викторовна	Инженер по ремонту	+79002000004	t	2025-05-20
5	Соколов Артём Олегович	Стажёр-техник	+79002000005	t	2026-10-01
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.order_items (order_item_id, order_id, service_id, quantity, unit_price) FROM stdin;
1	1	3	1	6500.00
2	1	4	2	2900.00
3	2	5	2	2200.00
4	2	6	1	2400.00
5	3	7	1	4500.00
6	3	8	2	5200.00
7	4	9	2	3100.00
8	4	10	1	1500.00
9	5	1	1	800.00
10	5	2	2	1800.00
11	6	3	2	6500.00
12	6	4	1	2900.00
13	7	5	1	2200.00
14	7	6	2	2400.00
15	8	7	2	4500.00
16	8	8	1	5200.00
17	9	9	1	3100.00
18	9	10	2	1500.00
19	10	1	2	800.00
20	10	2	1	1800.00
21	11	3	1	6500.00
22	11	4	2	2900.00
23	12	5	2	2200.00
24	12	6	1	2400.00
25	13	7	1	4500.00
26	13	8	2	5200.00
27	14	9	2	3100.00
28	14	10	1	1500.00
29	15	1	1	800.00
30	15	2	2	1800.00
31	16	3	2	6500.00
32	16	4	1	2900.00
33	17	5	1	2200.00
34	17	6	2	2400.00
35	18	7	2	4500.00
36	18	8	1	5200.00
37	19	9	1	3100.00
38	19	10	2	1500.00
39	20	1	2	800.00
40	20	2	1	1800.00
41	21	3	1	6500.00
42	21	4	2	2900.00
43	22	5	2	2200.00
44	22	6	1	2400.00
45	23	7	1	4500.00
46	23	8	2	5200.00
47	24	9	2	3100.00
48	24	10	1	1500.00
49	25	1	1	800.00
50	25	2	2	1800.00
51	29	9	1	3100.00
52	29	10	2	1500.00
53	30	1	2	800.00
54	30	2	1	1800.00
55	31	3	1	6500.00
56	31	4	2	2900.00
57	32	5	2	2200.00
58	32	6	1	2400.00
59	33	7	1	4500.00
60	33	8	2	5200.00
61	34	9	2	3100.00
62	34	10	1	1500.00
63	35	1	1	800.00
64	35	2	2	1800.00
65	36	3	2	6500.00
66	36	4	1	2900.00
67	37	5	1	2200.00
68	37	6	2	2400.00
69	38	7	2	4500.00
70	38	8	1	5200.00
71	39	9	1	3100.00
72	39	10	2	1500.00
73	40	1	2	800.00
74	40	2	1	1800.00
75	43	7	1	4500.00
76	43	8	2	5200.00
77	44	9	2	3100.00
78	44	10	1	1500.00
79	45	1	1	800.00
80	45	2	2	1800.00
81	46	3	2	6500.00
82	46	4	1	2900.00
83	47	5	1	2200.00
84	47	6	2	2400.00
85	48	7	2	4500.00
86	48	8	1	5200.00
87	49	9	1	3100.00
88	49	10	2	1500.00
89	50	1	2	800.00
90	50	2	1	1800.00
91	51	3	1	6500.00
92	51	4	2	2900.00
93	52	5	2	2200.00
94	52	6	1	2400.00
95	53	7	1	4500.00
96	53	8	2	5200.00
97	54	9	2	3100.00
98	54	10	1	1500.00
99	55	1	1	800.00
100	55	2	2	1800.00
101	56	3	2	6500.00
102	56	4	1	2900.00
103	57	5	1	2200.00
104	57	6	2	2400.00
105	58	7	2	4500.00
106	58	8	1	5200.00
107	59	9	1	3100.00
108	59	10	2	1500.00
109	60	1	2	800.00
110	60	2	1	1800.00
111	26	3	2	6500.00
112	26	4	1	2900.00
113	27	5	1	2200.00
114	27	6	2	2400.00
115	28	7	2	4500.00
116	28	8	1	5200.00
117	41	3	1	6500.00
118	41	4	2	2900.00
119	42	5	2	2200.00
120	42	6	1	2400.00
\.


--
-- Data for Name: repair_orders; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.repair_orders (order_id, device_id, employee_id, status_id, accepted_at, planned_completion_at, completed_at, problem_description) FROM stdin;
1	22	4	1	2026-11-09 11:00:00+05	2026-11-12 11:00:00+05	\N	Неисправность по заказу #52
2	21	3	1	2026-11-08 17:00:00+05	2026-11-11 17:00:00+05	\N	Неисправность по заказу #51
3	20	2	1	2026-11-07 23:00:00+05	2026-11-10 23:00:00+05	\N	Неисправность по заказу #50
4	19	1	1	2026-11-07 05:00:00+05	2026-11-10 05:00:00+05	\N	Неисправность по заказу #49
5	18	4	1	2026-11-06 11:00:00+05	2026-11-09 11:00:00+05	\N	Неисправность по заказу #48
6	17	3	1	2026-11-05 17:00:00+05	2026-11-08 17:00:00+05	\N	Неисправность по заказу #47
7	16	2	1	2026-11-04 23:00:00+05	2026-11-07 23:00:00+05	\N	Неисправность по заказу #46
8	15	1	1	2026-11-04 05:00:00+05	2026-11-07 05:00:00+05	\N	Неисправность по заказу #45
9	14	4	1	2026-11-03 11:00:00+05	2026-11-06 11:00:00+05	\N	Неисправность по заказу #44
10	13	3	1	2026-11-02 17:00:00+05	2026-11-05 17:00:00+05	\N	Неисправность по заказу #43
11	12	2	1	2026-11-01 23:00:00+05	2026-11-04 23:00:00+05	\N	Неисправность по заказу #42
12	11	1	1	2026-11-01 05:00:00+05	2026-11-04 05:00:00+05	\N	Неисправность по заказу #41
13	10	4	2	2026-10-31 11:00:00+05	2026-11-03 11:00:00+05	\N	Неисправность по заказу #40
14	9	3	2	2026-10-30 17:00:00+05	2026-11-02 17:00:00+05	\N	Неисправность по заказу #39
15	8	2	2	2026-10-29 23:00:00+05	2026-11-01 23:00:00+05	\N	Неисправность по заказу #38
16	7	1	2	2026-10-29 05:00:00+05	2026-11-01 05:00:00+05	\N	Неисправность по заказу #37
17	6	4	2	2026-10-28 11:00:00+05	2026-10-31 11:00:00+05	\N	Неисправность по заказу #36
18	5	3	2	2026-10-27 17:00:00+05	2026-10-30 17:00:00+05	\N	Неисправность по заказу #35
19	4	2	2	2026-10-26 23:00:00+05	2026-10-29 23:00:00+05	\N	Неисправность по заказу #34
20	3	1	2	2026-10-26 05:00:00+05	2026-10-29 05:00:00+05	\N	Неисправность по заказу #33
21	2	4	2	2026-10-25 11:00:00+05	2026-10-28 11:00:00+05	\N	Неисправность по заказу #32
22	1	3	2	2026-10-24 17:00:00+05	2026-10-27 17:00:00+05	\N	Неисправность по заказу #31
23	30	2	2	2026-10-23 23:00:00+05	2026-10-26 23:00:00+05	\N	Неисправность по заказу #30
24	29	1	2	2026-10-23 05:00:00+05	2026-10-26 05:00:00+05	\N	Неисправность по заказу #29
25	28	4	2	2026-10-22 11:00:00+05	2026-10-25 11:00:00+05	\N	Неисправность по заказу #28
29	24	4	3	2026-10-19 11:00:00+05	2026-10-22 11:00:00+05	2026-10-21 11:00:00+05	Неисправность по заказу #24
30	23	3	3	2026-10-18 17:00:00+05	2026-10-21 17:00:00+05	2026-10-20 17:00:00+05	Неисправность по заказу #23
31	22	2	3	2026-10-17 23:00:00+05	2026-10-20 23:00:00+05	2026-10-19 23:00:00+05	Неисправность по заказу #22
32	21	1	3	2026-10-17 05:00:00+05	2026-10-20 05:00:00+05	2026-10-19 05:00:00+05	Неисправность по заказу #21
33	20	4	3	2026-10-16 11:00:00+05	2026-10-19 11:00:00+05	2026-10-18 11:00:00+05	Неисправность по заказу #20
34	19	3	3	2026-10-15 17:00:00+05	2026-10-18 17:00:00+05	2026-10-17 17:00:00+05	Неисправность по заказу #19
35	18	2	3	2026-10-14 23:00:00+05	2026-10-17 23:00:00+05	2026-10-16 23:00:00+05	Неисправность по заказу #18
36	17	1	3	2026-10-14 05:00:00+05	2026-10-17 05:00:00+05	2026-10-16 05:00:00+05	Неисправность по заказу #17
37	16	4	3	2026-10-13 11:00:00+05	2026-10-16 11:00:00+05	2026-10-15 11:00:00+05	Неисправность по заказу #16
38	15	3	3	2026-10-12 17:00:00+05	2026-10-15 17:00:00+05	2026-10-14 17:00:00+05	Неисправность по заказу #15
39	14	2	3	2026-10-11 23:00:00+05	2026-10-14 23:00:00+05	2026-10-13 23:00:00+05	Неисправность по заказу #14
40	13	1	3	2026-10-11 05:00:00+05	2026-10-14 05:00:00+05	2026-10-13 05:00:00+05	Неисправность по заказу #13
43	10	2	3	2026-10-08 23:00:00+05	2026-10-11 23:00:00+05	2026-10-10 23:00:00+05	Неисправность по заказу #10
44	9	1	3	2026-10-08 05:00:00+05	2026-10-11 05:00:00+05	2026-10-10 05:00:00+05	Неисправность по заказу #9
45	8	4	3	2026-10-07 11:00:00+05	2026-10-10 11:00:00+05	2026-10-09 11:00:00+05	Неисправность по заказу #8
46	7	3	3	2026-10-06 17:00:00+05	2026-10-09 17:00:00+05	2026-10-08 17:00:00+05	Неисправность по заказу #7
47	6	2	3	2026-10-05 23:00:00+05	2026-10-08 23:00:00+05	2026-10-07 23:00:00+05	Неисправность по заказу #6
48	5	1	3	2026-10-05 05:00:00+05	2026-10-08 05:00:00+05	2026-10-07 05:00:00+05	Неисправность по заказу #5
49	4	4	3	2026-10-04 11:00:00+05	2026-10-07 11:00:00+05	2026-10-06 11:00:00+05	Неисправность по заказу #4
50	3	3	3	2026-10-03 17:00:00+05	2026-10-06 17:00:00+05	2026-10-05 17:00:00+05	Неисправность по заказу #3
51	2	2	3	2026-10-02 23:00:00+05	2026-10-05 23:00:00+05	2026-10-04 23:00:00+05	Неисправность по заказу #2
52	1	1	3	2026-10-02 05:00:00+05	2026-10-05 05:00:00+05	2026-10-04 05:00:00+05	Неисправность по заказу #1
53	30	4	4	2026-11-15 11:00:00+05	2026-11-18 11:00:00+05	\N	Неисправность по заказу #60
54	29	3	4	2026-11-14 17:00:00+05	2026-11-17 17:00:00+05	\N	Неисправность по заказу #59
55	28	2	4	2026-11-13 23:00:00+05	2026-11-16 23:00:00+05	\N	Неисправность по заказу #58
56	27	1	4	2026-11-13 05:00:00+05	2026-11-16 05:00:00+05	\N	Неисправность по заказу #57
57	26	4	4	2026-11-12 11:00:00+05	2026-11-15 11:00:00+05	\N	Неисправность по заказу #56
58	25	3	4	2026-11-11 17:00:00+05	2026-11-14 17:00:00+05	\N	Неисправность по заказу #55
59	24	2	4	2026-11-10 23:00:00+05	2026-11-13 23:00:00+05	\N	Неисправность по заказу #54
60	23	1	4	2026-11-10 05:00:00+05	2026-11-13 05:00:00+05	\N	Неисправность по заказу #53
26	27	3	2	2026-11-01 12:00:00+05	2026-11-05 20:00:00+05	\N	Неисправность по заказу #27
27	26	2	2	2026-11-01 12:00:00+05	2026-11-05 20:00:00+05	\N	Неисправность по заказу #26
28	25	1	3	2026-11-01 12:00:00+05	2026-11-05 20:00:00+05	\N	Неисправность по заказу #25
41	12	4	3	2026-11-01 12:00:00+05	2026-11-05 20:00:00+05	\N	Неисправность по заказу #12
42	11	3	3	2026-11-01 12:00:00+05	2026-11-05 20:00:00+05	\N	Неисправность по заказу #11
\.


--
-- Data for Name: service_statuses; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.service_statuses (status_id, code, name, is_final) FROM stdin;
1	accepted	Принят	f
2	in_progress	В работе	f
3	completed	Завершён	t
4	cancelled	Отменён	t
\.


--
-- Data for Name: services; Type: TABLE DATA; Schema: service_center; Owner: postgres
--

COPY service_center.services (service_id, code, name, current_price, is_active) FROM stdin;
1	SRV-01	Диагностика устройства	800.00	t
2	SRV-02	Чистка от пыли и термопаста	1800.00	t
3	SRV-03	Замена дисплейного модуля	6500.00	t
4	SRV-04	Замена аккумулятора	2900.00	t
5	SRV-05	Переустановка ОС и драйверов	2200.00	t
6	SRV-06	Ремонт разъёма питания	2400.00	t
7	SRV-07	Восстановление данных	4500.00	t
8	SRV-08	Пайка элементов платы	5200.00	t
9	SRV-09	Замена клавиатуры ноутбука	3100.00	t
10	SRV-10	Настройка ПО и антивируса	1500.00	t
\.


--
-- Name: clients_client_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.clients_client_id_seq', 22, true);


--
-- Name: devices_device_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.devices_device_id_seq', 35, true);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.employees_employee_id_seq', 5, true);


--
-- Name: order_items_order_item_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.order_items_order_item_id_seq', 120, true);


--
-- Name: repair_orders_order_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.repair_orders_order_id_seq', 60, true);


--
-- Name: service_statuses_status_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.service_statuses_status_id_seq', 4, true);


--
-- Name: services_service_id_seq; Type: SEQUENCE SET; Schema: service_center; Owner: postgres
--

SELECT pg_catalog.setval('service_center.services_service_id_seq', 10, true);


--
-- Name: clients clients_email_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients
    ADD CONSTRAINT clients_email_key UNIQUE (email);


--
-- Name: clients clients_phone_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients
    ADD CONSTRAINT clients_phone_key UNIQUE (phone);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (client_id);


--
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (device_id);


--
-- Name: devices devices_serial_number_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.devices
    ADD CONSTRAINT devices_serial_number_key UNIQUE (serial_number);


--
-- Name: employees employees_phone_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.employees
    ADD CONSTRAINT employees_phone_key UNIQUE (phone);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_item_id);


--
-- Name: repair_orders repair_orders_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.repair_orders
    ADD CONSTRAINT repair_orders_pkey PRIMARY KEY (order_id);


--
-- Name: service_statuses service_statuses_code_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.service_statuses
    ADD CONSTRAINT service_statuses_code_key UNIQUE (code);


--
-- Name: service_statuses service_statuses_name_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.service_statuses
    ADD CONSTRAINT service_statuses_name_key UNIQUE (name);


--
-- Name: service_statuses service_statuses_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.service_statuses
    ADD CONSTRAINT service_statuses_pkey PRIMARY KEY (status_id);


--
-- Name: services services_code_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.services
    ADD CONSTRAINT services_code_key UNIQUE (code);


--
-- Name: services services_name_key; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.services
    ADD CONSTRAINT services_name_key UNIQUE (name);


--
-- Name: services services_pkey; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (service_id);


--
-- Name: order_items uq_order_service; Type: CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_items
    ADD CONSTRAINT uq_order_service UNIQUE (order_id, service_id);


--
-- Name: devices devices_client_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.devices
    ADD CONSTRAINT devices_client_id_fkey FOREIGN KEY (client_id) REFERENCES service_center.clients(client_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES service_center.repair_orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_items order_items_service_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.order_items
    ADD CONSTRAINT order_items_service_id_fkey FOREIGN KEY (service_id) REFERENCES service_center.services(service_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: repair_orders repair_orders_device_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.repair_orders
    ADD CONSTRAINT repair_orders_device_id_fkey FOREIGN KEY (device_id) REFERENCES service_center.devices(device_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: repair_orders repair_orders_employee_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.repair_orders
    ADD CONSTRAINT repair_orders_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES service_center.employees(employee_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: repair_orders repair_orders_status_id_fkey; Type: FK CONSTRAINT; Schema: service_center; Owner: postgres
--

ALTER TABLE ONLY service_center.repair_orders
    ADD CONSTRAINT repair_orders_status_id_fkey FOREIGN KEY (status_id) REFERENCES service_center.service_statuses(status_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict dvvvIxBgzkj9RS0DS3rmwaMMfxKfa0aXCvZqRPre3pxFKpdp4rtP47oMdOGGhGo

