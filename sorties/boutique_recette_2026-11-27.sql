--
-- PostgreSQL database dump
--

\restrict vcwrH8YDfLa8Emvb4BPX8r8L2P8lFBhbCrxEA3FNVo81Q0KZ79lzwoyfYJzuMP4

-- Dumped from database version 18.6 (Debian 18.6-1.pgdg13+2)
-- Dumped by pg_dump version 18.6 (Debian 18.6-1.pgdg13+2)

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
-- Name: ventes; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA ventes;


ALTER SCHEMA ventes OWNER TO postgres;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: clients; Type: TABLE; Schema: ventes; Owner: postgres
--

CREATE TABLE ventes.clients (
    id integer NOT NULL,
    nom text NOT NULL,
    prenom text NOT NULL,
    email text NOT NULL,
    telephone text,
    ville text,
    region text,
    date_naissance date,
    date_inscription date DEFAULT CURRENT_DATE,
    iban_chiffre bytea,
    iban_affichage text,
    iban_hmac text,
    CONSTRAINT clients_region_check CHECK ((region = ANY (ARRAY['Nord'::text, 'Sud'::text, 'Est'::text, 'Ouest'::text, 'IDF'::text])))
);


ALTER TABLE ventes.clients OWNER TO postgres;

--
-- Name: clients_id_seq; Type: SEQUENCE; Schema: ventes; Owner: postgres
--

CREATE SEQUENCE ventes.clients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ventes.clients_id_seq OWNER TO postgres;

--
-- Name: clients_id_seq; Type: SEQUENCE OWNED BY; Schema: ventes; Owner: postgres
--

ALTER SEQUENCE ventes.clients_id_seq OWNED BY ventes.clients.id;


--
-- Name: commandes; Type: TABLE; Schema: ventes; Owner: postgres
--

CREATE TABLE ventes.commandes (
    id integer NOT NULL,
    client_id integer,
    produit_id integer,
    region text,
    date_commande date,
    quantite integer,
    montant numeric(10,2),
    statut text
);


ALTER TABLE ventes.commandes OWNER TO postgres;

--
-- Name: commandes_id_seq; Type: SEQUENCE; Schema: ventes; Owner: postgres
--

CREATE SEQUENCE ventes.commandes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ventes.commandes_id_seq OWNER TO postgres;

--
-- Name: commandes_id_seq; Type: SEQUENCE OWNED BY; Schema: ventes; Owner: postgres
--

ALTER SEQUENCE ventes.commandes_id_seq OWNED BY ventes.commandes.id;


--
-- Name: paiements; Type: TABLE; Schema: ventes; Owner: postgres
--

CREATE TABLE ventes.paiements (
    id integer NOT NULL,
    commande_id integer,
    titulaire text,
    expiration text,
    date_paiement timestamp without time zone,
    pan_chiffre bytea,
    pan_affichage text
);


ALTER TABLE ventes.paiements OWNER TO postgres;

--
-- Name: paiements_id_seq; Type: SEQUENCE; Schema: ventes; Owner: postgres
--

CREATE SEQUENCE ventes.paiements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ventes.paiements_id_seq OWNER TO postgres;

--
-- Name: paiements_id_seq; Type: SEQUENCE OWNED BY; Schema: ventes; Owner: postgres
--

ALTER SEQUENCE ventes.paiements_id_seq OWNED BY ventes.paiements.id;


--
-- Name: produits; Type: TABLE; Schema: ventes; Owner: postgres
--

CREATE TABLE ventes.produits (
    id integer NOT NULL,
    libelle text NOT NULL,
    prix numeric(10,2) NOT NULL
);


ALTER TABLE ventes.produits OWNER TO postgres;

--
-- Name: produits_id_seq; Type: SEQUENCE; Schema: ventes; Owner: postgres
--

CREATE SEQUENCE ventes.produits_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ventes.produits_id_seq OWNER TO postgres;

--
-- Name: produits_id_seq; Type: SEQUENCE OWNED BY; Schema: ventes; Owner: postgres
--

ALTER SEQUENCE ventes.produits_id_seq OWNED BY ventes.produits.id;


--
-- Name: utilisateurs; Type: TABLE; Schema: ventes; Owner: postgres
--

CREATE TABLE ventes.utilisateurs (
    id integer NOT NULL,
    login text NOT NULL,
    mdp text NOT NULL,
    role text NOT NULL,
    mdp_algo text DEFAULT 'md5'::text NOT NULL
);


ALTER TABLE ventes.utilisateurs OWNER TO postgres;

--
-- Name: utilisateurs_id_seq; Type: SEQUENCE; Schema: ventes; Owner: postgres
--

CREATE SEQUENCE ventes.utilisateurs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ventes.utilisateurs_id_seq OWNER TO postgres;

--
-- Name: utilisateurs_id_seq; Type: SEQUENCE OWNED BY; Schema: ventes; Owner: postgres
--

ALTER SEQUENCE ventes.utilisateurs_id_seq OWNED BY ventes.utilisateurs.id;


--
-- Name: clients id; Type: DEFAULT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.clients ALTER COLUMN id SET DEFAULT nextval('ventes.clients_id_seq'::regclass);


--
-- Name: commandes id; Type: DEFAULT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.commandes ALTER COLUMN id SET DEFAULT nextval('ventes.commandes_id_seq'::regclass);


--
-- Name: paiements id; Type: DEFAULT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.paiements ALTER COLUMN id SET DEFAULT nextval('ventes.paiements_id_seq'::regclass);


--
-- Name: produits id; Type: DEFAULT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.produits ALTER COLUMN id SET DEFAULT nextval('ventes.produits_id_seq'::regclass);


--
-- Name: utilisateurs id; Type: DEFAULT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.utilisateurs ALTER COLUMN id SET DEFAULT nextval('ventes.utilisateurs_id_seq'::regclass);


--
-- Data for Name: clients; Type: TABLE DATA; Schema: ventes; Owner: postgres
--

COPY ventes.clients (id, nom, prenom, email, telephone, ville, region, date_naissance, date_inscription, iban_chiffre, iban_affichage, iban_hmac) FROM stdin;
1	Blanc	Adam	adam.blanc1@example.org	0600020264	Tours	Sud	1971-09-07	2023-01-06	\N	FR76 **** **** 0001	2e96105c29d2c92c48ffb367fa6e4b40db08207d649bcf83aa1cec30532a1e17
2	Simon	Anna	anna.simon2@example.org	0600028183	Rouen	Est	1993-05-13	2023-01-11	\N	FR76 **** **** 0002	73d68809233d210fefa83481fe8ebfe627494328a9406933cad1b3c4b8021ab4
3	Boyer	Hugo	hugo.boyer3@example.org	0600036102	Rennes	Ouest	1960-04-15	2023-01-16	\N	FR76 **** **** 0003	5413d234fd11475c1538d8d3b390d381f3f6d99b3bf02c48c71540510aea3793
4	Michel	Mila	mila.michel4@example.org	0600044021	Brest	IDF	1981-12-20	2023-01-21	\N	FR76 **** **** 0004	5e6c2df6ec165d22ab672c652a50e5f0b990350fd4ebb6fc2535c76410fb4da3
5	Chevalier	Theo	theo.chevalier5@example.org	0600051940	Nantes	Nord	2003-08-26	2023-01-26	\N	FR76 **** **** 0005	e1ff0445095b2029ed6cf9316e80ffbfed3328e5c4ac2aabdf7617676863ab87
6	Roux	Lea	lea.roux6@example.org	0600059859	Reims	Sud	1970-07-29	2023-01-31	\N	FR76 **** **** 0006	ecf0d78392a35ec73c119267b6c7b1aa05d830368f70c958943b19c2804bace1
7	Perrin	Ethan	ethan.perrin7@example.org	0600067778	Limoges	Est	1992-04-03	2023-02-05	\N	FR76 **** **** 0007	aee6b7a0fad973222a094484b26f9a18f9e3fbf14fa9ad49a7ca0393860a3ffb
8	Girard	Rose	rose.girard8@example.org	0600075697	Dijon	Ouest	1959-03-07	2023-02-10	\N	FR76 **** **** 0008	73e1cc37c834d915d58cd239ec782efe46efbaa079ee9820f807f658bfef8a93
26	Roux	Lea	lea.roux26@example.org	0600218239	Rouen	Sud	1966-02-20	2023-05-11	\N	FR76 **** **** 0026	afd65034e02f3c154fe3e1e20d7ee4178abf9b4238b5c54ddb154ef6a0fd6e81
58	Morin	Zoe	zoe.morin58@example.org	0600471647	Lille	Ouest	2002-11-06	2023-10-18	\N	FR76 **** **** 0058	80057c23f9b3f9c6628783dcd8d6b752e8153fa21cf7270b5ed5a56d6e664740
59	Andre	Jules	jules.andre59@example.org	0600479566	Nancy	IDF	1969-10-09	2023-10-23	\N	FR76 **** **** 0059	4f001268170d7436459014f0103c7644eff8863a9697dc416725c1f06e7fa5b1
60	Durand	Alice	alice.durand60@example.org	0600487485	Lyon	Nord	1991-06-15	2023-10-28	\N	FR76 **** **** 0060	b0814b34f925e8ea07a1014a9a13ae2290593704a2562c5114948dbed4b680d7
61	Blanc	Adam	adam.blanc61@example.org	0600495404	Tours	Sud	1958-05-18	2023-11-02	\N	FR76 **** **** 0061	9a814a7253116fcdc392ca48cbbe9964dc57aaa60971cb3aa0da2be0f3e25226
62	Simon	Anna	anna.simon62@example.org	0600503323	Rouen	Est	1980-01-22	2023-11-07	\N	FR76 **** **** 0062	8991d0eea1401e3796d8746ef2d6dc9b84ae8658d3f1c24a5ea77086bbe1f1c3
63	Boyer	Hugo	hugo.boyer63@example.org	0600511242	Rennes	Ouest	2001-09-27	2023-11-12	\N	FR76 **** **** 0063	341b89f5251d5c97681b8408efd9e3c98d8b5d34ab0dac65e0e0003d755b76cf
64	Michel	Mila	mila.michel64@example.org	0600519161	Brest	IDF	1968-08-30	2023-11-17	\N	FR76 **** **** 0064	08eb752216ee3f7625ed3d6ef54e22ec40f3f2400943eb0a9bbb9979863242d1
65	Chevalier	Theo	theo.chevalier65@example.org	0600527080	Nantes	Nord	1990-05-06	2023-11-22	\N	FR76 **** **** 0065	25c713083a606319ebd84f2a58648cedaab60519cedc59f778020cb6e1fd34fd
66	Roux	Lea	lea.roux66@example.org	0600534999	Reims	Sud	1957-04-08	2023-11-27	\N	FR76 **** **** 0066	9730e1876be5321ab8823d8485dce349f0ed5c4dc96d09b6f0351dc258c4d00a
67	Perrin	Ethan	ethan.perrin67@example.org	0600542918	Limoges	Est	1978-12-13	2023-12-02	\N	FR76 **** **** 0067	83f9bcd56f7f8a9d20d93bb6062a6729bafde4a2091c1d52c01ee2d0615aef1d
68	Girard	Rose	rose.girard68@example.org	0600550837	Dijon	Ouest	2000-08-18	2023-12-07	\N	FR76 **** **** 0068	d2a9a0ba3aba6f8e70442491cd0c3a937dd299d2f572ec2ad2fae11b02099b04
69	Faure	Noah	noah.faure69@example.org	0600558756	Amiens	IDF	1967-07-22	2023-12-12	\N	FR76 **** **** 0069	35631e0a4d2f16effc0d9f11f747cdbd1ae66e97d9e0a08579e5e5261ca6e956
70	Mercier	Nina	nina.mercier70@example.org	0600566675	Lille	Nord	1989-03-27	2023-12-17	\N	FR76 **** **** 0070	6d8da9cdabf3a610356aa208a40e18947bab3a0470e5c9645beddbb993c858a5
71	Moreau	Axel	axel.moreau71@example.org	0600574594	Nancy	Sud	1956-02-28	2023-12-22	\N	FR76 **** **** 0071	2419b298d7e477b11dcb6eccbae07415b393b829e98df0ea6dbacf473138b22a
72	Guerin	Jade	jade.guerin72@example.org	0600582513	Lyon	Est	1977-11-03	2023-12-27	\N	FR76 **** **** 0072	3b108f80040308fce465c5b08b144558f6936730d3eaca84eef77066c7e64458
73	Laurent	Louis	louis.laurent73@example.org	0600590432	Tours	Ouest	1999-07-10	2024-01-01	\N	FR76 **** **** 0073	e9631d88f04a0f5c9cdbab90e9b5ecec97bbe1208450bbf7becb3acb15b48160
74	Garnier	Eva	eva.garnier74@example.org	0600598351	Rouen	IDF	1966-06-12	2024-01-06	\N	FR76 **** **** 0074	12a50a5ea6f77754a85e6abdf6897a8a99eccde51c04a08ab9fe8a19947565f0
75	Garcia	Liam	liam.garcia75@example.org	0600606270	Rennes	Nord	1988-02-16	2024-01-11	\N	FR76 **** **** 0075	7609286676ece83e85f19882eee549219809c0aa1bed78d93a42570a25f68a1c
76	Francois	Lina	lina.francois76@example.org	0600614189	Brest	Sud	1955-01-19	2024-01-16	\N	FR76 **** **** 0076	f1e4253d198539bf53cdb7cf05a4fce7c0e5f136e0894a7ba33538ed2b10341f
77	Fournier	Tom	tom.fournier77@example.org	0600622108	Nantes	Est	1976-09-24	2024-01-21	\N	FR76 **** **** 0077	9e1daff94c593de5962ba44cf89d0d8ad934cdc482be855656e04d858bbb2009
78	Morin	Zoe	zoe.morin78@example.org	0600630027	Reims	Ouest	1998-05-31	2024-01-26	\N	FR76 **** **** 0078	94b0d80551a67a27463ae7835b520fce39556f1adb2543cfa0156edf419d6526
79	Andre	Jules	jules.andre79@example.org	0600637946	Limoges	IDF	1965-05-03	2024-01-31	\N	FR76 **** **** 0079	cc3afe23211d9c453234306dfa5cba85b2bc6b1b2d196bd3e10239d130cd5197
80	Durand	Alice	alice.durand80@example.org	0600645865	Dijon	Nord	1987-01-07	2024-02-05	\N	FR76 **** **** 0080	52391b3505d11b5b6edaaf31fef51e49b4defdb524491d3fe1d7ce2a6ada1d61
81	Blanc	Adam	adam.blanc81@example.org	0600653784	Amiens	Sud	1953-12-10	2024-02-10	\N	FR76 **** **** 0081	057ea83aabcef561c761e968eec1939ceb39ceb27f8b9f1b88aa506988446526
82	Simon	Anna	anna.simon82@example.org	0600661703	Lille	Est	1975-08-16	2024-02-15	\N	FR76 **** **** 0082	dcf1be646a390f474f749867581d2ec43af81270080d070137848de3c60ef8ed
84	Michel	Mila	mila.michel84@example.org	0600677541	Lyon	IDF	1964-03-24	2024-02-25	\N	FR76 **** **** 0084	427a4583f2e4fa63fe9fc096a5325dc7ccf918eba21019173c1c435a4193c64b
85	Chevalier	Theo	theo.chevalier85@example.org	0600685460	Tours	Nord	1985-11-28	2024-03-01	\N	FR76 **** **** 0085	34c71d3f44d193238b9efad17a28b72d5c658135a7ad4330feeac449027a76de
87	Perrin	Ethan	ethan.perrin87@example.org	0600701298	Rennes	Est	1974-07-07	2024-03-11	\N	FR76 **** **** 0087	feb3ef731d44c421b07cde1be907de2a5a69dc2c1e5a86087136ecd4693b8cdd
88	Girard	Rose	rose.girard88@example.org	0600709217	Brest	Ouest	1996-03-12	2024-03-16	\N	FR76 **** **** 0088	0cd36417dfffc42f4ff1fd75d76a977e0b1f24715deb8268e90f1dbbe06d1211
89	Faure	Noah	noah.faure89@example.org	0600717136	Nantes	IDF	1963-02-13	2024-03-21	\N	FR76 **** **** 0089	328335114eda7236107eb41f8b65dae13b8d4c1f480246d82322fbf421a21ff3
90	Mercier	Nina	nina.mercier90@example.org	0600725055	Reims	Nord	1984-10-19	2024-03-26	\N	FR76 **** **** 0090	8c29cf70be85734015dbe020bb96f27908f5755fff86f841373813ec48f77690
91	Moreau	Axel	axel.moreau91@example.org	0600732974	Limoges	Sud	1951-09-22	2024-03-31	\N	FR76 **** **** 0091	e412c13f09229545c996438cf026bbadc28811054271cd31218e5c3d3e19b822
92	Guerin	Jade	jade.guerin92@example.org	0600740893	Dijon	Est	1973-05-28	2024-04-05	\N	FR76 **** **** 0092	c797994d989c5b225aab8bdca77b4723a1625f916eb2897b5f5beb995e1ed4db
93	Laurent	Louis	louis.laurent93@example.org	0600748812	Amiens	Ouest	1995-02-01	2024-04-10	\N	FR76 **** **** 0093	d78012129e61436eef025679252cfb37d799f4447e20663abcf0f23c913dec3b
94	Garnier	Eva	eva.garnier94@example.org	0600756731	Lille	IDF	1962-01-04	2024-04-15	\N	FR76 **** **** 0094	ef1cdb96479f0f162c19228deca993f4d7a61717a3ff4db0be30bf7fb58471f1
95	Garcia	Liam	liam.garcia95@example.org	0600764650	Nancy	Nord	1983-09-10	2024-04-20	\N	FR76 **** **** 0095	16df8010410627462fe0b42eb8cbac4ea05ba094008ed3ea32a34840e2725d43
46	Roux	Lea	lea.roux46@example.org	0600376619	Lille	Sud	1961-09-14	2023-08-19	\N	FR76 **** **** 0046	7711ce6347637593c919ab2846e319bad68dbafaa0e831dbae897fa5b31b648e
96	Francois	Lina	lina.francois96@example.org	0600772569	Lyon	Sud	1950-08-13	2024-04-25	\N	FR76 **** **** 0096	a9adf78778a7a1d1cceeb55658a3a88ec05e9af627bbc4e9242f0c403b340027
97	Fournier	Tom	tom.fournier97@example.org	0600780488	Tours	Est	1972-04-18	2024-04-30	\N	FR76 **** **** 0097	cb6cf790e7baaf6b0ce32f6e7724591957c743d0b39abccdc8c8e596d44f97de
98	Morin	Zoe	zoe.morin98@example.org	0600788407	Rouen	Ouest	1993-12-23	2024-05-05	\N	FR76 **** **** 0098	7e2130e42126342b4342a7602243b16cac946d911538d5ff8b5fc7a38cde0b33
99	Andre	Jules	jules.andre99@example.org	0600796326	Rennes	IDF	1960-11-25	2024-05-10	\N	FR76 **** **** 0099	9d5c54252ffe44663ef785f82f6119bdce401696a1235277f88c96c732c3f8be
100	Durand	Alice	alice.durand100@example.org	0600804245	Brest	Nord	1982-08-01	2024-05-15	\N	FR76 **** **** 0100	857885319bbdc2d642960444f8f7ff7590e8729d469351d30e626ce4023abb7c
101	Blanc	Adam	adam.blanc101@example.org	0600812164	Nantes	Sud	2004-04-06	2024-05-20	\N	FR76 **** **** 0101	616a755f7d2f85753b3791750eba8dea918366ef3fa91b8dd74c40ca99bc6b9d
102	Simon	Anna	anna.simon102@example.org	0600820083	Reims	Est	1971-03-10	2024-05-25	\N	FR76 **** **** 0102	84fd764a96b3733df09d9264abcac7f7a5d40844aa81b29c34e3b5c2995873ca
103	Boyer	Hugo	hugo.boyer103@example.org	0600828002	Limoges	Ouest	1992-11-13	2024-05-30	\N	FR76 **** **** 0103	170527dfa0c206e3cc459125a15825a3919bb1963441c04a71fa18ca235cdba5
104	Michel	Mila	mila.michel104@example.org	0600835921	Dijon	IDF	1959-10-17	2024-06-04	\N	FR76 **** **** 0104	0c20a45149fdf3396a552c2dd6f61c9d717f945e19c4b5d66bc179e1781bd724
105	Chevalier	Theo	theo.chevalier105@example.org	0600843840	Amiens	Nord	1981-06-22	2024-06-09	\N	FR76 **** **** 0105	56b971e841e57f0e7253a72f2539ef180e48d02c3643f9d7d47a65ff63a31fab
107	Perrin	Ethan	ethan.perrin107@example.org	0600859678	Nancy	Est	1970-01-29	2024-06-19	\N	FR76 **** **** 0107	4f49180a181a7e2dbb9029590ee2c98580cccd35d15e1e668b8f1722fdfe9508
108	Girard	Rose	rose.girard108@example.org	0600867597	Lyon	Ouest	1991-10-05	2024-06-24	\N	FR76 **** **** 0108	45313239efed538ebc4db84d8d4c6a5b5ca98a885c9bd518aa6a905378eb9b6c
109	Faure	Noah	noah.faure109@example.org	0600875516	Tours	IDF	1958-09-07	2024-06-29	\N	FR76 **** **** 0109	28ea83c5f4a468cc9d38d12fd7d8707e30c35a4ac8080240bab66e74ca3bcb97
110	Mercier	Nina	nina.mercier110@example.org	0600883435	Rouen	Nord	1980-05-13	2024-07-04	\N	FR76 **** **** 0110	6f97841ff383759a87bc617cb13a3d9be77b11accc192a9f08a72ba92ad6bda0
111	Moreau	Axel	axel.moreau111@example.org	0600891354	Rennes	Sud	2002-01-17	2024-07-09	\N	FR76 **** **** 0111	ea4e6f883c1948608c64c5a296e007b64981c64ecea9f599934834189e8fe218
113	Laurent	Louis	louis.laurent113@example.org	0600907192	Nantes	Ouest	1990-08-26	2024-07-19	\N	FR76 **** **** 0113	094ca1ef3e2c50541560cc41d8f68e5bfea33abacd360f6076882f63717f0749
114	Garnier	Eva	eva.garnier114@example.org	0600915111	Reims	IDF	1957-07-29	2024-07-24	\N	FR76 **** **** 0114	c6d066043074f7a804c1e45d941e36aa5b072f1167ddc4e8252263faafb1d30d
115	Garcia	Liam	liam.garcia115@example.org	0600923030	Limoges	Nord	1979-04-04	2024-07-29	\N	FR76 **** **** 0115	da52f1b82516c4260f9fcf5d800d090224e22607a74e9535bbeace5c72023822
116	Francois	Lina	lina.francois116@example.org	0600930949	Dijon	Sud	2000-12-08	2024-08-03	\N	FR76 **** **** 0116	6c222875b7f280314e6dd75beedc00679e8bcefb0180a54203e7fe4aba84ee42
117	Fournier	Tom	tom.fournier117@example.org	0600938868	Amiens	Est	1967-11-11	2024-08-08	\N	FR76 **** **** 0117	ddd2adc7685b4b63eb22350be025103aa2b13ada05754f5755eb0bb378ab2128
118	Morin	Zoe	zoe.morin118@example.org	0600946787	Lille	Ouest	1989-07-17	2024-08-13	\N	FR76 **** **** 0118	8e6307c2ba3c06fc7ee1d094b5c390286cc954317bf0e0cbdbfef21a3aac9006
119	Andre	Jules	jules.andre119@example.org	0600954706	Nancy	IDF	1956-06-19	2024-08-18	\N	FR76 **** **** 0119	1f38b6456e8ba1213accbaa8ca63987762157c0b4432a0dff8b4097e4725ece6
120	Durand	Alice	alice.durand120@example.org	0600962625	Lyon	Nord	1978-02-23	2024-08-23	\N	FR76 **** **** 0120	0abe5855ded3798a3be13d8b1812b4201b9ad707cfa9d38821ec24690db85d05
121	Blanc	Adam	adam.blanc121@example.org	0600970544	Tours	Sud	1999-10-30	2024-08-28	\N	FR76 **** **** 0121	b2c30ed5b595da40329456e3de55aad57b579f1e8283f7b3eb91ee6a81358837
122	Simon	Anna	anna.simon122@example.org	0600978463	Rouen	Est	1966-10-02	2024-09-02	\N	FR76 **** **** 0122	604160afc3f1f0360d393b3788638a50a9f011705fd689b9eda694b07137e5e9
123	Boyer	Hugo	hugo.boyer123@example.org	0600986382	Rennes	Ouest	1988-06-07	2024-09-07	\N	FR76 **** **** 0123	fdfd86a4caabaef7764b23331bae2fb4611e64c7af319575d6b28fd83771faf5
124	Michel	Mila	mila.michel124@example.org	0600994301	Brest	IDF	1955-05-11	2024-09-12	\N	FR76 **** **** 0124	9ce2eaca623bb50aa9f2f16d55ae7c62e074e25aaf224c32d8176a4b9618c865
125	Chevalier	Theo	theo.chevalier125@example.org	0601002220	Nantes	Nord	1977-01-14	2024-09-17	\N	FR76 **** **** 0125	c9231fbbadd0c8f068b725e9c04bb8d0e191c5e3e6e057c0a3f165d4d12ff340
126	Roux	Lea	lea.roux126@example.org	0601010139	Reims	Sud	1998-09-20	2024-09-22	\N	FR76 **** **** 0126	5b61c1026b3c6273369bc80c1b56e481e61d1342f08ef3ec5c41b890231dc9fd
127	Perrin	Ethan	ethan.perrin127@example.org	0601018058	Limoges	Est	1965-08-23	2024-09-27	\N	FR76 **** **** 0127	7a3ec043d5501da1b55c55504e48e279e4dfe36e501606a8c60de0aed6946039
128	Girard	Rose	rose.girard128@example.org	0601025977	Dijon	Ouest	1987-04-29	2024-10-02	\N	FR76 **** **** 0128	0147ad7e19541e19d6517e39fc15c8b6ce8c22d843a6626b3a740cfe5714e594
129	Faure	Noah	noah.faure129@example.org	0601033896	Amiens	IDF	1954-04-01	2024-10-07	\N	FR76 **** **** 0129	d9e0140d397299a87955d5348efd340dd0ec84606653b20ed2fdcc5b11bbb220
130	Mercier	Nina	nina.mercier130@example.org	0601041815	Lille	Nord	1975-12-06	2024-10-12	\N	FR76 **** **** 0130	4cf1ce663369c39666b4be90a46c65fdee14d425fa274d76534120e1dd36fc60
131	Moreau	Axel	axel.moreau131@example.org	0601049734	Nancy	Sud	1997-08-11	2024-10-17	\N	FR76 **** **** 0131	4ad2b0ad2b3010292f3a69b4f3e6986f0989d29e96ad2c870dc8d0c0722fda1b
132	Guerin	Jade	jade.guerin132@example.org	0601057653	Lyon	Est	1964-07-14	2024-10-22	\N	FR76 **** **** 0132	a05b2c8feee52b4e928c20ff6535bb1428299b2286b278b4653e4299e64b9d18
133	Laurent	Louis	louis.laurent133@example.org	0601065572	Tours	Ouest	1986-03-20	2024-10-27	\N	FR76 **** **** 0133	a08d33df65cfe240b2fa7b8be387152bcae739266a564bdbd561ee67d58d0f0e
86	Roux	Lea	lea.roux86@example.org	0600693379	Rouen	Sud	1952-10-31	2024-03-06	\N	FR76 **** **** 0086	cc0a047aa779ebd577a12cd53d04afa64861df35217dff66ece03037a5672a4e
134	Garnier	Eva	eva.garnier134@example.org	0601073491	Rouen	IDF	1953-02-20	2024-11-01	\N	FR76 **** **** 0134	c34264e8ec41f274baa1554a68a4e9a19354f6e878d78c4965392d2d777c7a9a
135	Garcia	Liam	liam.garcia135@example.org	0601081410	Rennes	Nord	1974-10-27	2024-11-06	\N	FR76 **** **** 0135	f33db8b02980a41d8fd342d4ad6d4fde86d744feeb190b45f470f0d01c5a9248
136	Francois	Lina	lina.francois136@example.org	0601089329	Brest	Sud	1996-07-02	2024-11-11	\N	FR76 **** **** 0136	c97db6c10716f5e572146365db7cc1aa4f354692342bf3dd280bca2e2c0756b9
137	Fournier	Tom	tom.fournier137@example.org	0601097248	Nantes	Est	1963-06-05	2024-11-16	\N	FR76 **** **** 0137	40e9a7173983be50bb1d70d5260e279a1d87835a12023df83a8fa9ef24e7ed58
138	Morin	Zoe	zoe.morin138@example.org	0601105167	Reims	Ouest	1985-02-08	2024-11-21	\N	FR76 **** **** 0138	ca72f142f425ff11e6cbe2452b3e12bc2988c8456cbe8ba8e4d4744cab78539c
140	Durand	Alice	alice.durand140@example.org	0601121005	Dijon	Nord	1973-09-17	2024-12-01	\N	FR76 **** **** 0140	342cf75fe780397eee9af554e83ce9c826788d9d03304aadc096aa9ed7fd7ab2
141	Blanc	Adam	adam.blanc141@example.org	0601128924	Amiens	Sud	1995-05-24	2024-12-06	\N	FR76 **** **** 0141	ffabf89bb0355d4df04114bb4218929b9a56fc3a6d012ef64fa4aa425cec5ccc
142	Simon	Anna	anna.simon142@example.org	0601136843	Lille	Est	1962-04-26	2024-12-11	\N	FR76 **** **** 0142	538f8dc737a34cc15c4b36a1c36388ee3f6cc61393fa5a074d6f92da1fbd06ea
143	Boyer	Hugo	hugo.boyer143@example.org	0601144762	Nancy	Ouest	1983-12-31	2024-12-16	\N	FR76 **** **** 0143	367026005a2fa12b86ce3a26a13f5515b9ef429c3f79c5a993810fb7263ed251
144	Michel	Mila	mila.michel144@example.org	0601152681	Lyon	IDF	1950-12-03	2024-12-21	\N	FR76 **** **** 0144	f26b338be553a996f3c947b4e3b1d3b160b168eda74745697f14a8fb15d749dc
145	Chevalier	Theo	theo.chevalier145@example.org	0601160600	Tours	Nord	1972-08-08	2024-12-26	\N	FR76 **** **** 0145	a8d199f4d744653bf5556d3ba98d035ac242bda1cf7aa41576e86e44fa49263c
146	Roux	Lea	lea.roux146@example.org	0601168519	Rouen	Sud	1994-04-14	2024-12-31	\N	FR76 **** **** 0146	4a3128f15ef242201253fd8cdb3313a57ddac9f914df18534b7a236937a874b9
147	Perrin	Ethan	ethan.perrin147@example.org	0601176438	Rennes	Est	1961-03-17	2025-01-05	\N	FR76 **** **** 0147	99d9bf3a12aa23c57d5ac6bf4d024f63666128a54a2482db2c1158a1f56ed220
148	Girard	Rose	rose.girard148@example.org	0601184357	Brest	Ouest	1982-11-21	2025-01-10	\N	FR76 **** **** 0148	090c077dea3dd4b635934efc5b2b0a81f5b2010cba83662ae83a3b3225bf2b1d
149	Faure	Noah	noah.faure149@example.org	0601192276	Nantes	IDF	2004-07-27	2025-01-15	\N	FR76 **** **** 0149	62d65ae80162cdd2f9b1a662d698b39a3e552b6200cd812c8e8f546df7912b10
150	Mercier	Nina	nina.mercier150@example.org	0601200195	Reims	Nord	1971-06-30	2025-01-20	\N	FR76 **** **** 0150	d7b1cbd00c55b3bdcb4e4c732093a5bc7b73eacd57c9369a98f599daf7ad5353
151	Moreau	Axel	axel.moreau151@example.org	0601208114	Limoges	Sud	1993-03-05	2025-01-25	\N	FR76 **** **** 0151	a4a49a5f9e84877c0e5b4cdb493cf5626f239f18ba220f687d0e4040300289ae
152	Guerin	Jade	jade.guerin152@example.org	0601216033	Dijon	Est	1960-02-06	2025-01-30	\N	FR76 **** **** 0152	fe6039ad447aea2f0dc2183ee12e7c0d683a45594e899714c0b53b9458fd115b
153	Laurent	Louis	louis.laurent153@example.org	0601223952	Amiens	Ouest	1981-10-12	2025-02-04	\N	FR76 **** **** 0153	aae8d89d917d98131e39489667aedb57e9d969d8e253ee8d3b371691c05fb1e2
154	Garnier	Eva	eva.garnier154@example.org	0601231871	Lille	IDF	2003-06-18	2025-02-09	\N	FR76 **** **** 0154	ed1c0d172e9b4a359a8ded1ce9e11ba914098f5130a10c7b782c27d4ce4ba80c
155	Garcia	Liam	liam.garcia155@example.org	0601239790	Nancy	Nord	1970-05-21	2025-02-14	\N	FR76 **** **** 0155	21b6e112e44d568862ddc054d14a356d2f067da081f0895fbd3ba63c49723633
156	Francois	Lina	lina.francois156@example.org	0601247709	Lyon	Sud	1992-01-25	2025-02-19	\N	FR76 **** **** 0156	3b7d04911078d906c78e6347c4bb08d4e7f3476c0cae4d2db1bb6e7cf9abc588
157	Fournier	Tom	tom.fournier157@example.org	0601255628	Tours	Est	1958-12-28	2025-02-24	\N	FR76 **** **** 0157	bbeca10d8f52b2c8706409a334cf5f764ac9fe6ecc6433515710220461534e57
158	Morin	Zoe	zoe.morin158@example.org	0601263547	Rouen	Ouest	1980-09-02	2025-03-01	\N	FR76 **** **** 0158	a7c40f54c87423af9504247ae0e89612b22282a6838d6afb7315d1158228f1cd
159	Andre	Jules	jules.andre159@example.org	0601271466	Rennes	IDF	2002-05-09	2025-03-06	\N	FR76 **** **** 0159	7d9a3a80f026bdb58021f9dfe9bb69adf8ea8c7bc350907f1b2637b5116e612c
160	Durand	Alice	alice.durand160@example.org	0601279385	Brest	Nord	1969-04-11	2025-03-11	\N	FR76 **** **** 0160	cfd86d5d0073845c1bed678d225ec30f2636d984499a3b92d42fc5b9b1c890cb
161	Blanc	Adam	adam.blanc161@example.org	0601287304	Nantes	Sud	1990-12-16	2025-03-16	\N	FR76 **** **** 0161	e71cbb998cdffe49c59c38cef9923e3bd0e98287dcd0a4e0150aad80bacbe923
162	Simon	Anna	anna.simon162@example.org	0601295223	Reims	Est	1957-11-18	2025-03-21	\N	FR76 **** **** 0162	91721486a7317fcff5b35dbc11a0f58a456441a27f3da4075dcdca3c044faf31
163	Boyer	Hugo	hugo.boyer163@example.org	0601303142	Limoges	Ouest	1979-07-25	2025-03-26	\N	FR76 **** **** 0163	ac6f7d0e3bdbd7f694d15beb192b38d7ae24ab816f88f65e52a360780ed4e001
164	Michel	Mila	mila.michel164@example.org	0601311061	Dijon	IDF	2001-03-30	2025-03-31	\N	FR76 **** **** 0164	0e43233d66fe61cc98571883a8608dbd12b7eb246d1537f4d33b2b63a21124b2
165	Chevalier	Theo	theo.chevalier165@example.org	0601318980	Amiens	Nord	1968-03-02	2025-04-05	\N	FR76 **** **** 0165	d750957d3387dd51feb557612725e599fc7ec2c88bb901558fe4f0bc1e074f9a
168	Girard	Rose	rose.girard168@example.org	0601342737	Lyon	Ouest	1978-06-15	2025-04-20	\N	FR76 **** **** 0168	7ceecfeed0a66cce2462729faf96a6be31db69df316df13c217f49f6cc287d60
169	Faure	Noah	noah.faure169@example.org	0601350656	Tours	IDF	2000-02-19	2025-04-25	\N	FR76 **** **** 0169	a23b8228f8a4efdcf03877c2446233ddd587fb3f8b2df91f848b0b00c2651e2a
170	Mercier	Nina	nina.mercier170@example.org	0601358575	Rouen	Nord	1967-01-22	2025-04-30	\N	FR76 **** **** 0170	685dff99a6e63d0d50b065f7360e4ac06b23f8a2083d6fd1eca729349c62c51a
171	Moreau	Axel	axel.moreau171@example.org	0601366494	Rennes	Sud	1988-09-27	2025-05-05	\N	FR76 **** **** 0171	80d0c74245eba02ce2a65caffe8063a092805e6e0e92446c9fa56dcd25bfb5d9
172	Guerin	Jade	jade.guerin172@example.org	0601374413	Brest	Est	1955-08-31	2025-05-10	\N	FR76 **** **** 0172	0ae563b5746446c04d4644594b3f67288a2fa5d434ba74ce29867971cecacd4a
106	Roux	Lea	lea.roux106@example.org	0600851759	Lille	Sud	2003-02-26	2024-06-14	\N	FR76 **** **** 0106	3667e0b46157d1e0f0291ed31994083c096b6d0f49bc86753202a7882bcc1b8d
173	Laurent	Louis	louis.laurent173@example.org	0601382332	Nantes	Ouest	1977-05-06	2025-05-15	\N	FR76 **** **** 0173	e885dc9caea54f8ad16fc59a5f13ae83bce00b3bc697da59c1ed8eb79d3eb18d
174	Garnier	Eva	eva.garnier174@example.org	0601390251	Reims	IDF	1999-01-10	2025-05-20	\N	FR76 **** **** 0174	0cd94381efb821d1320afd5a187cb0e21c5a8c2b620867b76c21e6dbcd26bf26
175	Garcia	Liam	liam.garcia175@example.org	0601398170	Limoges	Nord	1965-12-13	2025-05-25	\N	FR76 **** **** 0175	2c7a8c89317ab990a9bf764040643e023d5867b65f503ccb3d162dab1ec58cab
176	Francois	Lina	lina.francois176@example.org	0601406089	Dijon	Sud	1987-08-19	2025-05-30	\N	FR76 **** **** 0176	dc2f912bb3e936e2c0b0817a49d5ef4888d060af285b2a80d1476670f2169aa5
177	Fournier	Tom	tom.fournier177@example.org	0601414008	Amiens	Est	1954-07-22	2025-06-04	\N	FR76 **** **** 0177	40603d743fb91fe245f9eb804b5d3455c94f35bc9d88fba4f2e9a3f9d7526086
178	Morin	Zoe	zoe.morin178@example.org	0601421927	Lille	Ouest	1976-03-27	2025-06-09	\N	FR76 **** **** 0178	9656fad3494361b3e90717c866dcefcecc24510a7a29bc226aed8ceab43203f2
179	Andre	Jules	jules.andre179@example.org	0601429846	Nancy	IDF	1997-12-01	2025-06-14	\N	FR76 **** **** 0179	efef667c584a77ff56dc408f45ad159d7756ed05f4d11490e2aa8baf8bf75500
180	Durand	Alice	alice.durand180@example.org	0601437765	Lyon	Nord	1964-11-03	2025-06-19	\N	FR76 **** **** 0180	776156973abc36ec680e44b070ca85edcea48a4fe9824c006524e95c65f5df7c
181	Blanc	Adam	adam.blanc181@example.org	0601445684	Tours	Sud	1986-07-10	2025-06-24	\N	FR76 **** **** 0181	bb91060c93c7b7151d59aa8688594aebf9988cc4bdc1c2dadf92cbef7a487526
182	Simon	Anna	anna.simon182@example.org	0601453603	Rouen	Est	1953-06-12	2025-06-29	\N	FR76 **** **** 0182	83daf1f5587534b781b7b4a002430ae7a0631b82b7340ecc46ace8123a8c09c9
183	Boyer	Hugo	hugo.boyer183@example.org	0601461522	Rennes	Ouest	1975-02-16	2025-07-04	\N	FR76 **** **** 0183	489881449c2b3413b8db1c55b3df15569f61f9382e1ce57497c386887d1b605a
184	Michel	Mila	mila.michel184@example.org	0601469441	Brest	IDF	1996-10-22	2025-07-09	\N	FR76 **** **** 0184	1e5904435a8cc859510150c24e55421306aec9fed2ea6e335b8dd1cc5df9506f
185	Chevalier	Theo	theo.chevalier185@example.org	0601477360	Nantes	Nord	1963-09-25	2025-07-14	\N	FR76 **** **** 0185	edc13b4e6d3874176990fa5b264ae97d4857b1325d99f15f183ef0b1af233369
186	Roux	Lea	lea.roux186@example.org	0601485279	Reims	Sud	1985-05-31	2025-07-19	\N	FR76 **** **** 0186	bc6fd15da208cf280261f235cc77758ab0cfb3dbb75d12471cf1f1b56e2b01f3
187	Perrin	Ethan	ethan.perrin187@example.org	0601493198	Limoges	Est	1952-05-03	2025-07-24	\N	FR76 **** **** 0187	d19bef64afefc221d4bac81e646b4a434190d5b15d0dbbd262e1800fd8713aa8
188	Girard	Rose	rose.girard188@example.org	0601501117	Dijon	Ouest	1974-01-07	2025-07-29	\N	FR76 **** **** 0188	349f464885b76708fd75103d48804d62ff68334cfb1efed56d806e775daca3fd
189	Faure	Noah	noah.faure189@example.org	0601509036	Amiens	IDF	1995-09-13	2025-08-03	\N	FR76 **** **** 0189	a4f5ef85177998e7043c4df8815b58511a7e5ffbe96fba59982fd03ca5f9001e
190	Mercier	Nina	nina.mercier190@example.org	0601516955	Lille	Nord	1962-08-16	2025-08-08	\N	FR76 **** **** 0190	480f3a0a5609c0dfab80aef9710ba82a19cac79cf957023e8eb66b1a19aee857
191	Moreau	Axel	axel.moreau191@example.org	0601524874	Nancy	Sud	1984-04-21	2025-08-13	\N	FR76 **** **** 0191	814f0a44df73bb125ccb6548a6e0c44ecff1b3a5c7b5eda75541fecc5b7e3857
192	Guerin	Jade	jade.guerin192@example.org	0601532793	Lyon	Est	1951-03-25	2025-08-18	\N	FR76 **** **** 0192	3de6015918c5811b4b196b8f196d9cf76b9ed33c0b2b983761a407d751a7d04b
193	Laurent	Louis	louis.laurent193@example.org	0601540712	Tours	Ouest	1972-11-28	2025-08-23	\N	FR76 **** **** 0193	db0aa8b9850dfe6ee5af41b10eace814f134fa3422d830718070c2abaa541900
194	Garnier	Eva	eva.garnier194@example.org	0601548631	Rouen	IDF	1994-08-04	2025-08-28	\N	FR76 **** **** 0194	be4a84f23b9a1e1b7979b75ac403a7a70785f4e1d5b0b95ea7bdfe4161c3d611
195	Garcia	Liam	liam.garcia195@example.org	0601556550	Rennes	Nord	1961-07-07	2025-09-02	\N	FR76 **** **** 0195	eff5b5d2d652644243a98948a825a62a71b78d2cfc79788b06add35915bb7120
196	Francois	Lina	lina.francois196@example.org	0601564469	Brest	Sud	1983-03-13	2025-09-07	\N	FR76 **** **** 0196	49f9f990f4acd9138e3a4f3ec3fbea94f720e1485200c8b91d014cefa5b7562b
197	Fournier	Tom	tom.fournier197@example.org	0601572388	Nantes	Est	1950-02-13	2025-09-12	\N	FR76 **** **** 0197	0a3b38d808f06baa8849d7f5334363283a77fd45a74ab0c291ca2f7cf7e3c0c2
198	Morin	Zoe	zoe.morin198@example.org	0601580307	Reims	Ouest	1971-10-20	2025-09-17	\N	FR76 **** **** 0198	53459c804c9b9a5917bb764b8d39f653238635003e20fc84afe7a51157263248
199	Andre	Jules	jules.andre199@example.org	0601588226	Limoges	IDF	1993-06-25	2025-09-22	\N	FR76 **** **** 0199	d81076fdebca81cfc83f4c16f886659be49227c5ea7f8d120235f53c68279011
200	Durand	Alice	alice.durand200@example.org	0601596145	Dijon	Nord	1960-05-28	2023-01-01	\N	FR76 **** **** 0200	6aa5f31cc28759cb702f3d1b86a5872a04d5ac65d5362048c270ace637734fce
166	Roux	Lea	lea.roux166@example.org	0601326899	Lille	Sud	1989-11-06	2025-04-10	\N	FR76 **** **** 0166	875886f44f2a92805a12db711db18914c93d71824a58feddba8cfb61ca76fb2f
12	Guerin	Jade	jade.guerin12@example.org	0600107373	Lyon	Est	1991-02-23	2023-03-02	\N	FR76 **** **** 0012	1b29e0706c6ed75c6cf72427a391147e7f13360d0cfdfc1bc2d1544e78c9bdd7
13	Laurent	Louis	louis.laurent13@example.org	0600115292	Tours	Ouest	1958-01-26	2023-03-07	\N	FR76 **** **** 0013	b4cd04e1edceb45df19dfefa4d5e15497324b4f477935be6493305d08ef2902c
14	Garnier	Eva	eva.garnier14@example.org	0600123211	Rouen	IDF	1979-10-02	2023-03-12	\N	FR76 **** **** 0014	9367548dbc4b2b6c6625cf3c874e1d7b36ce8e8d4266b8ded5a0dd3418999b11
15	Garcia	Liam	liam.garcia15@example.org	0600131130	Rennes	Nord	2001-06-07	2023-03-17	\N	FR76 **** **** 0015	844b44f5f6257f413ba34b50e8fc0cbe012bfaf02c0a5af3b5cae649967bdf8c
16	Francois	Lina	lina.francois16@example.org	0600139049	Brest	Sud	1968-05-10	2023-03-22	\N	FR76 **** **** 0016	60e0cc891992b376c3b794d98f49189dd02baab6fd365eb82214ec6edba50d87
17	Fournier	Tom	tom.fournier17@example.org	0600146968	Nantes	Est	1990-01-14	2023-03-27	\N	FR76 **** **** 0017	de9c065c644b66afaacb0d2755404cab068a3976e96ee924402f363ac70e5142
18	Morin	Zoe	zoe.morin18@example.org	0600154887	Reims	Ouest	1956-12-17	2023-04-01	\N	FR76 **** **** 0018	3d4f973d5311b7f25525df6f7e27a70449afc5ac0b58135482b34aedfb5b1446
19	Andre	Jules	jules.andre19@example.org	0600162806	Limoges	IDF	1978-08-23	2023-04-06	\N	FR76 **** **** 0019	6e72820d01560ca2481ceb2cd1228bec12180606eefc2a4a62d0fcae59fbf3cc
20	Durand	Alice	alice.durand20@example.org	0600170725	Dijon	Nord	2000-04-28	2023-04-11	\N	FR76 **** **** 0020	00a8a7d552b01793a01bebbd3e19dff8229241dd5ef2ed08db5e66a9df500398
21	Blanc	Adam	adam.blanc21@example.org	0600178644	Amiens	Sud	1967-04-01	2023-04-16	\N	FR76 **** **** 0021	60906923e29702ea29e6193e8bb94462c2a9e28ccaa560ef4a5833f4a52c7320
22	Simon	Anna	anna.simon22@example.org	0600186563	Lille	Est	1988-12-05	2023-04-21	\N	FR76 **** **** 0022	ec6d1aa488906ec6c8b27204d9a0f17ee8b30eade94aaac4b4c74d4ccc299513
23	Boyer	Hugo	hugo.boyer23@example.org	0600194482	Nancy	Ouest	1955-11-08	2023-04-26	\N	FR76 **** **** 0023	72ee2e6fe5c821cec0ae7ad583715aca3a5177e4cff37e8bd7c547b139af45c3
24	Michel	Mila	mila.michel24@example.org	0600202401	Lyon	IDF	1977-07-14	2023-05-01	\N	FR76 **** **** 0024	3fae3db47cddf54958fd274dde22c3234bac2fb659943865f3e9ce584225bdc9
25	Chevalier	Theo	theo.chevalier25@example.org	0600210320	Tours	Nord	1999-03-20	2023-05-06	\N	FR76 **** **** 0025	925b1d35dc9b0658778ad188f7182959b2915455bb23ac151f0ef330ba00757f
27	Perrin	Ethan	ethan.perrin27@example.org	0600226158	Rennes	Est	1987-10-27	2023-05-16	\N	FR76 **** **** 0027	3911880b8481aafba523a33fb39dd39d090a3c94039f6d79b1d9b68880404a1a
28	Girard	Rose	rose.girard28@example.org	0600234077	Brest	Ouest	1954-09-29	2023-05-21	\N	FR76 **** **** 0028	c1991a1c0f80cfe926d6318f880c54e4b0324f8de79fc5cc531e296e32b6885c
56	Francois	Lina	lina.francois56@example.org	0600455809	Dijon	Sud	1959-06-27	2023-10-08	\N	FR76 **** **** 0056	a411b109be241bcffa926998bf9235773341f6abe14cb76727a46baa82fa7bde
83	Boyer	Hugo	hugo.boyer83@example.org	0600669622	Nancy	Ouest	1997-04-21	2024-02-20	\N	FR76 **** **** 0083	dcdc98fe3285540e8c72713daa5ced84fc1034caf715aba26e371a837e945b8d
112	Guerin	Jade	jade.guerin112@example.org	0600899273	Brest	Est	1968-12-20	2024-07-14	\N	FR76 **** **** 0112	c05948dce3c26f75ec848c983e7ecdb8ffc22df5c78ec04b220c4b89983e6619
139	Andre	Jules	jules.andre139@example.org	0601113086	Limoges	IDF	1952-01-12	2024-11-26	\N	FR76 **** **** 0139	75f4d03d928337adb5d1647dadc94446fc38c9fd9e8b14acab20d52ebbdccaa3
167	Perrin	Ethan	ethan.perrin167@example.org	0601334818	Nancy	Est	1956-10-09	2025-04-15	\N	FR76 **** **** 0167	b16c976444693ae8d850a84e943e2d646ad760c84678dc8de9cd0f51c299ba73
9	Faure	Noah	noah.faure9@example.org	0600083616	Amiens	IDF	1980-11-10	2023-02-15	\N	FR76 **** **** 0009	75bcc80d6042679c4f26d14cf43a5b0c0ecbd6a224898b627ea20d341fcd68dd
10	Mercier	Nina	nina.mercier10@example.org	0600091535	Lille	Nord	2002-07-17	2023-02-20	\N	FR76 **** **** 0010	a4b4477d1fb8cf77d4ce0be0745b4e2a646961361d493dcd19da14b116d7a15f
11	Moreau	Axel	axel.moreau11@example.org	0600099454	Nancy	Sud	1969-06-19	2023-02-25	\N	FR76 **** **** 0011	aada74dce9ebe3ca8987a51d03b1657900dfe8f8a2715dd75ac8df66d95347b5
29	Faure	Noah	noah.faure29@example.org	0600241996	Nantes	IDF	1976-06-04	2023-05-26	\N	FR76 **** **** 0029	a87c725b03dc68f95310fd99ae4f023458552cb0b5273a4d91550fc44c0348b0
30	Mercier	Nina	nina.mercier30@example.org	0600249915	Reims	Nord	1998-02-08	2023-05-31	\N	FR76 **** **** 0030	a7d4b964584a0d9913f1886602afdf0e224056eb3bdd1fc2d80b005f687a99ec
31	Moreau	Axel	axel.moreau31@example.org	0600257834	Limoges	Sud	1965-01-11	2023-06-05	\N	FR76 **** **** 0031	386b0c0c0fa8cd656d36579d6990245fbb6d36c26a0c9035d4ec57a5ef7b9b88
32	Guerin	Jade	jade.guerin32@example.org	0600265753	Dijon	Est	1986-09-17	2023-06-10	\N	FR76 **** **** 0032	77d557bf1df542d3e31f0534a0f087d5f868762326124f18b8bed947b0ad9963
33	Laurent	Louis	louis.laurent33@example.org	0600273672	Amiens	Ouest	1953-08-20	2023-06-15	\N	FR76 **** **** 0033	f7d5ef271c1ea2bc7f3dc8d9074d1b1063bf9ad53dd523a3cd1d75ac8733d42e
34	Garnier	Eva	eva.garnier34@example.org	0600281591	Lille	IDF	1975-04-26	2023-06-20	\N	FR76 **** **** 0034	b91e4e8f69ad668f71a0adf6544eef97ffd8ee0ecc48289b4ed1c45d3cc7c5b2
35	Garcia	Liam	liam.garcia35@example.org	0600289510	Nancy	Nord	1996-12-30	2023-06-25	\N	FR76 **** **** 0035	d4b91b35f9421cfef90b19eac68bc65c31e5168c458b52060d4ef034d1b8810b
36	Francois	Lina	lina.francois36@example.org	0600297429	Lyon	Sud	1963-12-03	2023-06-30	\N	FR76 **** **** 0036	9d3bed2f5480d17d33ec8345364bc3bd7afb066a8d2b39c24e97cf0c1ec62955
37	Fournier	Tom	tom.fournier37@example.org	0600305348	Tours	Est	1985-08-08	2023-07-05	\N	FR76 **** **** 0037	f46099e5832eae2576cc2e08c15fcc3ff4027ad4f253f21da05599c05804c386
38	Morin	Zoe	zoe.morin38@example.org	0600313267	Rouen	Ouest	1952-07-11	2023-07-10	\N	FR76 **** **** 0038	f9bea7c1192200e5f0094f98d0d5be4c511624fb21978f73e8e5c2f9d815aad7
39	Andre	Jules	jules.andre39@example.org	0600321186	Rennes	IDF	1974-03-17	2023-07-15	\N	FR76 **** **** 0039	c8e22aa8f7d6418be16bf83a54e0a8de94b4df0512195c5f576f43ace4ed7db4
40	Durand	Alice	alice.durand40@example.org	0600329105	Brest	Nord	1995-11-21	2023-07-20	\N	FR76 **** **** 0040	2dae41c50186c9266d420ca828c43932457f396565617862d8809cf30aa83b03
41	Blanc	Adam	adam.blanc41@example.org	0600337024	Nantes	Sud	1962-10-24	2023-07-25	\N	FR76 **** **** 0041	b0623bef9cd0ac133531840dc8cd55bcaa8432bbb542900e7c0e7f7411ff9da3
42	Simon	Anna	anna.simon42@example.org	0600344943	Reims	Est	1984-06-29	2023-07-30	\N	FR76 **** **** 0042	51ddf81d62baadd23e6eaeab711394f9426eb8b1fd7514decd4ebd37a405b937
43	Boyer	Hugo	hugo.boyer43@example.org	0600352862	Limoges	Ouest	1951-06-02	2023-08-04	\N	FR76 **** **** 0043	8215331ed05bf2417b01ca082df67919cd0181c23efff757982465bb6436ccdd
44	Michel	Mila	mila.michel44@example.org	0600360781	Dijon	IDF	1973-02-05	2023-08-09	\N	FR76 **** **** 0044	2e7f8228786698cbf88da0a4b99e2e1fda257c91c9d5929b1f39a87afc2b631d
45	Chevalier	Theo	theo.chevalier45@example.org	0600368700	Amiens	Nord	1994-10-12	2023-08-14	\N	FR76 **** **** 0045	2f5d47b4d9c8ddb346aa0607dcf5dba7bcd08ba23de11d9433092853db302159
47	Perrin	Ethan	ethan.perrin47@example.org	0600384538	Nancy	Est	1983-05-21	2023-08-24	\N	FR76 **** **** 0047	d582f179346111e45afeae4429fe89ea2bdff8e057f17513fc3be218e35437fb
48	Girard	Rose	rose.girard48@example.org	0600392457	Lyon	Ouest	1950-04-23	2023-08-29	\N	FR76 **** **** 0048	3305ccf759c22bc9c62ce045569ef4f45acb4a9d48baf57eefbd65a49ebede8d
49	Faure	Noah	noah.faure49@example.org	0600400376	Tours	IDF	1971-12-28	2023-09-03	\N	FR76 **** **** 0049	1dd9e5b76df3742c0edfb8560fe24d8d220d47b123a801e63d4850d782c4da84
50	Mercier	Nina	nina.mercier50@example.org	0600408295	Rouen	Nord	1993-09-02	2023-09-08	\N	FR76 **** **** 0050	07a5902895ce4ac8392da3ff2c15afab3d3a1c30ab399f819e9c77731b91af67
51	Moreau	Axel	axel.moreau51@example.org	0600416214	Rennes	Sud	1960-08-05	2023-09-13	\N	FR76 **** **** 0051	4f261685569b5d16a56d63c49b41cbc5d1231504db7e5efdb8b2c118e7740770
52	Guerin	Jade	jade.guerin52@example.org	0600424133	Brest	Est	1982-04-11	2023-09-18	\N	FR76 **** **** 0052	854b7d05565ee355d124acb5028ce4ba229b326b12c92f3fa041d4a7367c812e
53	Laurent	Louis	louis.laurent53@example.org	0600432052	Nantes	Ouest	2003-12-16	2023-09-23	\N	FR76 **** **** 0053	9443bef63fefb4c9475f8541fe99da39f8f67d3d3f547825b8d3a981a67bf470
54	Garnier	Eva	eva.garnier54@example.org	0600439971	Reims	IDF	1970-11-18	2023-09-28	\N	FR76 **** **** 0054	f5aa1121552ecd4260362136dba6caf737003b48ead177d1ecf0a8ade12800c7
55	Garcia	Liam	liam.garcia55@example.org	0600447890	Limoges	Nord	1992-07-24	2023-10-03	\N	FR76 **** **** 0055	a808ba78e256a72f7e8e7dfee2a2245e2b2fe64831c0fac40c1034100aab622b
57	Fournier	Tom	tom.fournier57@example.org	0600463728	Amiens	Est	1981-03-02	2023-10-13	\N	FR76 **** **** 0057	fff8d79b55a8e9dfb65a090ff2960a14d19e5e6a6f39b5fb024beb71e7b52712
\.


--
-- Data for Name: commandes; Type: TABLE DATA; Schema: ventes; Owner: postgres
--

COPY ventes.commandes (id, client_id, produit_id, region, date_commande, quantite, montant, statut) FROM stdin;
1	38	2	Ouest	2025-01-04	2	73.80	expédiée
2	75	3	Nord	2025-01-07	3	151.20	livrée
3	112	4	Est	2025-01-10	4	255.60	annulée
4	149	5	IDF	2025-01-13	1	77.40	payée
5	186	6	Sud	2025-01-16	2	181.80	expédiée
6	23	7	Ouest	2025-01-19	3	313.20	livrée
7	60	8	Nord	2025-01-22	4	471.60	annulée
8	97	9	Est	2025-01-25	1	131.40	payée
9	134	10	IDF	2025-01-28	2	289.80	expédiée
10	171	11	Sud	2025-01-31	3	475.20	livrée
11	8	12	Ouest	2025-02-03	4	687.60	annulée
12	45	13	Nord	2025-02-06	1	185.40	payée
13	82	14	Est	2025-02-09	2	397.80	expédiée
14	119	15	IDF	2025-02-12	3	637.20	livrée
15	156	16	Sud	2025-02-15	4	903.60	annulée
16	193	17	Ouest	2025-02-18	1	239.40	payée
17	30	18	Nord	2025-02-21	2	505.80	expédiée
18	67	19	Est	2025-02-24	3	799.20	livrée
19	104	20	IDF	2025-02-27	4	1119.60	annulée
20	141	1	Sud	2025-03-02	1	23.40	payée
21	178	2	Ouest	2025-03-05	2	73.80	expédiée
22	15	3	Nord	2025-03-08	3	151.20	livrée
23	52	4	Est	2025-03-11	4	255.60	annulée
24	89	5	IDF	2025-03-14	1	77.40	payée
25	126	6	Sud	2025-03-17	2	181.80	expédiée
26	163	7	Ouest	2025-03-20	3	313.20	livrée
27	200	8	Nord	2025-03-23	4	471.60	annulée
28	37	9	Est	2025-03-26	1	131.40	payée
29	74	10	IDF	2025-03-29	2	289.80	expédiée
30	111	11	Sud	2025-04-01	3	475.20	livrée
31	148	12	Ouest	2025-04-04	4	687.60	annulée
32	185	13	Nord	2025-04-07	1	185.40	payée
33	22	14	Est	2025-04-10	2	397.80	expédiée
34	59	15	IDF	2025-04-13	3	637.20	livrée
35	96	16	Sud	2025-04-16	4	903.60	annulée
36	133	17	Ouest	2025-04-19	1	239.40	payée
37	170	18	Nord	2025-04-22	2	505.80	expédiée
38	7	19	Est	2025-04-25	3	799.20	livrée
39	44	20	IDF	2025-04-28	4	1119.60	annulée
40	81	1	Sud	2025-05-01	1	23.40	payée
41	118	2	Ouest	2025-05-04	2	73.80	expédiée
42	155	3	Nord	2025-05-07	3	151.20	livrée
43	192	4	Est	2025-05-10	4	255.60	annulée
44	29	5	IDF	2025-05-13	1	77.40	payée
45	66	6	Sud	2025-05-16	2	181.80	expédiée
46	103	7	Ouest	2025-05-19	3	313.20	livrée
47	140	8	Nord	2025-05-22	4	471.60	annulée
48	177	9	Est	2025-05-25	1	131.40	payée
49	14	10	IDF	2025-05-28	2	289.80	expédiée
50	51	11	Sud	2025-05-31	3	475.20	livrée
51	88	12	Ouest	2025-06-03	4	687.60	annulée
52	125	13	Nord	2025-06-06	1	185.40	payée
53	162	14	Est	2025-06-09	2	397.80	expédiée
54	199	15	IDF	2025-06-12	3	637.20	livrée
55	36	16	Sud	2025-06-15	4	903.60	annulée
56	73	17	Ouest	2025-06-18	1	239.40	payée
57	110	18	Nord	2025-06-21	2	505.80	expédiée
58	147	19	Est	2025-06-24	3	799.20	livrée
59	184	20	IDF	2025-06-27	4	1119.60	annulée
60	21	1	Sud	2025-06-30	1	23.40	payée
61	58	2	Ouest	2025-07-03	2	73.80	expédiée
62	95	3	Nord	2025-07-06	3	151.20	livrée
63	132	4	Est	2025-07-09	4	255.60	annulée
64	169	5	IDF	2025-07-12	1	77.40	payée
65	6	6	Sud	2025-07-15	2	181.80	expédiée
66	43	7	Ouest	2025-07-18	3	313.20	livrée
67	80	8	Nord	2025-07-21	4	471.60	annulée
68	117	9	Est	2025-07-24	1	131.40	payée
69	154	10	IDF	2025-07-27	2	289.80	expédiée
70	191	11	Sud	2025-07-30	3	475.20	livrée
71	28	12	Ouest	2025-08-02	4	687.60	annulée
72	65	13	Nord	2025-08-05	1	185.40	payée
73	102	14	Est	2025-08-08	2	397.80	expédiée
74	139	15	IDF	2025-08-11	3	637.20	livrée
75	176	16	Sud	2025-08-14	4	903.60	annulée
76	13	17	Ouest	2025-08-17	1	239.40	payée
77	50	18	Nord	2025-08-20	2	505.80	expédiée
78	87	19	Est	2025-08-23	3	799.20	livrée
79	124	20	IDF	2025-08-26	4	1119.60	annulée
80	161	1	Sud	2025-08-29	1	23.40	payée
81	198	2	Ouest	2025-09-01	2	73.80	expédiée
82	35	3	Nord	2025-09-04	3	151.20	livrée
83	72	4	Est	2025-09-07	4	255.60	annulée
84	109	5	IDF	2025-09-10	1	77.40	payée
85	146	6	Sud	2025-09-13	2	181.80	expédiée
86	183	7	Ouest	2025-09-16	3	313.20	livrée
87	20	8	Nord	2025-09-19	4	471.60	annulée
88	57	9	Est	2025-09-22	1	131.40	payée
89	94	10	IDF	2025-09-25	2	289.80	expédiée
90	131	11	Sud	2025-09-28	3	475.20	livrée
91	168	12	Ouest	2025-10-01	4	687.60	annulée
92	5	13	Nord	2025-10-04	1	185.40	payée
93	42	14	Est	2025-10-07	2	397.80	expédiée
94	79	15	IDF	2025-10-10	3	637.20	livrée
95	116	16	Sud	2025-10-13	4	903.60	annulée
96	153	17	Ouest	2025-10-16	1	239.40	payée
97	190	18	Nord	2025-10-19	2	505.80	expédiée
98	27	19	Est	2025-10-22	3	799.20	livrée
99	64	20	IDF	2025-10-25	4	1119.60	annulée
100	101	1	Sud	2025-10-28	1	23.40	payée
101	138	2	Ouest	2025-10-31	2	73.80	expédiée
102	175	3	Nord	2025-11-03	3	151.20	livrée
103	12	4	Est	2025-11-06	4	255.60	annulée
104	49	5	IDF	2025-11-09	1	77.40	payée
105	86	6	Sud	2025-11-12	2	181.80	expédiée
106	123	7	Ouest	2025-11-15	3	313.20	livrée
107	160	8	Nord	2025-11-18	4	471.60	annulée
108	197	9	Est	2025-11-21	1	131.40	payée
109	34	10	IDF	2025-11-24	2	289.80	expédiée
110	71	11	Sud	2025-11-27	3	475.20	livrée
111	108	12	Ouest	2025-11-30	4	687.60	annulée
112	145	13	Nord	2025-12-03	1	185.40	payée
113	182	14	Est	2025-12-06	2	397.80	expédiée
114	19	15	IDF	2025-12-09	3	637.20	livrée
115	56	16	Sud	2025-12-12	4	903.60	annulée
116	93	17	Ouest	2025-12-15	1	239.40	payée
117	130	18	Nord	2025-12-18	2	505.80	expédiée
118	167	19	Est	2025-12-21	3	799.20	livrée
119	4	20	IDF	2025-12-24	4	1119.60	annulée
120	41	1	Sud	2025-12-27	1	23.40	payée
121	78	2	Ouest	2025-12-30	2	73.80	expédiée
122	115	3	Nord	2026-01-02	3	151.20	livrée
123	152	4	Est	2026-01-05	4	255.60	annulée
124	189	5	IDF	2026-01-08	1	77.40	payée
125	26	6	Sud	2026-01-11	2	181.80	expédiée
126	63	7	Ouest	2026-01-14	3	313.20	livrée
127	100	8	Nord	2026-01-17	4	471.60	annulée
128	137	9	Est	2026-01-20	1	131.40	payée
129	174	10	IDF	2026-01-23	2	289.80	expédiée
130	11	11	Sud	2026-01-26	3	475.20	livrée
131	48	12	Ouest	2026-01-29	4	687.60	annulée
132	85	13	Nord	2026-02-01	1	185.40	payée
133	122	14	Est	2026-02-04	2	397.80	expédiée
134	159	15	IDF	2026-02-07	3	637.20	livrée
135	196	16	Sud	2026-02-10	4	903.60	annulée
136	33	17	Ouest	2026-02-13	1	239.40	payée
137	70	18	Nord	2026-02-16	2	505.80	expédiée
138	107	19	Est	2026-02-19	3	799.20	livrée
139	144	20	IDF	2026-02-22	4	1119.60	annulée
140	181	1	Sud	2026-02-25	1	23.40	payée
141	18	2	Ouest	2026-02-28	2	73.80	expédiée
142	55	3	Nord	2026-03-03	3	151.20	livrée
143	92	4	Est	2026-03-06	4	255.60	annulée
144	129	5	IDF	2026-03-09	1	77.40	payée
145	166	6	Sud	2026-03-12	2	181.80	expédiée
146	3	7	Ouest	2026-03-15	3	313.20	livrée
147	40	8	Nord	2026-03-18	4	471.60	annulée
148	77	9	Est	2026-03-21	1	131.40	payée
149	114	10	IDF	2026-03-24	2	289.80	expédiée
150	151	11	Sud	2026-03-27	3	475.20	livrée
151	188	12	Ouest	2026-03-30	4	687.60	annulée
152	25	13	Nord	2026-04-02	1	185.40	payée
153	62	14	Est	2026-04-05	2	397.80	expédiée
154	99	15	IDF	2026-04-08	3	637.20	livrée
155	136	16	Sud	2026-04-11	4	903.60	annulée
156	173	17	Ouest	2026-04-14	1	239.40	payée
157	10	18	Nord	2026-04-17	2	505.80	expédiée
158	47	19	Est	2026-04-20	3	799.20	livrée
159	84	20	IDF	2026-04-23	4	1119.60	annulée
160	121	1	Sud	2026-04-26	1	23.40	payée
161	158	2	Ouest	2026-04-29	2	73.80	expédiée
162	195	3	Nord	2026-05-02	3	151.20	livrée
163	32	4	Est	2026-05-05	4	255.60	annulée
164	69	5	IDF	2026-05-08	1	77.40	payée
165	106	6	Sud	2026-05-11	2	181.80	expédiée
166	143	7	Ouest	2026-05-14	3	313.20	livrée
167	180	8	Nord	2026-05-17	4	471.60	annulée
168	17	9	Est	2026-05-20	1	131.40	payée
169	54	10	IDF	2026-05-23	2	289.80	expédiée
170	91	11	Sud	2026-05-26	3	475.20	livrée
171	128	12	Ouest	2026-05-29	4	687.60	annulée
172	165	13	Nord	2026-06-01	1	185.40	payée
173	2	14	Est	2026-06-04	2	397.80	expédiée
174	39	15	IDF	2026-06-07	3	637.20	livrée
175	76	16	Sud	2026-06-10	4	903.60	annulée
176	113	17	Ouest	2026-06-13	1	239.40	payée
177	150	18	Nord	2026-06-16	2	505.80	expédiée
178	187	19	Est	2026-06-19	3	799.20	livrée
179	24	20	IDF	2026-06-22	4	1119.60	annulée
180	61	1	Sud	2026-06-25	1	23.40	payée
181	98	2	Ouest	2026-06-28	2	73.80	expédiée
182	135	3	Nord	2026-07-01	3	151.20	livrée
183	172	4	Est	2026-07-04	4	255.60	annulée
184	9	5	IDF	2026-07-07	1	77.40	payée
185	46	6	Sud	2026-07-10	2	181.80	expédiée
186	83	7	Ouest	2026-07-13	3	313.20	livrée
187	120	8	Nord	2026-07-16	4	471.60	annulée
188	157	9	Est	2026-07-19	1	131.40	payée
189	194	10	IDF	2026-07-22	2	289.80	expédiée
190	31	11	Sud	2026-07-25	3	475.20	livrée
191	68	12	Ouest	2026-07-28	4	687.60	annulée
192	105	13	Nord	2026-07-31	1	185.40	payée
193	142	14	Est	2026-08-03	2	397.80	expédiée
194	179	15	IDF	2026-08-06	3	637.20	livrée
195	16	16	Sud	2026-08-09	4	903.60	annulée
196	53	17	Ouest	2026-08-12	1	239.40	payée
197	90	18	Nord	2026-08-15	2	505.80	expédiée
198	127	19	Est	2026-08-18	3	799.20	livrée
199	164	20	IDF	2026-08-21	4	1119.60	annulée
200	1	1	Sud	2025-01-01	1	23.40	payée
201	38	2	Ouest	2025-01-04	2	73.80	expédiée
202	75	3	Nord	2025-01-07	3	151.20	livrée
203	112	4	Est	2025-01-10	4	255.60	annulée
204	149	5	IDF	2025-01-13	1	77.40	payée
205	186	6	Sud	2025-01-16	2	181.80	expédiée
206	23	7	Ouest	2025-01-19	3	313.20	livrée
207	60	8	Nord	2025-01-22	4	471.60	annulée
208	97	9	Est	2025-01-25	1	131.40	payée
209	134	10	IDF	2025-01-28	2	289.80	expédiée
210	171	11	Sud	2025-01-31	3	475.20	livrée
211	8	12	Ouest	2025-02-03	4	687.60	annulée
212	45	13	Nord	2025-02-06	1	185.40	payée
213	82	14	Est	2025-02-09	2	397.80	expédiée
214	119	15	IDF	2025-02-12	3	637.20	livrée
215	156	16	Sud	2025-02-15	4	903.60	annulée
216	193	17	Ouest	2025-02-18	1	239.40	payée
217	30	18	Nord	2025-02-21	2	505.80	expédiée
218	67	19	Est	2025-02-24	3	799.20	livrée
219	104	20	IDF	2025-02-27	4	1119.60	annulée
220	141	1	Sud	2025-03-02	1	23.40	payée
221	178	2	Ouest	2025-03-05	2	73.80	expédiée
222	15	3	Nord	2025-03-08	3	151.20	livrée
223	52	4	Est	2025-03-11	4	255.60	annulée
224	89	5	IDF	2025-03-14	1	77.40	payée
225	126	6	Sud	2025-03-17	2	181.80	expédiée
226	163	7	Ouest	2025-03-20	3	313.20	livrée
227	200	8	Nord	2025-03-23	4	471.60	annulée
228	37	9	Est	2025-03-26	1	131.40	payée
229	74	10	IDF	2025-03-29	2	289.80	expédiée
230	111	11	Sud	2025-04-01	3	475.20	livrée
231	148	12	Ouest	2025-04-04	4	687.60	annulée
232	185	13	Nord	2025-04-07	1	185.40	payée
233	22	14	Est	2025-04-10	2	397.80	expédiée
234	59	15	IDF	2025-04-13	3	637.20	livrée
235	96	16	Sud	2025-04-16	4	903.60	annulée
236	133	17	Ouest	2025-04-19	1	239.40	payée
237	170	18	Nord	2025-04-22	2	505.80	expédiée
238	7	19	Est	2025-04-25	3	799.20	livrée
239	44	20	IDF	2025-04-28	4	1119.60	annulée
240	81	1	Sud	2025-05-01	1	23.40	payée
241	118	2	Ouest	2025-05-04	2	73.80	expédiée
242	155	3	Nord	2025-05-07	3	151.20	livrée
243	192	4	Est	2025-05-10	4	255.60	annulée
244	29	5	IDF	2025-05-13	1	77.40	payée
245	66	6	Sud	2025-05-16	2	181.80	expédiée
246	103	7	Ouest	2025-05-19	3	313.20	livrée
247	140	8	Nord	2025-05-22	4	471.60	annulée
248	177	9	Est	2025-05-25	1	131.40	payée
249	14	10	IDF	2025-05-28	2	289.80	expédiée
250	51	11	Sud	2025-05-31	3	475.20	livrée
251	88	12	Ouest	2025-06-03	4	687.60	annulée
252	125	13	Nord	2025-06-06	1	185.40	payée
253	162	14	Est	2025-06-09	2	397.80	expédiée
254	199	15	IDF	2025-06-12	3	637.20	livrée
255	36	16	Sud	2025-06-15	4	903.60	annulée
256	73	17	Ouest	2025-06-18	1	239.40	payée
257	110	18	Nord	2025-06-21	2	505.80	expédiée
258	147	19	Est	2025-06-24	3	799.20	livrée
259	184	20	IDF	2025-06-27	4	1119.60	annulée
260	21	1	Sud	2025-06-30	1	23.40	payée
261	58	2	Ouest	2025-07-03	2	73.80	expédiée
262	95	3	Nord	2025-07-06	3	151.20	livrée
263	132	4	Est	2025-07-09	4	255.60	annulée
264	169	5	IDF	2025-07-12	1	77.40	payée
265	6	6	Sud	2025-07-15	2	181.80	expédiée
266	43	7	Ouest	2025-07-18	3	313.20	livrée
267	80	8	Nord	2025-07-21	4	471.60	annulée
268	117	9	Est	2025-07-24	1	131.40	payée
269	154	10	IDF	2025-07-27	2	289.80	expédiée
270	191	11	Sud	2025-07-30	3	475.20	livrée
271	28	12	Ouest	2025-08-02	4	687.60	annulée
272	65	13	Nord	2025-08-05	1	185.40	payée
273	102	14	Est	2025-08-08	2	397.80	expédiée
274	139	15	IDF	2025-08-11	3	637.20	livrée
275	176	16	Sud	2025-08-14	4	903.60	annulée
276	13	17	Ouest	2025-08-17	1	239.40	payée
277	50	18	Nord	2025-08-20	2	505.80	expédiée
278	87	19	Est	2025-08-23	3	799.20	livrée
279	124	20	IDF	2025-08-26	4	1119.60	annulée
280	161	1	Sud	2025-08-29	1	23.40	payée
281	198	2	Ouest	2025-09-01	2	73.80	expédiée
282	35	3	Nord	2025-09-04	3	151.20	livrée
283	72	4	Est	2025-09-07	4	255.60	annulée
284	109	5	IDF	2025-09-10	1	77.40	payée
285	146	6	Sud	2025-09-13	2	181.80	expédiée
286	183	7	Ouest	2025-09-16	3	313.20	livrée
287	20	8	Nord	2025-09-19	4	471.60	annulée
288	57	9	Est	2025-09-22	1	131.40	payée
289	94	10	IDF	2025-09-25	2	289.80	expédiée
290	131	11	Sud	2025-09-28	3	475.20	livrée
291	168	12	Ouest	2025-10-01	4	687.60	annulée
292	5	13	Nord	2025-10-04	1	185.40	payée
293	42	14	Est	2025-10-07	2	397.80	expédiée
294	79	15	IDF	2025-10-10	3	637.20	livrée
295	116	16	Sud	2025-10-13	4	903.60	annulée
296	153	17	Ouest	2025-10-16	1	239.40	payée
297	190	18	Nord	2025-10-19	2	505.80	expédiée
298	27	19	Est	2025-10-22	3	799.20	livrée
299	64	20	IDF	2025-10-25	4	1119.60	annulée
300	101	1	Sud	2025-10-28	1	23.40	payée
301	138	2	Ouest	2025-10-31	2	73.80	expédiée
302	175	3	Nord	2025-11-03	3	151.20	livrée
303	12	4	Est	2025-11-06	4	255.60	annulée
304	49	5	IDF	2025-11-09	1	77.40	payée
305	86	6	Sud	2025-11-12	2	181.80	expédiée
306	123	7	Ouest	2025-11-15	3	313.20	livrée
307	160	8	Nord	2025-11-18	4	471.60	annulée
308	197	9	Est	2025-11-21	1	131.40	payée
309	34	10	IDF	2025-11-24	2	289.80	expédiée
310	71	11	Sud	2025-11-27	3	475.20	livrée
311	108	12	Ouest	2025-11-30	4	687.60	annulée
312	145	13	Nord	2025-12-03	1	185.40	payée
313	182	14	Est	2025-12-06	2	397.80	expédiée
314	19	15	IDF	2025-12-09	3	637.20	livrée
315	56	16	Sud	2025-12-12	4	903.60	annulée
316	93	17	Ouest	2025-12-15	1	239.40	payée
317	130	18	Nord	2025-12-18	2	505.80	expédiée
318	167	19	Est	2025-12-21	3	799.20	livrée
319	4	20	IDF	2025-12-24	4	1119.60	annulée
320	41	1	Sud	2025-12-27	1	23.40	payée
321	78	2	Ouest	2025-12-30	2	73.80	expédiée
322	115	3	Nord	2026-01-02	3	151.20	livrée
323	152	4	Est	2026-01-05	4	255.60	annulée
324	189	5	IDF	2026-01-08	1	77.40	payée
325	26	6	Sud	2026-01-11	2	181.80	expédiée
326	63	7	Ouest	2026-01-14	3	313.20	livrée
327	100	8	Nord	2026-01-17	4	471.60	annulée
328	137	9	Est	2026-01-20	1	131.40	payée
329	174	10	IDF	2026-01-23	2	289.80	expédiée
330	11	11	Sud	2026-01-26	3	475.20	livrée
331	48	12	Ouest	2026-01-29	4	687.60	annulée
332	85	13	Nord	2026-02-01	1	185.40	payée
333	122	14	Est	2026-02-04	2	397.80	expédiée
334	159	15	IDF	2026-02-07	3	637.20	livrée
335	196	16	Sud	2026-02-10	4	903.60	annulée
336	33	17	Ouest	2026-02-13	1	239.40	payée
337	70	18	Nord	2026-02-16	2	505.80	expédiée
338	107	19	Est	2026-02-19	3	799.20	livrée
339	144	20	IDF	2026-02-22	4	1119.60	annulée
340	181	1	Sud	2026-02-25	1	23.40	payée
341	18	2	Ouest	2026-02-28	2	73.80	expédiée
342	55	3	Nord	2026-03-03	3	151.20	livrée
343	92	4	Est	2026-03-06	4	255.60	annulée
344	129	5	IDF	2026-03-09	1	77.40	payée
345	166	6	Sud	2026-03-12	2	181.80	expédiée
346	3	7	Ouest	2026-03-15	3	313.20	livrée
347	40	8	Nord	2026-03-18	4	471.60	annulée
348	77	9	Est	2026-03-21	1	131.40	payée
349	114	10	IDF	2026-03-24	2	289.80	expédiée
350	151	11	Sud	2026-03-27	3	475.20	livrée
351	188	12	Ouest	2026-03-30	4	687.60	annulée
352	25	13	Nord	2026-04-02	1	185.40	payée
353	62	14	Est	2026-04-05	2	397.80	expédiée
354	99	15	IDF	2026-04-08	3	637.20	livrée
355	136	16	Sud	2026-04-11	4	903.60	annulée
356	173	17	Ouest	2026-04-14	1	239.40	payée
357	10	18	Nord	2026-04-17	2	505.80	expédiée
358	47	19	Est	2026-04-20	3	799.20	livrée
359	84	20	IDF	2026-04-23	4	1119.60	annulée
360	121	1	Sud	2026-04-26	1	23.40	payée
361	158	2	Ouest	2026-04-29	2	73.80	expédiée
362	195	3	Nord	2026-05-02	3	151.20	livrée
363	32	4	Est	2026-05-05	4	255.60	annulée
364	69	5	IDF	2026-05-08	1	77.40	payée
365	106	6	Sud	2026-05-11	2	181.80	expédiée
366	143	7	Ouest	2026-05-14	3	313.20	livrée
367	180	8	Nord	2026-05-17	4	471.60	annulée
368	17	9	Est	2026-05-20	1	131.40	payée
369	54	10	IDF	2026-05-23	2	289.80	expédiée
370	91	11	Sud	2026-05-26	3	475.20	livrée
371	128	12	Ouest	2026-05-29	4	687.60	annulée
372	165	13	Nord	2026-06-01	1	185.40	payée
373	2	14	Est	2026-06-04	2	397.80	expédiée
374	39	15	IDF	2026-06-07	3	637.20	livrée
375	76	16	Sud	2026-06-10	4	903.60	annulée
376	113	17	Ouest	2026-06-13	1	239.40	payée
377	150	18	Nord	2026-06-16	2	505.80	expédiée
378	187	19	Est	2026-06-19	3	799.20	livrée
379	24	20	IDF	2026-06-22	4	1119.60	annulée
380	61	1	Sud	2026-06-25	1	23.40	payée
381	98	2	Ouest	2026-06-28	2	73.80	expédiée
382	135	3	Nord	2026-07-01	3	151.20	livrée
383	172	4	Est	2026-07-04	4	255.60	annulée
384	9	5	IDF	2026-07-07	1	77.40	payée
385	46	6	Sud	2026-07-10	2	181.80	expédiée
386	83	7	Ouest	2026-07-13	3	313.20	livrée
387	120	8	Nord	2026-07-16	4	471.60	annulée
388	157	9	Est	2026-07-19	1	131.40	payée
389	194	10	IDF	2026-07-22	2	289.80	expédiée
390	31	11	Sud	2026-07-25	3	475.20	livrée
391	68	12	Ouest	2026-07-28	4	687.60	annulée
392	105	13	Nord	2026-07-31	1	185.40	payée
393	142	14	Est	2026-08-03	2	397.80	expédiée
394	179	15	IDF	2026-08-06	3	637.20	livrée
395	16	16	Sud	2026-08-09	4	903.60	annulée
396	53	17	Ouest	2026-08-12	1	239.40	payée
397	90	18	Nord	2026-08-15	2	505.80	expédiée
398	127	19	Est	2026-08-18	3	799.20	livrée
399	164	20	IDF	2026-08-21	4	1119.60	annulée
400	1	1	Sud	2025-01-01	1	23.40	payée
401	38	2	Ouest	2025-01-04	2	73.80	expédiée
402	75	3	Nord	2025-01-07	3	151.20	livrée
403	112	4	Est	2025-01-10	4	255.60	annulée
404	149	5	IDF	2025-01-13	1	77.40	payée
405	186	6	Sud	2025-01-16	2	181.80	expédiée
406	23	7	Ouest	2025-01-19	3	313.20	livrée
407	60	8	Nord	2025-01-22	4	471.60	annulée
408	97	9	Est	2025-01-25	1	131.40	payée
409	134	10	IDF	2025-01-28	2	289.80	expédiée
410	171	11	Sud	2025-01-31	3	475.20	livrée
411	8	12	Ouest	2025-02-03	4	687.60	annulée
412	45	13	Nord	2025-02-06	1	185.40	payée
413	82	14	Est	2025-02-09	2	397.80	expédiée
414	119	15	IDF	2025-02-12	3	637.20	livrée
415	156	16	Sud	2025-02-15	4	903.60	annulée
416	193	17	Ouest	2025-02-18	1	239.40	payée
417	30	18	Nord	2025-02-21	2	505.80	expédiée
418	67	19	Est	2025-02-24	3	799.20	livrée
419	104	20	IDF	2025-02-27	4	1119.60	annulée
420	141	1	Sud	2025-03-02	1	23.40	payée
421	178	2	Ouest	2025-03-05	2	73.80	expédiée
422	15	3	Nord	2025-03-08	3	151.20	livrée
423	52	4	Est	2025-03-11	4	255.60	annulée
424	89	5	IDF	2025-03-14	1	77.40	payée
425	126	6	Sud	2025-03-17	2	181.80	expédiée
426	163	7	Ouest	2025-03-20	3	313.20	livrée
427	200	8	Nord	2025-03-23	4	471.60	annulée
428	37	9	Est	2025-03-26	1	131.40	payée
429	74	10	IDF	2025-03-29	2	289.80	expédiée
430	111	11	Sud	2025-04-01	3	475.20	livrée
431	148	12	Ouest	2025-04-04	4	687.60	annulée
432	185	13	Nord	2025-04-07	1	185.40	payée
433	22	14	Est	2025-04-10	2	397.80	expédiée
434	59	15	IDF	2025-04-13	3	637.20	livrée
435	96	16	Sud	2025-04-16	4	903.60	annulée
436	133	17	Ouest	2025-04-19	1	239.40	payée
437	170	18	Nord	2025-04-22	2	505.80	expédiée
438	7	19	Est	2025-04-25	3	799.20	livrée
439	44	20	IDF	2025-04-28	4	1119.60	annulée
440	81	1	Sud	2025-05-01	1	23.40	payée
441	118	2	Ouest	2025-05-04	2	73.80	expédiée
442	155	3	Nord	2025-05-07	3	151.20	livrée
443	192	4	Est	2025-05-10	4	255.60	annulée
444	29	5	IDF	2025-05-13	1	77.40	payée
445	66	6	Sud	2025-05-16	2	181.80	expédiée
446	103	7	Ouest	2025-05-19	3	313.20	livrée
447	140	8	Nord	2025-05-22	4	471.60	annulée
448	177	9	Est	2025-05-25	1	131.40	payée
449	14	10	IDF	2025-05-28	2	289.80	expédiée
450	51	11	Sud	2025-05-31	3	475.20	livrée
451	88	12	Ouest	2025-06-03	4	687.60	annulée
452	125	13	Nord	2025-06-06	1	185.40	payée
453	162	14	Est	2025-06-09	2	397.80	expédiée
454	199	15	IDF	2025-06-12	3	637.20	livrée
455	36	16	Sud	2025-06-15	4	903.60	annulée
456	73	17	Ouest	2025-06-18	1	239.40	payée
457	110	18	Nord	2025-06-21	2	505.80	expédiée
458	147	19	Est	2025-06-24	3	799.20	livrée
459	184	20	IDF	2025-06-27	4	1119.60	annulée
460	21	1	Sud	2025-06-30	1	23.40	payée
461	58	2	Ouest	2025-07-03	2	73.80	expédiée
462	95	3	Nord	2025-07-06	3	151.20	livrée
463	132	4	Est	2025-07-09	4	255.60	annulée
464	169	5	IDF	2025-07-12	1	77.40	payée
465	6	6	Sud	2025-07-15	2	181.80	expédiée
466	43	7	Ouest	2025-07-18	3	313.20	livrée
467	80	8	Nord	2025-07-21	4	471.60	annulée
468	117	9	Est	2025-07-24	1	131.40	payée
469	154	10	IDF	2025-07-27	2	289.80	expédiée
470	191	11	Sud	2025-07-30	3	475.20	livrée
471	28	12	Ouest	2025-08-02	4	687.60	annulée
472	65	13	Nord	2025-08-05	1	185.40	payée
473	102	14	Est	2025-08-08	2	397.80	expédiée
474	139	15	IDF	2025-08-11	3	637.20	livrée
475	176	16	Sud	2025-08-14	4	903.60	annulée
476	13	17	Ouest	2025-08-17	1	239.40	payée
477	50	18	Nord	2025-08-20	2	505.80	expédiée
478	87	19	Est	2025-08-23	3	799.20	livrée
479	124	20	IDF	2025-08-26	4	1119.60	annulée
480	161	1	Sud	2025-08-29	1	23.40	payée
481	198	2	Ouest	2025-09-01	2	73.80	expédiée
482	35	3	Nord	2025-09-04	3	151.20	livrée
483	72	4	Est	2025-09-07	4	255.60	annulée
484	109	5	IDF	2025-09-10	1	77.40	payée
485	146	6	Sud	2025-09-13	2	181.80	expédiée
486	183	7	Ouest	2025-09-16	3	313.20	livrée
487	20	8	Nord	2025-09-19	4	471.60	annulée
488	57	9	Est	2025-09-22	1	131.40	payée
489	94	10	IDF	2025-09-25	2	289.80	expédiée
490	131	11	Sud	2025-09-28	3	475.20	livrée
491	168	12	Ouest	2025-10-01	4	687.60	annulée
492	5	13	Nord	2025-10-04	1	185.40	payée
493	42	14	Est	2025-10-07	2	397.80	expédiée
494	79	15	IDF	2025-10-10	3	637.20	livrée
495	116	16	Sud	2025-10-13	4	903.60	annulée
496	153	17	Ouest	2025-10-16	1	239.40	payée
497	190	18	Nord	2025-10-19	2	505.80	expédiée
498	27	19	Est	2025-10-22	3	799.20	livrée
499	64	20	IDF	2025-10-25	4	1119.60	annulée
500	101	1	Sud	2025-10-28	1	23.40	payée
501	138	2	Ouest	2025-10-31	2	73.80	expédiée
502	175	3	Nord	2025-11-03	3	151.20	livrée
503	12	4	Est	2025-11-06	4	255.60	annulée
504	49	5	IDF	2025-11-09	1	77.40	payée
505	86	6	Sud	2025-11-12	2	181.80	expédiée
506	123	7	Ouest	2025-11-15	3	313.20	livrée
507	160	8	Nord	2025-11-18	4	471.60	annulée
508	197	9	Est	2025-11-21	1	131.40	payée
509	34	10	IDF	2025-11-24	2	289.80	expédiée
510	71	11	Sud	2025-11-27	3	475.20	livrée
511	108	12	Ouest	2025-11-30	4	687.60	annulée
512	145	13	Nord	2025-12-03	1	185.40	payée
513	182	14	Est	2025-12-06	2	397.80	expédiée
514	19	15	IDF	2025-12-09	3	637.20	livrée
515	56	16	Sud	2025-12-12	4	903.60	annulée
516	93	17	Ouest	2025-12-15	1	239.40	payée
517	130	18	Nord	2025-12-18	2	505.80	expédiée
518	167	19	Est	2025-12-21	3	799.20	livrée
519	4	20	IDF	2025-12-24	4	1119.60	annulée
520	41	1	Sud	2025-12-27	1	23.40	payée
521	78	2	Ouest	2025-12-30	2	73.80	expédiée
522	115	3	Nord	2026-01-02	3	151.20	livrée
523	152	4	Est	2026-01-05	4	255.60	annulée
524	189	5	IDF	2026-01-08	1	77.40	payée
525	26	6	Sud	2026-01-11	2	181.80	expédiée
526	63	7	Ouest	2026-01-14	3	313.20	livrée
527	100	8	Nord	2026-01-17	4	471.60	annulée
528	137	9	Est	2026-01-20	1	131.40	payée
529	174	10	IDF	2026-01-23	2	289.80	expédiée
530	11	11	Sud	2026-01-26	3	475.20	livrée
531	48	12	Ouest	2026-01-29	4	687.60	annulée
532	85	13	Nord	2026-02-01	1	185.40	payée
533	122	14	Est	2026-02-04	2	397.80	expédiée
534	159	15	IDF	2026-02-07	3	637.20	livrée
535	196	16	Sud	2026-02-10	4	903.60	annulée
536	33	17	Ouest	2026-02-13	1	239.40	payée
537	70	18	Nord	2026-02-16	2	505.80	expédiée
538	107	19	Est	2026-02-19	3	799.20	livrée
539	144	20	IDF	2026-02-22	4	1119.60	annulée
540	181	1	Sud	2026-02-25	1	23.40	payée
541	18	2	Ouest	2026-02-28	2	73.80	expédiée
542	55	3	Nord	2026-03-03	3	151.20	livrée
543	92	4	Est	2026-03-06	4	255.60	annulée
544	129	5	IDF	2026-03-09	1	77.40	payée
545	166	6	Sud	2026-03-12	2	181.80	expédiée
546	3	7	Ouest	2026-03-15	3	313.20	livrée
547	40	8	Nord	2026-03-18	4	471.60	annulée
548	77	9	Est	2026-03-21	1	131.40	payée
549	114	10	IDF	2026-03-24	2	289.80	expédiée
550	151	11	Sud	2026-03-27	3	475.20	livrée
551	188	12	Ouest	2026-03-30	4	687.60	annulée
552	25	13	Nord	2026-04-02	1	185.40	payée
553	62	14	Est	2026-04-05	2	397.80	expédiée
554	99	15	IDF	2026-04-08	3	637.20	livrée
555	136	16	Sud	2026-04-11	4	903.60	annulée
556	173	17	Ouest	2026-04-14	1	239.40	payée
557	10	18	Nord	2026-04-17	2	505.80	expédiée
558	47	19	Est	2026-04-20	3	799.20	livrée
559	84	20	IDF	2026-04-23	4	1119.60	annulée
560	121	1	Sud	2026-04-26	1	23.40	payée
561	158	2	Ouest	2026-04-29	2	73.80	expédiée
562	195	3	Nord	2026-05-02	3	151.20	livrée
563	32	4	Est	2026-05-05	4	255.60	annulée
564	69	5	IDF	2026-05-08	1	77.40	payée
565	106	6	Sud	2026-05-11	2	181.80	expédiée
566	143	7	Ouest	2026-05-14	3	313.20	livrée
567	180	8	Nord	2026-05-17	4	471.60	annulée
568	17	9	Est	2026-05-20	1	131.40	payée
569	54	10	IDF	2026-05-23	2	289.80	expédiée
570	91	11	Sud	2026-05-26	3	475.20	livrée
571	128	12	Ouest	2026-05-29	4	687.60	annulée
572	165	13	Nord	2026-06-01	1	185.40	payée
573	2	14	Est	2026-06-04	2	397.80	expédiée
574	39	15	IDF	2026-06-07	3	637.20	livrée
575	76	16	Sud	2026-06-10	4	903.60	annulée
576	113	17	Ouest	2026-06-13	1	239.40	payée
577	150	18	Nord	2026-06-16	2	505.80	expédiée
578	187	19	Est	2026-06-19	3	799.20	livrée
579	24	20	IDF	2026-06-22	4	1119.60	annulée
580	61	1	Sud	2026-06-25	1	23.40	payée
581	98	2	Ouest	2026-06-28	2	73.80	expédiée
582	135	3	Nord	2026-07-01	3	151.20	livrée
583	172	4	Est	2026-07-04	4	255.60	annulée
584	9	5	IDF	2026-07-07	1	77.40	payée
585	46	6	Sud	2026-07-10	2	181.80	expédiée
586	83	7	Ouest	2026-07-13	3	313.20	livrée
587	120	8	Nord	2026-07-16	4	471.60	annulée
588	157	9	Est	2026-07-19	1	131.40	payée
589	194	10	IDF	2026-07-22	2	289.80	expédiée
590	31	11	Sud	2026-07-25	3	475.20	livrée
591	68	12	Ouest	2026-07-28	4	687.60	annulée
592	105	13	Nord	2026-07-31	1	185.40	payée
593	142	14	Est	2026-08-03	2	397.80	expédiée
594	179	15	IDF	2026-08-06	3	637.20	livrée
595	16	16	Sud	2026-08-09	4	903.60	annulée
596	53	17	Ouest	2026-08-12	1	239.40	payée
597	90	18	Nord	2026-08-15	2	505.80	expédiée
598	127	19	Est	2026-08-18	3	799.20	livrée
599	164	20	IDF	2026-08-21	4	1119.60	annulée
600	1	1	Sud	2025-01-01	1	23.40	payée
\.


--
-- Data for Name: paiements; Type: TABLE DATA; Schema: ventes; Owner: postgres
--

COPY ventes.paiements (id, commande_id, titulaire, expiration, date_paiement, pan_chiffre, pan_affichage) FROM stdin;
1	1	Noah Garcia	02/29	2025-01-04 14:00:00	\N	400000******0001
2	2	Zoe Simon	03/30	2025-01-07 14:00:00	\N	400000******0002
3	3	Ethan Fournier	04/28	2025-01-10 14:00:00	\N	400000******0003
4	4	Lea Michel	05/29	2025-01-13 14:00:00	\N	400000******0004
5	5	Liam Moreau	06/30	2025-01-16 14:00:00	\N	400000******0005
6	6	Mila Roux	07/28	2025-01-19 14:00:00	\N	400000******0006
7	7	Hugo Laurent	08/29	2025-01-22 14:00:00	\N	400000******0007
8	8	Jade Durand	09/30	2025-01-25 14:00:00	\N	400000******0008
9	9	Adam Garcia	10/28	2025-01-28 14:00:00	\N	400000******0009
10	10	Alice Simon	11/29	2025-01-31 14:00:00	\N	400000******0010
11	11	Noah Fournier	12/30	2025-02-03 14:00:00	\N	400000******0011
12	12	Zoe Michel	01/28	2025-02-06 14:00:00	\N	400000******0012
13	13	Ethan Moreau	02/29	2025-02-09 14:00:00	\N	400000******0013
14	14	Lea Roux	03/30	2025-02-12 14:00:00	\N	400000******0014
15	15	Liam Laurent	04/28	2025-02-15 14:00:00	\N	400000******0015
16	16	Mila Durand	05/29	2025-02-18 14:00:00	\N	400000******0016
17	17	Hugo Garcia	06/30	2025-02-21 14:00:00	\N	400000******0017
18	18	Jade Simon	07/28	2025-02-24 14:00:00	\N	400000******0018
19	19	Adam Fournier	08/29	2025-02-27 14:00:00	\N	400000******0019
20	20	Alice Michel	09/30	2025-03-02 14:00:00	\N	400000******0020
21	21	Noah Moreau	10/28	2025-03-05 14:00:00	\N	400000******0021
22	22	Zoe Roux	11/29	2025-03-08 14:00:00	\N	400000******0022
23	23	Ethan Laurent	12/30	2025-03-11 14:00:00	\N	400000******0023
24	24	Lea Durand	01/28	2025-03-14 14:00:00	\N	400000******0024
25	25	Liam Garcia	02/29	2025-03-17 14:00:00	\N	400000******0025
26	26	Mila Simon	03/30	2025-03-20 14:00:00	\N	400000******0026
27	27	Hugo Fournier	04/28	2025-03-23 14:00:00	\N	400000******0027
28	28	Jade Michel	05/29	2025-03-26 14:00:00	\N	400000******0028
29	29	Adam Moreau	06/30	2025-03-29 14:00:00	\N	400000******0029
30	30	Alice Roux	07/28	2025-04-01 14:00:00	\N	400000******0030
31	31	Noah Laurent	08/29	2025-04-04 14:00:00	\N	400000******0031
32	32	Zoe Durand	09/30	2025-04-07 14:00:00	\N	400000******0032
33	33	Ethan Garcia	10/28	2025-04-10 14:00:00	\N	400000******0033
34	34	Lea Simon	11/29	2025-04-13 14:00:00	\N	400000******0034
35	35	Liam Fournier	12/30	2025-04-16 14:00:00	\N	400000******0035
36	36	Mila Michel	01/28	2025-04-19 14:00:00	\N	400000******0036
37	37	Hugo Moreau	02/29	2025-04-22 14:00:00	\N	400000******0037
38	38	Jade Roux	03/30	2025-04-25 14:00:00	\N	400000******0038
39	39	Adam Laurent	04/28	2025-04-28 14:00:00	\N	400000******0039
40	40	Alice Durand	05/29	2025-05-01 14:00:00	\N	400000******0040
41	41	Noah Garcia	06/30	2025-05-04 14:00:00	\N	400000******0041
42	42	Zoe Simon	07/28	2025-05-07 14:00:00	\N	400000******0042
43	43	Ethan Fournier	08/29	2025-05-10 14:00:00	\N	400000******0043
44	44	Lea Michel	09/30	2025-05-13 14:00:00	\N	400000******0044
45	45	Liam Moreau	10/28	2025-05-16 14:00:00	\N	400000******0045
46	46	Mila Roux	11/29	2025-05-19 14:00:00	\N	400000******0046
47	47	Hugo Laurent	12/30	2025-05-22 14:00:00	\N	400000******0047
48	48	Jade Durand	01/28	2025-05-25 14:00:00	\N	400000******0048
49	49	Adam Garcia	02/29	2025-05-28 14:00:00	\N	400000******0049
50	50	Alice Simon	03/30	2025-05-31 14:00:00	\N	400000******0050
51	51	Noah Fournier	04/28	2025-06-03 14:00:00	\N	400000******0051
52	52	Zoe Michel	05/29	2025-06-06 14:00:00	\N	400000******0052
53	53	Ethan Moreau	06/30	2025-06-09 14:00:00	\N	400000******0053
54	54	Lea Roux	07/28	2025-06-12 14:00:00	\N	400000******0054
55	55	Liam Laurent	08/29	2025-06-15 14:00:00	\N	400000******0055
56	56	Mila Durand	09/30	2025-06-18 14:00:00	\N	400000******0056
57	57	Hugo Garcia	10/28	2025-06-21 14:00:00	\N	400000******0057
58	58	Jade Simon	11/29	2025-06-24 14:00:00	\N	400000******0058
59	59	Adam Fournier	12/30	2025-06-27 14:00:00	\N	400000******0059
60	60	Alice Michel	01/28	2025-06-30 14:00:00	\N	400000******0060
61	61	Noah Moreau	02/29	2025-07-03 14:00:00	\N	400000******0061
62	62	Zoe Roux	03/30	2025-07-06 14:00:00	\N	400000******0062
63	63	Ethan Laurent	04/28	2025-07-09 14:00:00	\N	400000******0063
64	64	Lea Durand	05/29	2025-07-12 14:00:00	\N	400000******0064
65	65	Liam Garcia	06/30	2025-07-15 14:00:00	\N	400000******0065
66	66	Mila Simon	07/28	2025-07-18 14:00:00	\N	400000******0066
67	67	Hugo Fournier	08/29	2025-07-21 14:00:00	\N	400000******0067
68	68	Jade Michel	09/30	2025-07-24 14:00:00	\N	400000******0068
69	69	Adam Moreau	10/28	2025-07-27 14:00:00	\N	400000******0069
70	70	Alice Roux	11/29	2025-07-30 14:00:00	\N	400000******0070
71	71	Noah Laurent	12/30	2025-08-02 14:00:00	\N	400000******0071
72	72	Zoe Durand	01/28	2025-08-05 14:00:00	\N	400000******0072
73	73	Ethan Garcia	02/29	2025-08-08 14:00:00	\N	400000******0073
74	74	Lea Simon	03/30	2025-08-11 14:00:00	\N	400000******0074
75	75	Liam Fournier	04/28	2025-08-14 14:00:00	\N	400000******0075
76	76	Mila Michel	05/29	2025-08-17 14:00:00	\N	400000******0076
77	77	Hugo Moreau	06/30	2025-08-20 14:00:00	\N	400000******0077
78	78	Jade Roux	07/28	2025-08-23 14:00:00	\N	400000******0078
79	79	Adam Laurent	08/29	2025-08-26 14:00:00	\N	400000******0079
80	80	Alice Durand	09/30	2025-08-29 14:00:00	\N	400000******0080
81	81	Noah Garcia	10/28	2025-09-01 14:00:00	\N	400000******0081
82	82	Zoe Simon	11/29	2025-09-04 14:00:00	\N	400000******0082
83	83	Ethan Fournier	12/30	2025-09-07 14:00:00	\N	400000******0083
84	84	Lea Michel	01/28	2025-09-10 14:00:00	\N	400000******0084
85	85	Liam Moreau	02/29	2025-09-13 14:00:00	\N	400000******0085
86	86	Mila Roux	03/30	2025-09-16 14:00:00	\N	400000******0086
87	87	Hugo Laurent	04/28	2025-09-19 14:00:00	\N	400000******0087
88	88	Jade Durand	05/29	2025-09-22 14:00:00	\N	400000******0088
89	89	Adam Garcia	06/30	2025-09-25 14:00:00	\N	400000******0089
90	90	Alice Simon	07/28	2025-09-28 14:00:00	\N	400000******0090
91	91	Noah Fournier	08/29	2025-10-01 14:00:00	\N	400000******0091
92	92	Zoe Michel	09/30	2025-10-04 14:00:00	\N	400000******0092
93	93	Ethan Moreau	10/28	2025-10-07 14:00:00	\N	400000******0093
94	94	Lea Roux	11/29	2025-10-10 14:00:00	\N	400000******0094
95	95	Liam Laurent	12/30	2025-10-13 14:00:00	\N	400000******0095
96	96	Mila Durand	01/28	2025-10-16 14:00:00	\N	400000******0096
97	97	Hugo Garcia	02/29	2025-10-19 14:00:00	\N	400000******0097
98	98	Jade Simon	03/30	2025-10-22 14:00:00	\N	400000******0098
99	99	Adam Fournier	04/28	2025-10-25 14:00:00	\N	400000******0099
100	100	Alice Michel	05/29	2025-10-28 14:00:00	\N	400000******0100
101	101	Noah Moreau	06/30	2025-10-31 14:00:00	\N	400000******0101
102	102	Zoe Roux	07/28	2025-11-03 14:00:00	\N	400000******0102
103	103	Ethan Laurent	08/29	2025-11-06 14:00:00	\N	400000******0103
104	104	Lea Durand	09/30	2025-11-09 14:00:00	\N	400000******0104
105	105	Liam Garcia	10/28	2025-11-12 14:00:00	\N	400000******0105
106	106	Mila Simon	11/29	2025-11-15 14:00:00	\N	400000******0106
107	107	Hugo Fournier	12/30	2025-11-18 14:00:00	\N	400000******0107
108	108	Jade Michel	01/28	2025-11-21 14:00:00	\N	400000******0108
109	109	Adam Moreau	02/29	2025-11-24 14:00:00	\N	400000******0109
110	110	Alice Roux	03/30	2025-11-27 14:00:00	\N	400000******0110
111	111	Noah Laurent	04/28	2025-11-30 14:00:00	\N	400000******0111
112	112	Zoe Durand	05/29	2025-12-03 14:00:00	\N	400000******0112
113	113	Ethan Garcia	06/30	2025-12-06 14:00:00	\N	400000******0113
114	114	Lea Simon	07/28	2025-12-09 14:00:00	\N	400000******0114
115	115	Liam Fournier	08/29	2025-12-12 14:00:00	\N	400000******0115
116	116	Mila Michel	09/30	2025-12-15 14:00:00	\N	400000******0116
117	117	Hugo Moreau	10/28	2025-12-18 14:00:00	\N	400000******0117
118	118	Jade Roux	11/29	2025-12-21 14:00:00	\N	400000******0118
119	119	Adam Laurent	12/30	2025-12-24 14:00:00	\N	400000******0119
120	120	Alice Durand	01/28	2025-12-27 14:00:00	\N	400000******0120
121	121	Noah Garcia	02/29	2025-12-30 14:00:00	\N	400000******0121
122	122	Zoe Simon	03/30	2026-01-02 14:00:00	\N	400000******0122
123	123	Ethan Fournier	04/28	2026-01-05 14:00:00	\N	400000******0123
124	124	Lea Michel	05/29	2026-01-08 14:00:00	\N	400000******0124
125	125	Liam Moreau	06/30	2026-01-11 14:00:00	\N	400000******0125
126	126	Mila Roux	07/28	2026-01-14 14:00:00	\N	400000******0126
127	127	Hugo Laurent	08/29	2026-01-17 14:00:00	\N	400000******0127
128	128	Jade Durand	09/30	2026-01-20 14:00:00	\N	400000******0128
129	129	Adam Garcia	10/28	2026-01-23 14:00:00	\N	400000******0129
130	130	Alice Simon	11/29	2026-01-26 14:00:00	\N	400000******0130
131	131	Noah Fournier	12/30	2026-01-29 14:00:00	\N	400000******0131
132	132	Zoe Michel	01/28	2026-02-01 14:00:00	\N	400000******0132
133	133	Ethan Moreau	02/29	2026-02-04 14:00:00	\N	400000******0133
134	134	Lea Roux	03/30	2026-02-07 14:00:00	\N	400000******0134
135	135	Liam Laurent	04/28	2026-02-10 14:00:00	\N	400000******0135
136	136	Mila Durand	05/29	2026-02-13 14:00:00	\N	400000******0136
137	137	Hugo Garcia	06/30	2026-02-16 14:00:00	\N	400000******0137
138	138	Jade Simon	07/28	2026-02-19 14:00:00	\N	400000******0138
139	139	Adam Fournier	08/29	2026-02-22 14:00:00	\N	400000******0139
140	140	Alice Michel	09/30	2026-02-25 14:00:00	\N	400000******0140
141	141	Noah Moreau	10/28	2026-02-28 14:00:00	\N	400000******0141
142	142	Zoe Roux	11/29	2026-03-03 14:00:00	\N	400000******0142
143	143	Ethan Laurent	12/30	2026-03-06 14:00:00	\N	400000******0143
144	144	Lea Durand	01/28	2026-03-09 14:00:00	\N	400000******0144
145	145	Liam Garcia	02/29	2026-03-12 14:00:00	\N	400000******0145
146	146	Mila Simon	03/30	2026-03-15 14:00:00	\N	400000******0146
147	147	Hugo Fournier	04/28	2026-03-18 14:00:00	\N	400000******0147
148	148	Jade Michel	05/29	2026-03-21 14:00:00	\N	400000******0148
149	149	Adam Moreau	06/30	2026-03-24 14:00:00	\N	400000******0149
150	150	Alice Roux	07/28	2026-03-27 14:00:00	\N	400000******0150
151	151	Noah Laurent	08/29	2026-03-30 14:00:00	\N	400000******0151
152	152	Zoe Durand	09/30	2026-04-02 14:00:00	\N	400000******0152
153	153	Ethan Garcia	10/28	2026-04-05 14:00:00	\N	400000******0153
154	154	Lea Simon	11/29	2026-04-08 14:00:00	\N	400000******0154
155	155	Liam Fournier	12/30	2026-04-11 14:00:00	\N	400000******0155
156	156	Mila Michel	01/28	2026-04-14 14:00:00	\N	400000******0156
157	157	Hugo Moreau	02/29	2026-04-17 14:00:00	\N	400000******0157
158	158	Jade Roux	03/30	2026-04-20 14:00:00	\N	400000******0158
159	159	Adam Laurent	04/28	2026-04-23 14:00:00	\N	400000******0159
160	160	Alice Durand	05/29	2026-04-26 14:00:00	\N	400000******0160
161	161	Noah Garcia	06/30	2026-04-29 14:00:00	\N	400000******0161
162	162	Zoe Simon	07/28	2026-05-02 14:00:00	\N	400000******0162
163	163	Ethan Fournier	08/29	2026-05-05 14:00:00	\N	400000******0163
164	164	Lea Michel	09/30	2026-05-08 14:00:00	\N	400000******0164
165	165	Liam Moreau	10/28	2026-05-11 14:00:00	\N	400000******0165
166	166	Mila Roux	11/29	2026-05-14 14:00:00	\N	400000******0166
167	167	Hugo Laurent	12/30	2026-05-17 14:00:00	\N	400000******0167
168	168	Jade Durand	01/28	2026-05-20 14:00:00	\N	400000******0168
169	169	Adam Garcia	02/29	2026-05-23 14:00:00	\N	400000******0169
170	170	Alice Simon	03/30	2026-05-26 14:00:00	\N	400000******0170
171	171	Noah Fournier	04/28	2026-05-29 14:00:00	\N	400000******0171
172	172	Zoe Michel	05/29	2026-06-01 14:00:00	\N	400000******0172
173	173	Ethan Moreau	06/30	2026-06-04 14:00:00	\N	400000******0173
174	174	Lea Roux	07/28	2026-06-07 14:00:00	\N	400000******0174
175	175	Liam Laurent	08/29	2026-06-10 14:00:00	\N	400000******0175
176	176	Mila Durand	09/30	2026-06-13 14:00:00	\N	400000******0176
177	177	Hugo Garcia	10/28	2026-06-16 14:00:00	\N	400000******0177
178	178	Jade Simon	11/29	2026-06-19 14:00:00	\N	400000******0178
179	179	Adam Fournier	12/30	2026-06-22 14:00:00	\N	400000******0179
180	180	Alice Michel	01/28	2026-06-25 14:00:00	\N	400000******0180
181	181	Noah Moreau	02/29	2026-06-28 14:00:00	\N	400000******0181
182	182	Zoe Roux	03/30	2026-07-01 14:00:00	\N	400000******0182
183	183	Ethan Laurent	04/28	2026-07-04 14:00:00	\N	400000******0183
184	184	Lea Durand	05/29	2026-07-07 14:00:00	\N	400000******0184
185	185	Liam Garcia	06/30	2026-07-10 14:00:00	\N	400000******0185
186	186	Mila Simon	07/28	2026-07-13 14:00:00	\N	400000******0186
187	187	Hugo Fournier	08/29	2026-07-16 14:00:00	\N	400000******0187
188	188	Jade Michel	09/30	2026-07-19 14:00:00	\N	400000******0188
189	189	Adam Moreau	10/28	2026-07-22 14:00:00	\N	400000******0189
190	190	Alice Roux	11/29	2026-07-25 14:00:00	\N	400000******0190
191	191	Noah Laurent	12/30	2026-07-28 14:00:00	\N	400000******0191
192	192	Zoe Durand	01/28	2026-07-31 14:00:00	\N	400000******0192
193	193	Ethan Garcia	02/29	2026-08-03 14:00:00	\N	400000******0193
194	194	Lea Simon	03/30	2026-08-06 14:00:00	\N	400000******0194
195	195	Liam Fournier	04/28	2026-08-09 14:00:00	\N	400000******0195
196	196	Mila Michel	05/29	2026-08-12 14:00:00	\N	400000******0196
197	197	Hugo Moreau	06/30	2026-08-15 14:00:00	\N	400000******0197
198	198	Jade Roux	07/28	2026-08-18 14:00:00	\N	400000******0198
199	199	Adam Laurent	08/29	2026-08-21 14:00:00	\N	400000******0199
200	200	Alice Durand	09/30	2025-01-01 14:00:00	\N	400000******0200
201	201	Noah Garcia	10/28	2025-01-04 14:00:00	\N	400000******0201
202	202	Zoe Simon	11/29	2025-01-07 14:00:00	\N	400000******0202
203	203	Ethan Fournier	12/30	2025-01-10 14:00:00	\N	400000******0203
204	204	Lea Michel	01/28	2025-01-13 14:00:00	\N	400000******0204
205	205	Liam Moreau	02/29	2025-01-16 14:00:00	\N	400000******0205
206	206	Mila Roux	03/30	2025-01-19 14:00:00	\N	400000******0206
207	207	Hugo Laurent	04/28	2025-01-22 14:00:00	\N	400000******0207
208	208	Jade Durand	05/29	2025-01-25 14:00:00	\N	400000******0208
209	209	Adam Garcia	06/30	2025-01-28 14:00:00	\N	400000******0209
210	210	Alice Simon	07/28	2025-01-31 14:00:00	\N	400000******0210
211	211	Noah Fournier	08/29	2025-02-03 14:00:00	\N	400000******0211
212	212	Zoe Michel	09/30	2025-02-06 14:00:00	\N	400000******0212
213	213	Ethan Moreau	10/28	2025-02-09 14:00:00	\N	400000******0213
214	214	Lea Roux	11/29	2025-02-12 14:00:00	\N	400000******0214
215	215	Liam Laurent	12/30	2025-02-15 14:00:00	\N	400000******0215
216	216	Mila Durand	01/28	2025-02-18 14:00:00	\N	400000******0216
217	217	Hugo Garcia	02/29	2025-02-21 14:00:00	\N	400000******0217
218	218	Jade Simon	03/30	2025-02-24 14:00:00	\N	400000******0218
219	219	Adam Fournier	04/28	2025-02-27 14:00:00	\N	400000******0219
220	220	Alice Michel	05/29	2025-03-02 14:00:00	\N	400000******0220
221	221	Noah Moreau	06/30	2025-03-05 14:00:00	\N	400000******0221
222	222	Zoe Roux	07/28	2025-03-08 14:00:00	\N	400000******0222
223	223	Ethan Laurent	08/29	2025-03-11 14:00:00	\N	400000******0223
224	224	Lea Durand	09/30	2025-03-14 14:00:00	\N	400000******0224
225	225	Liam Garcia	10/28	2025-03-17 14:00:00	\N	400000******0225
226	226	Mila Simon	11/29	2025-03-20 14:00:00	\N	400000******0226
227	227	Hugo Fournier	12/30	2025-03-23 14:00:00	\N	400000******0227
228	228	Jade Michel	01/28	2025-03-26 14:00:00	\N	400000******0228
229	229	Adam Moreau	02/29	2025-03-29 14:00:00	\N	400000******0229
230	230	Alice Roux	03/30	2025-04-01 14:00:00	\N	400000******0230
231	231	Noah Laurent	04/28	2025-04-04 14:00:00	\N	400000******0231
232	232	Zoe Durand	05/29	2025-04-07 14:00:00	\N	400000******0232
233	233	Ethan Garcia	06/30	2025-04-10 14:00:00	\N	400000******0233
234	234	Lea Simon	07/28	2025-04-13 14:00:00	\N	400000******0234
235	235	Liam Fournier	08/29	2025-04-16 14:00:00	\N	400000******0235
236	236	Mila Michel	09/30	2025-04-19 14:00:00	\N	400000******0236
237	237	Hugo Moreau	10/28	2025-04-22 14:00:00	\N	400000******0237
238	238	Jade Roux	11/29	2025-04-25 14:00:00	\N	400000******0238
239	239	Adam Laurent	12/30	2025-04-28 14:00:00	\N	400000******0239
240	240	Alice Durand	01/28	2025-05-01 14:00:00	\N	400000******0240
241	241	Noah Garcia	02/29	2025-05-04 14:00:00	\N	400000******0241
242	242	Zoe Simon	03/30	2025-05-07 14:00:00	\N	400000******0242
243	243	Ethan Fournier	04/28	2025-05-10 14:00:00	\N	400000******0243
244	244	Lea Michel	05/29	2025-05-13 14:00:00	\N	400000******0244
245	245	Liam Moreau	06/30	2025-05-16 14:00:00	\N	400000******0245
246	246	Mila Roux	07/28	2025-05-19 14:00:00	\N	400000******0246
247	247	Hugo Laurent	08/29	2025-05-22 14:00:00	\N	400000******0247
248	248	Jade Durand	09/30	2025-05-25 14:00:00	\N	400000******0248
249	249	Adam Garcia	10/28	2025-05-28 14:00:00	\N	400000******0249
250	250	Alice Simon	11/29	2025-05-31 14:00:00	\N	400000******0250
251	251	Noah Fournier	12/30	2025-06-03 14:00:00	\N	400000******0251
252	252	Zoe Michel	01/28	2025-06-06 14:00:00	\N	400000******0252
253	253	Ethan Moreau	02/29	2025-06-09 14:00:00	\N	400000******0253
254	254	Lea Roux	03/30	2025-06-12 14:00:00	\N	400000******0254
255	255	Liam Laurent	04/28	2025-06-15 14:00:00	\N	400000******0255
256	256	Mila Durand	05/29	2025-06-18 14:00:00	\N	400000******0256
257	257	Hugo Garcia	06/30	2025-06-21 14:00:00	\N	400000******0257
258	258	Jade Simon	07/28	2025-06-24 14:00:00	\N	400000******0258
259	259	Adam Fournier	08/29	2025-06-27 14:00:00	\N	400000******0259
260	260	Alice Michel	09/30	2025-06-30 14:00:00	\N	400000******0260
261	261	Noah Moreau	10/28	2025-07-03 14:00:00	\N	400000******0261
262	262	Zoe Roux	11/29	2025-07-06 14:00:00	\N	400000******0262
263	263	Ethan Laurent	12/30	2025-07-09 14:00:00	\N	400000******0263
264	264	Lea Durand	01/28	2025-07-12 14:00:00	\N	400000******0264
265	265	Liam Garcia	02/29	2025-07-15 14:00:00	\N	400000******0265
266	266	Mila Simon	03/30	2025-07-18 14:00:00	\N	400000******0266
267	267	Hugo Fournier	04/28	2025-07-21 14:00:00	\N	400000******0267
268	268	Jade Michel	05/29	2025-07-24 14:00:00	\N	400000******0268
269	269	Adam Moreau	06/30	2025-07-27 14:00:00	\N	400000******0269
270	270	Alice Roux	07/28	2025-07-30 14:00:00	\N	400000******0270
271	271	Noah Laurent	08/29	2025-08-02 14:00:00	\N	400000******0271
272	272	Zoe Durand	09/30	2025-08-05 14:00:00	\N	400000******0272
273	273	Ethan Garcia	10/28	2025-08-08 14:00:00	\N	400000******0273
274	274	Lea Simon	11/29	2025-08-11 14:00:00	\N	400000******0274
275	275	Liam Fournier	12/30	2025-08-14 14:00:00	\N	400000******0275
276	276	Mila Michel	01/28	2025-08-17 14:00:00	\N	400000******0276
277	277	Hugo Moreau	02/29	2025-08-20 14:00:00	\N	400000******0277
278	278	Jade Roux	03/30	2025-08-23 14:00:00	\N	400000******0278
279	279	Adam Laurent	04/28	2025-08-26 14:00:00	\N	400000******0279
280	280	Alice Durand	05/29	2025-08-29 14:00:00	\N	400000******0280
281	281	Noah Garcia	06/30	2025-09-01 14:00:00	\N	400000******0281
282	282	Zoe Simon	07/28	2025-09-04 14:00:00	\N	400000******0282
283	283	Ethan Fournier	08/29	2025-09-07 14:00:00	\N	400000******0283
284	284	Lea Michel	09/30	2025-09-10 14:00:00	\N	400000******0284
285	285	Liam Moreau	10/28	2025-09-13 14:00:00	\N	400000******0285
286	286	Mila Roux	11/29	2025-09-16 14:00:00	\N	400000******0286
287	287	Hugo Laurent	12/30	2025-09-19 14:00:00	\N	400000******0287
288	288	Jade Durand	01/28	2025-09-22 14:00:00	\N	400000******0288
289	289	Adam Garcia	02/29	2025-09-25 14:00:00	\N	400000******0289
290	290	Alice Simon	03/30	2025-09-28 14:00:00	\N	400000******0290
291	291	Noah Fournier	04/28	2025-10-01 14:00:00	\N	400000******0291
292	292	Zoe Michel	05/29	2025-10-04 14:00:00	\N	400000******0292
293	293	Ethan Moreau	06/30	2025-10-07 14:00:00	\N	400000******0293
294	294	Lea Roux	07/28	2025-10-10 14:00:00	\N	400000******0294
295	295	Liam Laurent	08/29	2025-10-13 14:00:00	\N	400000******0295
296	296	Mila Durand	09/30	2025-10-16 14:00:00	\N	400000******0296
297	297	Hugo Garcia	10/28	2025-10-19 14:00:00	\N	400000******0297
298	298	Jade Simon	11/29	2025-10-22 14:00:00	\N	400000******0298
299	299	Adam Fournier	12/30	2025-10-25 14:00:00	\N	400000******0299
300	300	Alice Michel	01/28	2025-10-28 14:00:00	\N	400000******0300
301	301	Noah Moreau	02/29	2025-10-31 14:00:00	\N	400000******0301
302	302	Zoe Roux	03/30	2025-11-03 14:00:00	\N	400000******0302
303	303	Ethan Laurent	04/28	2025-11-06 14:00:00	\N	400000******0303
304	304	Lea Durand	05/29	2025-11-09 14:00:00	\N	400000******0304
305	305	Liam Garcia	06/30	2025-11-12 14:00:00	\N	400000******0305
306	306	Mila Simon	07/28	2025-11-15 14:00:00	\N	400000******0306
307	307	Hugo Fournier	08/29	2025-11-18 14:00:00	\N	400000******0307
308	308	Jade Michel	09/30	2025-11-21 14:00:00	\N	400000******0308
309	309	Adam Moreau	10/28	2025-11-24 14:00:00	\N	400000******0309
310	310	Alice Roux	11/29	2025-11-27 14:00:00	\N	400000******0310
311	311	Noah Laurent	12/30	2025-11-30 14:00:00	\N	400000******0311
312	312	Zoe Durand	01/28	2025-12-03 14:00:00	\N	400000******0312
313	313	Ethan Garcia	02/29	2025-12-06 14:00:00	\N	400000******0313
314	314	Lea Simon	03/30	2025-12-09 14:00:00	\N	400000******0314
315	315	Liam Fournier	04/28	2025-12-12 14:00:00	\N	400000******0315
316	316	Mila Michel	05/29	2025-12-15 14:00:00	\N	400000******0316
317	317	Hugo Moreau	06/30	2025-12-18 14:00:00	\N	400000******0317
318	318	Jade Roux	07/28	2025-12-21 14:00:00	\N	400000******0318
319	319	Adam Laurent	08/29	2025-12-24 14:00:00	\N	400000******0319
320	320	Alice Durand	09/30	2025-12-27 14:00:00	\N	400000******0320
321	321	Noah Garcia	10/28	2025-12-30 14:00:00	\N	400000******0321
322	322	Zoe Simon	11/29	2026-01-02 14:00:00	\N	400000******0322
323	323	Ethan Fournier	12/30	2026-01-05 14:00:00	\N	400000******0323
324	324	Lea Michel	01/28	2026-01-08 14:00:00	\N	400000******0324
325	325	Liam Moreau	02/29	2026-01-11 14:00:00	\N	400000******0325
326	326	Mila Roux	03/30	2026-01-14 14:00:00	\N	400000******0326
327	327	Hugo Laurent	04/28	2026-01-17 14:00:00	\N	400000******0327
328	328	Jade Durand	05/29	2026-01-20 14:00:00	\N	400000******0328
329	329	Adam Garcia	06/30	2026-01-23 14:00:00	\N	400000******0329
330	330	Alice Simon	07/28	2026-01-26 14:00:00	\N	400000******0330
331	331	Noah Fournier	08/29	2026-01-29 14:00:00	\N	400000******0331
332	332	Zoe Michel	09/30	2026-02-01 14:00:00	\N	400000******0332
333	333	Ethan Moreau	10/28	2026-02-04 14:00:00	\N	400000******0333
334	334	Lea Roux	11/29	2026-02-07 14:00:00	\N	400000******0334
335	335	Liam Laurent	12/30	2026-02-10 14:00:00	\N	400000******0335
336	336	Mila Durand	01/28	2026-02-13 14:00:00	\N	400000******0336
337	337	Hugo Garcia	02/29	2026-02-16 14:00:00	\N	400000******0337
338	338	Jade Simon	03/30	2026-02-19 14:00:00	\N	400000******0338
339	339	Adam Fournier	04/28	2026-02-22 14:00:00	\N	400000******0339
340	340	Alice Michel	05/29	2026-02-25 14:00:00	\N	400000******0340
341	341	Noah Moreau	06/30	2026-02-28 14:00:00	\N	400000******0341
342	342	Zoe Roux	07/28	2026-03-03 14:00:00	\N	400000******0342
343	343	Ethan Laurent	08/29	2026-03-06 14:00:00	\N	400000******0343
344	344	Lea Durand	09/30	2026-03-09 14:00:00	\N	400000******0344
345	345	Liam Garcia	10/28	2026-03-12 14:00:00	\N	400000******0345
346	346	Mila Simon	11/29	2026-03-15 14:00:00	\N	400000******0346
347	347	Hugo Fournier	12/30	2026-03-18 14:00:00	\N	400000******0347
348	348	Jade Michel	01/28	2026-03-21 14:00:00	\N	400000******0348
349	349	Adam Moreau	02/29	2026-03-24 14:00:00	\N	400000******0349
350	350	Alice Roux	03/30	2026-03-27 14:00:00	\N	400000******0350
351	351	Noah Laurent	04/28	2026-03-30 14:00:00	\N	400000******0351
352	352	Zoe Durand	05/29	2026-04-02 14:00:00	\N	400000******0352
353	353	Ethan Garcia	06/30	2026-04-05 14:00:00	\N	400000******0353
354	354	Lea Simon	07/28	2026-04-08 14:00:00	\N	400000******0354
355	355	Liam Fournier	08/29	2026-04-11 14:00:00	\N	400000******0355
356	356	Mila Michel	09/30	2026-04-14 14:00:00	\N	400000******0356
357	357	Hugo Moreau	10/28	2026-04-17 14:00:00	\N	400000******0357
358	358	Jade Roux	11/29	2026-04-20 14:00:00	\N	400000******0358
359	359	Adam Laurent	12/30	2026-04-23 14:00:00	\N	400000******0359
360	360	Alice Durand	01/28	2026-04-26 14:00:00	\N	400000******0360
361	361	Noah Garcia	02/29	2026-04-29 14:00:00	\N	400000******0361
362	362	Zoe Simon	03/30	2026-05-02 14:00:00	\N	400000******0362
363	363	Ethan Fournier	04/28	2026-05-05 14:00:00	\N	400000******0363
364	364	Lea Michel	05/29	2026-05-08 14:00:00	\N	400000******0364
365	365	Liam Moreau	06/30	2026-05-11 14:00:00	\N	400000******0365
366	366	Mila Roux	07/28	2026-05-14 14:00:00	\N	400000******0366
367	367	Hugo Laurent	08/29	2026-05-17 14:00:00	\N	400000******0367
368	368	Jade Durand	09/30	2026-05-20 14:00:00	\N	400000******0368
369	369	Adam Garcia	10/28	2026-05-23 14:00:00	\N	400000******0369
370	370	Alice Simon	11/29	2026-05-26 14:00:00	\N	400000******0370
371	371	Noah Fournier	12/30	2026-05-29 14:00:00	\N	400000******0371
372	372	Zoe Michel	01/28	2026-06-01 14:00:00	\N	400000******0372
373	373	Ethan Moreau	02/29	2026-06-04 14:00:00	\N	400000******0373
374	374	Lea Roux	03/30	2026-06-07 14:00:00	\N	400000******0374
375	375	Liam Laurent	04/28	2026-06-10 14:00:00	\N	400000******0375
376	376	Mila Durand	05/29	2026-06-13 14:00:00	\N	400000******0376
377	377	Hugo Garcia	06/30	2026-06-16 14:00:00	\N	400000******0377
378	378	Jade Simon	07/28	2026-06-19 14:00:00	\N	400000******0378
379	379	Adam Fournier	08/29	2026-06-22 14:00:00	\N	400000******0379
380	380	Alice Michel	09/30	2026-06-25 14:00:00	\N	400000******0380
381	381	Noah Moreau	10/28	2026-06-28 14:00:00	\N	400000******0381
382	382	Zoe Roux	11/29	2026-07-01 14:00:00	\N	400000******0382
383	383	Ethan Laurent	12/30	2026-07-04 14:00:00	\N	400000******0383
384	384	Lea Durand	01/28	2026-07-07 14:00:00	\N	400000******0384
385	385	Liam Garcia	02/29	2026-07-10 14:00:00	\N	400000******0385
386	386	Mila Simon	03/30	2026-07-13 14:00:00	\N	400000******0386
387	387	Hugo Fournier	04/28	2026-07-16 14:00:00	\N	400000******0387
388	388	Jade Michel	05/29	2026-07-19 14:00:00	\N	400000******0388
389	389	Adam Moreau	06/30	2026-07-22 14:00:00	\N	400000******0389
390	390	Alice Roux	07/28	2026-07-25 14:00:00	\N	400000******0390
391	391	Noah Laurent	08/29	2026-07-28 14:00:00	\N	400000******0391
392	392	Zoe Durand	09/30	2026-07-31 14:00:00	\N	400000******0392
393	393	Ethan Garcia	10/28	2026-08-03 14:00:00	\N	400000******0393
394	394	Lea Simon	11/29	2026-08-06 14:00:00	\N	400000******0394
395	395	Liam Fournier	12/30	2026-08-09 14:00:00	\N	400000******0395
396	396	Mila Michel	01/28	2026-08-12 14:00:00	\N	400000******0396
397	397	Hugo Moreau	02/29	2026-08-15 14:00:00	\N	400000******0397
398	398	Jade Roux	03/30	2026-08-18 14:00:00	\N	400000******0398
399	399	Adam Laurent	04/28	2026-08-21 14:00:00	\N	400000******0399
400	400	Alice Durand	05/29	2025-01-01 14:00:00	\N	400000******0400
401	401	Noah Garcia	06/30	2025-01-04 14:00:00	\N	400000******0401
402	402	Zoe Simon	07/28	2025-01-07 14:00:00	\N	400000******0402
403	403	Ethan Fournier	08/29	2025-01-10 14:00:00	\N	400000******0403
404	404	Lea Michel	09/30	2025-01-13 14:00:00	\N	400000******0404
405	405	Liam Moreau	10/28	2025-01-16 14:00:00	\N	400000******0405
406	406	Mila Roux	11/29	2025-01-19 14:00:00	\N	400000******0406
407	407	Hugo Laurent	12/30	2025-01-22 14:00:00	\N	400000******0407
408	408	Jade Durand	01/28	2025-01-25 14:00:00	\N	400000******0408
409	409	Adam Garcia	02/29	2025-01-28 14:00:00	\N	400000******0409
410	410	Alice Simon	03/30	2025-01-31 14:00:00	\N	400000******0410
411	411	Noah Fournier	04/28	2025-02-03 14:00:00	\N	400000******0411
412	412	Zoe Michel	05/29	2025-02-06 14:00:00	\N	400000******0412
413	413	Ethan Moreau	06/30	2025-02-09 14:00:00	\N	400000******0413
414	414	Lea Roux	07/28	2025-02-12 14:00:00	\N	400000******0414
415	415	Liam Laurent	08/29	2025-02-15 14:00:00	\N	400000******0415
416	416	Mila Durand	09/30	2025-02-18 14:00:00	\N	400000******0416
417	417	Hugo Garcia	10/28	2025-02-21 14:00:00	\N	400000******0417
418	418	Jade Simon	11/29	2025-02-24 14:00:00	\N	400000******0418
419	419	Adam Fournier	12/30	2025-02-27 14:00:00	\N	400000******0419
420	420	Alice Michel	01/28	2025-03-02 14:00:00	\N	400000******0420
421	421	Noah Moreau	02/29	2025-03-05 14:00:00	\N	400000******0421
422	422	Zoe Roux	03/30	2025-03-08 14:00:00	\N	400000******0422
423	423	Ethan Laurent	04/28	2025-03-11 14:00:00	\N	400000******0423
424	424	Lea Durand	05/29	2025-03-14 14:00:00	\N	400000******0424
425	425	Liam Garcia	06/30	2025-03-17 14:00:00	\N	400000******0425
426	426	Mila Simon	07/28	2025-03-20 14:00:00	\N	400000******0426
427	427	Hugo Fournier	08/29	2025-03-23 14:00:00	\N	400000******0427
428	428	Jade Michel	09/30	2025-03-26 14:00:00	\N	400000******0428
429	429	Adam Moreau	10/28	2025-03-29 14:00:00	\N	400000******0429
430	430	Alice Roux	11/29	2025-04-01 14:00:00	\N	400000******0430
431	431	Noah Laurent	12/30	2025-04-04 14:00:00	\N	400000******0431
432	432	Zoe Durand	01/28	2025-04-07 14:00:00	\N	400000******0432
433	433	Ethan Garcia	02/29	2025-04-10 14:00:00	\N	400000******0433
434	434	Lea Simon	03/30	2025-04-13 14:00:00	\N	400000******0434
435	435	Liam Fournier	04/28	2025-04-16 14:00:00	\N	400000******0435
436	436	Mila Michel	05/29	2025-04-19 14:00:00	\N	400000******0436
437	437	Hugo Moreau	06/30	2025-04-22 14:00:00	\N	400000******0437
438	438	Jade Roux	07/28	2025-04-25 14:00:00	\N	400000******0438
439	439	Adam Laurent	08/29	2025-04-28 14:00:00	\N	400000******0439
440	440	Alice Durand	09/30	2025-05-01 14:00:00	\N	400000******0440
441	441	Noah Garcia	10/28	2025-05-04 14:00:00	\N	400000******0441
442	442	Zoe Simon	11/29	2025-05-07 14:00:00	\N	400000******0442
443	443	Ethan Fournier	12/30	2025-05-10 14:00:00	\N	400000******0443
444	444	Lea Michel	01/28	2025-05-13 14:00:00	\N	400000******0444
445	445	Liam Moreau	02/29	2025-05-16 14:00:00	\N	400000******0445
446	446	Mila Roux	03/30	2025-05-19 14:00:00	\N	400000******0446
447	447	Hugo Laurent	04/28	2025-05-22 14:00:00	\N	400000******0447
448	448	Jade Durand	05/29	2025-05-25 14:00:00	\N	400000******0448
449	449	Adam Garcia	06/30	2025-05-28 14:00:00	\N	400000******0449
450	450	Alice Simon	07/28	2025-05-31 14:00:00	\N	400000******0450
451	451	Noah Fournier	08/29	2025-06-03 14:00:00	\N	400000******0451
452	452	Zoe Michel	09/30	2025-06-06 14:00:00	\N	400000******0452
453	453	Ethan Moreau	10/28	2025-06-09 14:00:00	\N	400000******0453
454	454	Lea Roux	11/29	2025-06-12 14:00:00	\N	400000******0454
455	455	Liam Laurent	12/30	2025-06-15 14:00:00	\N	400000******0455
456	456	Mila Durand	01/28	2025-06-18 14:00:00	\N	400000******0456
457	457	Hugo Garcia	02/29	2025-06-21 14:00:00	\N	400000******0457
458	458	Jade Simon	03/30	2025-06-24 14:00:00	\N	400000******0458
459	459	Adam Fournier	04/28	2025-06-27 14:00:00	\N	400000******0459
460	460	Alice Michel	05/29	2025-06-30 14:00:00	\N	400000******0460
461	461	Noah Moreau	06/30	2025-07-03 14:00:00	\N	400000******0461
462	462	Zoe Roux	07/28	2025-07-06 14:00:00	\N	400000******0462
463	463	Ethan Laurent	08/29	2025-07-09 14:00:00	\N	400000******0463
464	464	Lea Durand	09/30	2025-07-12 14:00:00	\N	400000******0464
465	465	Liam Garcia	10/28	2025-07-15 14:00:00	\N	400000******0465
466	466	Mila Simon	11/29	2025-07-18 14:00:00	\N	400000******0466
467	467	Hugo Fournier	12/30	2025-07-21 14:00:00	\N	400000******0467
468	468	Jade Michel	01/28	2025-07-24 14:00:00	\N	400000******0468
469	469	Adam Moreau	02/29	2025-07-27 14:00:00	\N	400000******0469
470	470	Alice Roux	03/30	2025-07-30 14:00:00	\N	400000******0470
471	471	Noah Laurent	04/28	2025-08-02 14:00:00	\N	400000******0471
472	472	Zoe Durand	05/29	2025-08-05 14:00:00	\N	400000******0472
473	473	Ethan Garcia	06/30	2025-08-08 14:00:00	\N	400000******0473
474	474	Lea Simon	07/28	2025-08-11 14:00:00	\N	400000******0474
475	475	Liam Fournier	08/29	2025-08-14 14:00:00	\N	400000******0475
476	476	Mila Michel	09/30	2025-08-17 14:00:00	\N	400000******0476
477	477	Hugo Moreau	10/28	2025-08-20 14:00:00	\N	400000******0477
478	478	Jade Roux	11/29	2025-08-23 14:00:00	\N	400000******0478
479	479	Adam Laurent	12/30	2025-08-26 14:00:00	\N	400000******0479
480	480	Alice Durand	01/28	2025-08-29 14:00:00	\N	400000******0480
481	481	Noah Garcia	02/29	2025-09-01 14:00:00	\N	400000******0481
482	482	Zoe Simon	03/30	2025-09-04 14:00:00	\N	400000******0482
483	483	Ethan Fournier	04/28	2025-09-07 14:00:00	\N	400000******0483
484	484	Lea Michel	05/29	2025-09-10 14:00:00	\N	400000******0484
485	485	Liam Moreau	06/30	2025-09-13 14:00:00	\N	400000******0485
486	486	Mila Roux	07/28	2025-09-16 14:00:00	\N	400000******0486
487	487	Hugo Laurent	08/29	2025-09-19 14:00:00	\N	400000******0487
488	488	Jade Durand	09/30	2025-09-22 14:00:00	\N	400000******0488
489	489	Adam Garcia	10/28	2025-09-25 14:00:00	\N	400000******0489
490	490	Alice Simon	11/29	2025-09-28 14:00:00	\N	400000******0490
491	491	Noah Fournier	12/30	2025-10-01 14:00:00	\N	400000******0491
492	492	Zoe Michel	01/28	2025-10-04 14:00:00	\N	400000******0492
493	493	Ethan Moreau	02/29	2025-10-07 14:00:00	\N	400000******0493
494	494	Lea Roux	03/30	2025-10-10 14:00:00	\N	400000******0494
495	495	Liam Laurent	04/28	2025-10-13 14:00:00	\N	400000******0495
496	496	Mila Durand	05/29	2025-10-16 14:00:00	\N	400000******0496
497	497	Hugo Garcia	06/30	2025-10-19 14:00:00	\N	400000******0497
498	498	Jade Simon	07/28	2025-10-22 14:00:00	\N	400000******0498
499	499	Adam Fournier	08/29	2025-10-25 14:00:00	\N	400000******0499
500	500	Alice Michel	09/30	2025-10-28 14:00:00	\N	400000******0500
501	501	Noah Moreau	10/28	2025-10-31 14:00:00	\N	400000******0501
502	502	Zoe Roux	11/29	2025-11-03 14:00:00	\N	400000******0502
503	503	Ethan Laurent	12/30	2025-11-06 14:00:00	\N	400000******0503
504	504	Lea Durand	01/28	2025-11-09 14:00:00	\N	400000******0504
505	505	Liam Garcia	02/29	2025-11-12 14:00:00	\N	400000******0505
506	506	Mila Simon	03/30	2025-11-15 14:00:00	\N	400000******0506
507	507	Hugo Fournier	04/28	2025-11-18 14:00:00	\N	400000******0507
508	508	Jade Michel	05/29	2025-11-21 14:00:00	\N	400000******0508
509	509	Adam Moreau	06/30	2025-11-24 14:00:00	\N	400000******0509
510	510	Alice Roux	07/28	2025-11-27 14:00:00	\N	400000******0510
511	511	Noah Laurent	08/29	2025-11-30 14:00:00	\N	400000******0511
512	512	Zoe Durand	09/30	2025-12-03 14:00:00	\N	400000******0512
513	513	Ethan Garcia	10/28	2025-12-06 14:00:00	\N	400000******0513
514	514	Lea Simon	11/29	2025-12-09 14:00:00	\N	400000******0514
515	515	Liam Fournier	12/30	2025-12-12 14:00:00	\N	400000******0515
516	516	Mila Michel	01/28	2025-12-15 14:00:00	\N	400000******0516
517	517	Hugo Moreau	02/29	2025-12-18 14:00:00	\N	400000******0517
518	518	Jade Roux	03/30	2025-12-21 14:00:00	\N	400000******0518
519	519	Adam Laurent	04/28	2025-12-24 14:00:00	\N	400000******0519
520	520	Alice Durand	05/29	2025-12-27 14:00:00	\N	400000******0520
521	521	Noah Garcia	06/30	2025-12-30 14:00:00	\N	400000******0521
522	522	Zoe Simon	07/28	2026-01-02 14:00:00	\N	400000******0522
523	523	Ethan Fournier	08/29	2026-01-05 14:00:00	\N	400000******0523
524	524	Lea Michel	09/30	2026-01-08 14:00:00	\N	400000******0524
525	525	Liam Moreau	10/28	2026-01-11 14:00:00	\N	400000******0525
526	526	Mila Roux	11/29	2026-01-14 14:00:00	\N	400000******0526
527	527	Hugo Laurent	12/30	2026-01-17 14:00:00	\N	400000******0527
528	528	Jade Durand	01/28	2026-01-20 14:00:00	\N	400000******0528
529	529	Adam Garcia	02/29	2026-01-23 14:00:00	\N	400000******0529
530	530	Alice Simon	03/30	2026-01-26 14:00:00	\N	400000******0530
531	531	Noah Fournier	04/28	2026-01-29 14:00:00	\N	400000******0531
532	532	Zoe Michel	05/29	2026-02-01 14:00:00	\N	400000******0532
533	533	Ethan Moreau	06/30	2026-02-04 14:00:00	\N	400000******0533
534	534	Lea Roux	07/28	2026-02-07 14:00:00	\N	400000******0534
535	535	Liam Laurent	08/29	2026-02-10 14:00:00	\N	400000******0535
536	536	Mila Durand	09/30	2026-02-13 14:00:00	\N	400000******0536
537	537	Hugo Garcia	10/28	2026-02-16 14:00:00	\N	400000******0537
538	538	Jade Simon	11/29	2026-02-19 14:00:00	\N	400000******0538
539	539	Adam Fournier	12/30	2026-02-22 14:00:00	\N	400000******0539
540	540	Alice Michel	01/28	2026-02-25 14:00:00	\N	400000******0540
541	541	Noah Moreau	02/29	2026-02-28 14:00:00	\N	400000******0541
542	542	Zoe Roux	03/30	2026-03-03 14:00:00	\N	400000******0542
543	543	Ethan Laurent	04/28	2026-03-06 14:00:00	\N	400000******0543
544	544	Lea Durand	05/29	2026-03-09 14:00:00	\N	400000******0544
545	545	Liam Garcia	06/30	2026-03-12 14:00:00	\N	400000******0545
546	546	Mila Simon	07/28	2026-03-15 14:00:00	\N	400000******0546
547	547	Hugo Fournier	08/29	2026-03-18 14:00:00	\N	400000******0547
548	548	Jade Michel	09/30	2026-03-21 14:00:00	\N	400000******0548
549	549	Adam Moreau	10/28	2026-03-24 14:00:00	\N	400000******0549
550	550	Alice Roux	11/29	2026-03-27 14:00:00	\N	400000******0550
551	551	Noah Laurent	12/30	2026-03-30 14:00:00	\N	400000******0551
552	552	Zoe Durand	01/28	2026-04-02 14:00:00	\N	400000******0552
553	553	Ethan Garcia	02/29	2026-04-05 14:00:00	\N	400000******0553
554	554	Lea Simon	03/30	2026-04-08 14:00:00	\N	400000******0554
555	555	Liam Fournier	04/28	2026-04-11 14:00:00	\N	400000******0555
556	556	Mila Michel	05/29	2026-04-14 14:00:00	\N	400000******0556
557	557	Hugo Moreau	06/30	2026-04-17 14:00:00	\N	400000******0557
558	558	Jade Roux	07/28	2026-04-20 14:00:00	\N	400000******0558
559	559	Adam Laurent	08/29	2026-04-23 14:00:00	\N	400000******0559
560	560	Alice Durand	09/30	2026-04-26 14:00:00	\N	400000******0560
561	561	Noah Garcia	10/28	2026-04-29 14:00:00	\N	400000******0561
562	562	Zoe Simon	11/29	2026-05-02 14:00:00	\N	400000******0562
563	563	Ethan Fournier	12/30	2026-05-05 14:00:00	\N	400000******0563
564	564	Lea Michel	01/28	2026-05-08 14:00:00	\N	400000******0564
565	565	Liam Moreau	02/29	2026-05-11 14:00:00	\N	400000******0565
566	566	Mila Roux	03/30	2026-05-14 14:00:00	\N	400000******0566
567	567	Hugo Laurent	04/28	2026-05-17 14:00:00	\N	400000******0567
568	568	Jade Durand	05/29	2026-05-20 14:00:00	\N	400000******0568
569	569	Adam Garcia	06/30	2026-05-23 14:00:00	\N	400000******0569
570	570	Alice Simon	07/28	2026-05-26 14:00:00	\N	400000******0570
571	571	Noah Fournier	08/29	2026-05-29 14:00:00	\N	400000******0571
572	572	Zoe Michel	09/30	2026-06-01 14:00:00	\N	400000******0572
573	573	Ethan Moreau	10/28	2026-06-04 14:00:00	\N	400000******0573
574	574	Lea Roux	11/29	2026-06-07 14:00:00	\N	400000******0574
575	575	Liam Laurent	12/30	2026-06-10 14:00:00	\N	400000******0575
576	576	Mila Durand	01/28	2026-06-13 14:00:00	\N	400000******0576
577	577	Hugo Garcia	02/29	2026-06-16 14:00:00	\N	400000******0577
578	578	Jade Simon	03/30	2026-06-19 14:00:00	\N	400000******0578
579	579	Adam Fournier	04/28	2026-06-22 14:00:00	\N	400000******0579
580	580	Alice Michel	05/29	2026-06-25 14:00:00	\N	400000******0580
581	581	Noah Moreau	06/30	2026-06-28 14:00:00	\N	400000******0581
582	582	Zoe Roux	07/28	2026-07-01 14:00:00	\N	400000******0582
583	583	Ethan Laurent	08/29	2026-07-04 14:00:00	\N	400000******0583
584	584	Lea Durand	09/30	2026-07-07 14:00:00	\N	400000******0584
585	585	Liam Garcia	10/28	2026-07-10 14:00:00	\N	400000******0585
586	586	Mila Simon	11/29	2026-07-13 14:00:00	\N	400000******0586
587	587	Hugo Fournier	12/30	2026-07-16 14:00:00	\N	400000******0587
588	588	Jade Michel	01/28	2026-07-19 14:00:00	\N	400000******0588
589	589	Adam Moreau	02/29	2026-07-22 14:00:00	\N	400000******0589
590	590	Alice Roux	03/30	2026-07-25 14:00:00	\N	400000******0590
591	591	Noah Laurent	04/28	2026-07-28 14:00:00	\N	400000******0591
592	592	Zoe Durand	05/29	2026-07-31 14:00:00	\N	400000******0592
593	593	Ethan Garcia	06/30	2026-08-03 14:00:00	\N	400000******0593
594	594	Lea Simon	07/28	2026-08-06 14:00:00	\N	400000******0594
595	595	Liam Fournier	08/29	2026-08-09 14:00:00	\N	400000******0595
596	596	Mila Michel	09/30	2026-08-12 14:00:00	\N	400000******0596
597	597	Hugo Moreau	10/28	2026-08-15 14:00:00	\N	400000******0597
598	598	Jade Roux	11/29	2026-08-18 14:00:00	\N	400000******0598
599	599	Adam Laurent	12/30	2026-08-21 14:00:00	\N	400000******0599
600	600	Alice Durand	01/28	2025-01-01 14:00:00	\N	400000******0600
\.


--
-- Data for Name: produits; Type: TABLE DATA; Schema: ventes; Owner: postgres
--

COPY ventes.produits (id, libelle, prix) FROM stdin;
1	Produit 01	23.40
2	Produit 02	36.90
3	Produit 03	50.40
4	Produit 04	63.90
5	Produit 05	77.40
6	Produit 06	90.90
7	Produit 07	104.40
8	Produit 08	117.90
9	Produit 09	131.40
10	Produit 10	144.90
11	Produit 11	158.40
12	Produit 12	171.90
13	Produit 13	185.40
14	Produit 14	198.90
15	Produit 15	212.40
16	Produit 16	225.90
17	Produit 17	239.40
18	Produit 18	252.90
19	Produit 19	266.40
20	Produit 20	279.90
\.


--
-- Data for Name: utilisateurs; Type: TABLE DATA; Schema: ventes; Owner: postgres
--

COPY ventes.utilisateurs (id, login, mdp, role, mdp_algo) FROM stdin;
1	user_1	$2a$10$Ueh2fSPMsWqZ4MQ.EEUttOXc3hH0dC5tL.AMc7IXzupZ2ED7bfgBW	administrateur	bf
2	user_2	$2a$10$Y87CclppE6XyKuPC1bWYjOi6WPybcZOlUUZJAcBknrHxmhKPe1Fdq	commercial	bf
3	user_3	$2a$10$rFItVuI.Je6FFjoDG6KO9Of3UZgapq5Fo7cEOgeknycd9h/dK3Gw6	support	bf
4	user_4	$2a$10$EBKz56OK.I5kzH9vOps2Jer6tPklgEiq9ewlJ92WY4ZWkrhU/TylG	comptable	bf
5	user_5	$2a$10$wTnnfi5m.auo0QQY1.2xn.NLUVP3k2yV9aFOc8k02m4OU5woGZeze	commercial	bf
6	user_6	$2a$10$pNlsdYPfb05RJDfBWrOFZOIFHK3ALB9vT4bRw0WFUEL5bDwd5PQHi	analyste	bf
\.


--
-- Name: clients_id_seq; Type: SEQUENCE SET; Schema: ventes; Owner: postgres
--

SELECT pg_catalog.setval('ventes.clients_id_seq', 200, true);


--
-- Name: commandes_id_seq; Type: SEQUENCE SET; Schema: ventes; Owner: postgres
--

SELECT pg_catalog.setval('ventes.commandes_id_seq', 600, true);


--
-- Name: paiements_id_seq; Type: SEQUENCE SET; Schema: ventes; Owner: postgres
--

SELECT pg_catalog.setval('ventes.paiements_id_seq', 600, true);


--
-- Name: produits_id_seq; Type: SEQUENCE SET; Schema: ventes; Owner: postgres
--

SELECT pg_catalog.setval('ventes.produits_id_seq', 20, true);


--
-- Name: utilisateurs_id_seq; Type: SEQUENCE SET; Schema: ventes; Owner: postgres
--

SELECT pg_catalog.setval('ventes.utilisateurs_id_seq', 6, true);


--
-- Name: clients clients_email_key; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.clients
    ADD CONSTRAINT clients_email_key UNIQUE (email);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);


--
-- Name: commandes commandes_pkey; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.commandes
    ADD CONSTRAINT commandes_pkey PRIMARY KEY (id);


--
-- Name: paiements paiements_pkey; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.paiements
    ADD CONSTRAINT paiements_pkey PRIMARY KEY (id);


--
-- Name: produits produits_pkey; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.produits
    ADD CONSTRAINT produits_pkey PRIMARY KEY (id);


--
-- Name: utilisateurs utilisateurs_login_key; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.utilisateurs
    ADD CONSTRAINT utilisateurs_login_key UNIQUE (login);


--
-- Name: utilisateurs utilisateurs_pkey; Type: CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.utilisateurs
    ADD CONSTRAINT utilisateurs_pkey PRIMARY KEY (id);


--
-- Name: clients_iban_hmac_idx; Type: INDEX; Schema: ventes; Owner: postgres
--

CREATE INDEX clients_iban_hmac_idx ON ventes.clients USING btree (iban_hmac);


--
-- Name: commandes commandes_client_id_fkey; Type: FK CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.commandes
    ADD CONSTRAINT commandes_client_id_fkey FOREIGN KEY (client_id) REFERENCES ventes.clients(id);


--
-- Name: commandes commandes_produit_id_fkey; Type: FK CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.commandes
    ADD CONSTRAINT commandes_produit_id_fkey FOREIGN KEY (produit_id) REFERENCES ventes.produits(id);


--
-- Name: paiements paiements_commande_id_fkey; Type: FK CONSTRAINT; Schema: ventes; Owner: postgres
--

ALTER TABLE ONLY ventes.paiements
    ADD CONSTRAINT paiements_commande_id_fkey FOREIGN KEY (commande_id) REFERENCES ventes.commandes(id);


--
-- PostgreSQL database dump complete
--

\unrestrict vcwrH8YDfLa8Emvb4BPX8r8L2P8lFBhbCrxEA3FNVo81Q0KZ79lzwoyfYJzuMP4

