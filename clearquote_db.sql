--
-- PostgreSQL database dump
--

\restrict j9lFcfBbVY7712DJHWb7l82OPowcuAQPV7foJCHDrEbegr44BRHDMZdkD7QdArx

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: damage_detections; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.damage_detections (
    damage_id integer NOT NULL,
    card_id integer,
    panel_name text,
    damage_type text,
    severity text,
    confidence double precision,
    detected_at date
);


ALTER TABLE public.damage_detections OWNER TO postgres;

--
-- Name: quotes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.quotes (
    quote_id integer NOT NULL,
    card_id integer,
    total_estimated_cost double precision,
    currency text,
    generated_at date
);


ALTER TABLE public.quotes OWNER TO postgres;

--
-- Name: repairs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.repairs (
    repair_id integer NOT NULL,
    card_id integer,
    panel_name text,
    repair_action text,
    repair_cost double precision,
    approved boolean,
    created_at date
);


ALTER TABLE public.repairs OWNER TO postgres;

--
-- Name: vehicle_cards; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vehicle_cards (
    card_id integer NOT NULL,
    vehicle_type text,
    manufacturer text,
    model text,
    manufacture_year integer,
    created_at date
);


ALTER TABLE public.vehicle_cards OWNER TO postgres;

--
-- Data for Name: damage_detections; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.damage_detections (damage_id, card_id, panel_name, damage_type, severity, confidence, detected_at) FROM stdin;
1	1	door_left	dent	minor	0.66	2026-01-28
2	2	door_right	scratch	minor	0.78	2025-11-14
3	3	rear_bumper	scratch	severe	0.75	2025-12-13
4	3	rear_bumper	dent	severe	0.87	2026-01-20
5	3	door_right	dent	minor	0.91	2025-11-05
6	4	door_right	dent	severe	0.7	2026-01-18
7	4	door_right	dent	moderate	0.86	2025-11-23
8	4	bonnet	crack	moderate	0.84	2025-11-30
9	5	bonnet	crack	minor	0.89	2025-12-04
10	5	door_right	crack	minor	0.93	2025-12-29
11	6	door_right	scratch	minor	0.71	2026-01-24
12	6	door_left	dent	moderate	0.73	2025-11-25
13	6	front_bumper	dent	minor	0.69	2025-11-06
14	7	rear_bumper	dent	moderate	0.76	2025-11-25
15	8	door_right	dent	minor	0.92	2025-12-15
16	8	bonnet	scratch	minor	0.93	2025-11-21
17	9	door_right	dent	moderate	0.72	2025-12-15
18	9	door_right	scratch	severe	0.89	2025-11-17
19	10	door_right	dent	moderate	0.77	2026-01-30
20	11	door_left	scratch	severe	0.91	2026-01-12
21	11	door_right	dent	severe	0.81	2025-12-14
22	12	bonnet	scratch	minor	0.63	2025-12-10
23	12	rear_bumper	crack	minor	0.62	2025-12-16
24	12	door_left	dent	moderate	0.73	2025-12-16
25	13	door_right	crack	minor	0.78	2025-11-25
26	13	front_bumper	crack	minor	0.85	2025-11-11
27	14	front_bumper	dent	minor	0.93	2025-11-15
28	15	rear_bumper	dent	moderate	0.86	2025-11-22
29	16	door_right	scratch	moderate	0.9	2026-01-12
30	17	bonnet	scratch	severe	0.64	2026-01-13
31	17	door_left	dent	severe	0.61	2025-12-25
32	17	bonnet	scratch	moderate	0.75	2026-01-08
33	18	bonnet	scratch	severe	0.69	2025-11-05
34	19	bonnet	dent	severe	0.91	2025-12-20
35	19	bonnet	crack	severe	0.74	2025-11-30
36	20	door_left	dent	moderate	0.92	2026-01-20
37	20	door_right	crack	severe	0.95	2025-12-06
38	20	rear_bumper	crack	minor	0.89	2025-11-11
39	21	bonnet	scratch	moderate	0.78	2025-11-19
40	21	door_left	crack	minor	0.92	2026-01-22
41	22	door_right	dent	moderate	0.82	2025-11-09
42	22	door_right	crack	minor	0.79	2025-12-23
43	23	door_right	dent	moderate	0.91	2025-12-21
44	24	bonnet	scratch	moderate	0.82	2025-11-28
45	24	rear_bumper	dent	minor	0.88	2025-12-02
46	25	rear_bumper	scratch	moderate	0.85	2025-12-02
47	25	door_right	dent	minor	0.71	2025-12-13
48	25	rear_bumper	crack	severe	0.83	2025-12-04
49	26	bonnet	crack	moderate	0.99	2025-11-24
50	26	door_left	crack	severe	0.78	2025-12-25
51	26	door_left	dent	minor	0.88	2025-12-24
52	27	bonnet	scratch	minor	0.67	2025-12-03
53	28	bonnet	scratch	severe	0.71	2026-01-21
54	28	rear_bumper	crack	minor	0.74	2025-12-26
55	29	bonnet	dent	moderate	0.62	2026-01-27
56	30	door_left	scratch	minor	0.85	2025-12-02
57	30	front_bumper	dent	severe	0.71	2025-12-03
58	30	door_right	crack	minor	0.98	2026-01-01
59	31	front_bumper	dent	moderate	0.79	2025-11-21
60	31	front_bumper	dent	minor	0.92	2025-12-26
61	32	rear_bumper	dent	severe	0.9	2025-11-17
62	33	bonnet	dent	severe	0.75	2025-12-08
63	33	door_left	scratch	moderate	0.72	2025-11-15
64	33	front_bumper	scratch	severe	0.64	2026-01-07
65	34	rear_bumper	crack	severe	0.63	2026-01-03
66	34	rear_bumper	scratch	minor	0.66	2025-12-12
67	34	door_right	scratch	severe	0.78	2026-01-29
68	35	door_left	scratch	moderate	0.87	2025-12-06
69	36	rear_bumper	crack	severe	0.83	2026-01-08
70	37	front_bumper	scratch	minor	0.85	2025-12-30
71	37	rear_bumper	dent	minor	0.66	2025-12-25
72	38	bonnet	crack	moderate	0.65	2025-11-06
73	38	door_left	scratch	moderate	0.97	2025-11-30
74	38	bonnet	crack	moderate	0.63	2026-01-28
75	39	door_left	scratch	moderate	0.61	2026-01-04
76	39	bonnet	scratch	minor	0.99	2025-11-08
77	40	bonnet	dent	minor	0.78	2025-11-11
78	40	door_right	crack	minor	0.99	2025-12-09
79	41	door_right	dent	moderate	0.74	2025-12-22
80	41	door_left	scratch	minor	0.93	2025-12-22
81	41	door_right	scratch	moderate	0.71	2025-12-13
82	42	front_bumper	crack	minor	0.72	2025-12-23
83	42	front_bumper	crack	severe	0.92	2026-02-02
84	42	bonnet	crack	moderate	0.62	2025-11-28
85	43	bonnet	crack	severe	0.77	2026-01-27
86	43	rear_bumper	crack	severe	0.65	2025-12-28
87	44	door_right	dent	minor	0.98	2025-11-17
88	44	rear_bumper	scratch	minor	0.72	2026-02-01
89	45	door_right	dent	minor	0.99	2026-01-19
90	45	door_right	dent	severe	0.92	2025-12-01
91	45	door_left	scratch	severe	0.71	2025-12-03
92	46	rear_bumper	crack	severe	0.66	2026-01-09
93	46	bonnet	scratch	severe	0.94	2026-01-25
94	47	door_right	crack	severe	0.7	2026-02-02
95	47	door_left	scratch	moderate	0.93	2025-11-20
96	48	door_right	dent	moderate	0.81	2025-12-20
97	48	door_left	scratch	severe	0.75	2025-12-23
98	48	rear_bumper	scratch	minor	0.82	2026-01-04
99	49	front_bumper	crack	severe	0.78	2025-12-16
100	49	door_right	scratch	severe	0.98	2025-12-01
101	50	rear_bumper	scratch	severe	0.73	2026-01-21
102	51	front_bumper	scratch	moderate	0.61	2026-01-15
103	51	door_right	scratch	minor	0.63	2025-12-31
104	52	bonnet	scratch	moderate	0.85	2025-12-22
105	52	bonnet	crack	moderate	0.84	2025-12-02
106	53	front_bumper	scratch	minor	0.69	2025-11-07
107	53	door_left	dent	severe	0.64	2026-01-21
108	53	front_bumper	crack	minor	0.87	2026-01-30
109	54	door_left	dent	moderate	0.74	2025-12-09
110	55	rear_bumper	scratch	moderate	0.82	2026-01-10
111	56	rear_bumper	dent	severe	0.94	2025-11-15
112	57	rear_bumper	crack	severe	0.66	2025-12-05
113	57	door_left	crack	moderate	0.86	2025-12-05
114	57	door_left	scratch	severe	0.66	2025-12-08
115	58	bonnet	crack	severe	0.98	2025-11-06
116	58	door_left	crack	moderate	0.68	2025-12-15
117	59	front_bumper	dent	moderate	0.82	2025-11-21
118	59	door_left	scratch	moderate	0.61	2025-11-10
119	60	door_left	dent	severe	0.94	2026-01-27
120	60	bonnet	scratch	moderate	0.92	2025-12-28
121	61	bonnet	crack	minor	0.85	2025-11-15
122	62	rear_bumper	scratch	minor	0.95	2025-11-12
123	62	front_bumper	crack	moderate	0.61	2025-12-18
124	63	rear_bumper	dent	moderate	0.73	2025-12-11
125	63	rear_bumper	dent	minor	0.91	2025-12-18
126	63	bonnet	scratch	moderate	0.92	2026-01-01
127	64	door_left	scratch	moderate	0.91	2025-12-05
128	64	front_bumper	dent	minor	0.94	2025-11-08
129	65	bonnet	crack	minor	0.91	2026-02-01
130	65	door_left	scratch	minor	0.78	2025-11-08
131	66	door_left	scratch	moderate	0.92	2025-12-17
132	66	front_bumper	scratch	minor	0.78	2025-11-15
133	66	bonnet	crack	severe	0.69	2026-01-25
134	67	door_right	scratch	moderate	0.85	2026-01-19
135	67	rear_bumper	dent	minor	0.72	2025-12-01
136	67	front_bumper	dent	minor	0.95	2026-01-16
137	68	door_right	crack	severe	0.97	2025-11-05
138	68	bonnet	crack	severe	0.89	2026-01-14
139	69	front_bumper	crack	severe	0.76	2025-12-29
140	69	front_bumper	scratch	moderate	0.68	2025-12-08
141	70	door_left	dent	severe	0.74	2025-11-12
142	71	front_bumper	crack	moderate	0.67	2026-01-18
143	71	door_right	dent	severe	0.68	2025-11-13
144	72	front_bumper	dent	moderate	0.69	2026-01-17
145	72	bonnet	dent	minor	0.92	2025-11-24
146	72	rear_bumper	scratch	minor	0.92	2026-01-04
147	73	rear_bumper	scratch	minor	0.71	2026-01-15
148	73	rear_bumper	scratch	moderate	0.91	2026-01-19
149	74	front_bumper	dent	minor	0.74	2026-01-03
150	74	bonnet	crack	minor	0.67	2026-01-27
151	74	rear_bumper	scratch	moderate	0.81	2026-01-25
152	75	door_right	crack	severe	0.83	2025-12-07
153	75	bonnet	dent	severe	0.62	2025-11-10
154	76	door_left	crack	severe	0.98	2026-01-26
155	76	door_right	crack	moderate	0.87	2025-12-02
156	76	door_right	dent	minor	0.73	2026-01-15
157	77	rear_bumper	crack	severe	0.85	2025-11-24
158	78	door_left	crack	severe	0.81	2025-12-06
159	78	bonnet	scratch	moderate	0.64	2025-11-05
160	78	front_bumper	scratch	severe	0.94	2025-11-24
161	79	rear_bumper	crack	moderate	0.95	2025-12-12
162	79	door_left	crack	moderate	0.76	2026-01-21
163	79	door_left	crack	moderate	0.86	2025-12-17
164	80	door_right	dent	minor	0.92	2026-01-22
165	81	front_bumper	scratch	severe	0.75	2026-01-17
166	81	bonnet	dent	severe	0.97	2025-11-23
167	82	front_bumper	crack	moderate	0.94	2025-12-10
168	82	front_bumper	crack	severe	0.72	2026-01-20
169	83	bonnet	dent	minor	0.86	2026-01-05
170	83	front_bumper	crack	severe	0.74	2025-12-29
171	83	bonnet	dent	moderate	0.93	2025-11-15
172	84	bonnet	dent	severe	0.96	2025-11-06
173	84	door_left	dent	minor	0.71	2025-12-25
174	84	door_left	crack	minor	0.67	2026-01-15
175	85	door_right	dent	minor	0.89	2026-01-30
176	85	front_bumper	scratch	severe	0.68	2025-12-11
177	85	door_right	crack	minor	0.74	2025-12-23
178	86	bonnet	dent	minor	0.66	2025-11-15
179	86	front_bumper	scratch	minor	0.71	2025-11-10
180	86	door_right	crack	severe	0.77	2025-12-30
181	87	bonnet	dent	moderate	0.77	2025-12-28
182	88	bonnet	crack	severe	0.86	2026-01-28
183	88	rear_bumper	crack	severe	0.62	2026-01-07
184	88	door_left	dent	minor	0.9	2025-12-27
185	89	front_bumper	dent	moderate	0.89	2026-01-11
186	89	rear_bumper	crack	severe	0.87	2025-11-30
187	90	door_left	dent	moderate	0.94	2026-01-28
188	90	door_right	dent	moderate	0.96	2025-12-24
189	90	bonnet	crack	severe	0.76	2025-11-13
190	91	door_left	dent	moderate	0.61	2025-12-23
191	91	rear_bumper	scratch	moderate	0.92	2025-12-18
192	92	door_right	dent	minor	0.77	2025-12-13
193	93	front_bumper	crack	moderate	0.89	2026-01-05
194	93	door_left	dent	minor	0.8	2026-01-19
195	93	bonnet	scratch	minor	0.95	2025-12-20
196	94	rear_bumper	dent	minor	0.66	2026-01-08
197	94	rear_bumper	scratch	minor	0.9	2025-11-11
198	95	rear_bumper	scratch	moderate	0.78	2025-11-22
199	96	door_right	scratch	severe	0.85	2025-11-15
200	96	door_left	scratch	moderate	0.66	2026-01-25
201	96	door_right	crack	severe	0.72	2025-12-29
202	97	front_bumper	crack	severe	0.63	2025-12-05
203	97	door_right	dent	minor	0.74	2025-12-28
204	97	front_bumper	scratch	minor	0.84	2025-11-30
205	98	door_right	scratch	severe	0.97	2026-01-28
206	98	door_right	scratch	severe	0.67	2025-11-17
207	99	bonnet	dent	minor	0.78	2025-12-21
208	99	front_bumper	scratch	severe	0.67	2026-01-02
209	100	door_right	crack	severe	0.8	2026-01-13
210	100	door_left	crack	moderate	0.75	2025-12-21
211	100	bonnet	dent	severe	0.85	2026-01-25
\.


--
-- Data for Name: quotes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.quotes (quote_id, card_id, total_estimated_cost, currency, generated_at) FROM stdin;
1	1	44483	INR	2026-01-01
2	2	31305	INR	2026-01-01
3	3	7638	INR	2026-01-31
4	4	7550	INR	2026-01-25
5	5	51765	INR	2026-01-12
6	6	57688	INR	2026-01-03
7	7	39034	INR	2026-01-04
8	8	14760	INR	2025-12-26
9	9	38784	INR	2026-01-25
10	10	26493	INR	2025-12-05
11	11	45178	INR	2026-01-13
12	12	15649	INR	2026-01-08
13	13	45402	INR	2025-12-17
14	14	24610	INR	2025-12-27
15	15	27044	INR	2026-01-01
16	16	59282	INR	2026-01-01
17	17	39887	INR	2026-01-02
18	18	51447	INR	2025-12-28
19	19	24647	INR	2026-01-03
20	20	58460	INR	2026-02-01
21	21	29140	INR	2026-01-12
22	22	49158	INR	2026-01-26
23	23	32298	INR	2025-12-27
24	24	25163	INR	2025-12-14
25	25	52534	INR	2025-12-09
26	26	50091	INR	2025-12-24
27	27	6746	INR	2025-12-26
28	28	36102	INR	2026-01-17
29	29	47964	INR	2025-12-14
30	30	55866	INR	2025-12-27
31	31	42855	INR	2026-01-19
32	32	52277	INR	2026-01-30
33	33	43241	INR	2026-01-03
34	34	16174	INR	2025-12-31
35	35	46223	INR	2025-12-18
36	36	45615	INR	2025-12-15
37	37	29916	INR	2026-01-24
38	38	58848	INR	2025-12-21
39	39	20872	INR	2026-01-31
40	40	42523	INR	2025-12-04
41	41	50909	INR	2026-01-26
42	42	17503	INR	2026-02-01
43	43	33903	INR	2026-01-13
44	44	32445	INR	2026-01-24
45	45	32063	INR	2025-12-20
46	46	18362	INR	2026-01-07
47	47	37887	INR	2025-12-15
48	48	45073	INR	2025-12-06
49	49	35907	INR	2025-12-09
50	50	53223	INR	2025-12-18
51	51	9081	INR	2025-12-19
52	52	14049	INR	2025-12-31
53	53	18588	INR	2025-12-29
54	54	26302	INR	2025-12-22
55	55	36350	INR	2025-12-31
56	56	29695	INR	2026-01-13
57	57	16349	INR	2026-01-04
58	58	39939	INR	2026-01-12
59	59	40800	INR	2026-01-11
60	60	49293	INR	2025-12-15
61	61	52246	INR	2025-12-21
62	62	47159	INR	2025-12-13
63	63	50436	INR	2026-01-17
64	64	44981	INR	2026-01-03
65	65	17600	INR	2026-01-18
66	66	23284	INR	2025-12-29
67	67	24562	INR	2026-01-19
68	68	24504	INR	2025-12-15
69	69	23940	INR	2025-12-19
70	70	18584	INR	2025-12-20
71	71	51202	INR	2026-01-02
72	72	25777	INR	2026-01-03
73	73	27859	INR	2025-12-29
74	74	57127	INR	2025-12-18
75	75	22921	INR	2026-01-15
76	76	12987	INR	2025-12-28
77	77	49343	INR	2025-12-30
78	78	29883	INR	2025-12-07
79	79	30856	INR	2025-12-12
80	80	27618	INR	2025-12-15
81	81	57731	INR	2026-01-24
82	82	24035	INR	2026-01-31
83	83	23850	INR	2025-12-19
84	84	10179	INR	2026-01-11
85	85	33991	INR	2025-12-23
86	86	21806	INR	2025-12-17
87	87	36396	INR	2026-01-20
88	88	18242	INR	2025-12-12
89	89	40296	INR	2026-01-16
90	90	41832	INR	2025-12-20
91	91	22800	INR	2026-01-25
92	92	12158	INR	2025-12-25
93	93	53555	INR	2025-12-27
94	94	20681	INR	2026-01-18
95	95	8326	INR	2025-12-22
96	96	39802	INR	2026-01-19
97	97	46808	INR	2026-01-19
98	98	8440	INR	2026-01-27
99	99	32086	INR	2026-01-12
100	100	52012	INR	2026-01-03
\.


--
-- Data for Name: repairs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.repairs (repair_id, card_id, panel_name, repair_action, repair_cost, approved, created_at) FROM stdin;
1	1	bonnet	repair	9193	f	2026-01-15
2	2	rear_bumper	paint	42498	t	2025-12-27
3	3	door_left	paint	12268	f	2026-01-25
4	3	front_bumper	paint	41996	f	2025-12-23
5	4	bonnet	replace	11375	f	2026-01-01
6	5	door_left	paint	4194	t	2025-12-04
7	7	rear_bumper	replace	34868	t	2026-01-24
8	9	bonnet	repair	9628	t	2025-12-22
9	10	rear_bumper	repair	43503	f	2026-01-24
10	13	rear_bumper	repair	43942	f	2026-01-31
11	13	door_left	repair	29926	t	2026-01-05
12	14	door_right	replace	21673	t	2026-01-14
13	14	rear_bumper	paint	33737	f	2026-01-04
14	15	bonnet	repair	28026	f	2026-01-23
15	17	door_left	replace	12070	f	2025-12-09
16	17	bonnet	replace	27327	t	2026-01-15
17	20	bonnet	replace	32446	f	2026-01-28
18	22	front_bumper	paint	25910	t	2026-01-08
19	23	rear_bumper	paint	27507	t	2026-01-10
20	23	front_bumper	paint	17715	t	2025-12-11
21	24	rear_bumper	replace	24973	t	2026-01-15
22	24	rear_bumper	repair	33962	f	2026-01-05
23	25	front_bumper	replace	3344	f	2026-01-20
24	25	bonnet	repair	12798	f	2026-01-26
25	26	door_left	replace	18573	t	2026-01-18
26	27	bonnet	paint	44874	t	2026-01-26
27	28	bonnet	replace	42107	t	2025-12-19
28	30	front_bumper	repair	31130	f	2026-01-18
29	31	rear_bumper	repair	30300	t	2025-12-31
30	31	front_bumper	repair	26632	t	2026-01-09
31	32	door_right	paint	5853	f	2025-12-17
32	34	door_left	replace	7427	t	2025-12-15
33	35	rear_bumper	replace	24791	f	2025-12-30
34	35	rear_bumper	repair	25187	f	2025-12-20
35	36	rear_bumper	replace	44401	t	2025-12-19
36	37	door_left	replace	5423	t	2025-12-14
37	40	bonnet	paint	23321	f	2026-01-17
38	42	door_left	paint	15524	t	2025-12-09
39	42	door_left	replace	24753	f	2026-01-06
40	43	door_right	paint	31818	t	2026-01-02
41	44	door_left	repair	35605	f	2025-12-13
42	44	door_right	replace	8414	f	2025-12-26
43	46	door_left	replace	22252	t	2026-01-13
44	46	door_left	paint	22375	f	2026-01-23
45	47	door_left	paint	32091	t	2025-12-18
46	47	bonnet	paint	26105	f	2025-12-24
47	50	door_right	paint	44780	t	2025-12-04
48	50	rear_bumper	repair	5040	f	2026-01-31
49	54	door_left	paint	27007	t	2025-12-26
50	54	door_right	paint	13055	f	2026-01-05
51	56	bonnet	paint	12023	f	2026-01-13
52	56	rear_bumper	replace	21264	t	2025-12-17
53	58	door_right	repair	36930	t	2026-01-17
54	59	rear_bumper	repair	32246	f	2025-12-20
55	60	front_bumper	replace	16118	t	2026-01-05
56	62	front_bumper	repair	32170	f	2025-12-22
57	62	front_bumper	repair	25768	f	2025-12-07
58	63	rear_bumper	paint	13322	t	2026-01-26
59	67	door_left	repair	4722	f	2026-01-04
60	68	bonnet	replace	11504	t	2026-01-14
61	68	door_right	repair	29093	f	2025-12-15
62	69	front_bumper	replace	40676	f	2025-12-23
63	71	bonnet	paint	33528	t	2025-12-08
64	72	bonnet	replace	44929	t	2026-01-06
65	72	front_bumper	replace	35955	t	2026-01-14
66	75	door_left	repair	17776	f	2025-12-10
67	77	bonnet	paint	15864	t	2025-12-24
68	78	bonnet	replace	43267	t	2025-12-27
69	79	rear_bumper	repair	13105	f	2025-12-11
70	79	front_bumper	replace	39937	t	2026-01-31
71	80	door_left	repair	40799	t	2025-12-15
72	80	door_right	repair	40495	t	2026-01-02
73	81	door_left	repair	38754	f	2026-01-03
74	81	door_right	paint	19048	f	2026-01-29
75	82	rear_bumper	paint	6926	f	2026-01-03
76	82	rear_bumper	paint	33437	t	2026-01-13
77	83	door_left	paint	23926	t	2025-12-16
78	83	bonnet	repair	27283	t	2026-01-13
79	85	door_left	paint	11029	t	2026-01-24
80	88	bonnet	paint	28175	t	2025-12-09
81	90	door_left	replace	40859	t	2026-01-02
82	91	door_right	paint	33593	f	2026-02-01
83	91	door_right	repair	8901	f	2026-01-18
84	93	front_bumper	replace	26127	f	2026-01-02
85	93	door_right	paint	42158	t	2025-12-10
86	95	door_left	repair	11777	f	2025-12-16
87	96	front_bumper	paint	26982	t	2025-12-28
88	97	door_left	repair	15756	f	2026-01-29
89	97	bonnet	paint	28319	f	2025-12-12
90	98	front_bumper	replace	43045	t	2026-01-08
91	98	door_left	repair	27457	f	2025-12-16
\.


--
-- Data for Name: vehicle_cards; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicle_cards (card_id, vehicle_type, manufacturer, model, manufacture_year, created_at) FROM stdin;
1	Car	Toyota	Fortuner	2019	2026-01-02
2	Car	Hyundai	Verna	2016	2025-11-08
3	Car	Maruti	Baleno	2015	2026-01-30
4	Car	Toyota	Corolla	2023	2025-11-17
5	Car	Toyota	Fortuner	2023	2025-12-11
6	SUV	Hyundai	Verna	2019	2025-10-22
7	Car	Toyota	Fortuner	2021	2025-12-21
8	Car	Kia	Seltos	2020	2026-01-20
9	SUV	Toyota	Corolla	2020	2025-10-17
10	SUV	Kia	Seltos	2022	2025-11-26
11	SUV	Toyota	Corolla	2023	2025-12-27
12	SUV	Maruti	Swift	2016	2026-01-28
13	SUV	Hyundai	i20	2018	2025-10-15
14	SUV	Toyota	Camry	2022	2025-11-13
15	Car	Kia	Sonet	2020	2026-01-07
16	Car	Kia	Seltos	2023	2025-11-01
17	Car	Hyundai	Creta	2021	2025-12-30
18	Car	Maruti	Baleno	2015	2026-01-04
19	SUV	Toyota	Camry	2019	2026-01-25
20	SUV	Hyundai	i20	2022	2025-12-14
21	Car	Honda	Amaze	2017	2026-01-02
22	SUV	Maruti	Baleno	2021	2025-12-18
23	Car	Hyundai	Verna	2022	2026-01-22
24	Car	Toyota	Corolla	2017	2025-10-24
25	Car	Honda	Amaze	2021	2025-11-18
26	SUV	Honda	City	2016	2025-11-07
27	SUV	Maruti	Baleno	2016	2025-12-27
28	Car	Honda	Amaze	2015	2025-11-02
29	Car	Kia	Seltos	2019	2025-10-18
30	Car	Maruti	Swift	2020	2025-10-28
31	Car	Hyundai	Verna	2020	2025-12-02
32	Car	Toyota	Camry	2019	2026-01-03
33	Car	Toyota	Fortuner	2016	2026-01-23
34	Car	Honda	City	2017	2025-11-10
35	Car	Honda	Amaze	2023	2025-10-14
36	SUV	Maruti	Swift	2023	2025-10-29
37	SUV	Hyundai	Creta	2020	2025-12-08
38	SUV	Maruti	Swift	2018	2026-01-05
39	SUV	Toyota	Corolla	2023	2026-01-04
40	Car	Maruti	Swift	2016	2025-11-04
41	Car	Toyota	Corolla	2015	2025-10-15
42	Car	Kia	Seltos	2019	2025-11-09
43	Car	Honda	City	2022	2026-01-02
44	SUV	Honda	City	2016	2026-01-21
45	SUV	Honda	Amaze	2021	2025-12-05
46	Car	Toyota	Corolla	2021	2025-11-01
47	Car	Kia	Seltos	2018	2026-01-09
48	SUV	Maruti	Swift	2021	2026-01-10
49	SUV	Kia	Seltos	2016	2025-12-08
50	Car	Maruti	Swift	2023	2025-10-18
51	Car	Toyota	Corolla	2017	2025-12-12
52	SUV	Honda	City	2021	2025-10-10
53	Car	Toyota	Camry	2015	2025-12-15
54	SUV	Kia	Sonet	2021	2025-11-05
55	SUV	Maruti	Swift	2018	2025-12-27
56	Car	Hyundai	Verna	2023	2026-01-26
57	Car	Kia	Seltos	2022	2025-11-30
58	Car	Maruti	Swift	2023	2026-01-23
59	Car	Hyundai	Verna	2016	2025-11-08
60	SUV	Hyundai	i20	2018	2025-11-20
61	Car	Maruti	Swift	2021	2025-11-10
62	SUV	Maruti	Baleno	2018	2025-11-09
63	Car	Kia	Sonet	2021	2026-01-17
64	SUV	Kia	Sonet	2016	2026-02-01
65	Car	Honda	City	2023	2026-01-06
66	SUV	Maruti	Swift	2020	2025-10-13
67	Car	Toyota	Camry	2019	2026-01-13
68	SUV	Honda	City	2023	2025-12-26
69	Car	Toyota	Camry	2016	2025-10-12
70	Car	Toyota	Camry	2019	2025-11-17
71	SUV	Hyundai	i20	2019	2025-11-30
72	SUV	Honda	City	2016	2025-11-13
73	SUV	Honda	City	2015	2025-12-22
74	SUV	Hyundai	i20	2022	2025-11-24
75	Car	Honda	City	2016	2025-10-05
76	Car	Hyundai	Creta	2023	2026-01-15
77	Car	Honda	City	2019	2025-12-18
78	SUV	Toyota	Corolla	2018	2025-11-09
79	SUV	Toyota	Fortuner	2021	2025-11-15
80	Car	Hyundai	i20	2017	2025-10-13
81	Car	Honda	City	2020	2025-10-25
82	Car	Honda	Amaze	2017	2025-10-25
83	SUV	Toyota	Corolla	2022	2026-01-05
84	SUV	Hyundai	Creta	2019	2025-10-20
85	Car	Hyundai	i20	2018	2025-12-13
86	SUV	Kia	Seltos	2019	2025-12-20
87	SUV	Maruti	Baleno	2015	2026-01-19
88	Car	Kia	Sonet	2015	2026-01-20
89	SUV	Maruti	Baleno	2020	2025-12-09
90	Car	Maruti	Baleno	2018	2026-01-01
91	SUV	Toyota	Corolla	2023	2025-10-07
92	Car	Maruti	Baleno	2021	2026-01-25
93	SUV	Kia	Seltos	2019	2025-11-30
94	SUV	Kia	Sonet	2021	2025-11-05
95	Car	Kia	Seltos	2021	2025-11-09
96	Car	Honda	Amaze	2021	2025-11-24
97	SUV	Toyota	Camry	2018	2025-12-09
98	SUV	Maruti	Baleno	2022	2025-12-08
99	SUV	Hyundai	Verna	2017	2025-11-10
100	SUV	Toyota	Fortuner	2020	2026-01-22
\.


--
-- Name: damage_detections damage_detections_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_detections
    ADD CONSTRAINT damage_detections_pkey PRIMARY KEY (damage_id);


--
-- Name: quotes quotes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.quotes
    ADD CONSTRAINT quotes_pkey PRIMARY KEY (quote_id);


--
-- Name: repairs repairs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.repairs
    ADD CONSTRAINT repairs_pkey PRIMARY KEY (repair_id);


--
-- Name: vehicle_cards vehicle_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicle_cards
    ADD CONSTRAINT vehicle_cards_pkey PRIMARY KEY (card_id);


--
-- PostgreSQL database dump complete
--

\unrestrict j9lFcfBbVY7712DJHWb7l82OPowcuAQPV7foJCHDrEbegr44BRHDMZdkD7QdArx

