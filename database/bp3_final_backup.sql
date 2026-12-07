--
-- PostgreSQL database dump
--

\restrict GKdzW7dMfaYHHJlXjNuYdoxFlcinLxYswvcqA6hhzWR2w4Div0ecln1sfspyTtI

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-07 20:02:49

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
-- TOC entry 243 (class 1255 OID 33398)
-- Name: f_clan_kaskada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_clan_kaskada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE sastav_komisije
    SET imeprezime = NEW.imeprezime
    WHERE sifclana = NEW.sifclana;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.f_clan_kaskada() OWNER TO postgres;

--
-- TOC entry 245 (class 1255 OID 33403)
-- Name: f_komitent_kaskada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_komitent_kaskada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE profaktura
    SET nazivkomitenta = NEW.nazivkomitenta
    WHERE sifrakomitenta = NEW.sifrakomitenta;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.f_komitent_kaskada() OWNER TO postgres;

--
-- TOC entry 247 (class 1255 OID 33408)
-- Name: f_po_kaskada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_po_kaskada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE zapisnik_komisije
    SET imeprezimevlasnika = (
        SELECT imeprezime
        FROM vlasnik
        WHERE sifvlasnika = NEW.sifvlasnika
    )
    WHERE sifpo = NEW.sifpo;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.f_po_kaskada() OWNER TO postgres;

--
-- TOC entry 244 (class 1255 OID 33400)
-- Name: f_profaktura_popuni(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_profaktura_popuni() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    SELECT nazivkomitenta INTO NEW.nazivkomitenta
    FROM komitent
    WHERE sifrakomitenta = NEW.sifrakomitenta;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.f_profaktura_popuni() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 33412)
-- Name: f_resenje_dp_popuni(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_resenje_dp_popuni() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    SELECT s.nazivdp INTO STRICT NEW.nazivdp
    FROM sektor s
    WHERE s.nazivsektora = NEW.nazivsektora;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.f_resenje_dp_popuni() OWNER TO postgres;

--
-- TOC entry 241 (class 1255 OID 33394)
-- Name: f_sastav_popuni(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_sastav_popuni() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    SELECT imeprezime INTO NEW.imeprezime
    FROM clan_komisije
    WHERE sifclana = NEW.sifclana;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.f_sastav_popuni() OWNER TO postgres;

--
-- TOC entry 250 (class 1255 OID 33415)
-- Name: f_sektor_dp_kaskada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_sektor_dp_kaskada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE resenje_o_imenovanju_komisije
    SET nazivdp = NEW.nazivdp
    WHERE nazivsektora = NEW.nazivsektora;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.f_sektor_dp_kaskada() OWNER TO postgres;

--
-- TOC entry 248 (class 1255 OID 33410)
-- Name: f_vlasnik_kaskada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_vlasnik_kaskada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE zapisnik_komisije
    SET imeprezimevlasnika = NEW.imeprezime
    WHERE sifpo IN (
        SELECT sifpo
        FROM proizvodni_objekat
        WHERE sifvlasnika = NEW.sifvlasnika
    );

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.f_vlasnik_kaskada() OWNER TO postgres;

--
-- TOC entry 242 (class 1255 OID 33396)
-- Name: f_zabrana_izmene(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_zabrana_izmene() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF pg_trigger_depth() = 1 THEN
        RAISE EXCEPTION
        'Direktna izmena redundantne kolone nije dozvoljena.';
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.f_zabrana_izmene() OWNER TO postgres;

--
-- TOC entry 246 (class 1255 OID 33405)
-- Name: f_zapisnik_popuni(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_zapisnik_popuni() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    SELECT v.imeprezime INTO NEW.imeprezimevlasnika
    FROM proizvodni_objekat po
    JOIN vlasnik v
        ON v.sifvlasnika = po.sifvlasnika
    WHERE po.sifpo = NEW.sifpo;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.f_zapisnik_popuni() OWNER TO postgres;

--
-- TOC entry 255 (class 1255 OID 33431)
-- Name: f_zapisnik_pregled_crud(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.f_zapisnik_pregled_crud() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    -- UNOS KROZ POGLED

    IF TG_OP = 'INSERT' THEN

        INSERT INTO zapisnik_osnovni_opt (
            brojzapisnika,
            datumzapisnika,
            datumpregleda,
            brojresenja,
            sifpo
        )
        VALUES (
            NEW.brojzapisnika,
            NEW.datumzapisnika,
            NEW.datumpregleda,
            NEW.brojresenja,
            NEW.sifpo
        );

        INSERT INTO zapisnik_detalji_opt (
            brojzapisnika,
            primedbe,
            zakljucak,
            potvrdauskladjenosti,
            pogonskaspremnost
        )
        VALUES (
            NEW.brojzapisnika,
            NEW.primedbe,
            NEW.zakljucak,
            NEW.potvrdauskladjenosti,
            NEW.pogonskaspremnost
        );

        RETURN NEW;


    -- IZMENA KROZ POGLED

    ELSIF TG_OP = 'UPDATE' THEN

        IF NEW.brojzapisnika IS DISTINCT FROM
           OLD.brojzapisnika THEN

            -- Privremeno uklanjanje zavisnog reda
            DELETE FROM zapisnik_detalji_opt
            WHERE brojzapisnika = OLD.brojzapisnika;

        END IF;

        UPDATE zapisnik_osnovni_opt
        SET brojzapisnika = NEW.brojzapisnika,
            datumzapisnika = NEW.datumzapisnika,
            datumpregleda = NEW.datumpregleda,
            brojresenja = NEW.brojresenja,
            sifpo = NEW.sifpo
        WHERE brojzapisnika = OLD.brojzapisnika;

        INSERT INTO zapisnik_detalji_opt (
            brojzapisnika,
            primedbe,
            zakljucak,
            potvrdauskladjenosti,
            pogonskaspremnost
        )
        VALUES (
            NEW.brojzapisnika,
            NEW.primedbe,
            NEW.zakljucak,
            NEW.potvrdauskladjenosti,
            NEW.pogonskaspremnost
        )
        ON CONFLICT (brojzapisnika)
        DO UPDATE SET
            primedbe = EXCLUDED.primedbe,
            zakljucak = EXCLUDED.zakljucak,
            potvrdauskladjenosti =
                EXCLUDED.potvrdauskladjenosti,
            pogonskaspremnost =
                EXCLUDED.pogonskaspremnost;

        RETURN NEW;


    -- BRISANJE KROZ POGLED

    ELSIF TG_OP = 'DELETE' THEN

        DELETE FROM zapisnik_detalji_opt
        WHERE brojzapisnika = OLD.brojzapisnika;

        DELETE FROM zapisnik_osnovni_opt
        WHERE brojzapisnika = OLD.brojzapisnika;

        RETURN OLD;

    END IF;

    RETURN NULL;

END;
$$;


ALTER FUNCTION public.f_zapisnik_pregled_crud() OWNER TO postgres;

--
-- TOC entry 254 (class 1255 OID 33427)
-- Name: opt_cena_poslednja_trg(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_cena_poslednja_trg() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP <> 'INSERT' THEN
        PERFORM opt_osvezi_poslednju_cenu(
            OLD.nazivusluge
        );
    END IF;

    IF TG_OP <> 'DELETE' THEN
        PERFORM opt_osvezi_poslednju_cenu(
            NEW.nazivusluge
        );
    END IF;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.opt_cena_poslednja_trg() OWNER TO postgres;

--
-- TOC entry 257 (class 1255 OID 33417)
-- Name: opt_izracunaj_ukupno(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_izracunaj_ukupno(p_broj integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN

    UPDATE profaktura
    SET datumizdavanja = datumizdavanja
    WHERE brojprofakture = p_broj;

END;
$$;


ALTER FUNCTION public.opt_izracunaj_ukupno(p_broj integer) OWNER TO postgres;

--
-- TOC entry 270 (class 1255 OID 33426)
-- Name: opt_osvezi_poslednju_cenu(text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_osvezi_poslednju_cenu(p_naziv text) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN

    UPDATE usluga_opt
    SET jedinicamere = jedinicamere
    WHERE nazivusluge = p_naziv;

END;
$$;


ALTER FUNCTION public.opt_osvezi_poslednju_cenu(p_naziv text) OWNER TO postgres;

--
-- TOC entry 263 (class 1255 OID 33439)
-- Name: opt_postavi_poslednju_cenu(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_postavi_poslednju_cenu() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    IF TG_OP = 'INSERT' THEN
        IF NEW.poslednjacena IS NOT NULL THEN
            RAISE EXCEPTION
                'Direktan unos PoslednjaCena nije dozvoljen.';
        END IF;
    END IF;

    SELECT iznoscene
    INTO NEW.poslednjacena
    FROM cena_usluge_opt
    WHERE nazivusluge = NEW.nazivusluge
    ORDER BY vazioddatuma DESC
    LIMIT 1;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.opt_postavi_poslednju_cenu() OWNER TO postgres;

--
-- TOC entry 256 (class 1255 OID 33437)
-- Name: opt_postavi_ukupnu_cenu(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_postavi_ukupnu_cenu() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    IF TG_OP = 'INSERT' THEN
        IF NEW.ukupnacena IS DISTINCT FROM 0 THEN
            RAISE EXCEPTION
                'Direktan unos UkupnaCena nije dozvoljen.';
        END IF;
    END IF;

    SELECT COALESCE(
        ROUND(
            SUM(
                s.kolicina * c.iznoscene *
                (1 + p.procenatpdv / 100)
            ), 2
        ), 0
    )
    INTO NEW.ukupnacena
    FROM stavka_profakture_opt s
    JOIN cena_usluge_opt c
        ON s.nazivusluge = c.nazivusluge
        AND s.vazioddatuma = c.vazioddatuma
    JOIN stopa_pdv_opt p
        ON s.vaziodstope = p.vaziodstope
    WHERE s.brojprofakture = NEW.brojprofakture;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.opt_postavi_ukupnu_cenu() OWNER TO postgres;

--
-- TOC entry 252 (class 1255 OID 33420)
-- Name: opt_promena_cene(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_promena_cene() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT DISTINCT brojprofakture
        FROM stavka_profakture_opt
        WHERE nazivusluge = NEW.nazivusluge
          AND vazioddatuma = NEW.vazioddatuma
    LOOP
        PERFORM opt_izracunaj_ukupno(
            r.brojprofakture
        );
    END LOOP;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.opt_promena_cene() OWNER TO postgres;

--
-- TOC entry 253 (class 1255 OID 33422)
-- Name: opt_promena_pdv(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_promena_pdv() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT DISTINCT brojprofakture
        FROM stavka_profakture_opt
        WHERE vaziodstope = NEW.vaziodstope
    LOOP
        PERFORM opt_izracunaj_ukupno(
            r.brojprofakture
        );
    END LOOP;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.opt_promena_pdv() OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 33418)
-- Name: opt_stavka_promena(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_stavka_promena() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP <> 'INSERT' THEN
        PERFORM opt_izracunaj_ukupno(
            OLD.brojprofakture
        );
    END IF;

    IF TG_OP <> 'DELETE' THEN
        PERFORM opt_izracunaj_ukupno(
            NEW.brojprofakture
        );
    END IF;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.opt_stavka_promena() OWNER TO postgres;

--
-- TOC entry 262 (class 1255 OID 33424)
-- Name: opt_zabrani_rucnu_cenu(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_zabrani_rucnu_cenu() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    RAISE EXCEPTION
        'Direktna izmena UkupnaCena nije dozvoljena.';

END;
$$;


ALTER FUNCTION public.opt_zabrani_rucnu_cenu() OWNER TO postgres;

--
-- TOC entry 271 (class 1255 OID 33429)
-- Name: opt_zabrani_rucnu_poslednju_cenu(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.opt_zabrani_rucnu_poslednju_cenu() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    RAISE EXCEPTION
        'Direktna izmena PoslednjaCena nije dozvoljena.';

END;
$$;


ALTER FUNCTION public.opt_zabrani_rucnu_poslednju_cenu() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 230 (class 1259 OID 33270)
-- Name: cena_usluge_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cena_usluge_opt (
    nazivusluge text NOT NULL,
    vazioddatuma date NOT NULL,
    vazidodatuma date,
    iznoscene numeric(12,2) NOT NULL
);


ALTER TABLE public.cena_usluge_opt OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 33148)
-- Name: clan_komisije; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clan_komisije (
    sifclana integer NOT NULL,
    imeprezime character varying(100) NOT NULL
);


ALTER TABLE public.clan_komisije OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 33226)
-- Name: distributivno_podrucje; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.distributivno_podrucje (
    nazivdp character varying(100) NOT NULL
);


ALTER TABLE public.distributivno_podrucje OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 33174)
-- Name: komitent; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.komitent (
    sifrakomitenta integer NOT NULL,
    nazivkomitenta character varying(100) NOT NULL
);


ALTER TABLE public.komitent OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 33368)
-- Name: oprema; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.oprema (
    brojzapisnika integer NOT NULL,
    vrstaopreme character varying(100) NOT NULL,
    proizvodjac character varying(100),
    model character varying(100),
    tehnickipodaci jsonb,
    serijskibroj character varying(100),
    CONSTRAINT oprema_tehnickipodaci_check CHECK ((jsonb_typeof(tehnickipodaci) = 'object'::text))
);


ALTER TABLE public.oprema OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 33212)
-- Name: profaktura; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profaktura (
    brojprofakture integer NOT NULL,
    datumizdavanja date,
    sifrakomitenta integer NOT NULL,
    nazivkomitenta character varying(100),
    ukupnacena numeric(14,2) DEFAULT 0 NOT NULL
);


ALTER TABLE public.profaktura OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 33321)
-- Name: profaktura_part; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profaktura_part (
    brojprofakture integer NOT NULL,
    datumizdavanja date NOT NULL,
    sifrakomitenta integer
)
PARTITION BY RANGE (datumizdavanja);


ALTER TABLE public.profaktura_part OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 33328)
-- Name: profaktura_2025; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profaktura_2025 (
    brojprofakture integer CONSTRAINT profaktura_part_brojprofakture_not_null NOT NULL,
    datumizdavanja date CONSTRAINT profaktura_part_datumizdavanja_not_null NOT NULL,
    sifrakomitenta integer
);


ALTER TABLE public.profaktura_2025 OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 33335)
-- Name: profaktura_2026; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profaktura_2026 (
    brojprofakture integer CONSTRAINT profaktura_part_brojprofakture_not_null NOT NULL,
    datumizdavanja date CONSTRAINT profaktura_part_datumizdavanja_not_null NOT NULL,
    sifrakomitenta integer
);


ALTER TABLE public.profaktura_2026 OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 33342)
-- Name: profaktura_2027; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profaktura_2027 (
    brojprofakture integer CONSTRAINT profaktura_part_brojprofakture_not_null NOT NULL,
    datumizdavanja date CONSTRAINT profaktura_part_datumizdavanja_not_null NOT NULL,
    sifrakomitenta integer
);


ALTER TABLE public.profaktura_2027 OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 33162)
-- Name: proizvodni_objekat; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.proizvodni_objekat (
    sifpo integer NOT NULL,
    sifvlasnika integer NOT NULL
);


ALTER TABLE public.proizvodni_objekat OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 33244)
-- Name: resenje_o_imenovanju_komisije; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resenje_o_imenovanju_komisije (
    brojresenja integer NOT NULL,
    nazivsektora character varying(100) NOT NULL,
    nazivdp character varying(100) NOT NULL
);


ALTER TABLE public.resenje_o_imenovanju_komisije OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 33195)
-- Name: sastav_komisije; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sastav_komisije (
    brojzapisnika integer NOT NULL,
    sifclana integer NOT NULL,
    funkcija character varying(50),
    imeprezime character varying(100)
);


ALTER TABLE public.sastav_komisije OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 33232)
-- Name: sektor; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sektor (
    nazivsektora character varying(100) NOT NULL,
    nazivdp character varying(100) NOT NULL
);


ALTER TABLE public.sektor OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 33292)
-- Name: stavka_profakture_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stavka_profakture_opt (
    brojprofakture integer NOT NULL,
    rbr integer NOT NULL,
    kolicina numeric(12,2) NOT NULL,
    nazivusluge text NOT NULL,
    vazioddatuma date NOT NULL,
    vaziodstope date NOT NULL,
    CONSTRAINT stavka_profakture_opt_kolicina_check CHECK ((kolicina >= (0)::numeric))
);


ALTER TABLE public.stavka_profakture_opt OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 33285)
-- Name: stopa_pdv_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stopa_pdv_opt (
    vaziodstope date NOT NULL,
    vazidostope date,
    procenatpdv numeric(5,2) NOT NULL
);


ALTER TABLE public.stopa_pdv_opt OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 33262)
-- Name: usluga_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usluga_opt (
    nazivusluge text NOT NULL,
    jedinicamere text,
    poslednjacena numeric(12,2)
);


ALTER TABLE public.usluga_opt OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 33155)
-- Name: vlasnik; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vlasnik (
    sifvlasnika integer NOT NULL,
    imeprezime character varying(100) NOT NULL
);


ALTER TABLE public.vlasnik OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 33355)
-- Name: zapisnik_detalji_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.zapisnik_detalji_opt (
    brojzapisnika integer NOT NULL,
    primedbe text,
    zakljucak text,
    potvrdauskladjenosti boolean,
    pogonskaspremnost boolean
);


ALTER TABLE public.zapisnik_detalji_opt OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 33181)
-- Name: zapisnik_komisije; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.zapisnik_komisije (
    brojzapisnika integer NOT NULL,
    datumzapisnika date,
    sifpo integer NOT NULL,
    imeprezimevlasnika character varying(100),
    datumpregleda date,
    primedbe text,
    zakljucak text,
    tekst_pretrage tsvector GENERATED ALWAYS AS (to_tsvector('simple'::regconfig, ((COALESCE(primedbe, ''::text) || ' '::text) || COALESCE(zakljucak, ''::text)))) STORED
);


ALTER TABLE public.zapisnik_komisije OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 33349)
-- Name: zapisnik_osnovni_opt; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.zapisnik_osnovni_opt (
    brojzapisnika integer NOT NULL,
    datumzapisnika date,
    datumpregleda date,
    brojresenja integer,
    sifpo integer
);


ALTER TABLE public.zapisnik_osnovni_opt OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 33390)
-- Name: zapisnik_pregled_opt; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.zapisnik_pregled_opt AS
 SELECT o.brojzapisnika,
    o.datumzapisnika,
    o.datumpregleda,
    o.brojresenja,
    o.sifpo,
    d.primedbe,
    d.zakljucak,
    d.potvrdauskladjenosti,
    d.pogonskaspremnost
   FROM (public.zapisnik_osnovni_opt o
     LEFT JOIN public.zapisnik_detalji_opt d ON ((d.brojzapisnika = o.brojzapisnika)));


ALTER VIEW public.zapisnik_pregled_opt OWNER TO postgres;

--
-- TOC entry 4960 (class 0 OID 0)
-- Name: profaktura_2025; Type: TABLE ATTACH; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_part ATTACH PARTITION public.profaktura_2025 FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');


--
-- TOC entry 4961 (class 0 OID 0)
-- Name: profaktura_2026; Type: TABLE ATTACH; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_part ATTACH PARTITION public.profaktura_2026 FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');


--
-- TOC entry 4962 (class 0 OID 0)
-- Name: profaktura_2027; Type: TABLE ATTACH; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_part ATTACH PARTITION public.profaktura_2027 FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');


--
-- TOC entry 5211 (class 0 OID 33270)
-- Dependencies: 230
-- Data for Name: cena_usluge_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cena_usluge_opt (nazivusluge, vazioddatuma, vazidodatuma, iznoscene) FROM stdin;
Dodatna usluga	2026-01-01	\N	500.00
Prilagodjenje mernog mesta	2026-01-01	\N	1000.00
\.


--
-- TOC entry 5200 (class 0 OID 33148)
-- Dependencies: 219
-- Data for Name: clan_komisije; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clan_komisije (sifclana, imeprezime) FROM stdin;
2	Jovana Jovic
3	Mira Miric
1	Petar Petrovic Novi
\.


--
-- TOC entry 5207 (class 0 OID 33226)
-- Dependencies: 226
-- Data for Name: distributivno_podrucje; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.distributivno_podrucje (nazivdp) FROM stdin;
Banovo brdo
Beograd
\.


--
-- TOC entry 5203 (class 0 OID 33174)
-- Dependencies: 222
-- Data for Name: komitent; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.komitent (sifrakomitenta, nazivkomitenta) FROM stdin;
30187328	Drugi komitent
30187327	Novi naziv komitenta
\.


--
-- TOC entry 5219 (class 0 OID 33368)
-- Dependencies: 239
-- Data for Name: oprema; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.oprema (brojzapisnika, vrstaopreme, proizvodjac, model, tehnickipodaci, serijskibroj) FROM stdin;
1	Solarni panel	LONGi	LR5	{"snaga_W": 450, "efikasnost": 21.5, "tip_celija": "monokristalni"}	SP001
2	Brojilo	Iskra	MT174	{"broj_faza": 3, "klasa_tacnosti": 1, "dvosmerno_merenje": true}	BR001
3	Inverter	Fronius	Primo	{"snaga_kW": 3, "broj_faza": 1, "mppt_ulazi": 2}	INV002
1	Inverter	Huawei	SUN2000	{"snaga_kW": 10, "broj_faza": 3, "efikasnost": 98, "mppt_ulazi": 2}	INV001
\.


--
-- TOC entry 5206 (class 0 OID 33212)
-- Dependencies: 225
-- Data for Name: profaktura; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.profaktura (brojprofakture, datumizdavanja, sifrakomitenta, nazivkomitenta, ukupnacena) FROM stdin;
502	2026-10-11	30187327	Novi naziv komitenta	0.00
9001	2026-11-01	30187327	Novi naziv komitenta	2950.00
501	2026-10-10	30187327	Novi naziv komitenta	0.00
9002	2026-11-02	30187328	Drugi komitent	0.00
\.


--
-- TOC entry 5214 (class 0 OID 33328)
-- Dependencies: 234
-- Data for Name: profaktura_2025; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.profaktura_2025 (brojprofakture, datumizdavanja, sifrakomitenta) FROM stdin;
501	2025-10-10	30187327
\.


--
-- TOC entry 5215 (class 0 OID 33335)
-- Dependencies: 235
-- Data for Name: profaktura_2026; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.profaktura_2026 (brojprofakture, datumizdavanja, sifrakomitenta) FROM stdin;
502	2026-10-11	30187327
\.


--
-- TOC entry 5216 (class 0 OID 33342)
-- Dependencies: 236
-- Data for Name: profaktura_2027; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.profaktura_2027 (brojprofakture, datumizdavanja, sifrakomitenta) FROM stdin;
503	2027-03-01	30187328
\.


--
-- TOC entry 5202 (class 0 OID 33162)
-- Dependencies: 221
-- Data for Name: proizvodni_objekat; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.proizvodni_objekat (sifpo, sifvlasnika) FROM stdin;
101	10
102	11
100	11
\.


--
-- TOC entry 5209 (class 0 OID 33244)
-- Dependencies: 228
-- Data for Name: resenje_o_imenovanju_komisije; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.resenje_o_imenovanju_komisije (brojresenja, nazivsektora, nazivdp) FROM stdin;
402	Tehnicka sluzba	Beograd
401	Planiranje i investicije	Beograd
\.


--
-- TOC entry 5205 (class 0 OID 33195)
-- Dependencies: 224
-- Data for Name: sastav_komisije; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sastav_komisije (brojzapisnika, sifclana, funkcija, imeprezime) FROM stdin;
101	2	Clan	Jovana Jovic
101	1	Predsednik	Petar Petrovic Novi
102	1	Clan	Petar Petrovic Novi
\.


--
-- TOC entry 5208 (class 0 OID 33232)
-- Dependencies: 227
-- Data for Name: sektor; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sektor (nazivsektora, nazivdp) FROM stdin;
Tehnicka sluzba	Beograd
Planiranje i investicije	Beograd
\.


--
-- TOC entry 5213 (class 0 OID 33292)
-- Dependencies: 232
-- Data for Name: stavka_profakture_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stavka_profakture_opt (brojprofakture, rbr, kolicina, nazivusluge, vazioddatuma, vaziodstope) FROM stdin;
9001	2	1.00	Dodatna usluga	2026-01-01	2026-07-01
9001	1	2.00	Prilagodjenje mernog mesta	2026-01-01	2026-01-01
\.


--
-- TOC entry 5212 (class 0 OID 33285)
-- Dependencies: 231
-- Data for Name: stopa_pdv_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stopa_pdv_opt (vaziodstope, vazidostope, procenatpdv) FROM stdin;
2026-07-01	\N	10.00
2026-01-01	\N	20.00
\.


--
-- TOC entry 5210 (class 0 OID 33262)
-- Dependencies: 229
-- Data for Name: usluga_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usluga_opt (nazivusluge, jedinicamere, poslednjacena) FROM stdin;
Prilagodjenje mernog mesta	kom	1000.00
Dodatna usluga	kom	500.00
\.


--
-- TOC entry 5201 (class 0 OID 33155)
-- Dependencies: 220
-- Data for Name: vlasnik; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vlasnik (sifvlasnika, imeprezime) FROM stdin;
11	Ana Anic
10	Marko Markovic Novi
\.


--
-- TOC entry 5218 (class 0 OID 33355)
-- Dependencies: 238
-- Data for Name: zapisnik_detalji_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.zapisnik_detalji_opt (brojzapisnika, primedbe, zakljucak, potvrdauskladjenosti, pogonskaspremnost) FROM stdin;
101	Nema primedbi.	Elektrana je pogonski spremna.	t	t
102	Potrebna dodatna kontrola.	Elektrana nije pogonski spremna.	f	f
\.


--
-- TOC entry 5204 (class 0 OID 33181)
-- Dependencies: 223
-- Data for Name: zapisnik_komisije; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.zapisnik_komisije (brojzapisnika, datumzapisnika, sifpo, imeprezimevlasnika, datumpregleda, primedbe, zakljucak) FROM stdin;
103	2026-10-09	102	Ana Anic	\N	\N	\N
3	2026-10-08	102	Ana Anic	2026-10-07	Nedostaje tehnička dokumentacija.	Potrebno je dopuniti dokumentaciju.
102	2026-10-08	101	Marko Markovic Novi	\N	\N	\N
2	2026-10-05	101	Marko Markovic Novi	2026-10-04	Utvrđena neispravnost brojila.	Potrebna je zamena brojila.
101	2026-10-07	100	Ana Anic	\N	\N	\N
1	2026-10-02	100	Ana Anic	2026-10-01	Nema primedbi na izvedene radove.	Solarna elektrana je pogonski spremna.
\.


--
-- TOC entry 5217 (class 0 OID 33349)
-- Dependencies: 237
-- Data for Name: zapisnik_osnovni_opt; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.zapisnik_osnovni_opt (brojzapisnika, datumzapisnika, datumpregleda, brojresenja, sifpo) FROM stdin;
101	2026-10-07	2026-10-06	401	100
102	2026-10-08	2026-10-07	402	101
\.


--
-- TOC entry 4993 (class 2606 OID 33279)
-- Name: cena_usluge_opt cena_usluge_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cena_usluge_opt
    ADD CONSTRAINT cena_usluge_opt_pkey PRIMARY KEY (nazivusluge, vazioddatuma);


--
-- TOC entry 4968 (class 2606 OID 33154)
-- Name: clan_komisije clan_komisije_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clan_komisije
    ADD CONSTRAINT clan_komisije_pkey PRIMARY KEY (sifclana);


--
-- TOC entry 4985 (class 2606 OID 33231)
-- Name: distributivno_podrucje distributivno_podrucje_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.distributivno_podrucje
    ADD CONSTRAINT distributivno_podrucje_pkey PRIMARY KEY (nazivdp);


--
-- TOC entry 4974 (class 2606 OID 33180)
-- Name: komitent komitent_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.komitent
    ADD CONSTRAINT komitent_pkey PRIMARY KEY (sifrakomitenta);


--
-- TOC entry 5012 (class 2606 OID 33377)
-- Name: oprema oprema_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.oprema
    ADD CONSTRAINT oprema_pkey PRIMARY KEY (brojzapisnika, vrstaopreme);


--
-- TOC entry 4999 (class 2606 OID 33327)
-- Name: profaktura_part profaktura_part_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_part
    ADD CONSTRAINT profaktura_part_pkey PRIMARY KEY (brojprofakture, datumizdavanja);


--
-- TOC entry 5001 (class 2606 OID 33332)
-- Name: profaktura_2025 profaktura_2025_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_2025
    ADD CONSTRAINT profaktura_2025_pkey PRIMARY KEY (brojprofakture, datumizdavanja);


--
-- TOC entry 5003 (class 2606 OID 33339)
-- Name: profaktura_2026 profaktura_2026_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_2026
    ADD CONSTRAINT profaktura_2026_pkey PRIMARY KEY (brojprofakture, datumizdavanja);


--
-- TOC entry 5005 (class 2606 OID 33346)
-- Name: profaktura_2027 profaktura_2027_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura_2027
    ADD CONSTRAINT profaktura_2027_pkey PRIMARY KEY (brojprofakture, datumizdavanja);


--
-- TOC entry 4983 (class 2606 OID 33220)
-- Name: profaktura profaktura_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura
    ADD CONSTRAINT profaktura_pkey PRIMARY KEY (brojprofakture);


--
-- TOC entry 4972 (class 2606 OID 33168)
-- Name: proizvodni_objekat proizvodni_objekat_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proizvodni_objekat
    ADD CONSTRAINT proizvodni_objekat_pkey PRIMARY KEY (sifpo);


--
-- TOC entry 4989 (class 2606 OID 33251)
-- Name: resenje_o_imenovanju_komisije resenje_o_imenovanju_komisije_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resenje_o_imenovanju_komisije
    ADD CONSTRAINT resenje_o_imenovanju_komisije_pkey PRIMARY KEY (brojresenja);


--
-- TOC entry 4979 (class 2606 OID 33201)
-- Name: sastav_komisije sastav_komisije_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sastav_komisije
    ADD CONSTRAINT sastav_komisije_pkey PRIMARY KEY (brojzapisnika, sifclana);


--
-- TOC entry 4987 (class 2606 OID 33238)
-- Name: sektor sektor_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sektor
    ADD CONSTRAINT sektor_pkey PRIMARY KEY (nazivsektora);


--
-- TOC entry 4997 (class 2606 OID 33305)
-- Name: stavka_profakture_opt stavka_profakture_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stavka_profakture_opt
    ADD CONSTRAINT stavka_profakture_opt_pkey PRIMARY KEY (brojprofakture, rbr);


--
-- TOC entry 4995 (class 2606 OID 33291)
-- Name: stopa_pdv_opt stopa_pdv_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stopa_pdv_opt
    ADD CONSTRAINT stopa_pdv_opt_pkey PRIMARY KEY (vaziodstope);


--
-- TOC entry 4991 (class 2606 OID 33269)
-- Name: usluga_opt usluga_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usluga_opt
    ADD CONSTRAINT usluga_opt_pkey PRIMARY KEY (nazivusluge);


--
-- TOC entry 4970 (class 2606 OID 33161)
-- Name: vlasnik vlasnik_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vlasnik
    ADD CONSTRAINT vlasnik_pkey PRIMARY KEY (sifvlasnika);


--
-- TOC entry 5009 (class 2606 OID 33362)
-- Name: zapisnik_detalji_opt zapisnik_detalji_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zapisnik_detalji_opt
    ADD CONSTRAINT zapisnik_detalji_opt_pkey PRIMARY KEY (brojzapisnika);


--
-- TOC entry 4977 (class 2606 OID 33189)
-- Name: zapisnik_komisije zapisnik_komisije_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zapisnik_komisije
    ADD CONSTRAINT zapisnik_komisije_pkey PRIMARY KEY (brojzapisnika);


--
-- TOC entry 5007 (class 2606 OID 33354)
-- Name: zapisnik_osnovni_opt zapisnik_osnovni_opt_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zapisnik_osnovni_opt
    ADD CONSTRAINT zapisnik_osnovni_opt_pkey PRIMARY KEY (brojzapisnika);


--
-- TOC entry 5010 (class 1259 OID 33435)
-- Name: idx_oprema_json; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_oprema_json ON public.oprema USING gin (tehnickipodaci);


--
-- TOC entry 4980 (class 1259 OID 33433)
-- Name: idx_profaktura_datum; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_profaktura_datum ON public.profaktura USING btree (datumizdavanja);


--
-- TOC entry 4981 (class 1259 OID 33434)
-- Name: idx_profaktura_komitent_hash; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_profaktura_komitent_hash ON public.profaktura USING hash (sifrakomitenta);


--
-- TOC entry 4975 (class 1259 OID 33436)
-- Name: idx_zapisnik_tekst; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_zapisnik_tekst ON public.zapisnik_komisije USING gin (tekst_pretrage);


--
-- TOC entry 5013 (class 0 OID 0)
-- Name: profaktura_2025_pkey; Type: INDEX ATTACH; Schema: public; Owner: postgres
--

ALTER INDEX public.profaktura_part_pkey ATTACH PARTITION public.profaktura_2025_pkey;


--
-- TOC entry 5014 (class 0 OID 0)
-- Name: profaktura_2026_pkey; Type: INDEX ATTACH; Schema: public; Owner: postgres
--

ALTER INDEX public.profaktura_part_pkey ATTACH PARTITION public.profaktura_2026_pkey;


--
-- TOC entry 5015 (class 0 OID 0)
-- Name: profaktura_2027_pkey; Type: INDEX ATTACH; Schema: public; Owner: postgres
--

ALTER INDEX public.profaktura_part_pkey ATTACH PARTITION public.profaktura_2027_pkey;


--
-- TOC entry 5047 (class 2620 OID 33421)
-- Name: cena_usluge_opt opt_cena_azuriranje; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_cena_azuriranje AFTER UPDATE OF iznoscene ON public.cena_usluge_opt FOR EACH ROW EXECUTE FUNCTION public.opt_promena_cene();


--
-- TOC entry 5048 (class 2620 OID 33428)
-- Name: cena_usluge_opt opt_cena_poslednja; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_cena_poslednja AFTER INSERT OR DELETE OR UPDATE ON public.cena_usluge_opt FOR EACH ROW EXECUTE FUNCTION public.opt_cena_poslednja_trg();


--
-- TOC entry 5049 (class 2620 OID 33423)
-- Name: stopa_pdv_opt opt_pdv_azuriranje; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_pdv_azuriranje AFTER UPDATE OF procenatpdv ON public.stopa_pdv_opt FOR EACH ROW EXECUTE FUNCTION public.opt_promena_pdv();


--
-- TOC entry 5045 (class 2620 OID 33440)
-- Name: usluga_opt opt_postavljanje_poslednje_cene; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_postavljanje_poslednje_cene BEFORE INSERT OR UPDATE OF jedinicamere ON public.usluga_opt FOR EACH ROW EXECUTE FUNCTION public.opt_postavi_poslednju_cenu();


--
-- TOC entry 5038 (class 2620 OID 33438)
-- Name: profaktura opt_postavljanje_ukupne_cene; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_postavljanje_ukupne_cene BEFORE INSERT OR UPDATE OF datumizdavanja ON public.profaktura FOR EACH ROW EXECUTE FUNCTION public.opt_postavi_ukupnu_cenu();


--
-- TOC entry 5050 (class 2620 OID 33419)
-- Name: stavka_profakture_opt opt_stavka_odrzavanje; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_stavka_odrzavanje AFTER INSERT OR DELETE OR UPDATE ON public.stavka_profakture_opt FOR EACH ROW EXECUTE FUNCTION public.opt_stavka_promena();


--
-- TOC entry 5046 (class 2620 OID 33430)
-- Name: usluga_opt opt_zastita_poslednje_cene; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_zastita_poslednje_cene BEFORE UPDATE OF poslednjacena ON public.usluga_opt FOR EACH ROW EXECUTE FUNCTION public.opt_zabrani_rucnu_poslednju_cenu();


--
-- TOC entry 5039 (class 2620 OID 33425)
-- Name: profaktura opt_zastita_ukupne_cene; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER opt_zastita_ukupne_cene BEFORE UPDATE OF ukupnacena ON public.profaktura FOR EACH ROW EXECUTE FUNCTION public.opt_zabrani_rucnu_cenu();


--
-- TOC entry 5030 (class 2620 OID 33399)
-- Name: clan_komisije tau_clan_komisije; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tau_clan_komisije AFTER UPDATE OF imeprezime ON public.clan_komisije FOR EACH ROW EXECUTE FUNCTION public.f_clan_kaskada();


--
-- TOC entry 5033 (class 2620 OID 33404)
-- Name: komitent tau_komitent; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tau_komitent AFTER UPDATE OF nazivkomitenta ON public.komitent FOR EACH ROW EXECUTE FUNCTION public.f_komitent_kaskada();


--
-- TOC entry 5032 (class 2620 OID 33409)
-- Name: proizvodni_objekat tau_proizvodni_objekat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tau_proizvodni_objekat AFTER UPDATE OF sifvlasnika ON public.proizvodni_objekat FOR EACH ROW EXECUTE FUNCTION public.f_po_kaskada();


--
-- TOC entry 5042 (class 2620 OID 33416)
-- Name: sektor tau_sektor_dp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tau_sektor_dp AFTER UPDATE OF nazivdp ON public.sektor FOR EACH ROW EXECUTE FUNCTION public.f_sektor_dp_kaskada();


--
-- TOC entry 5031 (class 2620 OID 33411)
-- Name: vlasnik tau_vlasnik; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tau_vlasnik AFTER UPDATE OF imeprezime ON public.vlasnik FOR EACH ROW EXECUTE FUNCTION public.f_vlasnik_kaskada();


--
-- TOC entry 5040 (class 2620 OID 33401)
-- Name: profaktura tbi_profaktura; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbi_profaktura BEFORE INSERT OR UPDATE OF sifrakomitenta ON public.profaktura FOR EACH ROW EXECUTE FUNCTION public.f_profaktura_popuni();


--
-- TOC entry 5043 (class 2620 OID 33413)
-- Name: resenje_o_imenovanju_komisije tbi_resenje_dp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbi_resenje_dp BEFORE INSERT OR UPDATE OF nazivsektora ON public.resenje_o_imenovanju_komisije FOR EACH ROW EXECUTE FUNCTION public.f_resenje_dp_popuni();


--
-- TOC entry 5036 (class 2620 OID 33395)
-- Name: sastav_komisije tbi_sastav_komisije; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbi_sastav_komisije BEFORE INSERT OR UPDATE OF sifclana ON public.sastav_komisije FOR EACH ROW EXECUTE FUNCTION public.f_sastav_popuni();


--
-- TOC entry 5034 (class 2620 OID 33406)
-- Name: zapisnik_komisije tbi_zapisnik_komisije; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbi_zapisnik_komisije BEFORE INSERT OR UPDATE OF sifpo ON public.zapisnik_komisije FOR EACH ROW EXECUTE FUNCTION public.f_zapisnik_popuni();


--
-- TOC entry 5041 (class 2620 OID 33402)
-- Name: profaktura tbu_profaktura_naziv; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbu_profaktura_naziv BEFORE UPDATE OF nazivkomitenta ON public.profaktura FOR EACH ROW EXECUTE FUNCTION public.f_zabrana_izmene();


--
-- TOC entry 5044 (class 2620 OID 33414)
-- Name: resenje_o_imenovanju_komisije tbu_resenje_dp; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbu_resenje_dp BEFORE UPDATE OF nazivdp ON public.resenje_o_imenovanju_komisije FOR EACH ROW EXECUTE FUNCTION public.f_zabrana_izmene();


--
-- TOC entry 5037 (class 2620 OID 33397)
-- Name: sastav_komisije tbu_sastav_imeprezime; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbu_sastav_imeprezime BEFORE UPDATE OF imeprezime ON public.sastav_komisije FOR EACH ROW EXECUTE FUNCTION public.f_zabrana_izmene();


--
-- TOC entry 5035 (class 2620 OID 33407)
-- Name: zapisnik_komisije tbu_zapisnik_vlasnik; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tbu_zapisnik_vlasnik BEFORE UPDATE OF imeprezimevlasnika ON public.zapisnik_komisije FOR EACH ROW EXECUTE FUNCTION public.f_zabrana_izmene();


--
-- TOC entry 5051 (class 2620 OID 33432)
-- Name: zapisnik_pregled_opt trg_zapisnik_pregled_crud; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_zapisnik_pregled_crud INSTEAD OF INSERT OR DELETE OR UPDATE ON public.zapisnik_pregled_opt FOR EACH ROW EXECUTE FUNCTION public.f_zapisnik_pregled_crud();


--
-- TOC entry 5024 (class 2606 OID 33280)
-- Name: cena_usluge_opt cena_usluge_opt_nazivusluge_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cena_usluge_opt
    ADD CONSTRAINT cena_usluge_opt_nazivusluge_fkey FOREIGN KEY (nazivusluge) REFERENCES public.usluga_opt(nazivusluge);


--
-- TOC entry 5029 (class 2606 OID 33378)
-- Name: oprema oprema_brojzapisnika_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.oprema
    ADD CONSTRAINT oprema_brojzapisnika_fkey FOREIGN KEY (brojzapisnika) REFERENCES public.zapisnik_komisije(brojzapisnika);


--
-- TOC entry 5020 (class 2606 OID 33221)
-- Name: profaktura profaktura_sifrakomitenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profaktura
    ADD CONSTRAINT profaktura_sifrakomitenta_fkey FOREIGN KEY (sifrakomitenta) REFERENCES public.komitent(sifrakomitenta);


--
-- TOC entry 5016 (class 2606 OID 33169)
-- Name: proizvodni_objekat proizvodni_objekat_sifvlasnika_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proizvodni_objekat
    ADD CONSTRAINT proizvodni_objekat_sifvlasnika_fkey FOREIGN KEY (sifvlasnika) REFERENCES public.vlasnik(sifvlasnika);


--
-- TOC entry 5022 (class 2606 OID 33257)
-- Name: resenje_o_imenovanju_komisije resenje_o_imenovanju_komisije_nazivdp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resenje_o_imenovanju_komisije
    ADD CONSTRAINT resenje_o_imenovanju_komisije_nazivdp_fkey FOREIGN KEY (nazivdp) REFERENCES public.distributivno_podrucje(nazivdp);


--
-- TOC entry 5023 (class 2606 OID 33252)
-- Name: resenje_o_imenovanju_komisije resenje_o_imenovanju_komisije_nazivsektora_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resenje_o_imenovanju_komisije
    ADD CONSTRAINT resenje_o_imenovanju_komisije_nazivsektora_fkey FOREIGN KEY (nazivsektora) REFERENCES public.sektor(nazivsektora);


--
-- TOC entry 5018 (class 2606 OID 33202)
-- Name: sastav_komisije sastav_komisije_brojzapisnika_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sastav_komisije
    ADD CONSTRAINT sastav_komisije_brojzapisnika_fkey FOREIGN KEY (brojzapisnika) REFERENCES public.zapisnik_komisije(brojzapisnika);


--
-- TOC entry 5019 (class 2606 OID 33207)
-- Name: sastav_komisije sastav_komisije_sifclana_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sastav_komisije
    ADD CONSTRAINT sastav_komisije_sifclana_fkey FOREIGN KEY (sifclana) REFERENCES public.clan_komisije(sifclana);


--
-- TOC entry 5021 (class 2606 OID 33239)
-- Name: sektor sektor_nazivdp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sektor
    ADD CONSTRAINT sektor_nazivdp_fkey FOREIGN KEY (nazivdp) REFERENCES public.distributivno_podrucje(nazivdp);


--
-- TOC entry 5025 (class 2606 OID 33306)
-- Name: stavka_profakture_opt stavka_profakture_opt_brojprofakture_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stavka_profakture_opt
    ADD CONSTRAINT stavka_profakture_opt_brojprofakture_fkey FOREIGN KEY (brojprofakture) REFERENCES public.profaktura(brojprofakture);


--
-- TOC entry 5026 (class 2606 OID 33316)
-- Name: stavka_profakture_opt stavka_profakture_opt_nazivusluge_vazioddatuma_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stavka_profakture_opt
    ADD CONSTRAINT stavka_profakture_opt_nazivusluge_vazioddatuma_fkey FOREIGN KEY (nazivusluge, vazioddatuma) REFERENCES public.cena_usluge_opt(nazivusluge, vazioddatuma);


--
-- TOC entry 5027 (class 2606 OID 33311)
-- Name: stavka_profakture_opt stavka_profakture_opt_vaziodstope_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stavka_profakture_opt
    ADD CONSTRAINT stavka_profakture_opt_vaziodstope_fkey FOREIGN KEY (vaziodstope) REFERENCES public.stopa_pdv_opt(vaziodstope);


--
-- TOC entry 5028 (class 2606 OID 33363)
-- Name: zapisnik_detalji_opt zapisnik_detalji_opt_brojzapisnika_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zapisnik_detalji_opt
    ADD CONSTRAINT zapisnik_detalji_opt_brojzapisnika_fkey FOREIGN KEY (brojzapisnika) REFERENCES public.zapisnik_osnovni_opt(brojzapisnika);


--
-- TOC entry 5017 (class 2606 OID 33190)
-- Name: zapisnik_komisije zapisnik_komisije_sifpo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.zapisnik_komisije
    ADD CONSTRAINT zapisnik_komisije_sifpo_fkey FOREIGN KEY (sifpo) REFERENCES public.proizvodni_objekat(sifpo);


-- Completed on 2026-12-07 20:02:50

--
-- PostgreSQL database dump complete
--

\unrestrict GKdzW7dMfaYHHJlXjNuYdoxFlcinLxYswvcqA6hhzWR2w4Div0ecln1sfspyTtI

