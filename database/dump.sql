--
-- PostgreSQL database dump
--

SET statement_timeout = 0;
SET lock_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET client_min_messages = warning;

--
-- Name: test; Type: SCHEMA; Schema: -; Owner: u2mical
--

CREATE SCHEMA test;


ALTER SCHEMA test OWNER TO u2mical;

--
-- Name: plpgsql; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS plpgsql WITH SCHEMA pg_catalog;


--
-- Name: EXTENSION plpgsql; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION plpgsql IS 'PL/pgSQL procedural language';


SET search_path = public, pg_catalog;

--
-- Name: dom_day; Type: DOMAIN; Schema: public; Owner: u2mical
--

CREATE DOMAIN dom_day AS date
	CONSTRAINT check_dow CHECK ((((VALUE < '2011-04-01'::date) AND (btrim(to_char((VALUE)::timestamp with time zone, 'day'::text)) = 'friday'::text)) OR ((VALUE >= '2011-04-01'::date) AND (btrim(to_char((VALUE)::timestamp with time zone, 'day'::text)) = 'saturday'::text))));


ALTER DOMAIN public.dom_day OWNER TO u2mical;

--
-- Name: DOMAIN dom_day; Type: COMMENT; Schema: public; Owner: u2mical
--

COMMENT ON DOMAIN dom_day IS 'Day rules';


--
-- Name: sum_prod; Type: TYPE; Schema: public; Owner: u2mical
--

CREATE TYPE sum_prod AS (
	sum integer,
	product integer
);


ALTER TYPE public.sum_prod OWNER TO u2mical;

--
-- Name: czas_miedzydwoma_przystankami_na_lini(integer, integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION czas_miedzydwoma_przystankami_na_lini(integer, integer, integer) RETURNS time without time zone
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        linia ALIAS FOR  $1;
        przystanek1 ALIAS FOR $2;
        przystanek2 ALIAS FOR  $3;
        obecny_przystanek INTEGER;
        czas FLOAT;
        rec RECORD;
        time_r TIME;
    BEGIN
        IF przystanek1 = przystanek2 THEN
            time_r := "00:00";
            RETURN time_r;
        END IF;
        
        obecny_przystanek := przystanek1;
        
        WHILE obecny_przystanek <> przystanek2 LOOP
            SELECT  * INTO rec FROM przystanki_na_trasie WHERE przystanki_id = obecny_przystanek AND linie_id = linia;
            
            czas = czas + (SELECT czas FROM czas_miedzy_przystankami WHERE przystanek_1_id = rec.przystanki_id AND przystanek_2_id = rec.nastepny);
            obecny_przystanek = rec.nastepny;
        END LOOP;
        
        RETURN time_r;       
    END;
$_$;


ALTER FUNCTION public.czas_miedzydwoma_przystankami_na_lini(integer, integer, integer) OWNER TO u2mical;

--
-- Name: czas_petla_przystanek(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION czas_petla_przystanek(integer, integer) RETURNS time without time zone
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        linia_id ALIAS FOR  $1;
        przystanek1 ALIAS FOR $2;
        obecny_przystanek INTEGER;
        czas_float FLOAT ;
        rec RECORD;
        time_r TIME;
        
    BEGIN
        czas_float = 0;
        time_r = to_timestamp('0:0', 'HH24:MI');
        obecny_przystanek = (SELECT petla_poczatkowa FROM linie WHERE id = linia_id);
    
        IF przystanek1 = obecny_przystanek THEN
            RETURN to_timestamp('0:0', 'HH24:MI');
        END IF;
        
        
        WHILE obecny_przystanek <> przystanek1 LOOP
            SELECT  * INTO rec FROM przystanki_na_trasie WHERE przystanki_id = obecny_przystanek AND linie_id = linia_id;
            
            czas_float = czas_float + (SELECT czas FROM czasy_miedzy_przystankami WHERE przystanek_id_1 = rec.przystanki_id AND przystanek_id_2 = rec.nastepny);
            obecny_przystanek = rec.nastepny;
        END LOOP;
        
        RETURN to_timestamp(to_char(czas_float, '99999'), 'MI');       
    END;
$_$;


ALTER FUNCTION public.czas_petla_przystanek(integer, integer) OWNER TO u2mical;

--
-- Name: czas_przystanki(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION czas_przystanki(integer, integer) RETURNS double precision
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        czas_f float;
        
    BEGIN
        SELECT czas INTO czas_f FROM czasy_miedzy_przystankami
        WHERE przystanek_id_1 = $1 AND przystanek_id_2 = $2;
        
        RETURN czas_f;   
    END;

$_$;


ALTER FUNCTION public.czas_przystanki(integer, integer) OWNER TO u2mical;

--
-- Name: dadaj_jeden(double precision); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dadaj_jeden(double precision) RETURNS double precision
    LANGUAGE plpgsql
    AS $_$
BEGIN
RETURN $1 + 1;
END;
$_$;


ALTER FUNCTION public.dadaj_jeden(double precision) OWNER TO u2mical;

--
-- Name: dadaj_jeden(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dadaj_jeden(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
BEGIN
RETURN $1 + 1;
END;
$_$;


ALTER FUNCTION public.dadaj_jeden(integer) OWNER TO u2mical;

--
-- Name: dodaj_kierowce(integer, text, text, double precision); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dodaj_kierowce(integer, text, text, double precision) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        numer_p ALIAS FOR $1;
        imie_p ALIAS FOR $2;
        nazwisko_p ALIAS FOR $3;
        rok_p ALIAS FOR $4;
    BEGIN
        IF (SELECT count(*) FROM kierowcy WHERE numer = numer_p) = 0 THEN
            INSERT INTO kierowcy VALUES(DEFAULT, numer_p, imie_p, nazwisko_p, rok_p);
            RETURN 1;        
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.dodaj_kierowce(integer, text, text, double precision) OWNER TO u2mical;

SET default_tablespace = '';

SET default_with_oids = false;

--
-- Name: status; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE status (
    status integer,
    komunikat character varying(100)
);


ALTER TABLE public.status OWNER TO u2mical;

--
-- Name: dodaj_linie(integer, integer, integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dodaj_linie(integer, integer, integer, integer) RETURNS status
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        numer_lini ALIAS FOR $1;
        petla_poczatkowa ALIAS FOR $2;
        petla_koncowa ALIAS FOR $3;
        kierunek_lini ALIAS FOR $4;
        stat status;
        
    BEGIN
        IF (SELECT COUNT(*) FROM linie WHERE numer = numer_lini AND kierunek = kierunek_lini) > 0 THEN
            stat.status = 0;
            stat.komunikat = 'Istanieje już taka linia z takimi parametrami';
        ELSE
            INSERT INTO linie VALUES(DEFAULT, numer_lini, petla_poczatkowa, petla_koncowa, kierunek_lini);
            stat.status = 1;
            stat.komunikat = 'Dodano nową linie';
        END IF;
        RETURN stat;
    END;

$_$;


ALTER FUNCTION public.dodaj_linie(integer, integer, integer, integer) OWNER TO u2mical;

--
-- Name: dodaj_przystanek(integer, text, double precision, double precision); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dodaj_przystanek(integer, text, double precision, double precision) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        numer_p ALIAS FOR $1;
        nazwa_p ALIAS FOR $2;
        x_p ALIAS FOR $3;
        y_p ALIAS FOR $4;
    BEGIN
        IF (SELECT count(*) FROM przystanki WHERE numer = numer_p) = 0 THEN
            INSERT INTO przystanki VALUES(DEFAULT, numer_p, nazwa_p, x_p, y_p);
            RETURN 1;
        
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.dodaj_przystanek(integer, text, double precision, double precision) OWNER TO u2mical;

--
-- Name: dodaj_skarge(integer, text); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION dodaj_skarge(integer, text) RETURNS text
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        kierowca_id ALIAS FOR $1;
        skarga ALIAS FOR $2;
        
    BEGIN
        IF (SELECT COUNT(*) FROM kierowcy WHERE id = kierowca_id) > 0 THEN
            INSERT INTO skargi VALUES(DEFAULT, kierowca_id, skarga);
            RETURN 'Dodano skrge';
        ELSE
            RETURN 'Nie znaleźono kierowcy o podanych danych';
        END IF;
    END;

$_$;


ALTER FUNCTION public.dodaj_skarge(integer, text) OWNER TO u2mical;

--
-- Name: edytuj_dane_kierowcy(integer, integer, text, text, double precision); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION edytuj_dane_kierowcy(integer, integer, text, text, double precision) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
        numer_p ALIAS FOR $2;
        imie_p ALIAS FOR $3;
        nazwisko_p ALIAS FOR $4;
        rok_p ALIAS FOR $5;
    BEGIN
        IF (SELECT count(*) FROM kierowcy WHERE numer = numer_p AND id <> id_p) = 0 THEN
            UPDATE kierowcy SET numer = numer_p, imie = imie_p, nazwisko=nazwisko_p, rok_zatrudnienia=rok_p WHERE id =id_p;
            RETURN 1;
        
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.edytuj_dane_kierowcy(integer, integer, text, text, double precision) OWNER TO u2mical;

--
-- Name: edytuj_przystanek(integer, integer, text, double precision, double precision); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION edytuj_przystanek(integer, integer, text, double precision, double precision) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
        numer_p ALIAS FOR $2;
        nazwa_p ALIAS FOR $3;
        x_p ALIAS FOR $4;
        y_p ALIAS FOR $5;
    BEGIN
        IF (SELECT count(*) FROM przystanki WHERE numer = numer_p AND id <> id_p) = 0 THEN
            UPDATE przystanki SET numer = numer_p, nazwa = nazwa_p, x=x_p, y=y_p WHERE id =id_p;
            RETURN 1;
        
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.edytuj_przystanek(integer, integer, text, double precision, double precision) OWNER TO u2mical;

--
-- Name: kierowcy; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE kierowcy (
    id integer NOT NULL,
    numer integer,
    imie character varying(20),
    nazwisko character varying(25),
    rok_zatrudnienia integer
);


ALTER TABLE public.kierowcy OWNER TO u2mical;

--
-- Name: kierowca_info(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION kierowca_info(integer) RETURNS kierowcy
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM kierowcy WHERE id = $1;
        RETURN val;
    END;
$_$;


ALTER FUNCTION public.kierowca_info(integer) OWNER TO u2mical;

--
-- Name: kierowca_linia(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION kierowca_linia(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
        ret INTEGER;
    BEGIN
        SELECT DISTINCT linia_id_to_nr(linie_id) INTO ret FROM wyjazdy WHERE kierowcy_id = id_p LIMIT 1;
        RETURN ret;
    END;
$_$;


ALTER FUNCTION public.kierowca_linia(integer) OWNER TO u2mical;

--
-- Name: kierowcy_status(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION kierowcy_status(integer, integer) RETURNS SETOF kierowcy
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
        bez_wyjazdow ALIAS FOR $2;
        ret INTEGER;
        rec RECORD;
    BEGIN
        IF bez_wyjazdow = 0 THEN
            FOR rec IN
                SELECT * FROM kierowcy k 
                WHERE k.id NOT IN (SELECT DISTINCT w.kierowcy_id FROM wyjazdy w)
                AND id <> id_p LOOP
                
                RETURN NEXT rec;
            END LOOP;                
        ELSE
            FOR rec IN
                SELECT * FROM kierowcy k 
                WHERE k.id IN (SELECT DISTINCT w.kierowcy_id FROM wyjazdy w)
                AND id <> id_p LOOP
                
                RETURN NEXT rec;
            END LOOP;  
        END IF;
        RETURN;
    END;
$_$;


ALTER FUNCTION public.kierowcy_status(integer, integer) OWNER TO u2mical;

--
-- Name: l_id(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION l_id(integer, integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM linie WHERE numer = $1 AND kierunek = $2;
        RETURN val.id;
    END;
$_$;


ALTER FUNCTION public.l_id(integer, integer) OWNER TO u2mical;

--
-- Name: len(real, real); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION len(real, real) RETURNS real
    LANGUAGE plpgsql
    AS $_$
BEGIN
RETURN sqrt($1*$1 + $2*$2);
END;
$_$;


ALTER FUNCTION public.len(real, real) OWNER TO u2mical;

--
-- Name: linia_id_to_nr(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linia_id_to_nr(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM linie WHERE id = $1;
        RETURN val.numer;
    END;
$_$;


ALTER FUNCTION public.linia_id_to_nr(integer) OWNER TO u2mical;

--
-- Name: linie; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE linie (
    id integer NOT NULL,
    numer integer,
    petla_poczatkowa integer,
    petla_koncowa integer,
    kierunek integer
);


ALTER TABLE public.linie OWNER TO u2mical;

--
-- Name: linia_info(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linia_info(integer) RETURNS linie
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM linie WHERE id = $1;
        RETURN val;
    END;
$_$;


ALTER FUNCTION public.linia_info(integer) OWNER TO u2mical;

--
-- Name: linia_przeciwna(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linia_przeciwna(integer) RETURNS SETOF linie
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        linia_id ALIAS FOR $1;
        kierunek_przeciwnej INTEGER;
        val RECORD;
    BEGIN
        SELECT * INTO val FROM linie WHERE id = linia_id;
        IF val.kierunek = 0 THEN
            kierunek_przeciwnej = 1;
        ELSE
            kierunek_przeciwnej = 0;
        END IF;
        
        SELECT * INTO val FROM linie WHERE numer = val.numer AND kierunek = kierunek_przeciwnej;
        RETURN NEXT val;
        
        RETURN ;
    END;
$_$;


ALTER FUNCTION public.linia_przeciwna(integer) OWNER TO u2mical;

--
-- Name: linia_z_dwoma_przystankami(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linia_z_dwoma_przystankami(integer, integer) RETURNS SETOF linie
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        przystanek1 ALIAS FOR $1;
        przystanek2 ALIAS FOR $2;
        rec RECORD;
        rec2 RECORD;
        
    BEGIN
        FOR rec IN SELECT * FROM przystanki_na_trasie WHERE przystanki_id = przystanek1 LOOP
            IF (SELECT COUNT(*) FROM przystanki_na_trasie WHERE przystanki_id = przystanek2 AND linie_id = rec.linie_id) <> 0 
            THEN
                SELECT * INTO rec2 FROM linie WHERE id = rec.linie_id;
                RETURN NEXT rec2;
            END IF;
        END LOOP;
        RETURN;
    END;

$_$;


ALTER FUNCTION public.linia_z_dwoma_przystankami(integer, integer) OWNER TO u2mical;

--
-- Name: linie_z_dwoma_przystankami(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linie_z_dwoma_przystankami(integer, integer) RETURNS SETOF integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        przystanek1 ALIAS FOR $1;
        przystanek2 ALIAS FOR $2;
        numer INTEGER;
        rec RECORD;
        rec2 RECORD;
        
    BEGIN
        FOR rec IN SELECT * FROM przystanki_na_trasie WHERE przystanki_id = przystanek1 LOOP
            IF (SELECT COUNT(*) FROM przystanki_na_trasie 
                WHERE przystanki_id = przystanek2 
                    AND linie_id = rec.linie_id 
                    AND nr_na_lini > rec.nr_na_lini) <> 0 
            THEN
                SELECT id INTO numer FROM linie WHERE id = rec.linie_id;
                RETURN NEXT numer;
            END IF;
        END LOOP;
        RETURN;
    END;
$_$;


ALTER FUNCTION public.linie_z_dwoma_przystankami(integer, integer) OWNER TO u2mical;

--
-- Name: linie_z_przystankiem(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION linie_z_przystankiem(integer) RETURNS SETOF integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
        number INTEGER;
    BEGIN
        FOR number IN 
        SELECT DISTINCT linia_id_to_nr(linie_id) FROM przystanki_na_trasie 
        WHERE przystanki_id = id_p LOOP
            RETURN NEXT number;
        END LOOP;
        RETURN;
        
    END;
$_$;


ALTER FUNCTION public.linie_z_przystankiem(integer) OWNER TO u2mical;

--
-- Name: login(text); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION login(text) RETURNS text
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        haslo_r TEXT;
    BEGIN
        haslo_r = (SELECT haslo FROM admin WHERE login = $1);
        RETURN haslo_r;
    END;
$_$;


ALTER FUNCTION public.login(text) OWNER TO u2mical;

--
-- Name: p_id(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION p_id(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM przystanki WHERE numer = $1;
        RETURN val.id;
    END;
$_$;


ALTER FUNCTION public.p_id(integer) OWNER TO u2mical;

--
-- Name: p_id(text); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION p_id(text) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
	DECLARE
         val RECORD;
	BEGIN
        SELECT * INTO val FROM test.przystanki WHERE numer = $1;
        RETURN val.id;
    END;
    $_$;


ALTER FUNCTION public.p_id(text) OWNER TO u2mical;

--
-- Name: pensje(); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION pensje() RETURNS void
    LANGUAGE plpgsql
    AS $$
	
	BEGIN
        FOR i IN 0 .. 20 LOOP
            INSERT INTO wynagrodzenie VALUES (DEFAULT, 1400 + i*100, i);
	    END LOOP;
	RETURN;
            
    END;
    $$;


ALTER FUNCTION public.pensje() OWNER TO u2mical;

--
-- Name: pokaz_czasy_na_przystanku_danej_lini(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION pokaz_czasy_na_przystanku_danej_lini(integer, integer) RETURNS SETOF time without time zone
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        val RECORD;
        val2 TIME;
        czas_do_dodania TIME;
    BEGIN
        SELECT  * INTO val  FROM przystanki_na_trasie WHERE przystanki_id = $2 AND linie_id = $1;
        
        czas_do_dodania = (SELECT czas_petla_przystanek(val.linie_id, $2));
        
        FOR val2 IN SELECT godzina FROM wyjazdy WHERE linie_id = val.linie_id LOOP
            val2  =  val2  + czas_do_dodania::interval ;
            RETURN NEXT val2 ; 
        END LOOP;
        
        RETURN;       
    END;
$_$;


ALTER FUNCTION public.pokaz_czasy_na_przystanku_danej_lini(integer, integer) OWNER TO u2mical;

--
-- Name: wyjazdy; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE wyjazdy (
    id integer NOT NULL,
    linie_id integer NOT NULL,
    tramwaje_id integer NOT NULL,
    kierowcy_id integer NOT NULL,
    godzina time without time zone
);


ALTER TABLE public.wyjazdy OWNER TO u2mical;

--
-- Name: pokaz_rozklad_na_przystanku(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION pokaz_rozklad_na_przystanku(integer) RETURNS SETOF wyjazdy
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        val RECORD;
        val2 RECORD;
        czas_do_dodania TIME;
    BEGIN
        FOR val IN 
            SELECT  *  FROM przystanki_na_trasie WHERE przystanki_id = $1 LOOP
                czas_do_dodania = (SELECT czas_petla_przystanek(val.linie_id, $1));
                FOR val2 IN SELECT * FROM wyjazdy WHERE linie_id = val.linie_id LOOP
                    val2.godzina =  val2.godzina + czas_do_dodania::interval ;
                    RETURN NEXT val2; 
                END LOOP;
        END LOOP;
        RETURN;       
    END;
$_$;


ALTER FUNCTION public.pokaz_rozklad_na_przystanku(integer) OWNER TO u2mical;

--
-- Name: pokaz_rozklad_na_przystanku_danej_lini(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION pokaz_rozklad_na_przystanku_danej_lini(integer, integer) RETURNS SETOF wyjazdy
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        val RECORD;
        val2 RECORD;
        czas_do_dodania TIME;
    BEGIN
        SELECT  * INTO val  FROM przystanki_na_trasie WHERE przystanki_id = $1 AND linie_id = $2;
            czas_do_dodania = (SELECT czas_petla_przystanek(val.linie_id, $1));
            FOR val2 IN SELECT * FROM wyjazdy WHERE linie_id = val.linie_id LOOP
                val2.godzina =  val2.godzina + czas_do_dodania::interval ;
                RETURN NEXT val2; 
            END LOOP;
        
        RETURN;       
    END;
$_$;


ALTER FUNCTION public.pokaz_rozklad_na_przystanku_danej_lini(integer, integer) OWNER TO u2mical;

--
-- Name: time2; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE time2 (
    x time without time zone,
    y time without time zone
);


ALTER TABLE public.time2 OWNER TO u2mical;

--
-- Name: pokaz_rozklad_na_przystanku_danej_lini_czas(integer, integer, integer, time without time zone); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION pokaz_rozklad_na_przystanku_danej_lini_czas(integer, integer, integer, time without time zone) RETURNS SETOF time2
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        linia_id ALIAS FOR $1;
        przy1_id ALIAS FOR $2;
        przy2_id ALIAS FOR $3;
        czas_start ALIAS FOR $4;
        
        czas_stop TIME;
    
        czas1 TIME;
        czas2 TIME;        
        
        ret time2;
        val TIME;
        
    BEGIN
        czas1 = (SELECT czas_petla_przystanek(linia_id, przy1_id));
        czas2 = (SELECT czas_petla_przystanek(linia_id, przy2_id));
        
        czas_stop = czas_start + to_timestamp('1:0', 'HH24:MI');  
        
        FOR val IN SELECT  pokaz_czasy_na_przystanku_danej_lini(linia_id, przy1_id) LOOP
        
            IF (val::interval > czas_start AND val::interval < czas_stop AND czas_start < czas_stop) OR
               ((val::interval > czas_start OR val::interval < czas_stop) AND czas_start > czas_stop)
            THEN
                ret.x = val + czas1::interval;
                ret.y = val + czas2::interval;
                
                RETURN NEXT ret; 
            END IF;
        END LOOP;
        
        RETURN;       
    END;
$_$;


ALTER FUNCTION public.pokaz_rozklad_na_przystanku_danej_lini_czas(integer, integer, integer, time without time zone) OWNER TO u2mical;

--
-- Name: przystanek_id_to_nr(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanek_id_to_nr(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM przystanek WHERE id = $1;
        RETURN val.numer;
    END;
$_$;


ALTER FUNCTION public.przystanek_id_to_nr(integer) OWNER TO u2mical;

--
-- Name: przystanki; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE przystanki (
    id integer NOT NULL,
    numer integer,
    nazwa character varying(50),
    x double precision,
    y double precision
);


ALTER TABLE public.przystanki OWNER TO u2mical;

--
-- Name: przystanek_info(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanek_info(integer) RETURNS przystanki
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM przystanki WHERE id = $1;
        RETURN val;
    END;
$_$;


ALTER FUNCTION public.przystanek_info(integer) OWNER TO u2mical;

--
-- Name: przystanek_nazwa(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanek_nazwa(integer) RETURNS text
    LANGUAGE plpgsql
    AS $_$
    DECLARE
        val RECORD;
    BEGIN
        SELECT * INTO val FROM przystanki WHERE id = $1;
        RETURN val.nazwa;
    END;
$_$;


ALTER FUNCTION public.przystanek_nazwa(integer) OWNER TO u2mical;

--
-- Name: przystanek_po_przeciwnej_stronie(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanek_po_przeciwnej_stronie(integer) RETURNS SETOF przystanki
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        przystanek_id ALIAS FOR $1;
        rec RECORD;
        prz_name TEXT;
        
    BEGIN
        prz_name = (SELECT nazwa FROM przystanki WHERE id = przystanek_id);
        FOR rec IN SELECT *  FROM przystanki WHERE nazwa  = prz_name AND id <> przystanek_id LOOP
            RETURN NEXT rec;
        END LOOP;
        RETURN;
    END;

$_$;


ALTER FUNCTION public.przystanek_po_przeciwnej_stronie(integer) OWNER TO u2mical;

--
-- Name: przystanki_na_lini(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanki_na_lini(integer) RETURNS SETOF przystanki
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        linia_id ALIAS FOR $1;
        rec RECORD;
        rec2 RECORD;
        
    BEGIN
        FOR rec IN SELECT * FROM przystanki_na_trasie WHERE linie_id = linia_id ORDER BY nr_na_lini LOOP
            SELECT * INTO rec2 FROM przystanki WHERE id  = rec.przystanki_id;
            RETURN NEXT rec2;
        END LOOP;
        SELECT * INTO rec2 FROM przystanki WHERE id  = rec.nastepny;
        RETURN NEXT rec2;
        RETURN;
    END;

$_$;


ALTER FUNCTION public.przystanki_na_lini(integer) OWNER TO u2mical;

--
-- Name: przystanki_o_takiej_samej_nazwie(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION przystanki_o_takiej_samej_nazwie(integer) RETURNS SETOF przystanki
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        przystanek_id ALIAS FOR $1;
        rec RECORD;
        prz_name TEXT;
        
    BEGIN
        prz_name = (SELECT nazwa FROM przystanki WHERE id = przystanek_id);
        FOR rec IN SELECT *  FROM przystanki WHERE nazwa  = prz_name LOOP
            RETURN NEXT rec;
        END LOOP;
        RETURN;
    END;

$_$;


ALTER FUNCTION public.przystanki_o_takiej_samej_nazwie(integer) OWNER TO u2mical;

--
-- Name: reffunc3(); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION reffunc3() RETURNS refcursor
    LANGUAGE plpgsql
    AS $$ 
 DECLARE 
ref refcursor; 
 BEGIN 
OPEN ref FOR SELECT col FROM test1; 
RETURN ref; 
 END; 
 $$;


ALTER FUNCTION public.reffunc3() OWNER TO u2mical;

--
-- Name: szukaj_kierowcy(integer, integer, time without time zone); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION szukaj_kierowcy(integer, integer, time without time zone) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        linia_id ALIAS FOR $1;
        przys_id ALIAS FOR $2;
        czas_wyj ALIAS FOR $3;
        
        czas_start TIME;
        czas_stop  TIME;
        
        czas_add TIME;
        
        rec RECORD;
        
    BEGIN
        
        czas_add = (SELECT czas_petla_przystanek(linia_id, przys_id));
        czas_start = (czas_wyj - czas_add::interval) - '00:10' ;
        czas_stop = (czas_wyj - czas_add::interval) + ' 00:10 ' ;
        
        FOR rec IN SELECT * FROM wyjazdy WHERE linie_id = linia_id AND godzina > czas_start AND godzina < czas_stop LOOP
            RETURN rec.kierowcy_id;
        END LOOP;
        
        RETURN 0;
        
    END;

$_$;


ALTER FUNCTION public.szukaj_kierowcy(integer, integer, time without time zone) OWNER TO u2mical;

--
-- Name: num3; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE num3 (
    x integer,
    y integer,
    z integer
);


ALTER TABLE public.num3 OWNER TO u2mical;

--
-- Name: szukaj_polaczenia(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION szukaj_polaczenia(integer, integer) RETURNS SETOF num3
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        przystanek1 ALIAS FOR $1;
        przystanek2 ALIAS FOR $2;
        przystanek1_nazwa TEXT;
        przystanek2_nazwa TEXT;
        
        numer INTEGER;
        
        ret num3;
        
        rec RECORD;
        rec2 RECORD;
        
    BEGIN
        przystanek1_nazwa = (SELECT nazwa FROM przystanki WHERE id = przystanek1);
        przystanek2_nazwa = (SELECT nazwa FROM przystanki WHERE id = przystanek2);
    
        FOR rec IN SELECT * FROM przystanki WHERE nazwa = przystanek1_nazwa LOOP
            FOR rec2 IN SELECT * FROM przystanki WHERE nazwa = przystanek2_nazwa LOOP
                IF rec.id <> rec2.id 
                THEN
                    FOR numer IN SELECT linie_z_dwoma_przystankami(rec.id, rec2.id) LOOP
                        ret.x = numer;
                        ret.y = rec.id;
                        ret.z = rec2.id;
                        
                        RETURN NEXT ret;
                    END LOOP;
                END IF;
            END LOOP;
        END LOOP;
        RETURN;
    END;
$_$;


ALTER FUNCTION public.szukaj_polaczenia(integer, integer) OWNER TO u2mical;

--
-- Name: szukaj_przystanku(text); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION szukaj_przystanku(text) RETURNS SETOF przystanki
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        val RECORD;
    BEGIN
        FOR val IN 
            SELECT MAX(id) AS id, nazwa FROM przystanki  WHERE LOWER(nazwa) LIKE LOWER($1)  GROUP BY nazwa ORDER BY nazwa LOOP
                SELECT * INTO val FROM przystanki WHERE id = val.id;
                RETURN NEXT val; 
        END LOOP;
        RETURN;       
    END;
$_$;


ALTER FUNCTION public.szukaj_przystanku(text) OWNER TO u2mical;

--
-- Name: usun_kierowce_z_bazy(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION usun_kierowce_z_bazy(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
    BEGIN
        IF (SELECT count(*) FROM wyjazdy WHERE kierowcy_id = id_p) = 0 THEN
            DELETE FROM kierowcy WHERE id = id_p;
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.usun_kierowce_z_bazy(integer) OWNER TO u2mical;

--
-- Name: usun_linie(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION usun_linie(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    BEGIN
        DELETE  FROM przystanki_na_trasie WHERE linie_id = $1;
        DELETE  FROM wyjazdy WHERE linie_id = $1;
        DELETE  FROM linie WHERE id = $1;
        RETURN 1;
    END;
$_$;


ALTER FUNCTION public.usun_linie(integer) OWNER TO u2mical;

--
-- Name: usun_przystanek(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION usun_przystanek(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_p ALIAS FOR $1;
    BEGIN
        IF (SELECT count(*) FROM przystanki_na_trasie WHERE przystanki_id = id_p) = 0 THEN
            DELETE FROM przystanki WHERE id = id_p;
            DELETE FROM czasy_miedzy_przystankami WHERE przystanek_id_1 = id_p OR przystanek_id_2 = id;
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
        
    END;
$_$;


ALTER FUNCTION public.usun_przystanek(integer) OWNER TO u2mical;

--
-- Name: usun_skarge(integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION usun_skarge(integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    BEGIN
        DELETE FROM skargi WHERE id = $1; 
        RETURN 1;       
    END;
$_$;


ALTER FUNCTION public.usun_skarge(integer) OWNER TO u2mical;

--
-- Name: usun_skargi(); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION usun_skargi() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
    
        rec INTEGER;
        ok INTEGER;
        
    BEGIN
        FOR rec IN SELECT id FROM skargi WHERE kierowcy_id = OLD.id LOOP
            SELECT usun_skarge(rec) INTO ok;
        END LOOP;  
        RETURN OLD;      
    END;
$$;


ALTER FUNCTION public.usun_skargi() OWNER TO u2mical;

--
-- Name: zamien_kierowcow(integer, integer); Type: FUNCTION; Schema: public; Owner: u2mical
--

CREATE FUNCTION zamien_kierowcow(integer, integer) RETURNS integer
    LANGUAGE plpgsql
    AS $_$
    DECLARE 
        id_o ALIAS FOR $1;
        id_n ALIAS FOR $2;
    BEGIN
        UPDATE wyjazdy SET kierowcy_id = id_n WHERE kierowcy_id = id_o;
        RETURN 1;
    END;
$_$;


ALTER FUNCTION public.zamien_kierowcow(integer, integer) OWNER TO u2mical;

--
-- Name: admin; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE admin (
    id integer NOT NULL,
    login character varying(100),
    haslo character varying(100)
);


ALTER TABLE public.admin OWNER TO u2mical;

--
-- Name: admin_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE admin_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.admin_id_seq OWNER TO u2mical;

--
-- Name: admin_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE admin_id_seq OWNED BY admin.id;


--
-- Name: czasy_miedzy_przystankami; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE czasy_miedzy_przystankami (
    id integer NOT NULL,
    przystanek_id_1 integer,
    przystanek_id_2 integer,
    czas double precision
);


ALTER TABLE public.czasy_miedzy_przystankami OWNER TO u2mical;

--
-- Name: czasy_miedzy_przystankami_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE czasy_miedzy_przystankami_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.czasy_miedzy_przystankami_id_seq OWNER TO u2mical;

--
-- Name: czasy_miedzy_przystankami_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE czasy_miedzy_przystankami_id_seq OWNED BY czasy_miedzy_przystankami.id;


--
-- Name: kierowcy_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE kierowcy_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.kierowcy_id_seq OWNER TO u2mical;

--
-- Name: kierowcy_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE kierowcy_id_seq OWNED BY kierowcy.id;


--
-- Name: linie_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE linie_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.linie_id_seq OWNER TO u2mical;

--
-- Name: linie_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE linie_id_seq OWNED BY linie.id;


--
-- Name: lista_lini; Type: VIEW; Schema: public; Owner: u2mical
--

CREATE VIEW lista_lini AS
 SELECT linie.id,
    linia_id_to_nr(linie.id) AS numer,
    przystanek_nazwa(linie.petla_poczatkowa) AS start,
    przystanek_nazwa(linie.petla_koncowa) AS koniec
   FROM linie;


ALTER TABLE public.lista_lini OWNER TO u2mical;

--
-- Name: skargi; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE skargi (
    id integer NOT NULL,
    kierowcy_id integer NOT NULL,
    tresc text
);


ALTER TABLE public.skargi OWNER TO u2mical;

--
-- Name: lista_skarg; Type: VIEW; Schema: public; Owner: u2mical
--

CREATE VIEW lista_skarg AS
 SELECT k.id,
    k.numer,
    k.imie,
    k.nazwisko,
    k.rok_zatrudnienia,
    s.tresc
   FROM kierowcy k,
    skargi s
  WHERE (k.id = s.kierowcy_id);


ALTER TABLE public.lista_skarg OWNER TO u2mical;

--
-- Name: przystanki_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE przystanki_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.przystanki_id_seq OWNER TO u2mical;

--
-- Name: przystanki_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE przystanki_id_seq OWNED BY przystanki.id;


--
-- Name: przystanki_na_trasie; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE przystanki_na_trasie (
    id integer NOT NULL,
    linie_id integer NOT NULL,
    przystanki_id integer NOT NULL,
    nastepny integer,
    nr_na_lini integer
);


ALTER TABLE public.przystanki_na_trasie OWNER TO u2mical;

--
-- Name: przystanki_na_trasie_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE przystanki_na_trasie_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.przystanki_na_trasie_id_seq OWNER TO u2mical;

--
-- Name: przystanki_na_trasie_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE przystanki_na_trasie_id_seq OWNED BY przystanki_na_trasie.id;


--
-- Name: seq_id; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE seq_id
    START WITH 10
    INCREMENT BY 1
    NO MINVALUE
    MAXVALUE 11
    CACHE 1;


ALTER TABLE public.seq_id OWNER TO u2mical;

--
-- Name: skargi_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE skargi_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.skargi_id_seq OWNER TO u2mical;

--
-- Name: skargi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE skargi_id_seq OWNED BY skargi.id;


--
-- Name: tramwaje; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE tramwaje (
    id integer NOT NULL,
    zajezdnia_id integer NOT NULL,
    numer integer,
    marka character varying(20),
    sprawny boolean
);


ALTER TABLE public.tramwaje OWNER TO u2mical;

--
-- Name: tramwaje_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE tramwaje_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.tramwaje_id_seq OWNER TO u2mical;

--
-- Name: tramwaje_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE tramwaje_id_seq OWNED BY tramwaje.id;


--
-- Name: wyjazdy_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE wyjazdy_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.wyjazdy_id_seq OWNER TO u2mical;

--
-- Name: wyjazdy_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE wyjazdy_id_seq OWNED BY wyjazdy.id;


--
-- Name: zajezdnia; Type: TABLE; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE TABLE zajezdnia (
    id integer NOT NULL,
    nazwa character varying(20)
);


ALTER TABLE public.zajezdnia OWNER TO u2mical;

--
-- Name: zajezdnia_id_seq; Type: SEQUENCE; Schema: public; Owner: u2mical
--

CREATE SEQUENCE zajezdnia_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.zajezdnia_id_seq OWNER TO u2mical;

--
-- Name: zajezdnia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: u2mical
--

ALTER SEQUENCE zajezdnia_id_seq OWNED BY zajezdnia.id;


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY admin ALTER COLUMN id SET DEFAULT nextval('admin_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY czasy_miedzy_przystankami ALTER COLUMN id SET DEFAULT nextval('czasy_miedzy_przystankami_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY kierowcy ALTER COLUMN id SET DEFAULT nextval('kierowcy_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY linie ALTER COLUMN id SET DEFAULT nextval('linie_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY przystanki ALTER COLUMN id SET DEFAULT nextval('przystanki_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY przystanki_na_trasie ALTER COLUMN id SET DEFAULT nextval('przystanki_na_trasie_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY skargi ALTER COLUMN id SET DEFAULT nextval('skargi_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY tramwaje ALTER COLUMN id SET DEFAULT nextval('tramwaje_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY wyjazdy ALTER COLUMN id SET DEFAULT nextval('wyjazdy_id_seq'::regclass);


--
-- Name: id; Type: DEFAULT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY zajezdnia ALTER COLUMN id SET DEFAULT nextval('zajezdnia_id_seq'::regclass);


--
-- Data for Name: admin; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY admin (id, login, haslo) FROM stdin;
1	ADMIN	2126e28ae7282a0254be3b19b7fb193829d6976c58793c1fe48d55876b14bea8
\.


--
-- Name: admin_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('admin_id_seq', 1, true);


--
-- Data for Name: czasy_miedzy_przystankami; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY czasy_miedzy_przystankami (id, przystanek_id_1, przystanek_id_2, czas) FROM stdin;
397	136	78	1.17999999999999994
398	245	188	1.31000000000000005
399	78	11	0.900000000000000022
400	188	242	1.75
401	11	270	1.15999999999999992
402	242	176	1.95999999999999996
403	270	206	1.6399999999999999
404	176	115	1.82000000000000006
405	206	208	1.48999999999999999
406	115	141	1.93999999999999995
407	208	85	1.59000000000000008
408	141	203	2.87999999999999989
409	85	22	2.41000000000000014
410	203	264	1.46999999999999997
411	22	42	1.40999999999999992
412	264	4	2.85999999999999988
413	42	40	2.02000000000000002
414	4	72	1.06000000000000005
415	40	216	1.51000000000000001
416	72	129	1.06000000000000005
417	216	152	1.62999999999999989
418	129	191	0.880000000000000004
419	152	277	1.84000000000000008
420	191	255	1.35000000000000009
421	277	287	1.19999999999999996
422	255	322	0.959999999999999964
423	287	97	1.23999999999999999
424	322	96	1.29000000000000004
425	97	323	1.57000000000000006
426	96	286	1.19999999999999996
427	323	256	1.02000000000000002
428	286	276	1.48999999999999999
429	256	192	1.12000000000000011
430	276	151	1.68999999999999995
431	192	130	1.19999999999999996
432	151	215	1.44999999999999996
433	130	73	1.12000000000000011
434	215	41	2.25
435	73	5	2
436	41	46	1.12000000000000011
437	5	265	2.2200000000000002
438	46	23	2.85999999999999988
439	265	204	1.89999999999999991
440	23	87	1.27000000000000002
441	204	140	2.04000000000000004
442	87	145	1.21999999999999997
443	140	114	1.97999999999999998
444	145	207	1.64999999999999991
445	114	175	1.72999999999999998
446	207	269	1.75
447	175	241	2.2200000000000002
448	269	10	1.19999999999999996
449	241	184	1.46999999999999997
450	10	77	0.819999999999999951
451	184	257	1.19999999999999996
452	77	136	1.1399999999999999
453	195	134	1.43999999999999995
454	134	76	1.43999999999999995
455	176	167	2.95999999999999996
456	76	147	2.08000000000000007
457	167	223	2.43000000000000016
458	147	222	2.2200000000000002
459	223	148	1.89999999999999991
460	222	168	2.24000000000000021
461	148	75	2.39000000000000012
462	168	177	3.10000000000000009
463	75	133	1.8600000000000001
464	177	241	2.2200000000000002
465	133	194	0.939999999999999947
466	194	258	1.21999999999999997
467	39	105	1.12000000000000011
468	88	262	1.41999999999999993
469	105	45	1.30000000000000004
470	262	199	1.41999999999999993
471	45	307	1.12000000000000011
472	199	138	2
473	307	246	1.71999999999999997
474	138	283	2.81999999999999984
475	246	181	1.58000000000000007
476	283	144	1.71999999999999997
477	181	119	1.26000000000000001
478	144	147	1.54000000000000004
479	119	60	1.67999999999999994
480	147	139	2.24000000000000021
481	60	320	1.58000000000000007
482	139	202	2.39999999999999991
483	320	253	2.14000000000000012
484	202	63	1.45999999999999996
485	253	189	1.91999999999999993
486	63	121	1.39999999999999991
487	189	128	1.6399999999999999
488	121	1	1.87999999999999989
489	128	2	2.16000000000000014
490	1	127	2.04000000000000004
491	2	122	2.02000000000000002
492	127	169	1.30000000000000004
493	122	122	1.08000000000000007
494	169	252	1.84000000000000008
495	122	201	2.31999999999999984
496	252	319	2.5
497	201	140	1.54000000000000004
498	319	59	2.02000000000000002
499	140	149	2.12000000000000011
500	59	118	1.45999999999999996
501	149	213	2.06000000000000005
502	118	180	1.23999999999999999
503	213	282	2
504	180	179	1.39999999999999991
505	282	161	2.33999999999999986
506	179	306	1.82000000000000006
507	161	198	1.76000000000000001
508	306	44	1.06000000000000005
509	198	261	1.39999999999999991
510	44	104	1.39999999999999991
511	261	88	1.23999999999999999
512	104	39	1.02000000000000002
513	102	235	1.68999999999999995
514	235	304	1.78000000000000003
515	304	236	1.27000000000000002
516	236	31	1.79000000000000004
517	270	292	1.71999999999999997
518	31	171	1.41999999999999993
519	292	65	1.8600000000000001
520	171	111	1.60000000000000009
521	65	295	1.69999999999999996
522	111	50	1.3600000000000001
523	295	227	3.33999999999999986
524	50	300	1.93999999999999995
525	227	163	2.91000000000000014
526	300	233	1.48999999999999999
527	163	271	1.75
528	233	61	1.75
529	271	22	2.22999999999999998
530	61	223	2.58000000000000007
531	40	178	1.06000000000000005
532	75	210	2.43000000000000016
533	178	123	1.67999999999999994
534	210	272	1.85000000000000009
535	123	74	1.22999999999999998
536	272	14	1.57000000000000006
537	74	281	1.44999999999999996
538	14	80	1.97999999999999998
539	281	81	2.58000000000000007
540	80	280	2.08000000000000007
541	81	15	1.28000000000000003
542	280	170	1.6399999999999999
543	15	273	1.69999999999999996
544	170	120	1.46999999999999997
545	273	211	2.10999999999999988
546	120	303	1.16999999999999993
547	211	94	1.75
548	303	43	1.77000000000000002
549	94	147	2.18999999999999995
550	43	46	1.12999999999999989
551	46	24	2.50999999999999979
552	24	125	1.37999999999999989
553	168	232	1.69999999999999996
554	125	165	2.02000000000000002
555	232	299	1.55000000000000004
556	165	226	2.4700000000000002
557	299	49	1.85000000000000009
558	226	294	2.64000000000000012
559	49	110	1.20999999999999996
560	294	68	2
561	110	70	1.14999999999999991
562	68	293	2.18999999999999995
563	70	27	1.48999999999999999
564	293	269	1.72999999999999998
565	27	237	1.71999999999999997
566	237	174	1.1399999999999999
567	174	230	1.70999999999999996
568	230	102	1.33000000000000007
569	199	137	1.78000000000000003
570	137	285	1.97999999999999998
571	285	284	1.6100000000000001
572	284	210	2.89999999999999991
573	42	41	2.02000000000000002
574	41	178	1.17999999999999994
575	303	240	1.70999999999999996
576	240	46	1.10000000000000009
577	273	296	2.64999999999999991
578	23	86	1.19999999999999996
579	296	289	2.31000000000000005
580	86	145	1.41999999999999993
581	289	83	1.19999999999999996
582	83	161	2
583	248	13	1.10000000000000009
584	13	183	1.06000000000000005
585	183	93	2.12000000000000011
586	93	239	2.87999999999999989
587	239	64	1.1399999999999999
588	64	28	1.72999999999999998
589	28	69	1.42999999999999994
590	69	158	1.53000000000000003
591	158	56	1.87999999999999989
592	56	317	1.33000000000000007
593	317	196	2.45000000000000018
594	61	177	2.97999999999999998
595	196	182	1.3899999999999999
596	177	115	1.8600000000000001
597	182	114	1.3899999999999999
598	115	79	1.66999999999999993
599	79	249	1.55000000000000004
600	175	167	3.08000000000000007
601	249	315	1.57000000000000006
602	167	232	1.91999999999999993
603	315	55	1.80000000000000004
604	55	193	1.89999999999999991
605	193	243	1.44999999999999996
606	243	301	1.48999999999999999
607	301	35	1.23999999999999999
608	35	219	1.40999999999999992
609	219	91	2.93999999999999995
610	91	143	1.91999999999999993
611	143	160	1.53000000000000003
612	160	248	1.17999999999999994
613	51	113	1.21999999999999997
614	113	173	1.02000000000000002
615	173	291	1.51000000000000001
616	291	153	1.44999999999999996
617	153	109	1.8600000000000001
618	109	316	1.95999999999999996
619	316	22	2.5299999999999998
620	122	38	1
621	38	203	2.52000000000000002
622	264	6	2.79999999999999982
623	211	5	2.85999999999999988
624	6	210	2.7799999999999998
625	204	63	1.95999999999999996
626	46	21	2.87999999999999989
627	21	298	1.59000000000000008
628	298	209	1.78000000000000003
629	209	221	1.46999999999999997
630	221	190	1.64999999999999991
631	190	172	1.31000000000000005
632	172	112	1.17999999999999994
633	112	51	0.979999999999999982
634	186	124	2.18000000000000016
635	124	67	1.3600000000000001
636	67	325	0.979999999999999982
637	325	225	1.28000000000000003
638	225	154	1.54000000000000004
639	154	268	1.21999999999999997
640	268	197	1.60000000000000009
641	197	217	2.74000000000000021
642	217	227	3.45999999999999996
643	227	164	3.02000000000000002
644	164	271	1.64999999999999991
645	196	141	2.02000000000000002
646	141	149	2.10000000000000009
647	149	75	2.5299999999999998
648	273	278	2.18000000000000016
649	278	94	1.87999999999999989
650	139	79	1.51000000000000001
651	294	135	2.68999999999999995
652	135	263	1.52000000000000002
653	263	17	0.959999999999999964
654	17	95	1.35000000000000009
655	95	324	1.20999999999999996
656	324	66	1.08000000000000007
657	66	101	1.27000000000000002
658	101	186	1.72999999999999998
659	128	82	1.45999999999999996
660	82	108	2.2200000000000002
661	108	56	1.87999999999999989
662	193	274	1.89999999999999991
663	274	127	1.8600000000000001
664	20	31	1.29000000000000004
665	75	211	2.10000000000000009
666	211	4	2.95999999999999996
667	5	212	1.87999999999999989
668	212	94	2.14999999999999991
669	27	20	1.5
670	271	21	2.33000000000000007
671	316	24	2.89999999999999991
672	214	275	1.78000000000000003
673	275	18	1.15999999999999992
674	18	54	1.1399999999999999
675	54	92	1.48999999999999999
676	138	34	2.08000000000000007
677	92	142	1.70999999999999996
678	34	308	2.06000000000000005
679	142	250	1.42999999999999994
680	308	224	1.51000000000000001
681	250	90	1.72999999999999998
682	224	168	2.4700000000000002
683	90	33	1.57000000000000006
684	33	52	1.97999999999999998
685	52	313	1.27000000000000002
686	313	244	1.68999999999999995
687	244	103	1.72999999999999998
688	103	314	1.59000000000000008
689	315	290	1.27000000000000002
690	314	196	1.91999999999999993
691	290	218	2.33000000000000007
692	218	312	1.17999999999999994
693	312	229	1.44999999999999996
694	229	32	1.37000000000000011
695	32	146	1.91999999999999993
696	146	247	1.72999999999999998
697	223	116	1.93999999999999995
698	247	238	1.37000000000000011
699	116	288	2.06000000000000005
700	238	297	1.6100000000000001
701	288	161	2.50999999999999979
702	297	37	1.46999999999999997
703	37	12	1.08000000000000007
704	12	254	1.23999999999999999
705	254	214	1.6100000000000001
706	126	187	1.1399999999999999
707	89	302	2.04000000000000004
708	187	156	1.26000000000000001
709	302	150	2.2799999999999998
710	156	231	0.959999999999999964
711	150	26	0.979999999999999982
712	231	47	1.41999999999999993
713	26	326	1.82000000000000006
714	47	310	1.62000000000000011
715	326	185	1.43999999999999995
716	310	167	2.33999999999999986
717	185	279	1.21999999999999997
718	279	6	2.83999999999999986
719	6	212	1.87999999999999989
720	211	7	3.10000000000000009
721	7	131	1.95999999999999996
722	131	166	0.979999999999999982
723	168	309	2.64000000000000012
724	166	58	2.06000000000000005
725	309	19	1.58000000000000007
726	58	25	1.23999999999999999
727	19	117	1.23999999999999999
728	25	48	2.10000000000000009
729	117	155	0.780000000000000027
730	48	84	1.45999999999999996
731	155	157	0.959999999999999964
732	84	89	1.5
733	157	126	1.28000000000000003
734	267	98	1.30000000000000004
735	98	266	1.30000000000000004
736	266	153	1.52000000000000002
737	294	318	3
738	318	263	1.39999999999999991
739	221	205	1.44999999999999996
740	205	228	1.15999999999999992
741	228	267	1.35000000000000009
742	220	107	1.04000000000000004
743	107	99	1.09000000000000008
744	99	9	0.939999999999999947
745	93	8	3.2200000000000002
746	9	295	2.06000000000000005
747	8	311	1.25
748	311	3	0.939999999999999947
749	3	90	1.85000000000000009
750	42	43	2.08000000000000007
751	43	216	1.39999999999999991
752	314	203	2.93999999999999995
753	204	260	2.66000000000000014
754	260	290	1.62000000000000011
755	215	240	2.18000000000000016
756	146	29	1.76000000000000001
757	29	106	1.04000000000000004
758	106	36	1.91999999999999993
759	294	234	2.14999999999999991
760	36	91	2.52000000000000002
761	234	132	0.979999999999999982
762	132	159	1.09000000000000008
763	159	220	1.16999999999999993
764	18	100	1.23999999999999999
765	100	92	1.6100000000000001
766	250	29	1.17999999999999994
767	36	239	1.19999999999999996
768	108	243	1.51000000000000001
769	158	274	1.95999999999999996
770	219	8	1.68999999999999995
771	3	247	1.95999999999999996
772	162	200	0.979999999999999982
773	200	16	1.42999999999999994
774	16	71	1.40999999999999992
775	71	57	1.42999999999999994
776	57	62	2.16000000000000014
777	62	320	1.64999999999999991
778	300	232	1.35000000000000009
779	232	61	1.64999999999999991
780	148	139	2.10000000000000009
781	38	201	2.7799999999999998
782	149	222	2.06000000000000005
783	319	30	2.31000000000000005
784	30	53	1.78000000000000003
785	53	321	1.44999999999999996
786	321	251	1.3899999999999999
787	251	305	1.29000000000000004
788	305	162	1.23999999999999999
789	284	211	3.10000000000000009
790	6	296	2.79999999999999982
791	314	201	3.93999999999999995
792	202	260	2.31000000000000005
\.


--
-- Name: czasy_miedzy_przystankami_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('czasy_miedzy_przystankami_id_seq', 792, true);


--
-- Data for Name: kierowcy; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY kierowcy (id, numer, imie, nazwisko, rok_zatrudnienia) FROM stdin;
1	20156	Dariusz	Abratański	2012
2	20157	Weronika	Adamska	2015
3	20158	Krzysztof	Adamski	2000
4	20159	Anna	Andrzejczak	1995
5	20160	Krzysztof	Antczak	1999
6	20161	Karolina	Antkowiak	1995
7	20162	Roman	Antoniewicz	2003
8	20163	Aleksandra	Antoniewicz-Kaszczyńska	2003
9	20164	Joanna	Apanasewicz	2001
10	20165	Rafał	Balcer	2010
11	20166	Zdzisław	BAŁWAS	2003
12	20167	Magdalena	Baran	2012
13	20168	Sebastian	Bartczak	2005
14	20169	Danuta	Bartkowiak	2013
15	20170	Małgorzata	Bartoszewicz	2005
16	20171	Krzysztof	Baska	2003
17	20172	Sławomir	Baturo	2003
18	20173	Genowefa	Bentkowska	2011
19	20174	Lucyna	Bernaczyk	2006
20	20175	Dariusz	Białecki	2009
21	20176	Ewa	Białowąs	2000
22	20177	Sebastian	Biegański	2008
23	20178	Beata	Bilska	2002
24	20179	Kaja	Bilska	1999
25	20180	Małgorzata	Bińkowska	2006
26	20181	Stanisław	Blask	2012
27	20182	Artur	Błażejewski	1999
28	20183	Anna	Błoch	2002
29	20184	Michał	Błoch	2007
30	20185	Władysław	Bobowski	2003
31	20186	Tadeusz	Bochiński	2008
32	20187	Wiesława	Bolewicka	2012
33	20188	Arkadiusz	Borach	1995
34	20189	Katarzyna	Borkowska	2008
35	20190	Rafał	Brzychcy	1999
36	20191	Justyna	Buczkowska	2010
37	20192	Krzysztof	Bukowski	2006
38	20193	Aleksandra	Ceglarek	1999
39	20194	Halina	Cembrowicz	1996
40	20195	Urszula	Chermuła	1995
41	20196	Paulina	Chłopkowska	2006
42	20197	Łukasz	Chmielarz	2001
43	20198	Renata	Chodorowska	1999
44	20199	Ireneusz	Cierniak	2002
45	20200	Piotr	Cieszkowski	1995
46	20201	Małgorzata	Cybichowska	1996
47	20202	Halina	Czajka	2002
48	20203	Marzena	Dach-Kolanko	2002
49	20204	Paweł	Dłużewski	2011
50	20205	Jolanta	Dojcz	2009
51	20206	Tomasz	Dolata	2009
52	20207	KRZYSZTOF	DRABCZYŃSKI	1996
53	20208	Hanna	Drapiewska	1999
54	20209	Renata	Drobnik	1999
55	20210	Mariusz	Duda	1998
56	20211	Lidia Małgorzata	Dudek	2001
57	20212	Jacek	Duks	2001
58	20213	Paweł	Dymała	2000
59	20214	Rozalia	Dziekan	2006
60	20215	Elżbieta	Dzierżyńska	2003
61	20216	Elżbieta	Eliks	2010
62	20217	Franciszek	Fąka	1997
63	20218	Jacek	Figiel	2013
64	20219	Mikołaj	Fiksa	2002
65	20220	Marta	Florkiewicz-Borkowska	2015
66	20221	Teresa	Frączkiewicz	2007
67	20222	Agnieszka	Gabryszak-Madzia	2004
68	20223	Grażyna	Galas	2013
69	20224	Magdalena	Gaweł	2014
70	20225	Marta	Gąsior	2007
71	20226	Józef	Gerowski	1996
72	20227	Elżbieta	Gęsior	2007
73	20228	Angelika	Giel	2008
74	20229	Małgorzata	Gieruszka	2010
75	20230	Krystyna	Giszczyńska	2005
76	20231	Marlena	Górczak	2011
77	20232	Renata	Grabowska	2009
78	20233	Andrzej	Gredecki	1997
79	20234	Alina	Grobelna	1995
80	20235	Joanna	Gruszczyńska	2014
81	20236	Jacek	Gryś	2002
82	20237	Aneta	Grządziel	1996
83	20238	Małgorzata	Grzechnik	1999
84	20239	Ewa	Grzegorska	2001
85	20240	Anna	Grzegory	2000
86	20241	Agnieszka	Grześ	1999
87	20242	Paweł	Grześkowiak	2015
88	20243	Małgorzata	Gucia	2010
89	20244	Elżbieta	Gucwa	2012
90	20245	Hanna	Gulińska	2015
91	20246	Romuald	Gurzyński	2003
92	20247	Katarzyna	Gusztaf	2001
93	20248	Barbara	Guzek	1996
94	20249	Krzysztof	Hałas	2007
95	20250	Małgorzata	Handzewniak	2013
96	20251	Donata	Hechmann	2005
97	20252	Dorota	Humienna	2001
98	20253	Mikołaj	Jackowiak	2013
99	20254	Pawel	Jagielski	1997
100	20255	Lidia	Jagodzińska	2015
101	20256	Beata	Janas	1995
102	20257	Krzysztof	Janik	1996
103	20258	Justyna	Janowska	2001
104	20259	Marlena	Jarczewska	2015
105	20260	Iwona	Jaroszewska	1997
106	20261	Emilia	Jasiak	2004
107	20262	Anita	Jaworska	2004
108	20263	Krystyna	Jęśko	2009
109	20264	Maciej	Juszczak	2011
110	20265	Lucyna	Juś	2009
111	20266	Grzegorz	Kaczmarek	2011
112	20267	Cezary	Kaczor	2012
113	20268	APOLONIA	KAŁUŻNA	1995
114	20269	Lidia	Kałwińska	2015
115	20270	Maciej	Kamiński	2009
116	20271	Artur	Kamiński	1996
117	20272	Joanna	Kardasz	2005
118	20273	Hanna	Kasperska	2009
119	20274	Artur	Kasprzak	2005
120	20275	Bartłomiej	Kątny	2007
121	20276	Ksawery	Kempa	2008
122	20277	Jolanta	Klak	2000
123	20278	Monika	Kleczewska	2007
124	20279	Bogna	Kmita	2010
125	20280	Małgorzata	Knobel	2002
126	20281	Honorata	Kocerka	2002
127	20282	Włodzimierz	Kogut	2001
128	20283	Renata	Kokot	2007
129	20284	Maciej	Kolankiewicz	2005
130	20285	Rafał	Kolanowski	2012
131	20286	Paweł	Koncewicz	2009
132	20287	Mirosław	Konieczny	2014
133	20288	Marcin	Konieczny	1997
134	20289	JERZY	KOŃ	2008
135	20290	Aleksander	Korczak	1998
136	20291	Joanna	Kordzińska	2009
137	20292	Piotr	Kornatka	2004
138	20293	Czesław	Kornikowski	2013
139	20294	Wojciech	Kos	2014
140	20295	JOANNA	KOSIKIEWICZ	2001
141	20296	Violetta	Kostera	2001
142	20297	Mariusz	Kostrzewski	2012
143	20298	Jerzy	Kośmider	2010
144	20299	Piotr	Kowalewski	2001
145	20300	Aleksandra	Kowalska	2006
146	20301	Katarzyna	Koza	2014
147	20302	Violetta	Kozielczyk	2001
148	20303	Marzena	Krajewska	2002
149	20304	Anna	Kramer	2008
150	20305	Elżbieta	Kreczmer	2002
151	20306	Jolanta	Krępeć	2014
152	20307	Anna	Król-Pawelska	1999
153	20308	Robert	Królikowski	2002
154	20309	ROBERT	KRZEMIEŃ	2006
155	20310	Małgorzata	Krzykowska	1999
156	20311	Maciej	Krzywdziński	2004
157	20312	Roman	Kubiak	2010
158	20313	Paweł	Kubiak	1996
159	20314	Izabela	Kulpa	2010
160	20315	Rafał	Kunaszyk	2001
161	20316	Renata	Kurasińska	2014
162	20317	Katarzyna	Kurek-Brzyk	2013
163	20318	Ewa	Kuźmińska	2007
164	20319	Aleksander	Kuźniak	2013
165	20320	Donata	Laskowska	2011
166	20321	Ilona	Lech-Przybyszewska	2008
167	20322	Marzena	Lemańska	1995
168	20323	Anna	Lemieszka	2011
169	20324	Teresa	Lewandowska	2011
170	20325	Andrzej	Lichwa	1999
171	20326	Monika	Lipnicka	2005
172	20327	Aleksandra	Lipnicka	2014
173	20328	Małgorzata	Łazarska	2000
174	20329	Tadeusz	Łukasik	2010
175	20330	Stanisław	Łukaszewicz	2004
176	20331	Agnieszka	Łukaszyk	2001
177	20332	Alina Jadwiga	Łysiak	2006
178	20333	Agata	Maćkowiak	2015
179	20334	Jolanta	Majkowska	1999
180	20335	Joanna	Malutkiewicz	2009
181	20336	Wojciech	Małuch	1996
182	20337	Alina	Mańka	2006
183	20338	Paweł	Matkowski	2001
184	20339	Jacek	Matula	2011
185	20340	Monika	Matuszewska	2002
186	20341	Maria	Meller	2010
187	20342	Magdalena	Mike - Roczek	2004
188	20343	Leszek	Misztal	2007
189	20344	Celina	Mołdrzyk	2010
190	20345	Małgorzata	Mołdysz-Lach	2010
191	20346	Dariusz	Mordal	2002
192	20347	Marta	Mróz	2002
193	20348	Elżbieta	Munyama	1997
194	20349	Radosław	Musiał	1998
195	20350	Rafał	Nawrocki	2015
196	20351	Maria	Neubauer-Darska	2008
197	20352	Sylwia	Niegmańska	2002
198	20353	Jacek	Nowak	2013
199	20354	Marta	Nowak	2006
200	20355	Hieronim	Nowakowski	2009
201	20356	Anna	Nowicka	2005
202	20357	Marlena	Oko-Kowalczyk	2013
203	20358	Jan	Olebiński	2015
204	20359	Dariusz	Olejniczak	1997
205	20360	Zbigniew	Orchowski	1999
206	20361	Renata	Orlicka	1997
207	20362	Dorota	Parniewicz	2011
208	20363	Marek	Pawlak	2014
209	20364	Urszula	Pawlikowska	2002
210	20365	Przemysław	Pawłowski	2000
211	20366	Magdalena	Pęczek	2010
212	20367	Ewa Maria	Piątas	1995
213	20368	Grzegorz	Piątas	1998
214	20369	Jacek	Pietraszak	2002
215	20370	Agnieszka	Pilarczyk	2007
216	20371	Grzegorz	Piskorz	2006
217	20372	Tadeusz	Pluschke	2006
218	20373	Barbara	Polachowska	1998
219	20374	Lidia	Popielarz-Kozłowska	2002
220	20375	Michał	Powałowski	2013
221	20376	Paweł	Prokop	2009
222	20377	Zdzisław	Prusak	2011
223	20378	Anna	Przybylska	1995
224	20379	Anna	Przydanek	2015
225	20380	Norbert	Rataj	2004
226	20381	Michał	Ratajczyk	2009
227	20382	Monika	Regulska	1998
228	20383	Krzysztof	Reimann	2002
229	20384	Agnieszka	Roj	1998
230	20385	Roman	Rozmysłowicz	2004
231	20386	Agnieszka	Rucioch	2008
232	20387	Andrzej	Rucioch	2005
233	20388	Anna	Rudzka	1998
234	20389	Jan	Ryba	2000
235	20390	Krzysztof	Rybka	2013
236	20391	Maria	Sadowska	2003
237	20392	Lech	Sadowski	2002
238	20393	Joanna	Schwarz	2011
239	20394	Hanna	Silbernagel	2008
240	20395	Wiesława	Skoczylas	1999
241	20396	Danuta	Smektała	2002
242	20397	Roman	Sobczyński	1999
243	20398	Katarzyna	Sobiak-Utrata	1999
244	20399	Elżbieta	Sobieszek	2015
245	20400	Marcin	Socha	2010
246	20401	Rafał M.	Socha	2008
247	20402	Dariusz	Stachecki	2002
248	20403	Arleta	Stachowiak-Szymańska	2010
249	20404	Elżbieta	Stawicka	2012
250	20405	Aneta	Stefaniak	1999
251	20406	Piotr	Stencel	2012
252	20407	Mirosław	Stuczyński	2014
253	20408	Waldemar	Suchta	2006
254	20409	Cezary	Sułkowski	2002
255	20410	Wojciech Andrzej	Sysło	2004
256	20411	Grzegorz	Szałkowski	2000
257	20412	Tomasz	Szczepaniak	2006
258	20413	Jędrzej	Szczepaniak	1999
259	20414	Barbara	Szczerbińska	2009
260	20415	Ziemisław	Szmaj	2011
261	20416	Wiesław	Szpak	2007
262	20417	Renata	Szpindor	2011
263	20418	Jolanta	Szpurka	2009
264	20419	Ilona	Szwarc	2015
265	20420	Małgorzata	Śmiałkowska	2001
266	20421	Magdalena	Środecka	1995
267	20422	Monika	Talaga-Piotrowka	2000
268	20423	Joanna	Tanaś	2003
269	20424	ALICJA	TOCICKA	2000
270	20425	Adam	Tomicki	2009
271	20426	Katarzyna	Tomkiewicz	2006
272	20427	Mirosława	Trafas	2002
273	20428	Ryszard	Tratwal	2003
274	20429	Hanna	Twardowska	2000
275	20430	Iwona	Tywanek	2000
276	20431	Dorota	Uchwat-Zaród	2010
277	20432	Krzysztof	Urbaniak	2013
278	20433	Justyna	Waśko	1996
279	20434	Barbara	Waśkowiak	2012
280	20435	Izabela	Węgrzynowska	2014
281	20436	Karolina	Widyńska	2015
282	20437	Joanna	Wieczorek	2010
283	20438	Radosław	Wilde	2004
284	20439	Jerzy	Wilk	2011
285	20440	Grażyna	Witczak	2007
286	20441	Dariusz	Witkowski	2015
287	20442	Waldemar	Wlazły	2015
288	20443	Małgorzata	Wojciechowska	2014
289	20444	Aurelia	Wolińska-Waligóra	2009
290	20445	Kryspin	Woliński	2002
291	20446	Hanna	Worsztynowicz	2011
292	20447	Wojciech	Wrona	2000
293	20448	Jolanta	Wrzos	2012
294	20449	Marta	Wysocka	2011
295	20450	Robert	Wysocki	2004
296	20451	Waldemar	Zajączkowski	2001
297	20452	Ewa	Zawieja	1997
298	20453	Beata	Zboralska	2010
299	20454	Bożena	Zembik	2001
300	20455	Aleksandra	Zielińska	2006
301	20456	Tomasz	Zmyślny	1996
302	20457	Magdalena	Żabicka	2010
\.


--
-- Name: kierowcy_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('kierowcy_id_seq', 305, true);


--
-- Data for Name: linie; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY linie (id, numer, petla_poczatkowa, petla_koncowa, kierunek) FROM stdin;
75	1	136	257	0
76	2	245	258	0
77	3	39	88	0
78	4	102	136	0
79	5	136	88	0
80	8	248	102	0
81	9	51	39	0
82	10	248	186	0
83	13	102	39	0
84	14	51	20	0
85	16	51	135	0
86	18	214	88	0
87	20	126	89	0
88	21	267	186	0
89	22	248	220	0
90	23	39	214	0
91	24	162	20	0
92	50	162	88	0
93	52	214	267	0
94	1	245	136	1
95	2	259	257	1
96	3	88	39	1
97	4	136	102	1
98	5	88	136	1
99	8	102	248	1
100	9	39	51	1
101	10	186	160	1
102	13	39	102	1
103	14	20	51	1
104	16	197	51	1
105	18	88	214	1
106	20	89	126	1
107	21	186	267	1
108	22	220	248	1
109	23	214	39	1
110	24	20	162	1
111	50	88	162	1
112	52	267	214	1
124	60	136	206	1
\.


--
-- Name: linie_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('linie_id_seq', 124, true);


--
-- Data for Name: num3; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY num3 (x, y, z) FROM stdin;
\.


--
-- Data for Name: przystanki; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY przystanki (id, numer, nazwa, x, y) FROM stdin;
1	64001	Plac Bohaterów Getta	0	0
2	64002	Plac Bohaterów Getta	0	0
3	55102	Borsucza	0	0
4	80901	Rondo Grzegórzeckie	0	0
5	80902	Rondo Grzegórzeckie	0	0
6	80903	Rondo Grzegórzeckie	0	0
7	80904	Rondo Grzegórzeckie	0	0
8	55305	Łagiewniki	0	0
9	10802	Mrozowa	0	0
10	12301	Darwina 	0	0
11	12302	Darwina 	0	0
12	29101	Kampus UJ	0	0
13	74302	Borek Fałęcki I	0	0
14	80401	Białucha 	0	0
15	80402	Białucha 	0	0
16	62702	Nowosądecka	0	0
17	21301	Brama nr 4	0	0
18	29102	Kampus UJ	0	0
19	82501	Cracovia	0	0
20	35701	Bronowice	0	0
21	11801	Rondo Kocmyrzowskie im.Ks Gorzelanego	0	0
22	11802	Rondo Kocmyrzowskie im. Ks. Gorzelanego 	0	0
23	11803	Rondo Kocmyrzowskie im. Ks. Gorzelanego 	0	0
24	11804	Rondo Kocmyrzowskie im.Ks.Gorzelanego	0	0
25	67101	Gromadzka	0	0
26	67102	Gromadzka	0	0
27	16901	Głowackiego	0	0
28	55802	Rondo Matecznego	0	0
29	55101	Borsucza	0	0
30	64603	Bieżanowska	0	0
31	16902	Głowackiego	0	0
32	52401	Słomiana	0	0
33	52402	Słomiana	0	0
34	83502	Nowy Kleparz	0	0
35	55901	Rzemieślnicza	0	0
36	55304	Łagiewniki	0	0
37	70601	Ruczaj	0	0
38	81502	Miodowa	0	0
39	70201	Nowy Bieżanów	0	0
40	10301	Rondo Czyżyńskie	0	0
41	10302	Rondo Czyżyńskie 	0	0
42	11701	Bieńczycka 	0	0
43	10304	Rondo Czyżyńskie	0	0
44	65601	Nowy Prokocim	0	0
45	65602	Nowy Prokocim	0	0
46	11702	Bieńczycka 	0	0
47	82502	Cracovia	0	0
48	67401	Lipska	0	0
49	35401	Urzędnicza	0	0
50	35402	Urzędnicza	0	0
51	13901	Mistrzejowice	0	0
52	52302	Kapelanka	0	0
53	63501	Dauna	0	0
54	70602	Ruczaj	0	0
55	82001	Plac Wolnica	0	0
56	82002	Plac Wolnica	0	0
57	63502	Dauna	0	0
58	67001	Kuklińskiego	0	0
59	64601	Bieżanowska	0	0
60	64602	Bieżanowska	0	0
61	82703	Teatr Bagatela	0	0
62	64604	Bieżanowska	0	0
63	81501	Miodowa	0	0
64	55902	Rzemieślnicza	0	0
65	19301	Zajezdnia Nowa Huta	0	0
66	21601	Meksyk	0	0
67	21602	Meksyk	0	0
68	19302	Zajezdnia Nowa Huta	0	0
69	55702	Smolki	0	0
70	35601	Uniwersytet Pedagogiczny	0	0
71	63402	Piaski Nowe	0	0
72	81001	Kordylewskiego	0	0
73	81002	Kordylewskiego	0	0
74	10002	AWF 	0	0
75	85102	Lubicz	0	0
76	85103	Lubicz	0	0
77	12401	Jarzębiny 	0	0
78	12402	Jarzębiny 	0	0
79	81702	Św. Gertrudy	0	0
80	80501	Wieczysta 	0	0
81	80502	Wieczysta 	0	0
82	64102	Limanowskiego	0	0
83	83903	Politechnika 	0	0
84	67801	Rzebika	0	0
85	11901	Teatr Ludowy 	0	0
86	11902	Teatr Ludowy 	0	0
87	11903	Teatr Ludowy	0	0
88	41601	Krowodrza Górka	0	0
89	71101	Mały Płaszów	0	0
90	52502	Kobierzyńska	0	0
91	56001	Sanktuarium Bożego Miłosierdzia	0	0
92	52702	Norymberska	0	0
93	56002	Sanktuarium Bożego Miłosierdzia	0	0
94	85101	Lubicz	0	0
95	21401	Jeżynowa	0	0
96	45201	Kraków Plaza	0	0
97	45202	Kraków Plaza	0	0
98	14702	Piasta Kołodzieja	0	0
99	10902	Blokowa	0	0
100	70302	Ruczaj	0	0
101	21701	Koksochemia	0	0
102	36001	Bronowice Małe	0	0
103	87202	Orzeszkowej	0	0
104	65701	Ćwiklińskiej	0	0
105	65702	Ćwiklińskiej	0	0
106	55201	Brożka	0	0
107	11002	Agencja Kraków Wschód	0	0
108	55602	Korona	0	0
109	16202	Rondo Hipokratesa	0	0
110	35501	Biprostal	0	0
111	35502	Biprostal	0	0
112	14001	Miśnieńska	0	0
113	14002	Miśnieńska	0	0
114	82101	Plac Wszystkich Świętych	0	0
115	82102	Plac Wszystkich Świętych	0	0
116	83401	Pędzichów	0	0
117	34501	Oleandry	0	0
118	64701	Wlotowa	0	0
119	64702	Wlotowa	0	0
120	10101	Stella-Sawickiego 	0	0
121	81601	Św.Wawrzyńca	0	0
122	81602	Św.Wawrzyńca	0	0
123	10102	Stella-Sawickiego 	0	0
124	21702	Koksochemia	0	0
125	13601	Os.Zgody	0	0
126	34701	Cichy Kącik	0	0
127	64201	Powstańców Wielkopolskich	0	0
128	64202	Powstańców Wielkopolskich	0	0
129	81101	Francesco Nullo	0	0
130	81102	Francesco Nullo	0	0
131	61901	Zabłocie	0	0
132	10901	Blokowa	0	0
133	85201	Uniwersytet Ekonomiczny	0	0
134	85202	Uniwersytet Ekonomiczny	0	0
135	21203	Kopiec Wandy	0	0
136	12501	Wzgórza Krzesławickie 	0	0
137	38102	Dworzec Towarowy 	0	0
138	38103	Dworzec Towarowy	0	0
139	80601	Poczta Główna	0	0
140	80602	Poczta Główna	0	0
141	80603	Poczta Główna	0	0
142	52602	Grota-Roweckiego	0	0
143	56101	Solvay	0	0
144	76001	Dworzec Główny Zachód	0	0
145	12002	Kocmyrzowska 	0	0
146	52501	Kobierzyńska	0	0
147	80101	Dworzec Główny	0	0
148	80102	Dworzec Główny	0	0
149	80103	Dworzec Główny	0	0
150	67402	Lipska	0	0
151	11501	Nowohucka	0	0
152	11502	Nowohucka	0	0
153	16102	Dunikowskiego	0	0
154	21302	Brama nr 4	0	0
155	45301	Park Jordana NŻ	0	0
156	45302	Park Jordana NŻ	0	0
157	34601	Reymana NŻ	0	0
158	55601	Korona	0	0
160	74301	Borek Fałęcki I	0	0
161	38101	Dworzec Towarowy	0	0
162	58401	Kurdwanów	0	0
163	10502	Plac Centralny im.R.Reagana	0	0
164	10503	Plac Centralny im.R.Reagana	0	0
165	10505	Plac Centralny im.R.Reagana	0	0
166	29401	Klimeckiego	0	0
167	82701	Teatr Bagatela	0	0
168	82702	Teatr Bagatela	0	0
169	64301	Cmentarz Podgórski	0	0
170	10001	AWF 	0	0
171	35602	Uniwersytet Pedagogiczny	0	0
172	14101	Os.Złotego Wieku	0	0
173	14102	Os.Złotego Wieku	0	0
174	35801	Wesele	0	0
175	82201	Filharmonia	0	0
176	82202	Filharmonia	0	0
177	82203	Filharmonia	0	0
178	10202	Czyżyny 	0	0
179	64901	Prokocim Szpital	0	0
180	64801	Prokocim	0	0
181	64802	Prokocim	0	0
182	81701	Św. Gertrudy	0	0
183	56102	Solvay	0	0
184	30001	Komorowskiego	0	0
185	29402	Klimeckiego	0	0
186	21801	Pleszów	0	0
187	34602	Reymana NŻ	0	0
188	30002	Komorowskiego	0	0
189	64302	Cmentarz Podgórski	0	0
190	14301	Rondo Piastowskie	0	0
191	81201	Fabryczna	0	0
192	81202	Fabryczna	0	0
193	55603	Korona	0	0
194	85301	Rakowicka NŻ	0	0
195	85302	Rakowicka NŻ	0	0
196	81801	Wawel	0	0
197	21202	Kopiec Wandy	0	0
198	38201	Prądnicka	0	0
199	38202	Prądnicka	0	0
200	58302	Witosa	0	0
201	80701	Starowiślna	0	0
202	80702	Starowiślna	0	0
203	80703	Starowiślna	0	0
204	80704	Starowiślna	0	0
205	14401	Kleeberga	0	0
206	12101	Wańkowicza 	0	0
207	12102	Wańkowicza 	0	0
208	12001	Kocmyrzowska 	0	0
209	16201	Rondo Hipokratesa	0	0
210	80202	Rondo Mogilskie 	0	0
211	80203	Rondo Mogilskie	0	0
212	80204	Rondo Mogilskie	0	0
213	76002	Dworzec Główny Zachód	0	0
214	29301	Czerwone Maki	0	0
215	11601	Centralna	0	0
216	11602	Centralna	0	0
217	10703	Kombinat	0	0
218	50101	Most Grunwaldzki	0	0
219	55301	Łagiewniki	0	0
220	11101	Walcownia	0	0
221	16101	Dunikowskiego	0	0
222	83301	Basztowa LOT	0	0
223	83302	Basztowa LOT	0	0
224	83303	Basztowa LOT	0	0
225	21402	Jeżynowa	0	0
226	10601	Struga	0	0
227	10602	Struga	0	0
228	14701	Piasta Kołodzieja	0	0
229	52301	Kapelanka	0	0
230	35901	Balicka Wiadukt	0	0
231	34502	Oleandry	0	0
232	82801	Batorego	0	0
233	82802	Batorego	0	0
234	10801	Mrozowa	0	0
235	35902	Balicka Wiadukt	0	0
236	35702	Bronowice	0	0
237	35703	Bronowice	0	0
238	52601	Grota-Roweckiego	0	0
239	55302	Łagiewniki	0	0
240	10303	Rondo Czyżyńskie 	0	0
241	82301	Jubilat	0	0
242	82302	Jubilat	0	0
243	55701	Smolki	0	0
244	50102	Most Grunwaldzki	0	0
245	30102	Salwator	0	0
246	64902	Prokocim Szpital	0	0
247	52801	Lipińskiego	0	0
248	56201	Borek Fałęcki	0	0
249	81802	Wawel	0	0
250	52802	Lipińskiego	0	0
251	62701	Nowosądecka	0	0
252	64401	Dworcowa	0	0
253	64402	Dworcowa	0	0
254	29201	Chmieleniec	0	0
255	81301	Ofiar Dąbia	0	0
256	81302	Ofiar Dąbia	0	0
257	30103	Salwator	0	0
258	85401	Cmentarz Rakowicki	0	0
259	85402	Cmentarz Rakowicki	0	0
260	81903	Stradom	0	0
261	38301	Bratysławska	0	0
262	38302	Bratysławska	0	0
263	88901	Fort Mogiła	0	0
264	80801	Hala Targowa	0	0
265	80802	Hala Targowa	0	0
266	14402	Kleeberga	0	0
267	14801	Os.Piastów	0	0
268	88902	Fort Mogiła	0	0
269	12201	Wiadukty 	0	0
270	12202	Wiadukty 	0	0
271	13602	Os.Zgody	0	0
272	80301	Cystersów 	0	0
273	80302	Cystersów 	0	0
274	64101	Limanowskiego	0	0
275	29202	Chmieleniec	0	0
276	88501	M1 Al. Pokoju	0	0
277	88502	M1 Al. Pokoju	0	0
278	80201	Rondo Mogilskie	0	0
279	61902	Zabłocie	0	0
280	79801	Muzeum Lotnictwa 	0	0
281	79802	Muzeum Lotnictwa 	0	0
282	83901	Politechnika	0	0
283	83902	Politechnika	0	0
284	90101	Dworzec Główny Tunel 	0	0
285	83904	Politechnika 	0	0
286	11201	Kraków Arena Al. Pokoju	0	0
287	11202	Kraków Arena Al. Pokoju	0	0
288	83501	Nowy Kleparz	0	0
289	90102	Dworzec Główny Tunel 	0	0
290	87201	Orzeszkowej	0	0
291	14302	Rondo Piastowskie	0	0
292	19401	Elektromontaż	0	0
293	19402	Elektromontaż	0	0
294	10701	Kombinat	0	0
295	10702	Kombinat	0	0
296	80205	Rondo Mogilskie 	0	0
297	52701	Norymberska	0	0
298	13501	DH Wanda	0	0
299	82901	Plac Inwalidów	0	0
300	82902	Plac Inwalidów	0	0
301	55801	Rondo Matecznego	0	0
302	67802	Rzebika	0	0
303	10201	Czyżyny 	0	0
304	35802	Wesele	0	0
305	58301	Witosa	0	0
306	65501	Teligi	0	0
307	65502	Teligi	0	0
308	83402	Pędzichów	0	0
309	82401	Uniwersytet Jagielloński	0	0
310	82402	Uniwersytet Jagielloński	0	0
311	55202	Brożka	0	0
312	52201	Szwedzka	0	0
313	52202	Szwedzka	0	0
314	81901	Stradom	0	0
315	81902	Stradom	0	0
316	13502	DH Wanda	0	0
317	81904	Stradom	0	0
318	21201	Kopiec Wandy	0	0
319	64501	Kabel	0	0
320	64502	Kabel	0	0
321	63401	Piaski Nowe	0	0
322	81401	Dąbie	0	0
323	81402	Dąbie	0	0
324	21501	Brama nr 5	0	0
325	21502	Brama nr 5	0	0
326	67002	Kuklińskiego	0	0
159	11001	Agencja Kraków Wschód          	0	0
\.


--
-- Name: przystanki_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('przystanki_id_seq', 329, true);


--
-- Data for Name: przystanki_na_trasie; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY przystanki_na_trasie (id, linie_id, przystanki_id, nastepny, nr_na_lini) FROM stdin;
1977	75	136	78	0
1978	75	78	11	1
1979	75	11	270	2
1980	75	270	206	3
1981	75	206	208	4
1982	75	208	85	5
1983	75	85	22	6
1984	75	22	42	7
1985	75	42	40	8
1986	75	40	216	9
1987	75	216	152	10
1988	75	152	277	11
1989	75	277	287	12
1990	75	287	97	13
1991	75	97	323	14
1992	75	323	256	15
1993	75	256	192	16
1994	75	192	130	17
1995	75	130	73	18
1996	75	73	5	19
1997	75	5	265	20
1998	75	265	204	21
1999	75	204	140	22
2000	75	140	114	23
2001	75	114	175	24
2002	75	175	241	25
2003	75	241	184	26
2004	75	184	257	27
2005	76	245	188	0
2006	76	188	242	1
2007	76	242	176	2
2008	76	176	167	3
2009	76	167	223	4
2010	76	223	148	5
2011	76	148	75	6
2012	76	75	133	7
2013	76	133	194	8
2014	76	194	258	9
2015	77	39	105	0
2016	77	105	45	1
2017	77	45	307	2
2018	77	307	246	3
2019	77	246	181	4
2020	77	181	119	5
2021	77	119	60	6
2022	77	60	320	7
2023	77	320	253	8
2024	77	253	189	9
2025	77	189	128	10
2026	77	128	2	11
2027	77	2	122	12
2028	77	122	122	13
2029	77	122	201	14
2030	77	201	140	15
2031	77	140	149	16
2032	77	149	213	17
2033	77	213	282	18
2034	77	282	161	19
2035	77	161	198	20
2036	77	198	261	21
2037	77	261	88	22
2038	78	102	235	0
2039	78	235	304	1
2040	78	304	236	2
2041	78	236	31	3
2042	78	31	171	4
2043	78	171	111	5
2044	78	111	50	6
2045	78	50	300	7
2046	78	300	233	8
2047	78	233	61	9
2048	78	61	223	10
2049	78	223	148	11
2050	78	148	75	12
2051	78	75	210	13
2052	78	210	272	14
2053	78	272	14	15
2054	78	14	80	16
2055	78	80	280	17
2056	78	280	170	18
2057	78	170	120	19
2058	78	120	303	20
2059	78	303	43	21
2060	78	43	46	22
2061	78	46	24	23
2062	78	24	125	24
2063	78	125	165	25
2064	78	165	226	26
2065	78	226	294	27
2066	78	294	68	28
2067	78	68	293	29
2068	78	293	269	30
2069	78	269	10	31
2070	78	10	77	32
2071	78	77	136	33
2072	79	136	78	0
2073	79	78	11	1
2074	79	11	270	2
2075	79	270	206	3
2076	79	206	208	4
2077	79	208	85	5
2078	79	85	22	6
2079	79	22	42	7
2080	79	42	41	8
2081	79	41	178	9
2082	79	178	123	10
2083	79	123	74	11
2084	79	74	281	12
2085	79	281	81	13
2086	79	81	15	14
2087	79	15	273	15
2088	79	273	296	16
2089	79	296	289	17
2090	79	289	83	18
2091	79	83	161	19
2092	79	161	198	20
2093	79	198	261	21
2094	79	261	88	22
2095	80	248	13	0
2096	80	13	183	1
2097	80	183	93	2
2098	80	93	239	3
2099	80	239	64	4
2100	80	64	28	5
2101	80	28	69	6
2102	80	69	158	7
2103	80	158	56	8
2104	80	56	317	9
2105	80	317	196	10
2106	80	196	182	11
2107	80	182	114	12
2108	80	114	175	13
2109	80	175	167	14
2110	80	167	232	15
2111	80	232	299	16
2112	80	299	49	17
2113	80	49	110	18
2114	80	110	70	19
2115	80	70	27	20
2116	80	27	237	21
2117	80	237	174	22
2118	80	174	230	23
2119	80	230	102	24
2120	81	51	113	0
2121	81	113	173	1
2122	81	173	291	2
2123	81	291	153	3
2124	81	153	109	4
2125	81	109	316	5
2126	81	316	22	6
2127	81	22	42	7
2128	81	42	40	8
2129	81	40	178	9
2130	81	178	123	10
2131	81	123	74	11
2132	81	74	281	12
2133	81	281	81	13
2134	81	81	15	14
2135	81	15	273	15
2136	81	273	211	16
2137	81	211	5	17
2138	81	5	265	18
2139	81	265	204	19
2140	81	204	63	20
2141	81	63	121	21
2142	81	121	1	22
2143	81	1	127	23
2144	81	127	169	24
2145	81	169	252	25
2146	81	252	319	26
2147	81	319	59	27
2148	81	59	118	28
2149	81	118	180	29
2150	81	180	179	30
2151	81	179	306	31
2152	81	306	44	32
2153	81	44	104	33
2154	81	104	39	34
2155	82	248	13	0
2156	82	13	183	1
2157	82	183	93	2
2158	82	93	239	3
2159	82	239	64	4
2160	82	64	28	5
2161	82	28	69	6
2162	82	69	158	7
2163	82	158	56	8
2164	82	56	317	9
2165	82	317	196	10
2166	82	196	141	11
2167	82	141	149	12
2168	82	149	75	13
2169	82	75	210	14
2170	82	210	272	15
2171	82	272	14	16
2172	82	14	80	17
2173	82	80	280	18
2174	82	280	170	19
2175	82	170	120	20
2176	82	120	303	21
2177	82	303	43	22
2178	82	43	46	23
2179	82	46	24	24
2180	82	24	125	25
2181	82	125	165	26
2182	82	165	226	27
2183	82	226	294	28
2184	82	294	135	29
2185	82	135	263	30
2186	82	263	17	31
2187	82	17	95	32
2188	82	95	324	33
2189	82	324	66	34
2190	82	66	101	35
2191	82	101	186	36
2192	83	102	235	0
2193	83	235	304	1
2194	83	304	236	2
2195	83	236	31	3
2196	83	31	171	4
2197	83	171	111	5
2198	83	111	50	6
2199	83	50	300	7
2200	83	300	233	8
2201	83	233	61	9
2202	83	61	177	10
2203	83	177	115	11
2204	83	115	79	12
2205	83	79	249	13
2206	83	249	315	14
2207	83	315	55	15
2208	83	55	193	16
2209	83	193	274	17
2210	83	274	127	18
2211	83	127	169	19
2212	83	169	252	20
2213	83	252	319	21
2214	83	319	59	22
2215	83	59	118	23
2216	83	118	180	24
2217	83	180	179	25
2218	83	179	306	26
2219	83	306	44	27
2220	83	44	104	28
2221	83	104	39	29
2222	84	51	113	0
2223	84	113	173	1
2224	84	173	291	2
2225	84	291	153	3
2226	84	153	109	4
2227	84	109	316	5
2228	84	316	22	6
2229	84	22	42	7
2230	84	42	40	8
2231	84	40	216	9
2232	84	216	152	10
2233	84	152	277	11
2234	84	277	287	12
2235	84	287	97	13
2236	84	97	323	14
2237	84	323	256	15
2238	84	256	192	16
2239	84	192	130	17
2240	84	130	73	18
2241	84	73	5	19
2242	84	5	212	20
2243	84	212	94	21
2244	84	94	147	22
2245	84	147	222	23
2246	84	222	168	24
2247	84	168	232	25
2248	84	232	299	26
2249	84	299	49	27
2250	84	49	110	28
2251	84	110	70	29
2252	84	70	27	30
2253	84	27	20	31
2254	85	51	113	0
2255	85	113	173	1
2256	85	173	291	2
2257	85	291	153	3
2258	85	153	109	4
2259	85	109	316	5
2260	85	316	24	6
2261	85	24	125	7
2262	85	125	165	8
2263	85	165	226	9
2264	85	226	294	10
2265	85	294	135	11
2266	92	162	200	0
2267	92	200	16	1
2268	92	16	71	2
2269	92	71	57	3
2270	92	57	62	4
2271	92	62	320	5
2272	92	320	253	6
2273	92	253	189	7
2274	92	189	128	8
2275	92	128	2	9
2276	92	2	122	10
2277	92	122	38	11
2278	92	38	203	12
2279	92	203	264	13
2280	92	264	6	14
2281	92	6	296	15
2282	92	296	289	16
2283	92	289	83	17
2284	92	83	161	18
2285	92	161	198	19
2286	92	198	261	20
2287	92	261	88	21
2288	86	214	275	0
2289	86	275	18	1
2290	86	18	54	2
2291	86	54	92	3
2292	86	92	142	4
2293	86	142	250	5
2294	86	250	90	6
2295	86	90	33	7
2296	86	33	52	8
2297	86	52	313	9
2298	86	313	244	10
2299	86	244	103	11
2300	86	103	314	12
2301	86	314	196	13
2302	86	196	182	14
2303	86	182	114	15
2304	86	114	175	16
2305	86	175	167	17
2306	86	167	223	18
2307	86	223	116	19
2308	86	116	288	20
2309	86	288	161	21
2310	86	161	198	22
2311	86	198	261	23
2312	86	261	88	24
2313	87	126	187	0
2314	87	187	156	1
2315	87	156	231	2
2316	87	231	47	3
2317	87	47	310	4
2318	87	310	167	5
2319	87	167	223	6
2320	87	223	148	7
2321	87	148	75	8
2322	87	75	211	9
2323	87	211	7	10
2324	87	7	131	11
2325	87	131	166	12
2326	87	166	58	13
2327	87	58	25	14
2328	87	25	48	15
2329	87	48	84	16
2330	87	84	89	17
2331	88	267	98	0
2332	88	98	266	1
2333	88	266	153	2
2334	88	153	109	3
2335	88	109	316	4
2336	88	316	24	5
2337	88	24	125	6
2338	88	125	165	7
2339	88	165	226	8
2340	88	226	294	9
2341	88	294	318	10
2342	88	318	263	11
2343	88	263	17	12
2344	88	17	95	13
2345	88	95	324	14
2346	88	324	66	15
2347	88	66	101	16
2348	88	101	186	17
2349	89	248	13	0
2350	89	13	183	1
2351	89	183	93	2
2352	89	93	8	3
2353	89	8	311	4
2354	89	311	3	5
2355	89	3	90	6
2356	89	90	33	7
2357	89	33	52	8
2358	89	52	313	9
2359	89	313	244	10
2360	89	244	103	11
2361	89	103	314	12
2362	89	314	203	13
2363	89	203	264	14
2364	89	264	4	15
2365	89	4	72	16
2366	89	72	129	17
2367	89	129	191	18
2368	89	191	255	19
2369	89	255	322	20
2370	89	322	96	21
2371	89	96	286	22
2372	89	286	276	23
2373	89	276	151	24
2374	89	151	215	25
2375	89	215	240	26
2376	89	240	46	27
2377	89	46	24	28
2378	89	24	125	29
2379	89	125	165	30
2380	89	165	226	31
2381	89	226	294	32
2382	89	294	234	33
2383	89	234	132	34
2384	89	132	159	35
2385	89	159	220	36
2386	90	39	105	0
2387	90	105	45	1
2388	90	45	307	2
2389	90	307	246	3
2390	90	246	181	4
2391	90	181	119	5
2392	90	119	60	6
2393	90	60	320	7
2394	90	320	253	8
2395	90	253	189	9
2396	90	189	128	10
2397	90	128	82	11
2398	90	82	108	12
2399	90	108	243	13
2400	90	243	301	14
2401	90	301	35	15
2402	90	35	219	16
2403	90	219	8	17
2404	90	8	311	18
2405	90	311	3	19
2406	90	3	247	20
2407	90	247	238	21
2408	90	238	297	22
2409	90	297	37	23
2410	90	37	12	24
2411	90	12	254	25
2412	90	254	214	26
2413	91	162	200	0
2414	91	200	16	1
2415	91	16	71	2
2416	91	71	57	3
2417	91	57	62	4
2418	91	62	320	5
2419	91	320	253	6
2420	91	253	189	7
2421	91	189	128	8
2422	91	128	2	9
2423	91	2	122	10
2424	91	122	38	11
2425	91	38	201	12
2426	91	201	140	13
2427	91	140	149	14
2428	91	149	222	15
2429	91	222	168	16
2430	91	168	232	17
2431	91	232	299	18
2432	91	299	49	19
2433	91	49	110	20
2434	91	110	70	21
2435	91	70	27	22
2436	91	27	20	23
2437	93	214	275	0
2438	93	275	18	1
2439	93	18	54	2
2440	93	54	92	3
2441	93	92	142	4
2442	93	142	250	5
2443	93	250	90	6
2444	93	90	33	7
2445	93	33	52	8
2446	93	52	313	9
2447	93	313	244	10
2448	93	244	103	11
2449	93	103	314	12
2450	93	314	201	13
2451	93	201	140	14
2452	93	140	149	15
2453	93	149	75	16
2454	93	75	210	17
2455	93	210	272	18
2456	93	272	14	19
2457	93	14	80	20
2458	93	80	280	21
2459	93	280	170	22
2460	93	170	120	23
2461	93	120	303	24
2462	93	303	43	25
2463	93	43	46	26
2464	93	46	21	27
2465	93	21	298	28
2466	93	298	209	29
2467	93	209	221	30
2468	93	221	205	31
2469	93	205	228	32
2470	93	228	267	33
2471	94	245	188	0
2472	94	188	242	1
2473	94	242	176	2
2474	94	176	115	3
2475	94	115	141	4
2476	94	141	203	5
2477	94	203	264	6
2478	94	264	4	7
2479	94	4	72	8
2480	94	72	129	9
2481	94	129	191	10
2482	94	191	255	11
2483	94	255	322	12
2484	94	322	96	13
2485	94	96	286	14
2486	94	286	276	15
2487	94	276	151	16
2488	94	151	215	17
2489	94	215	41	18
2490	94	41	46	19
2491	94	46	23	20
2492	94	23	87	21
2493	94	87	145	22
2494	94	145	207	23
2495	94	207	269	24
2496	94	269	10	25
2497	94	10	77	26
2498	94	77	136	27
2499	95	259	195	0
2500	95	195	134	1
2501	95	134	76	2
2502	95	76	147	3
2503	95	147	222	4
2504	95	222	168	5
2505	95	168	177	6
2506	95	177	241	7
2507	95	241	184	8
2508	95	184	257	9
2509	96	88	262	0
2510	96	262	199	1
2511	96	199	138	2
2512	96	138	283	3
2513	96	283	144	4
2514	96	144	147	5
2515	96	147	139	6
2516	96	139	202	7
2517	96	202	63	8
2518	96	63	121	9
2519	96	121	1	10
2520	96	1	127	11
2521	96	127	169	12
2522	96	169	252	13
2523	96	252	319	14
2524	96	319	59	15
2525	96	59	118	16
2526	96	118	180	17
2527	96	180	179	18
2528	96	179	306	19
2529	96	306	44	20
2530	96	44	104	21
2531	96	104	39	22
2532	97	136	78	0
2533	97	78	11	1
2534	97	11	270	2
2535	97	270	292	3
2536	97	292	65	4
2537	97	65	295	5
2538	97	295	227	6
2539	97	227	163	7
2540	97	163	271	8
2541	97	271	22	9
2542	97	22	42	10
2543	97	42	40	11
2544	97	40	178	12
2545	97	178	123	13
2546	97	123	74	14
2547	97	74	281	15
2548	97	281	81	16
2549	97	81	15	17
2550	97	15	273	18
2551	97	273	211	19
2552	97	211	94	20
2553	97	94	147	21
2554	97	147	222	22
2555	97	222	168	23
2556	97	168	232	24
2557	97	232	299	25
2558	97	299	49	26
2559	97	49	110	27
2560	97	110	70	28
2561	97	70	27	29
2562	97	27	237	30
2563	97	237	174	31
2564	97	174	230	32
2565	97	230	102	33
2566	98	88	262	0
2567	98	262	199	1
2568	98	199	137	2
2569	98	137	285	3
2570	98	285	284	4
2571	98	284	210	5
2572	98	210	272	6
2573	98	272	14	7
2574	98	14	80	8
2575	98	80	280	9
2576	98	280	170	10
2577	98	170	120	11
2578	98	120	303	12
2579	98	303	240	13
2580	98	240	46	14
2581	98	46	23	15
2582	98	23	86	16
2583	98	86	145	17
2584	98	145	207	18
2585	98	207	269	19
2586	98	269	10	20
2587	98	10	77	21
2588	98	77	136	22
2589	99	102	235	0
2590	99	235	304	1
2591	99	304	236	2
2592	99	236	31	3
2593	99	31	171	4
2594	99	171	111	5
2595	99	111	50	6
2596	99	50	300	7
2597	99	300	233	8
2598	99	233	61	9
2599	99	61	177	10
2600	99	177	115	11
2601	99	115	79	12
2602	99	79	249	13
2603	99	249	315	14
2604	99	315	55	15
2605	99	55	193	16
2606	99	193	243	17
2607	99	243	301	18
2608	99	301	35	19
2609	99	35	219	20
2610	99	219	91	21
2611	99	91	143	22
2612	99	143	160	23
2613	99	160	248	24
2614	100	39	105	0
2615	100	105	45	1
2616	100	45	307	2
2617	100	307	246	3
2618	100	246	181	4
2619	100	181	119	5
2620	100	119	60	6
2621	100	60	320	7
2622	100	320	253	8
2623	100	253	189	9
2624	100	189	128	10
2625	100	128	2	11
2626	100	2	122	12
2627	100	122	38	13
2628	100	38	203	14
2629	100	203	264	15
2630	100	264	6	16
2631	100	6	210	17
2632	100	210	272	18
2633	100	272	14	19
2634	100	14	80	20
2635	100	80	280	21
2636	100	280	170	22
2637	100	170	120	23
2638	100	120	303	24
2639	100	303	43	25
2640	100	43	46	26
2641	100	46	21	27
2642	100	21	298	28
2643	100	298	209	29
2644	100	209	221	30
2645	100	221	190	31
2646	100	190	172	32
2647	100	172	112	33
2648	100	112	51	34
2649	101	186	124	0
2650	101	124	67	1
2651	101	67	325	2
2652	101	325	225	3
2653	101	225	154	4
2654	101	154	268	5
2655	101	268	197	6
2656	101	197	217	7
2657	101	217	227	8
2658	101	227	164	9
2659	101	164	271	10
2660	101	271	22	11
2661	101	22	42	12
2662	101	42	41	13
2663	101	41	178	14
2664	101	178	123	15
2665	101	123	74	16
2666	101	74	281	17
2667	101	281	81	18
2668	101	81	15	19
2669	101	15	273	20
2670	101	273	278	21
2671	101	278	94	22
2672	101	94	147	23
2673	101	147	139	24
2674	101	139	79	25
2675	101	79	249	26
2676	101	249	315	27
2677	101	315	55	28
2678	101	55	193	29
2679	101	193	243	30
2680	101	243	301	31
2681	101	301	35	32
2682	101	35	219	33
2683	101	219	91	34
2684	101	91	143	35
2685	101	143	160	36
2686	102	39	105	0
2687	102	105	45	1
2688	102	45	307	2
2689	102	307	246	3
2690	102	246	181	4
2691	102	181	119	5
2692	102	119	60	6
2693	102	60	320	7
2694	102	320	253	8
2695	102	253	189	9
2696	102	189	128	10
2697	102	128	82	11
2698	102	82	108	12
2699	102	108	56	13
2700	102	56	317	14
2701	102	317	196	15
2702	102	196	182	16
2703	102	182	114	17
2704	102	114	175	18
2705	102	175	167	19
2706	102	167	232	20
2707	102	232	299	21
2708	102	299	49	22
2709	102	49	110	23
2710	102	110	70	24
2711	102	70	27	25
2712	102	27	237	26
2713	102	237	174	27
2714	102	174	230	28
2715	102	230	102	29
2716	103	20	31	0
2717	103	31	171	1
2718	103	171	111	2
2719	103	111	50	3
2720	103	50	300	4
2721	103	300	233	5
2722	103	233	61	6
2723	103	61	223	7
2724	103	223	148	8
2725	103	148	75	9
2726	103	75	211	10
2727	103	211	4	11
2728	103	4	72	12
2729	103	72	129	13
2730	103	129	191	14
2731	103	191	255	15
2732	103	255	322	16
2733	103	322	96	17
2734	103	96	286	18
2735	103	286	276	19
2736	103	276	151	20
2737	103	151	215	21
2738	103	215	41	22
2739	103	41	46	23
2740	103	46	21	24
2741	103	21	298	25
2742	103	298	209	26
2743	103	209	221	27
2744	103	221	190	28
2745	103	190	172	29
2746	103	172	112	30
2747	103	112	51	31
2748	104	197	217	0
2749	104	217	227	1
2750	104	227	163	2
2751	104	163	271	3
2752	104	271	21	4
2753	104	21	298	5
2754	104	298	209	6
2755	104	209	221	7
2756	104	221	190	8
2757	104	190	172	9
2758	104	172	112	10
2759	104	112	51	11
2760	111	88	262	0
2761	111	262	199	1
2762	111	199	137	2
2763	111	137	285	3
2764	111	285	284	4
2765	111	284	211	5
2766	111	211	5	6
2767	111	5	265	7
2768	111	265	204	8
2769	111	204	63	9
2770	111	63	121	10
2771	111	121	1	11
2772	111	1	127	12
2773	111	127	169	13
2774	111	169	252	14
2775	111	252	319	15
2776	111	319	30	16
2777	111	30	53	17
2778	111	53	321	18
2779	111	321	251	19
2780	111	251	305	20
2781	111	305	162	21
2782	105	88	262	0
2783	105	262	199	1
2784	105	199	138	2
2785	105	138	34	3
2786	105	34	308	4
2787	105	308	224	5
2788	105	224	168	6
2789	105	168	177	7
2790	105	177	115	8
2791	105	115	79	9
2792	105	79	249	10
2793	105	249	315	11
2794	105	315	290	12
2795	105	290	218	13
2796	105	218	312	14
2797	105	312	229	15
2798	105	229	32	16
2799	105	32	146	17
2800	105	146	247	18
2801	105	247	238	19
2802	105	238	297	20
2803	105	297	37	21
2804	105	37	12	22
2805	105	12	254	23
2806	105	254	214	24
2807	106	89	302	0
2808	106	302	150	1
2809	106	150	26	2
2810	106	26	326	3
2811	106	326	185	4
2812	106	185	279	5
2813	106	279	6	6
2814	106	6	212	7
2815	106	212	94	8
2816	106	94	147	9
2817	106	147	222	10
2818	106	222	168	11
2819	106	168	309	12
2820	106	309	19	13
2821	106	19	117	14
2822	106	117	155	15
2823	106	155	157	16
2824	106	157	126	17
2825	107	186	124	0
2826	107	124	67	1
2827	107	67	325	2
2828	107	325	225	3
2829	107	225	154	4
2830	107	154	268	5
2831	107	268	197	6
2832	107	197	217	7
2833	107	217	227	8
2834	107	227	163	9
2835	107	163	271	10
2836	107	271	21	11
2837	107	21	298	12
2838	107	298	209	13
2839	107	209	221	14
2840	107	221	205	15
2841	107	205	228	16
2842	107	228	267	17
2843	108	220	107	0
2844	108	107	99	1
2845	108	99	9	2
2846	108	9	295	3
2847	108	295	227	4
2848	108	227	163	5
2849	108	163	271	6
2850	108	271	22	7
2851	108	22	42	8
2852	108	42	43	9
2853	108	43	216	10
2854	108	216	152	11
2855	108	152	277	12
2856	108	277	287	13
2857	108	287	97	14
2858	108	97	323	15
2859	108	323	256	16
2860	108	256	192	17
2861	108	192	130	18
2862	108	130	73	19
2863	108	73	5	20
2864	108	5	265	21
2865	108	265	204	22
2866	108	204	260	23
2867	108	260	290	24
2868	108	290	218	25
2869	108	218	312	26
2870	108	312	229	27
2871	108	229	32	28
2872	108	32	146	29
2873	108	146	29	30
2874	108	29	106	31
2875	108	106	36	32
2876	108	36	91	33
2877	108	91	143	34
2878	108	143	160	35
2879	108	160	248	36
2880	109	214	275	0
2881	109	275	18	1
2882	109	18	100	2
2883	109	100	92	3
2884	109	92	142	4
2885	109	142	250	5
2886	109	250	29	6
2887	109	29	106	7
2888	109	106	36	8
2889	109	36	239	9
2890	109	239	64	10
2891	109	64	28	11
2892	109	28	69	12
2893	109	69	158	13
2894	109	158	274	14
2895	109	274	127	15
2896	109	127	169	16
2897	109	169	252	17
2898	109	252	319	18
2899	109	319	59	19
2900	109	59	118	20
2901	109	118	180	21
2902	109	180	179	22
2903	109	179	306	23
2904	109	306	44	24
2905	109	44	104	25
2906	109	104	39	26
2907	110	20	31	0
2908	110	31	171	1
2909	110	171	111	2
2910	110	111	50	3
2911	110	50	300	4
2912	110	300	232	5
2913	110	232	61	6
2914	110	61	223	7
2915	110	223	148	8
2916	110	148	139	9
2917	110	139	202	10
2918	110	202	63	11
2919	110	63	121	12
2920	110	121	1	13
2921	110	1	127	14
2922	110	127	169	15
2923	110	169	252	16
2924	110	252	319	17
2925	110	319	30	18
2926	110	30	53	19
2927	110	53	321	20
2928	110	321	251	21
2929	110	251	305	22
2930	110	305	162	23
2931	112	267	98	0
2932	112	98	266	1
2933	112	266	153	2
2934	112	153	109	3
2935	112	109	316	4
2936	112	316	22	5
2937	112	22	42	6
2938	112	42	40	7
2939	112	40	178	8
2940	112	178	123	9
2941	112	123	74	10
2942	112	74	281	11
2943	112	281	81	12
2944	112	81	15	13
2945	112	15	273	14
2946	112	273	278	15
2947	112	278	94	16
2948	112	94	147	17
2949	112	147	139	18
2950	112	139	202	19
2951	112	202	260	20
2952	112	260	290	21
2953	112	290	218	22
2954	112	218	312	23
2955	112	312	229	24
2956	112	229	32	25
2957	112	32	146	26
2958	112	146	247	27
2959	112	247	238	28
2960	112	238	297	29
2961	112	297	37	30
2962	112	37	12	31
2963	112	12	254	32
2964	112	254	214	33
3028	124	136	78	0
3029	124	78	11	1
3030	124	11	270	2
3031	124	270	206	3
\.


--
-- Name: przystanki_na_trasie_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('przystanki_na_trasie_id_seq', 3031, true);


--
-- Name: seq_id; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('seq_id', 10, false);


--
-- Data for Name: skargi; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY skargi (id, kierowcy_id, tresc) FROM stdin;
5	108	Nie podjechał na przystanek
\.


--
-- Name: skargi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('skargi_id_seq', 5, true);


--
-- Data for Name: status; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY status (status, komunikat) FROM stdin;
\.


--
-- Data for Name: time2; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY time2 (x, y) FROM stdin;
\.


--
-- Data for Name: tramwaje; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY tramwaje (id, zajezdnia_id, numer, marka, sprawny) FROM stdin;
1	1	20156	105N/Na	t
2	1	20157	105N/Na	t
3	1	20158	105N/Na	t
4	1	20159	105N/Na	t
5	1	20160	105N/Na	t
6	1	20161	105N/Na	t
7	1	20162	105N/Na	t
8	1	20163	105N/Na	t
9	1	20164	105N/Na	t
10	1	20165	105N/Na	t
11	1	20166	105N/Na	t
12	1	20167	105N/Na	t
13	1	20168	105N/Na	t
14	1	20169	105N/Na	t
15	1	20170	105N/Na	t
16	1	20171	105N/Na	t
17	1	20172	105N/Na	t
18	1	20173	105N/Na	t
19	1	20174	105N/Na	t
20	1	20175	105N/Na	t
21	1	20176	105N/Na	t
22	1	20177	105N/Na	t
23	1	20178	105N/Na	t
24	1	20179	105N/Na	t
25	1	20180	105N/Na	t
26	1	20181	105N/Na	t
27	1	20182	105N/Na	t
28	1	20183	105N/Na	t
29	1	20184	105N/Na	t
30	1	20185	105N/Na	t
31	1	20186	105N/Na	t
32	1	20187	105N/Na	t
33	1	20188	105N/Na	t
34	1	20189	105N/Na	t
35	1	20190	105N/Na	t
36	1	20191	105N/Na	t
37	1	20192	105N/Na	t
38	1	20193	105N/Na	t
39	1	20194	105N/Na	t
40	1	20195	105N/Na	t
41	1	20196	105N/Na	t
42	1	20197	105N/Na	t
43	1	20198	105N/Na	t
44	1	20199	105N/Na	t
45	1	20200	105N/Na	t
46	1	20201	105N/Na	t
47	1	20202	105N/Na	t
48	1	20203	105N/Na	t
49	1	20204	105N/Na	t
50	1	20205	105N/Na	t
51	1	20206	105N/Na	t
52	1	20207	105N/Na	t
53	1	20208	105N/Na	t
54	1	20209	105N/Na	t
55	1	20210	105N/Na	t
56	1	20211	105N/Na	t
57	1	20212	105N/Na	t
58	1	20213	105N/Na	t
59	1	20214	105N/Na	t
60	1	20215	105N/Na	t
61	1	20216	105N/Na	t
62	1	20217	105N/Na	t
63	1	20218	105N/Na	t
64	1	20219	105N/Na	t
65	1	20220	105N/Na	t
66	1	20221	105N/Na	t
67	1	20222	105N/Na	t
68	1	20223	105N/Na	t
69	1	20224	105N/Na	t
70	1	20225	105N/Na	t
71	1	20226	105N/Na	t
72	1	20227	105N/Na	t
73	1	20228	105N/Na	t
74	1	20229	105N/Na	t
75	1	20230	105N/Na	t
76	1	20231	105N/Na	t
77	1	20232	105N/Na	t
78	1	20233	105N/Na	t
79	1	20234	105N/Na	t
80	1	20235	105N/Na	t
81	1	20236	105N/Na	t
82	1	20237	105N/Na	t
83	1	20238	105N/Na	t
84	1	20239	105N/Na	t
85	1	20240	105N/Na	t
86	1	20241	105N/Na	t
87	1	20242	105N/Na	t
88	1	20243	105N/Na	t
89	1	20244	105N/Na	t
90	1	20245	105N/Na	t
91	1	20246	105N/Na	t
92	1	20247	105N/Na	t
93	1	20248	105N/Na	t
94	2	20356	126N Nevelo	t
95	1	20556	2014N Krakowiak	t
96	1	20557	2014N Krakowiak	t
97	1	20558	2014N Krakowiak	t
98	1	20559	2014N Krakowiak	t
99	1	20560	2014N Krakowiak	t
100	1	20561	2014N Krakowiak	t
101	1	20562	2014N Krakowiak	t
102	1	20563	2014N Krakowiak	t
103	1	20564	2014N Krakowiak	t
104	1	20565	2014N Krakowiak	t
105	1	20566	2014N Krakowiak	t
106	1	20567	2014N Krakowiak	t
107	1	20568	2014N Krakowiak	t
108	1	20569	2014N Krakowiak	t
109	1	20570	2014N Krakowiak	t
110	1	20571	2014N Krakowiak	t
111	1	20572	2014N Krakowiak	t
112	1	20573	2014N Krakowiak	t
113	1	20574	2014N Krakowiak	t
114	1	20575	2014N Krakowiak	t
115	1	20576	2014N Krakowiak	t
116	1	20577	2014N Krakowiak	t
117	1	20578	2014N Krakowiak	t
118	1	20579	2014N Krakowiak	t
119	1	20580	2014N Krakowiak	t
120	1	20581	2014N Krakowiak	t
121	1	20582	2014N Krakowiak	t
122	1	20583	2014N Krakowiak	t
123	1	20584	2014N Krakowiak	t
124	1	20585	2014N Krakowiak	t
125	1	20586	2014N Krakowiak	t
126	1	20587	2014N Krakowiak	t
127	1	20588	2014N Krakowiak	t
128	1	20589	2014N Krakowiak	t
129	1	20590	2014N Krakowiak	t
130	1	20591	2014N Krakowiak	t
131	2	20756	405N	t
132	1	20956	C3	t
133	1	20957	C3	t
134	1	20958	C3	t
135	1	20959	C3	t
136	1	20960	C3	t
137	1	20961	C3	t
138	1	20962	C3	t
139	1	20963	C3	t
140	1	20964	C3	t
141	1	20965	C3	t
142	1	20966	C3	t
143	1	20967	C3	t
144	1	20968	C3	t
145	1	20969	C3	t
146	1	20970	C3	t
147	1	20971	C3	t
148	1	20972	C3	t
149	1	20973	C3	t
150	1	20974	C3	t
151	1	20975	C3	t
152	1	20976	C3	t
153	1	20977	C3	t
154	1	20978	C3	t
155	1	20979	C3	t
156	1	20980	C3	t
157	1	20981	C3	t
158	1	20982	C3	t
159	1	20983	C3	t
160	1	20984	C3	t
161	1	20985	C3	t
162	1	20986	C3	t
163	1	20987	C3	t
164	1	20988	C3	t
165	1	20989	C3	t
166	1	20990	C3	t
167	1	20991	C3	t
168	1	20992	C3	t
169	1	20993	C3	t
170	1	20994	C3	t
171	1	20995	C3	t
172	1	20996	C3	t
173	1	20997	C3	t
174	1	20998	C3	t
175	1	20999	C3	t
176	1	21000	C3	t
177	1	21001	C3	t
178	1	21002	C3	t
179	1	21003	C3	t
180	1	21004	C3	t
181	1	21005	C3	t
182	1	21006	C3	t
183	1	21007	C3	t
184	1	21008	C3	t
185	1	21009	C3	t
186	1	21010	C3	t
187	1	21011	C3	t
188	1	21012	C3	t
189	1	21013	C3	t
190	1	21014	C3	t
191	1	21015	C3	t
192	1	21016	C3	t
193	1	21017	C3	t
194	1	21018	C3	t
195	1	21019	C3	t
196	2	21156	E1	t
197	2	21157	E1	t
198	2	21158	E1	t
199	2	21159	E1	t
200	2	21160	E1	t
201	2	21161	E1	t
202	2	21162	E1	t
203	2	21163	E1	t
204	2	21164	E1	t
205	2	21165	E1	t
206	2	21166	E1	t
207	2	21167	E1	t
208	2	21168	E1	t
209	2	21169	E1	t
210	2	21170	E1	t
211	2	21171	E1	t
212	2	21172	E1	t
213	2	21173	E1	t
214	2	21174	E1	t
215	2	21175	E1	t
216	2	21176	E1	t
217	2	21177	E1	t
218	2	21178	E1	t
219	2	21179	E1	t
220	2	21180	E1	t
221	2	21181	E1	t
222	2	21182	E1	t
223	2	21183	E1	t
224	2	21184	E1	t
225	2	21185	E1	t
226	2	21186	E1	t
227	2	21187	E1	t
228	2	21188	E1	t
229	2	21189	E1	t
230	2	21190	E1	t
231	2	21191	E1	t
232	2	21192	E1	t
233	2	21193	E1	t
234	2	21194	E1	t
235	2	21195	E1	t
236	2	21196	E1	t
237	2	21197	E1	t
238	2	21198	E1	t
239	2	21199	E1	t
240	2	21200	E1	t
241	2	21201	E1	t
242	2	21202	E1	t
243	2	21203	E1	t
244	2	21204	E1	t
245	2	21205	E1	t
246	2	21206	E1	t
247	2	21207	E1	t
248	2	21208	E1	t
249	2	21209	E1	t
250	2	21210	E1	t
251	2	21211	E1	t
252	2	21212	E1	t
253	2	21213	E1	t
254	2	21214	E1	t
255	2	21215	E1	t
256	2	21216	E1	t
257	2	21217	E1	t
258	2	21218	E1	t
259	2	21219	E1	t
260	2	21220	E1	t
261	2	21221	E1	t
262	2	21222	E1	t
263	2	21223	E1	t
264	2	21224	E1	t
265	2	21225	E1	t
266	2	21226	E1	t
267	2	21227	E1	t
268	2	21228	E1	t
269	2	21229	E1	t
270	1	21356	EU8N	t
271	1	21357	EU8N	t
272	1	21358	EU8N	t
273	1	21359	EU8N	t
274	1	21360	EU8N	t
275	1	21361	EU8N	t
276	1	21362	EU8N	t
277	1	21363	EU8N	t
278	1	21364	EU8N	t
279	1	21365	EU8N	t
280	1	21366	EU8N	t
281	1	21367	EU8N	t
282	1	21368	EU8N	t
283	1	21369	EU8N	t
284	1	21370	EU8N	t
285	1	21371	EU8N	t
286	1	21372	EU8N	t
287	1	21373	EU8N	t
288	1	21374	EU8N	t
289	1	21375	EU8N	t
290	1	21376	EU8N	t
291	1	21377	EU8N	t
292	1	21378	EU8N	t
293	1	21379	EU8N	t
294	1	21380	EU8N	t
295	1	21381	EU8N	t
296	1	21382	EU8N	t
297	1	21383	EU8N	t
298	1	21384	EU8N	t
299	1	21385	EU8N	t
300	1	21386	EU8N	t
301	1	21387	EU8N	t
302	1	21388	EU8N	t
303	1	21389	EU8N	t
304	2	21556	GT8C	t
305	1	21756	GT8S	t
306	1	21757	GT8S	t
307	1	21758	GT8S	t
308	1	21759	GT8S	t
309	1	21760	GT8S	t
310	1	21761	GT8S	t
311	1	21762	GT8S	t
312	1	21763	GT8S	t
313	1	21764	GT8S	t
314	1	21765	GT8S	t
315	1	21766	GT8S	t
316	1	21767	GT8S	t
317	1	21768	GT8S	t
318	1	21769	GT8S	t
319	1	21770	GT8S	t
320	1	21771	GT8S	t
321	1	21772	GT8S	t
322	1	21773	GT8S	t
323	1	21774	GT8S	t
324	1	21775	GT8S	t
325	1	21776	GT8S	t
326	1	21777	GT8S	t
327	1	21778	GT8S	t
328	1	21779	GT8S	t
329	1	21780	GT8S	t
330	1	21781	GT8S	t
331	2	21956	N8S	t
332	2	21957	N8S	t
333	2	21958	N8S	t
334	2	21959	N8S	t
335	2	21960	N8S	t
336	2	21961	N8S	t
337	2	21962	N8S	t
338	2	21963	N8S	t
339	2	21964	N8S	t
340	2	21965	N8S	t
341	2	21966	N8S	t
342	2	21967	N8S	t
343	1	22156	NGT6	t
344	1	22157	NGT6	t
345	1	22158	NGT6	t
346	1	22159	NGT6	t
347	1	22160	NGT6	t
348	1	22161	NGT6	t
349	1	22162	NGT6	t
350	1	22163	NGT6	t
351	1	22164	NGT6	t
352	1	22165	NGT6	t
353	1	22166	NGT6	t
354	1	22167	NGT6	t
355	1	22168	NGT6	t
356	1	22169	NGT6	t
357	1	22170	NGT6	t
358	1	22171	NGT6	t
359	1	22172	NGT6	t
360	1	22173	NGT6	t
361	1	22174	NGT6	t
362	1	22175	NGT6	t
363	1	22176	NGT6	t
364	1	22177	NGT6	t
365	1	22178	NGT6	t
366	1	22179	NGT6	t
367	1	22180	NGT6	t
368	1	22181	NGT6	t
369	1	22182	NGT6	t
370	1	22183	NGT6	t
371	1	22184	NGT6	t
372	1	22185	NGT6	t
373	1	22186	NGT6	t
374	1	22187	NGT6	t
375	1	22188	NGT6	t
376	1	22189	NGT6	t
377	1	22190	NGT6	t
378	1	22191	NGT6	t
379	1	22192	NGT6	t
380	1	22193	NGT6	t
381	1	22194	NGT6	t
382	1	22195	NGT6	t
383	1	22196	NGT6	t
384	1	22197	NGT6	t
385	1	22198	NGT6	t
386	1	22199	NGT6	t
387	1	22200	NGT6	t
388	1	22201	NGT6	t
389	1	22202	NGT6	t
390	1	22203	NGT6	t
391	1	22204	NGT6	t
392	1	22205	NGT6	t
393	2	22356	NGT8	t
394	2	22357	NGT8	t
395	2	22358	NGT8	t
396	2	22359	NGT8	t
397	2	22360	NGT8	t
398	2	22361	NGT8	t
399	2	22362	NGT8	t
400	2	22363	NGT8	t
401	2	22364	NGT8	t
402	2	22365	NGT8	t
403	2	22366	NGT8	t
404	2	22367	NGT8	t
405	2	22368	NGT8	t
406	2	22369	NGT8	t
407	2	22370	NGT8	t
408	2	22371	NGT8	t
409	2	22372	NGT8	t
410	2	22373	NGT8	t
411	2	22374	NGT8	t
412	2	22375	NGT8	t
413	2	22376	NGT8	t
414	2	22377	NGT8	t
415	2	22378	NGT8	t
416	2	22379	NGT8	t
\.


--
-- Name: tramwaje_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('tramwaje_id_seq', 416, true);


--
-- Data for Name: wyjazdy; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY wyjazdy (id, linie_id, tramwaje_id, kierowcy_id, godzina) FROM stdin;
1878	75	109	109	04:34:00
1879	75	108	108	04:59:00
1880	75	105	105	05:29:00
1881	75	107	107	05:59:00
1882	75	109	109	06:29:00
1883	75	108	108	06:59:00
1884	75	105	105	07:26:00
1885	75	107	107	07:46:00
1886	75	106	106	08:06:00
1887	75	109	109	08:26:00
1888	75	108	108	08:46:00
1889	75	110	110	09:06:00
1890	75	105	105	09:26:00
1891	75	107	107	09:46:00
1892	75	106	106	10:06:00
1893	75	109	109	10:26:00
1894	75	108	108	10:46:00
1895	75	110	110	11:06:00
1896	75	105	105	11:26:00
1897	75	107	107	11:46:00
1898	75	106	106	12:06:00
1899	75	109	109	12:26:00
1900	75	108	108	12:46:00
1901	75	110	110	13:06:00
1902	75	105	105	13:26:00
1903	75	107	107	13:46:00
1904	75	106	106	14:06:00
1905	75	109	109	14:26:00
1906	75	108	108	14:46:00
1907	75	110	110	15:06:00
1908	75	105	105	15:26:00
1909	75	107	107	15:46:00
1910	75	106	106	16:06:00
1911	75	109	109	16:26:00
1912	75	108	108	16:46:00
1913	75	110	110	17:06:00
1914	75	105	105	17:26:00
1915	75	107	107	17:46:00
1916	75	106	106	18:06:00
1917	75	109	109	18:26:00
1918	75	108	108	18:46:00
1919	75	110	110	19:06:00
1920	75	105	105	19:26:00
1921	75	107	107	19:46:00
1922	75	106	106	20:06:00
1923	75	109	109	20:26:00
1924	75	108	108	20:46:00
1925	75	110	110	21:06:00
1926	75	105	105	21:28:00
1927	75	106	106	22:02:00
1928	75	109	109	22:31:00
1929	94	107	107	04:58:00
1930	94	109	109	05:21:00
1931	94	108	108	05:51:00
1932	94	105	105	06:21:00
1933	94	107	107	06:51:00
1934	94	109	109	07:21:00
1935	94	108	108	07:51:00
1936	94	105	105	08:21:00
1937	94	107	107	08:51:00
1938	94	106	106	09:11:00
1939	94	109	109	09:31:00
1940	94	108	108	09:51:00
1941	94	110	110	10:11:00
1942	94	105	105	10:31:00
1943	94	107	107	10:51:00
1944	94	106	106	11:11:00
1945	94	109	109	11:31:00
1946	94	108	108	11:51:00
1947	94	110	110	12:11:00
1948	94	105	105	12:31:00
1949	94	107	107	12:51:00
1950	94	106	106	13:11:00
1951	94	109	109	13:31:00
1952	94	108	108	13:51:00
1953	94	110	110	14:11:00
1954	94	105	105	14:31:00
1955	94	107	107	14:51:00
1956	94	106	106	15:11:00
1957	94	109	109	15:31:00
1958	94	108	108	15:51:00
1959	94	110	110	16:11:00
1960	94	105	105	16:31:00
1961	94	107	107	16:51:00
1962	94	106	106	17:11:00
1963	94	109	109	17:31:00
1964	94	108	108	17:51:00
1965	94	110	110	18:11:00
1966	94	105	105	18:30:00
1967	94	107	107	18:50:00
1968	94	106	106	19:10:00
1969	94	109	109	19:30:00
1970	94	108	108	19:50:00
1971	94	110	110	20:11:00
1972	94	105	105	20:31:00
1973	94	107	107	20:51:00
1974	94	106	106	21:11:00
1975	94	109	109	21:31:00
1976	94	108	108	21:52:00
1977	94	110	110	22:12:00
1978	94	105	105	22:34:00
1979	94	106	106	22:54:00
1980	76	14	14	05:06:00
1981	76	15	15	05:36:00
1982	76	14	14	06:06:00
1983	76	15	15	06:36:00
1984	76	14	14	07:06:00
1985	76	15	15	07:36:00
1986	76	14	14	08:06:00
1987	76	15	15	08:36:00
1988	76	13	13	09:01:00
1989	76	14	14	09:21:00
1990	76	15	15	09:41:00
1991	76	13	13	10:01:00
1992	76	14	14	10:21:00
1993	76	15	15	10:41:00
1994	76	13	13	11:01:00
1995	76	14	14	11:21:00
1996	76	15	15	11:41:00
1997	76	13	13	12:01:00
1998	76	14	14	12:21:00
1999	76	15	15	12:41:00
2000	76	13	13	13:01:00
2001	76	14	14	13:21:00
2002	76	15	15	13:41:00
2003	76	13	13	14:01:00
2004	76	14	14	14:21:00
2005	76	15	15	14:41:00
2006	76	13	13	15:01:00
2007	76	14	14	15:21:00
2008	76	15	15	15:41:00
2009	76	13	13	16:01:00
2010	76	14	14	16:21:00
2011	76	15	15	16:41:00
2012	76	13	13	17:01:00
2013	76	14	14	17:21:00
2014	76	15	15	17:41:00
2015	76	13	13	18:01:00
2016	76	14	14	18:21:00
2017	76	15	15	18:41:00
2018	76	13	13	19:01:00
2019	76	14	14	19:21:00
2020	76	15	15	19:41:00
2021	76	13	13	20:00:00
2022	76	14	14	20:20:00
2023	76	15	15	20:40:00
2024	76	13	13	21:00:00
2025	76	14	14	21:20:00
2026	76	15	15	21:40:00
2027	76	13	13	22:00:00
2028	76	14	14	22:24:00
2029	95	15	15	05:09:00
2030	95	14	14	05:39:00
2031	95	15	15	06:09:00
2032	95	14	14	06:39:00
2033	95	15	15	07:09:00
2034	95	14	14	07:39:00
2035	95	15	15	08:05:00
2036	95	13	13	08:25:00
2037	95	14	14	08:44:00
2038	95	15	15	09:05:00
2039	95	13	13	09:25:00
2040	95	14	14	09:45:00
2041	95	15	15	10:05:00
2042	95	13	13	10:25:00
2043	95	14	14	10:45:00
2044	95	15	15	11:05:00
2045	95	13	13	11:25:00
2046	95	14	14	11:45:00
2047	95	15	15	12:05:00
2048	95	13	13	12:25:00
2049	95	14	14	12:45:00
2050	95	15	15	13:05:00
2051	95	13	13	13:25:00
2052	95	14	14	13:45:00
2053	95	15	15	14:05:00
2054	95	13	13	14:25:00
2055	95	14	14	14:45:00
2056	95	15	15	15:05:00
2057	95	13	13	15:25:00
2058	95	14	14	15:45:00
2059	95	15	15	16:05:00
2060	95	13	13	16:25:00
2061	95	14	14	16:45:00
2062	95	15	15	17:05:00
2063	95	13	13	17:25:00
2064	95	14	14	17:45:00
2065	95	15	15	18:05:00
2066	95	13	13	18:25:00
2067	95	14	14	18:45:00
2068	95	15	15	19:05:00
2069	95	13	13	19:25:00
2070	95	14	14	19:45:00
2071	95	15	15	20:04:00
2072	95	13	13	20:24:00
2073	95	14	14	20:44:00
2074	95	15	15	21:04:00
2075	95	13	13	21:24:00
2076	95	14	14	21:44:00
2077	95	15	15	22:04:00
2078	95	13	13	22:34:00
2079	77	65	65	05:06:00
2080	77	64	64	05:46:00
2081	77	63	63	06:19:00
2082	77	61	61	06:49:00
2083	77	65	65	07:19:00
2084	77	64	64	07:43:00
2085	77	63	63	08:04:00
2086	77	62	62	08:24:00
2087	77	61	61	08:44:00
2088	77	65	65	09:04:00
2089	77	64	64	09:24:00
2090	77	63	63	09:44:00
2091	77	62	62	10:04:00
2092	77	61	61	10:24:00
2093	77	66	66	10:44:00
2094	77	65	65	11:04:00
2095	77	64	64	11:24:00
2096	77	63	63	11:44:00
2097	77	62	62	12:04:00
2098	77	61	61	12:24:00
2099	77	66	66	12:44:00
2100	77	65	65	13:04:00
2101	77	64	64	13:24:00
2102	77	63	63	13:44:00
2103	77	62	62	14:04:00
2104	77	61	61	14:24:00
2105	77	66	66	14:44:00
2106	77	65	65	15:04:00
2107	77	64	64	15:24:00
2108	77	63	63	15:44:00
2109	77	62	62	16:04:00
2110	77	61	61	16:24:00
2111	77	66	66	16:44:00
2112	77	65	65	17:04:00
2113	77	64	64	17:24:00
2114	77	63	63	17:44:00
2115	77	62	62	18:04:00
2116	77	61	61	18:25:00
2117	77	66	66	18:44:00
2118	77	65	65	19:04:00
2119	77	64	64	19:24:00
2120	77	63	63	19:44:00
2121	77	127	127	20:04:00
2122	77	61	61	20:24:00
2123	77	66	66	20:44:00
2124	77	64	64	21:04:00
2125	77	126	126	21:24:00
2126	77	127	127	21:44:00
2127	77	61	61	22:04:00
2128	77	125	125	22:34:00
2129	96	63	63	05:13:00
2130	96	61	61	05:43:00
2131	96	65	65	06:13:00
2132	96	64	64	06:43:00
2133	96	63	63	07:13:00
2134	96	61	61	07:43:00
2135	96	65	65	08:12:00
2136	96	64	64	08:33:00
2137	96	63	63	08:53:00
2138	96	62	62	09:12:00
2139	96	61	61	09:32:00
2140	96	66	66	09:52:00
2141	96	65	65	10:12:00
2142	96	64	64	10:32:00
2143	96	63	63	10:52:00
2144	96	62	62	11:12:00
2145	96	61	61	11:32:00
2146	96	66	66	11:52:00
2147	96	65	65	12:12:00
2148	96	64	64	12:32:00
2149	96	63	63	12:52:00
2150	96	62	62	13:12:00
2151	96	61	61	13:32:00
2152	96	66	66	13:52:00
2153	96	65	65	14:12:00
2154	96	64	64	14:32:00
2155	96	63	63	14:52:00
2156	96	62	62	15:12:00
2157	96	61	61	15:32:00
2158	96	66	66	15:52:00
2159	96	65	65	16:12:00
2160	96	64	64	16:32:00
2161	96	63	63	16:52:00
2162	96	62	62	17:12:00
2163	96	61	61	17:32:00
2164	96	66	66	17:52:00
2165	96	65	65	18:12:00
2166	96	64	64	18:32:00
2167	96	63	63	18:52:00
2168	96	62	62	19:12:00
2169	96	61	61	19:32:00
2170	96	66	66	19:52:00
2171	96	64	64	20:11:00
2172	96	126	126	20:31:00
2173	96	127	127	20:51:00
2174	96	61	61	21:11:00
2175	96	125	125	21:31:00
2176	96	64	64	21:51:00
2177	96	126	126	22:11:00
2178	96	127	127	22:40:00
2179	78	124	124	04:39:00
2180	78	122	122	05:02:00
2181	78	120	120	05:32:00
2182	78	121	121	06:02:00
2183	78	118	118	06:32:00
2184	78	124	124	07:02:00
2185	78	122	122	07:32:00
2186	78	120	120	08:01:00
2187	78	121	121	08:20:00
2188	78	118	118	08:42:00
2189	78	119	119	09:01:00
2190	78	124	124	09:21:00
2191	78	122	122	09:41:00
2192	78	123	123	10:01:00
2193	78	120	120	10:21:00
2194	78	121	121	10:41:00
2195	78	118	118	11:01:00
2196	78	119	119	11:21:00
2197	78	124	124	11:41:00
2198	78	122	122	12:01:00
2199	78	123	123	12:21:00
2200	78	120	120	12:41:00
2201	78	121	121	13:01:00
2202	78	118	118	13:21:00
2203	78	119	119	13:41:00
2204	78	124	124	14:01:00
2205	78	122	122	14:21:00
2206	78	123	123	14:41:00
2207	78	120	120	15:01:00
2208	78	121	121	15:21:00
2209	78	118	118	15:41:00
2210	78	119	119	16:01:00
2211	78	124	124	16:21:00
2212	78	122	122	16:41:00
2213	78	123	123	17:01:00
2214	78	120	120	17:21:00
2215	78	121	121	17:41:00
2216	78	118	118	18:01:00
2217	78	119	119	18:21:00
2218	78	124	124	18:41:00
2219	78	122	122	19:01:00
2220	78	123	123	19:21:00
2221	78	120	120	19:41:00
2222	78	121	121	20:01:00
2223	78	118	118	20:21:00
2224	78	119	119	20:41:00
2225	78	124	124	21:01:00
2226	78	122	122	21:21:00
2227	78	123	123	21:41:00
2228	78	120	120	22:01:00
2229	78	121	121	22:21:00
2230	78	118	118	22:41:00
2231	78	119	119	23:00:00
2232	97	120	120	04:19:00
2233	97	121	121	04:49:00
2234	97	118	118	05:11:00
2235	97	124	124	05:41:00
2236	97	122	122	06:11:00
2237	97	120	120	06:41:00
2238	97	121	121	07:11:00
2239	97	118	118	07:37:00
2240	97	119	119	07:56:00
2241	97	124	124	08:16:00
2242	97	122	122	08:36:00
2243	97	123	123	08:56:00
2244	97	120	120	09:16:00
2245	97	121	121	09:36:00
2246	97	118	118	09:56:00
2247	97	119	119	10:16:00
2248	97	124	124	10:36:00
2249	97	122	122	10:56:00
2250	97	123	123	11:16:00
2251	97	120	120	11:36:00
2252	97	121	121	11:56:00
2253	97	118	118	12:16:00
2254	97	119	119	12:36:00
2255	97	124	124	12:56:00
2256	97	122	122	13:16:00
2257	97	123	123	13:36:00
2258	97	120	120	13:56:00
2259	97	121	121	14:16:00
2260	97	118	118	14:36:00
2261	97	119	119	14:56:00
2262	97	124	124	15:16:00
2263	97	122	122	15:36:00
2264	97	123	123	15:56:00
2265	97	120	120	16:16:00
2266	97	121	121	16:36:00
2267	97	118	118	16:56:00
2268	97	119	119	17:16:00
2269	97	124	124	17:36:00
2270	97	122	122	17:56:00
2271	97	123	123	18:16:00
2272	97	120	120	18:36:00
2273	97	121	121	18:56:00
2274	97	118	118	19:16:00
2275	97	119	119	19:36:00
2276	97	124	124	19:56:00
2277	97	122	122	20:16:00
2278	97	123	123	20:36:00
2279	97	120	120	20:56:00
2280	97	121	121	21:16:00
2281	97	118	118	21:36:00
2282	97	119	119	21:56:00
2283	97	124	124	22:19:00
2284	97	122	122	22:46:00
2286	79	22	22	05:13:00
2287	79	24	24	05:43:00
2288	79	23	23	06:13:00
2290	79	22	22	07:13:00
2291	79	24	24	07:43:00
2292	79	23	23	08:13:00
2295	79	22	22	09:18:00
2296	79	24	24	09:38:00
2297	79	23	23	09:58:00
2300	79	22	22	10:58:00
2301	79	24	24	11:18:00
2302	79	23	23	11:38:00
2305	79	22	22	12:38:00
2306	79	24	24	12:58:00
2307	79	23	23	13:18:00
2310	79	22	22	14:18:00
2311	79	24	24	14:38:00
2312	79	23	23	14:58:00
2315	79	22	22	15:58:00
2316	79	24	24	16:18:00
2317	79	23	23	16:38:00
2320	79	22	22	17:38:00
2321	79	24	24	17:58:00
2322	79	23	23	18:18:00
2325	79	22	22	19:18:00
2326	79	24	24	19:39:00
2327	79	23	23	19:59:00
2330	79	22	22	20:59:00
2331	79	24	24	21:19:00
2332	79	23	23	21:38:00
2335	98	23	23	05:16:00
2337	98	22	22	06:16:00
2338	98	24	24	06:46:00
2339	98	23	23	07:16:00
2341	98	22	22	08:18:00
2342	98	24	24	08:47:00
2343	98	23	23	09:07:00
2346	98	22	22	10:10:00
2347	98	24	24	10:30:00
2348	98	23	23	10:50:00
2294	79	20	217	08:58:00
2299	79	20	217	10:38:00
2304	79	20	217	12:18:00
2309	79	20	217	13:58:00
2314	79	20	217	15:38:00
2319	79	20	217	17:18:00
2324	79	20	217	18:58:00
2329	79	20	217	20:39:00
2334	79	20	217	22:26:00
2345	98	20	217	09:50:00
2351	98	22	22	11:50:00
2352	98	24	24	12:10:00
2353	98	23	23	12:30:00
2356	98	22	22	13:30:00
2357	98	24	24	13:50:00
2358	98	23	23	14:10:00
2361	98	22	22	15:10:00
2362	98	24	24	15:30:00
2363	98	23	23	15:50:00
2366	98	22	22	16:50:00
2367	98	24	24	17:10:00
2368	98	23	23	17:30:00
2371	98	22	22	18:30:00
2372	98	24	24	18:50:00
2373	98	23	23	19:10:00
2376	98	22	22	20:07:00
2377	98	24	24	20:27:00
2378	98	23	23	20:48:00
2381	98	22	22	21:48:00
2382	98	24	24	22:08:00
2383	98	23	23	22:31:00
2385	80	37	37	04:43:00
2386	80	34	34	05:06:00
2387	80	35	35	05:36:00
2388	80	39	39	06:06:00
2389	80	37	37	06:36:00
2390	80	34	34	07:06:00
2391	80	35	35	07:36:00
2392	80	39	39	07:56:00
2393	80	37	37	08:16:00
2394	80	36	36	08:36:00
2395	80	34	34	08:56:00
2396	80	35	35	09:16:00
2397	80	38	38	09:36:00
2398	80	39	39	09:56:00
2399	80	37	37	10:16:00
2400	80	36	36	10:36:00
2401	80	34	34	10:56:00
2402	80	35	35	11:16:00
2403	80	38	38	11:36:00
2404	80	39	39	11:56:00
2405	80	37	37	12:16:00
2406	80	36	36	12:36:00
2407	80	34	34	12:56:00
2408	80	35	35	13:16:00
2409	80	38	38	13:36:00
2410	80	39	39	13:56:00
2411	80	37	37	14:16:00
2412	80	36	36	14:36:00
2413	80	34	34	14:56:00
2414	80	35	35	15:16:00
2415	80	38	38	15:36:00
2416	80	39	39	15:56:00
2417	80	37	37	16:16:00
2418	80	36	36	16:36:00
2419	80	34	34	16:56:00
2420	80	35	35	17:16:00
2421	80	38	38	17:36:00
2422	80	39	39	17:56:00
2423	80	37	37	18:16:00
2424	80	36	36	18:36:00
2425	80	34	34	18:56:00
2426	80	35	35	19:16:00
2427	80	38	38	19:36:00
2428	80	39	39	19:56:00
2429	80	37	37	20:16:00
2430	80	36	36	20:36:00
2431	80	34	34	20:56:00
2432	80	35	35	21:16:00
2433	80	38	38	21:36:00
2434	80	39	39	21:56:00
2435	80	37	37	22:16:00
2436	80	34	34	22:46:00
2437	99	37	37	05:26:00
2438	99	34	34	05:56:00
2439	99	35	35	06:26:00
2440	99	39	39	06:56:00
2441	99	37	37	07:26:00
2442	99	34	34	07:56:00
2443	99	35	35	08:26:00
2444	99	39	39	08:56:00
2445	99	37	37	09:16:00
2446	99	36	36	09:36:00
2447	99	34	34	09:56:00
2448	99	35	35	10:16:00
2449	99	38	38	10:36:00
2450	99	39	39	10:56:00
2451	99	37	37	11:16:00
2452	99	36	36	11:36:00
2453	99	34	34	11:56:00
2454	99	35	35	12:16:00
2455	99	38	38	12:36:00
2456	99	39	39	12:56:00
2457	99	37	37	13:16:00
2458	99	36	36	13:36:00
2459	99	34	34	13:56:00
2460	99	35	35	14:16:00
2461	99	38	38	14:36:00
2462	99	39	39	14:56:00
2463	99	37	37	15:16:00
2464	99	36	36	15:36:00
2465	99	34	34	15:56:00
2466	99	35	35	16:16:00
2467	99	38	38	16:36:00
2468	99	39	39	16:56:00
2469	99	37	37	17:16:00
2470	99	36	36	17:36:00
2471	99	34	34	17:57:00
2472	99	35	35	18:17:00
2473	99	38	38	18:37:00
2474	99	39	39	18:57:00
2475	99	37	37	19:17:00
2476	99	36	36	19:37:00
2477	99	34	34	19:57:00
2478	99	35	35	20:17:00
2479	99	38	38	20:37:00
2480	99	39	39	20:57:00
2481	99	37	37	21:17:00
2482	99	36	36	21:38:00
2483	99	34	34	21:58:00
2484	99	35	35	22:18:00
2485	99	39	39	22:46:00
2486	99	37	37	23:17:00
2487	81	100	100	05:07:00
2488	81	17	17	05:37:00
2489	81	101	101	06:06:00
2490	81	19	19	06:37:00
2491	81	18	18	07:07:00
2492	81	100	100	07:37:00
2493	81	99	99	08:02:00
2494	81	17	17	08:20:00
2495	81	101	101	08:40:00
2496	81	19	19	09:00:00
2497	81	18	18	09:20:00
2498	81	95	95	09:40:00
2499	81	97	97	10:00:00
2500	81	100	100	10:20:00
2501	81	99	99	10:39:00
2502	81	17	17	11:00:00
2503	81	101	101	11:20:00
2504	81	19	19	11:40:00
2505	81	18	18	12:00:00
2350	98	20	217	11:30:00
2355	98	20	217	13:10:00
2360	98	20	217	14:50:00
2365	98	20	217	16:30:00
2370	98	20	217	18:10:00
2375	98	20	217	19:50:00
2506	81	95	95	12:20:00
2507	81	97	97	12:40:00
2508	81	100	100	13:00:00
2509	81	99	99	13:20:00
2510	81	17	17	13:40:00
2511	81	101	101	14:00:00
2512	81	19	19	14:20:00
2513	81	18	18	14:40:00
2514	81	95	95	15:00:00
2515	81	97	97	15:20:00
2516	81	100	100	15:40:00
2517	81	99	99	16:00:00
2518	81	17	17	16:20:00
2519	81	101	101	16:40:00
2520	81	19	19	17:00:00
2521	81	18	18	17:20:00
2522	81	95	95	17:40:00
2523	81	97	97	18:00:00
2524	81	100	100	18:20:00
2525	81	99	99	18:40:00
2526	81	17	17	19:00:00
2527	81	19	19	19:20:00
2528	81	18	18	19:40:00
2529	81	25	25	20:00:00
2530	81	97	97	20:20:00
2531	81	100	100	20:40:00
2532	81	99	99	21:00:00
2533	81	17	17	21:20:00
2534	81	19	19	21:40:00
2535	81	18	18	22:06:00
2536	81	25	25	22:29:00
2537	100	19	19	05:34:00
2538	100	18	18	06:04:00
2539	100	100	100	06:34:00
2540	100	17	17	07:04:00
2541	100	101	101	07:34:00
2542	100	19	19	07:56:00
2543	100	18	18	08:16:00
2544	100	26	26	08:36:00
2545	100	100	100	08:56:00
2546	100	99	99	09:16:00
2547	100	17	17	09:36:00
2548	100	101	101	09:56:00
2549	100	19	19	10:16:00
2550	100	18	18	10:36:00
2551	100	95	95	10:56:00
2552	100	97	97	11:16:00
2553	100	100	100	11:36:00
2554	100	99	99	11:56:00
2555	100	17	17	12:16:00
2556	100	101	101	12:36:00
2557	100	19	19	12:56:00
2558	100	18	18	13:16:00
2559	100	95	95	13:36:00
2560	100	97	97	13:56:00
2561	100	100	100	14:16:00
2562	100	99	99	14:36:00
2563	100	17	17	14:56:00
2564	100	101	101	15:16:00
2565	100	19	19	15:36:00
2566	100	18	18	15:56:00
2567	100	95	95	16:16:00
2568	100	97	97	16:36:00
2569	100	100	100	16:56:00
2570	100	99	99	17:16:00
2571	100	17	17	17:36:00
2572	100	101	101	17:56:00
2573	100	19	19	18:16:00
2574	100	18	18	18:36:00
2575	100	95	95	18:56:00
2576	100	97	97	19:16:00
2577	100	100	100	19:36:00
2578	100	99	99	19:56:00
2579	100	17	17	20:16:00
2580	100	19	19	20:36:00
2581	100	18	18	20:56:00
2582	100	25	25	21:16:00
2583	100	97	97	21:36:00
2584	100	100	100	21:56:00
2585	100	99	99	22:17:00
2586	100	17	17	22:43:00
2587	82	58	58	04:56:00
2588	82	56	56	05:19:00
2589	82	54	54	05:49:00
2590	82	59	59	06:19:00
2591	82	57	57	06:49:00
2592	82	50	50	07:19:00
2593	82	58	58	07:50:00
2594	82	56	56	08:18:00
2595	82	54	54	08:45:00
2596	82	59	59	09:05:00
2597	82	60	60	09:25:00
2598	82	57	57	09:45:00
2599	82	50	50	10:05:00
2600	82	58	58	10:25:00
2601	82	49	49	10:45:00
2602	82	56	56	11:05:00
2603	82	54	54	11:25:00
2604	82	55	55	11:45:00
2605	82	59	59	12:05:00
2606	82	60	60	12:25:00
2607	82	57	57	12:45:00
2608	82	58	58	13:05:00
2609	82	49	49	13:25:00
2610	82	56	56	13:45:00
2611	82	54	54	14:05:00
2612	82	50	50	14:25:00
2613	82	55	55	14:45:00
2614	82	59	59	15:05:00
2615	82	60	60	15:25:00
2616	82	57	57	15:45:00
2617	82	58	58	16:05:00
2618	82	49	49	16:25:00
2619	82	56	56	16:45:00
2620	82	54	54	17:05:00
2621	82	50	50	17:25:00
2622	82	55	55	17:45:00
2623	82	60	60	18:05:00
2624	82	57	57	18:25:00
2625	82	58	58	18:45:00
2626	82	49	49	19:05:00
2627	82	56	56	19:25:00
2628	82	54	54	19:45:00
2629	82	50	50	20:05:00
2630	82	55	55	20:25:00
2631	82	60	60	20:45:00
2632	82	57	57	21:05:00
2633	82	58	58	21:25:00
2634	82	49	49	21:50:00
2635	82	54	54	22:20:00
2636	82	50	50	22:53:00
2637	82	55	55	23:18:00
2638	101	54	54	04:35:00
2639	101	59	59	04:49:00
2640	101	57	57	05:19:00
2641	101	50	50	05:49:00
2642	101	58	58	06:19:00
2643	101	56	56	06:49:00
2644	101	54	54	07:20:00
2645	101	59	59	07:47:00
2646	101	57	57	08:19:00
2647	101	50	50	08:42:00
2648	101	58	58	09:02:00
2649	101	49	49	09:22:00
2650	101	56	56	09:42:00
2651	101	54	54	10:02:00
2652	101	55	55	10:22:00
2653	101	59	59	10:42:00
2654	101	60	60	11:02:00
2655	101	57	57	11:22:00
2656	101	58	58	11:42:00
2657	101	49	49	12:02:00
2658	101	56	56	12:22:00
2659	101	54	54	12:42:00
2660	101	50	50	13:02:00
2661	101	55	55	13:22:00
2662	101	59	59	13:42:00
2663	101	60	60	14:02:00
2664	101	57	57	14:22:00
2665	101	58	58	14:42:00
2666	101	49	49	15:02:00
2667	101	56	56	15:22:00
2668	101	54	54	15:42:00
2669	101	50	50	16:02:00
2670	101	55	55	16:22:00
2671	101	60	60	16:42:00
2672	101	57	57	17:02:00
2673	101	58	58	17:22:00
2674	101	49	49	17:42:00
2675	101	56	56	18:02:00
2676	101	54	54	18:22:00
2677	101	50	50	18:42:00
2678	101	55	55	19:02:00
2679	101	60	60	19:23:00
2680	101	57	57	19:43:00
2681	101	58	58	20:03:00
2682	101	49	49	20:23:00
2683	101	56	56	20:43:00
2684	101	54	54	21:03:00
2685	101	50	50	21:23:00
2686	101	55	55	21:43:00
2687	101	60	60	22:08:00
2688	101	58	58	22:37:00
2689	83	9	9	05:40:00
2690	83	7	7	06:10:00
2691	83	6	6	06:40:00
2692	83	10	10	07:10:00
2693	83	9	9	07:40:00
2694	83	7	7	08:10:00
2695	83	6	6	08:40:00
2696	83	5	5	09:05:00
2697	83	10	10	09:25:00
2698	83	9	9	09:45:00
2699	83	8	8	10:05:00
2700	83	7	7	10:25:00
2701	83	6	6	10:45:00
2702	83	5	5	11:05:00
2703	83	10	10	11:25:00
2704	83	9	9	11:45:00
2705	83	8	8	12:05:00
2706	83	7	7	12:25:00
2707	83	6	6	12:45:00
2708	83	5	5	13:05:00
2709	83	10	10	13:25:00
2710	83	9	9	13:45:00
2711	83	8	8	14:05:00
2712	83	7	7	14:25:00
2713	83	6	6	14:45:00
2714	83	5	5	15:05:00
2715	83	10	10	15:25:00
2716	83	9	9	15:45:00
2717	83	8	8	16:05:00
2718	83	7	7	16:25:00
2719	83	6	6	16:45:00
2720	83	5	5	17:05:00
2721	83	10	10	17:25:00
2722	83	9	9	17:45:00
2723	83	8	8	18:05:00
2724	83	7	7	18:25:00
2725	83	6	6	18:45:00
2726	83	5	5	19:05:00
2727	83	10	10	19:25:00
2728	83	9	9	19:45:00
2729	83	8	8	20:05:00
2730	83	7	7	20:25:00
2731	83	6	6	20:45:00
2732	83	5	5	21:05:00
2733	83	29	29	21:25:00
2734	83	9	9	21:45:00
2735	83	8	8	22:05:00
2736	83	7	7	22:27:00
2737	83	30	30	22:55:00
2738	102	7	7	05:15:00
2739	102	6	6	05:44:00
2740	102	10	10	06:14:00
2741	102	9	9	06:44:00
2742	102	7	7	07:14:00
2743	102	6	6	07:40:00
2744	102	5	5	08:00:00
2745	102	10	10	08:20:00
2746	102	9	9	08:40:00
2747	102	8	8	09:00:00
2748	102	7	7	09:20:00
2749	102	6	6	09:40:00
2750	102	5	5	10:00:00
2751	102	10	10	10:20:00
2752	102	9	9	10:40:00
2753	102	8	8	11:00:00
2754	102	7	7	11:20:00
2755	102	6	6	11:40:00
2756	102	5	5	12:00:00
2757	102	10	10	12:20:00
2758	102	9	9	12:40:00
2759	102	8	8	13:00:00
2760	102	7	7	13:20:00
2761	102	8	8	13:40:00
2762	102	5	5	14:00:00
2763	102	10	10	14:20:00
2764	102	9	9	14:40:00
2765	102	8	8	15:00:00
2766	102	7	7	15:20:00
2767	102	6	6	15:40:00
2768	102	5	5	16:00:00
2769	102	10	10	16:20:00
2770	102	9	9	16:40:00
2771	102	8	8	17:00:00
2772	102	7	7	17:20:00
2773	102	6	6	17:40:00
2774	102	5	5	18:00:00
2775	102	10	10	18:20:00
2776	102	9	9	18:40:00
2777	102	8	8	19:00:00
2778	102	7	7	19:20:00
2779	102	6	6	19:40:00
2780	102	5	5	20:00:00
2781	102	29	29	20:20:00
2782	102	9	9	20:40:00
2783	102	8	8	21:00:00
2784	102	7	7	21:20:00
2785	102	6	6	21:40:00
2786	102	30	30	22:00:00
2787	102	29	29	22:20:00
2788	84	68	68	04:51:00
2789	84	69	69	05:21:00
2790	84	129	129	05:50:00
2791	84	134	134	06:20:00
2792	84	68	68	06:50:00
2793	84	69	69	07:20:00
2794	84	71	71	07:49:00
2795	84	129	129	08:10:00
2796	84	134	134	08:30:00
2797	84	132	132	08:51:00
2798	84	133	133	09:11:00
2799	84	31	31	09:31:00
2800	84	33	33	09:51:00
2801	84	28	28	10:11:00
2802	84	129	129	10:31:00
2803	84	134	134	10:51:00
2804	84	132	132	11:11:00
2805	84	133	133	11:31:00
2806	84	31	31	11:51:00
2807	84	33	33	12:11:00
2808	84	28	28	12:31:00
2809	84	129	129	12:51:00
2810	84	134	134	13:11:00
2811	84	132	132	13:31:00
2812	84	133	133	13:51:00
2813	84	31	31	14:11:00
2814	84	33	33	14:31:00
2815	84	28	28	14:51:00
2816	84	129	129	15:11:00
2817	84	134	134	15:31:00
2818	84	132	132	15:51:00
2819	84	133	133	16:11:00
2820	84	31	31	16:31:00
2821	84	33	33	16:51:00
2822	84	28	28	17:11:00
2823	84	129	129	17:31:00
2824	84	134	134	17:51:00
2825	84	132	132	18:11:00
2826	84	133	133	18:31:00
2827	84	31	31	18:51:00
2828	84	33	33	19:11:00
2829	84	28	28	19:31:00
2830	84	129	129	19:51:00
2831	84	132	132	20:11:00
2832	84	133	133	20:31:00
2833	84	31	31	20:51:00
2834	84	33	33	21:11:00
2835	84	28	28	21:31:00
2836	84	129	129	21:52:00
2837	84	70	70	22:12:00
2838	84	133	133	22:38:00
2839	84	31	31	23:00:00
2840	103	129	129	04:56:00
2841	103	134	134	05:26:00
2842	103	68	68	05:56:00
2843	103	69	69	06:26:00
2844	103	129	129	06:56:00
2845	103	134	134	07:26:00
2846	103	132	132	07:53:00
2847	103	133	133	08:13:00
2848	103	31	31	08:33:00
2849	103	28	28	08:53:00
2850	103	129	129	09:13:00
2851	103	134	134	09:33:00
2852	103	132	132	09:53:00
2853	103	133	133	10:13:00
2854	103	31	31	10:33:00
2855	103	33	33	10:53:00
2856	103	28	28	11:13:00
2857	103	129	129	11:33:00
2858	103	134	134	11:53:00
2859	103	132	132	12:13:00
2860	103	133	133	12:33:00
2861	103	31	31	12:53:00
2862	103	33	33	13:13:00
2863	103	28	28	13:33:00
2864	103	129	129	13:53:00
2865	103	134	134	14:13:00
2866	103	132	132	14:33:00
2867	103	133	133	14:53:00
2868	103	31	31	15:13:00
2869	103	33	33	15:33:00
2870	103	28	28	15:53:00
2871	103	129	129	16:13:00
2872	103	134	134	16:33:00
2873	103	132	132	16:53:00
2874	103	133	133	17:13:00
2875	103	31	31	17:33:00
2876	103	33	33	17:53:00
2877	103	28	28	18:13:00
2878	103	129	129	18:33:00
2879	103	134	134	18:53:00
2880	103	132	132	19:13:00
2881	103	133	133	19:33:00
2882	103	31	31	19:53:00
2883	103	33	33	20:13:00
2884	103	28	28	20:33:00
2885	103	129	129	20:53:00
2886	103	70	70	21:13:00
2887	103	133	133	21:33:00
2888	103	31	31	21:53:00
2889	103	68	68	22:13:00
2890	103	71	71	22:43:00
2891	103	70	70	23:14:00
2892	85	102	102	08:04:00
2893	85	103	103	08:25:00
2894	85	104	104	08:45:00
2895	85	102	102	09:05:00
2896	85	103	103	09:25:00
2897	85	104	104	09:45:00
2898	85	102	102	10:25:00
2899	85	103	103	10:45:00
2900	85	104	104	11:05:00
2901	85	102	102	11:25:00
2902	85	103	103	11:45:00
2903	85	104	104	12:05:00
2904	85	102	102	12:45:00
2905	85	103	103	13:05:00
2906	85	104	104	13:25:00
2907	85	102	102	13:46:00
2908	85	103	103	14:05:00
2909	85	104	104	14:25:00
2910	85	102	102	14:45:00
2911	85	103	103	15:05:00
2912	85	104	104	15:25:00
2913	104	102	102	07:18:00
2914	104	103	103	07:48:00
2915	104	104	104	08:17:00
2916	104	102	102	08:37:00
2917	104	103	103	08:57:00
2918	104	104	104	09:17:00
2919	104	102	102	09:37:00
2920	104	103	103	09:57:00
2921	104	104	104	10:17:00
2922	104	102	102	10:57:00
2923	104	103	103	11:17:00
2924	104	104	104	11:37:00
2925	104	102	102	11:57:00
2926	104	103	103	12:17:00
2927	104	104	104	12:37:00
2928	104	102	102	13:17:00
2929	104	103	103	13:37:00
2930	104	104	104	13:57:00
2931	104	102	102	14:17:00
2932	104	103	103	14:37:00
2933	104	104	104	14:57:00
2934	86	78	78	04:58:00
2935	86	82	82	05:28:00
2936	86	80	80	05:57:00
2937	86	79	79	06:27:00
2938	86	78	78	06:58:00
2939	86	82	82	07:28:00
2940	86	80	80	07:56:00
2941	86	79	79	08:26:00
2942	86	78	78	08:49:00
2943	86	81	81	09:09:00
2944	86	82	82	09:29:00
2945	86	80	80	09:49:00
2946	86	79	79	10:09:00
2947	86	77	77	10:29:00
2948	86	78	78	10:49:00
2949	86	81	81	11:09:00
2950	86	82	82	11:29:00
2951	86	80	80	11:49:00
2952	86	79	79	12:09:00
2953	86	77	77	12:29:00
2954	86	78	78	12:49:00
2955	86	81	81	13:09:00
2956	86	82	82	13:29:00
2957	86	80	80	13:49:00
2958	86	79	79	14:09:00
2959	86	77	77	14:29:00
2960	86	78	78	14:49:00
2961	86	81	81	15:09:00
2962	86	82	82	15:29:00
2963	86	80	80	15:49:00
2964	86	79	79	16:09:00
2965	86	77	77	16:29:00
2966	86	78	78	16:49:00
2967	86	81	81	17:09:00
2968	86	82	82	17:29:00
2969	86	80	80	17:49:00
2970	86	79	79	18:09:00
2971	86	77	77	18:29:00
2972	86	78	78	18:49:00
2973	86	81	81	19:09:00
2974	86	82	82	19:29:00
2975	86	80	80	19:49:00
2976	86	79	79	20:09:00
2977	86	77	77	20:29:00
2978	86	78	78	20:49:00
2979	86	81	81	21:09:00
2980	86	80	80	21:29:00
2981	86	79	79	21:55:00
2982	86	78	78	22:31:00
2983	105	79	79	05:24:00
2984	105	78	78	05:54:00
2985	105	82	82	06:24:00
2986	105	80	80	06:54:00
2987	105	79	79	07:24:00
2988	105	78	78	07:54:00
2989	105	82	82	08:24:00
2990	105	80	80	08:50:00
2991	105	79	79	09:17:00
2992	105	77	77	09:37:00
2993	105	78	78	09:57:00
2994	105	81	81	10:17:00
2995	105	82	82	10:37:00
2996	105	80	80	10:57:00
2997	105	79	79	11:17:00
2998	105	77	77	11:37:00
2999	105	78	78	11:57:00
3000	105	81	81	12:17:00
3001	105	82	82	12:41:00
3002	105	80	80	12:57:00
3003	105	79	79	13:17:00
3004	105	77	77	13:37:00
3005	105	78	78	13:57:00
3006	105	81	81	14:17:00
3007	105	82	82	14:37:00
3008	105	80	80	14:57:00
3009	105	79	79	15:17:00
3010	105	77	77	15:37:00
3011	105	78	78	15:57:00
3012	105	81	81	16:17:00
3013	105	82	82	16:37:00
3014	105	80	80	16:57:00
3015	105	79	79	17:17:00
3016	105	77	77	17:37:00
3017	105	78	78	17:58:00
3018	105	81	81	18:18:00
3019	105	82	82	18:38:00
3020	105	80	80	18:58:00
3021	105	79	79	19:18:00
3022	105	77	77	19:38:00
3023	105	78	78	19:58:00
3024	105	81	81	20:18:00
3025	105	80	80	20:38:00
3026	105	79	79	20:58:00
3027	105	77	77	21:18:00
3028	105	78	78	21:38:00
3029	105	81	81	21:58:00
3030	105	80	80	22:28:00
3031	105	79	79	22:58:00
3032	87	128	128	05:05:00
3033	87	131	131	05:42:00
3034	87	130	130	06:12:00
3035	87	128	128	06:42:00
3036	87	131	131	07:12:00
3037	87	130	130	07:42:00
3038	87	128	128	08:12:00
3039	87	131	131	08:43:00
3040	87	130	130	09:05:00
3041	87	111	111	09:25:00
3042	87	128	128	09:45:00
3043	87	131	131	10:05:00
3044	87	111	111	10:25:00
3045	87	111	111	10:45:00
3046	87	135	135	11:05:00
3047	87	128	128	11:25:00
3048	87	131	131	11:45:00
3049	87	130	130	12:05:00
3050	87	111	111	12:25:00
3051	87	135	135	12:45:00
3052	87	128	128	13:05:00
3053	87	131	131	13:25:00
3054	87	130	130	13:45:00
3055	87	111	111	14:05:00
3056	87	135	135	14:25:00
3057	87	128	128	14:45:00
3058	87	131	131	15:05:00
3059	87	130	130	15:25:00
3060	87	111	111	15:45:00
3061	87	135	135	16:05:00
3062	87	128	128	16:25:00
3063	87	131	131	16:45:00
3064	87	130	130	17:05:00
3065	87	111	111	17:25:00
3066	87	135	135	17:45:00
3067	87	128	128	18:05:00
3068	87	131	131	18:25:00
3069	87	130	130	18:45:00
3070	87	111	111	19:05:00
3071	87	128	128	19:25:00
3072	87	131	131	19:45:00
3073	87	130	130	20:04:00
3074	87	111	111	20:24:00
3075	87	128	128	20:44:00
3076	87	131	131	21:04:00
3077	87	130	130	21:24:00
3078	87	111	111	21:44:00
3079	87	128	128	22:04:00
3080	87	131	131	22:24:00
3081	87	130	130	22:51:00
3082	106	131	131	05:00:00
3083	106	130	130	05:27:00
3084	106	128	128	05:57:00
3085	106	131	131	06:27:00
3086	106	130	130	06:57:00
3087	106	128	128	07:27:00
3088	106	131	131	07:56:00
3089	106	130	130	08:20:00
3090	106	111	111	08:40:00
3091	106	128	128	09:00:00
3092	106	131	131	09:20:00
3093	106	130	130	09:40:00
3094	106	111	111	10:00:00
3095	106	135	135	10:20:00
3096	106	128	128	10:40:00
3097	106	131	131	11:00:00
3098	106	130	130	11:20:00
3099	106	111	111	11:40:00
3100	106	135	135	12:00:00
3101	106	128	128	12:20:00
3102	106	131	131	12:40:00
3103	106	130	130	13:00:00
3104	106	111	111	13:20:00
3105	106	135	135	13:40:00
3106	106	128	128	14:00:00
3107	106	131	131	14:20:00
3108	106	130	130	14:40:00
3109	106	111	111	15:00:00
3110	106	135	135	15:20:00
3111	106	128	128	15:40:00
3112	106	131	131	16:00:00
3113	106	130	130	16:20:00
3114	106	111	111	16:40:00
3115	106	135	135	17:00:00
3116	106	128	128	17:20:00
3117	106	131	131	17:40:00
3118	106	130	130	18:00:00
3119	106	111	111	18:20:00
3120	106	128	128	18:40:00
3121	106	131	131	19:00:00
3122	106	130	130	19:20:00
3123	106	111	111	19:40:00
3124	106	128	128	20:00:00
3125	106	131	131	20:20:00
3126	106	130	130	20:40:00
3127	106	111	111	21:00:00
3128	106	128	128	21:20:00
3129	106	131	131	21:44:00
3130	106	130	130	22:14:00
3131	106	128	128	22:44:00
3132	88	4	4	04:33:00
3133	88	2	2	05:03:00
3135	88	4	4	06:13:00
3136	88	2	2	06:43:00
3138	88	4	4	07:43:00
3139	88	2	2	08:13:00
3140	88	3	3	08:36:00
3142	88	4	4	09:16:00
3143	88	2	2	09:36:00
3144	88	3	3	09:56:00
3146	88	4	4	10:36:00
3147	88	2	2	10:56:00
3148	88	3	3	11:16:00
3150	88	4	4	11:56:00
3151	88	136	136	12:16:00
3152	88	2	2	12:36:00
3153	88	3	3	12:56:00
3155	88	4	4	13:36:00
3156	88	2	2	13:56:00
3157	88	3	3	14:16:00
3159	88	4	4	14:56:00
3160	88	2	2	15:16:00
3161	88	3	3	15:36:00
3163	88	4	4	16:15:00
3164	88	137	137	16:35:00
3165	88	2	2	16:55:00
3166	88	3	3	17:15:00
3168	88	4	4	17:55:00
3169	88	137	137	18:15:00
3170	88	2	2	18:35:00
3171	88	3	3	18:55:00
3173	88	4	4	19:35:00
3174	88	2	2	19:55:00
3175	88	3	3	20:15:00
3177	88	4	4	20:55:00
3178	88	2	2	21:15:00
3179	88	3	3	21:35:00
3181	88	4	4	22:15:00
3183	107	4	4	05:25:00
3184	107	2	2	05:55:00
3186	107	4	4	06:55:00
3187	107	2	2	07:26:00
3188	107	3	3	07:56:00
3190	107	4	4	08:38:00
3191	107	2	2	08:57:00
3192	107	3	3	09:17:00
3194	107	4	4	09:57:00
3195	107	2	2	10:17:00
3196	107	3	3	10:37:00
3198	107	4	4	11:17:00
3199	107	136	136	11:37:00
3200	107	2	2	11:57:00
3201	107	3	3	12:17:00
3203	107	4	4	12:57:00
3204	107	2	2	13:17:00
3205	107	3	3	13:37:00
3207	107	4	4	14:17:00
3208	107	2	2	14:37:00
3209	107	3	3	14:57:00
3211	107	4	4	15:37:00
3212	107	137	137	15:57:00
3213	107	2	2	16:17:00
3214	107	3	3	16:37:00
3216	107	4	4	17:17:00
3217	107	137	137	17:37:00
3218	107	2	2	17:57:00
3219	107	3	3	18:17:00
3221	107	4	4	18:57:00
3222	107	2	2	19:17:00
3223	107	3	3	19:37:00
3225	107	4	4	20:17:00
3226	107	2	2	20:37:00
3227	107	3	3	20:57:00
3229	107	4	4	21:37:00
3230	107	2	2	21:57:00
3231	107	3	3	22:27:00
3232	107	4	4	22:55:00
3233	89	32	32	04:39:00
3234	89	96	96	05:01:00
3235	89	72	72	05:31:00
3236	89	16	16	06:01:00
3237	89	12	12	06:31:00
3238	89	11	11	07:01:00
3239	89	32	32	07:31:00
3240	89	96	96	08:02:00
3241	89	72	72	08:32:00
3242	89	16	16	08:53:00
3243	89	12	12	09:13:00
3244	89	11	11	09:33:00
3245	89	98	98	09:53:00
3246	89	32	32	10:13:00
3247	89	96	96	10:33:00
3248	89	90	90	10:53:00
3249	89	72	72	11:13:00
3250	89	16	16	11:33:00
3251	89	12	12	11:53:00
3252	89	11	11	12:13:00
3253	89	98	98	12:33:00
3254	89	32	32	12:53:00
3255	89	96	96	13:13:00
3256	89	90	90	13:33:00
3257	89	72	72	13:53:00
3258	89	16	16	14:13:00
3259	89	12	12	14:33:00
3260	89	11	11	14:53:00
3261	89	98	98	15:13:00
3262	89	32	32	15:33:00
3263	89	96	96	15:53:00
3264	89	90	90	16:13:00
3265	89	72	72	16:33:00
3266	89	16	16	16:53:00
3267	89	12	12	17:13:00
3268	89	11	11	17:33:00
3269	89	98	98	17:53:00
3270	89	32	32	18:13:00
3271	89	96	96	18:33:00
3272	89	90	90	18:53:00
3273	89	72	72	19:13:00
3274	89	16	16	19:33:00
3275	89	12	12	19:53:00
3276	89	11	11	20:13:00
3277	89	98	98	20:33:00
3278	89	32	32	20:53:00
3279	89	96	96	21:13:00
3280	89	90	90	21:33:00
3281	89	72	72	21:53:00
3282	89	16	16	22:13:00
3283	89	12	12	22:38:00
3284	89	98	98	23:00:00
3285	108	72	72	04:12:00
3286	108	16	16	04:42:00
3287	108	12	12	05:12:00
3288	108	11	11	05:42:00
3289	108	32	32	06:06:00
3290	108	96	96	06:36:00
3291	108	72	72	07:06:00
3292	108	16	16	07:32:00
3293	108	12	12	07:52:00
3294	108	11	11	08:12:00
3295	108	98	98	08:32:00
3296	108	32	32	08:52:00
3297	108	96	96	09:12:00
3298	108	90	90	09:32:00
3299	108	72	72	09:52:00
3300	108	16	16	10:12:00
3301	108	12	12	10:32:00
3302	108	11	11	10:52:00
3303	108	98	98	11:12:00
3304	108	32	32	11:32:00
3305	108	96	96	11:52:00
3306	108	90	90	12:12:00
3307	108	72	72	12:32:00
3308	108	16	16	12:52:00
3309	108	12	12	13:12:00
3310	108	11	11	13:32:00
3311	108	98	98	13:52:00
3312	108	32	32	14:12:00
3313	108	96	96	14:32:00
3314	108	90	90	14:52:00
3315	108	72	72	15:12:00
3316	108	16	16	15:32:00
3317	108	12	12	15:52:00
3318	108	11	11	16:12:00
3319	108	98	98	16:32:00
3320	108	32	32	16:52:00
3321	108	96	96	17:12:00
3322	108	90	90	17:32:00
3323	108	72	72	17:52:00
3324	108	16	16	18:12:00
3325	108	12	12	18:32:00
3326	108	11	11	18:52:00
3327	108	98	98	19:12:00
3328	108	32	32	19:33:00
3329	108	96	96	19:53:00
3330	108	90	90	20:13:00
3331	108	72	72	20:33:00
3332	108	16	16	20:53:00
3333	108	12	12	21:13:00
3334	108	98	98	21:41:00
3335	108	32	32	22:13:00
3336	108	96	96	22:43:00
3337	90	116	116	05:59:00
3338	90	112	112	06:29:00
3339	90	113	113	06:59:00
3340	90	115	115	07:29:00
3341	90	116	116	07:50:00
3342	90	117	117	08:10:00
3343	90	112	112	08:30:00
3344	90	113	113	08:50:00
3345	90	114	114	09:10:00
3346	90	115	115	09:30:00
3347	90	116	116	09:50:00
3348	90	117	117	10:10:00
3349	90	112	112	10:30:00
3350	90	113	113	10:50:00
3351	90	114	114	11:10:00
3352	90	115	115	11:30:00
3353	90	116	116	11:50:00
3354	90	117	117	12:10:00
3355	90	112	112	12:30:00
3356	90	113	113	12:50:00
3357	90	114	114	13:10:00
3358	90	115	115	13:30:00
3359	90	116	116	13:50:00
3360	90	117	117	14:10:00
3361	90	112	112	14:30:00
3362	90	113	113	14:50:00
3363	90	114	114	15:10:00
3364	90	115	115	15:30:00
3365	90	116	116	15:50:00
3366	90	117	117	16:10:00
3367	90	112	112	16:30:00
3368	90	113	113	16:50:00
3369	90	114	114	17:10:00
3370	90	115	115	17:30:00
3371	90	116	116	17:50:00
3372	90	117	117	18:10:00
3373	90	112	112	18:30:00
3374	90	113	113	18:50:00
3375	90	114	114	19:10:00
3376	90	115	115	19:30:00
3377	90	116	116	19:50:00
3378	90	112	112	20:10:00
3379	90	113	113	20:30:00
3380	90	114	114	20:50:00
3381	90	115	115	21:10:00
3382	90	116	116	21:30:00
3383	90	112	112	21:50:00
3384	90	113	113	22:10:00
3385	90	114	114	22:38:00
3386	109	112	112	05:33:00
3387	109	113	113	06:03:00
3388	109	115	115	06:33:00
3389	109	116	116	07:03:00
3390	109	112	112	07:33:00
3391	109	113	113	08:03:00
3392	109	115	115	08:23:00
3393	109	116	116	08:43:00
3394	109	117	117	09:03:00
3395	109	112	112	09:23:00
3396	109	113	113	09:43:00
3397	109	114	114	10:03:00
3398	109	115	115	10:23:00
3399	109	116	116	10:43:00
3400	109	117	117	11:03:00
3401	109	112	112	11:23:00
3402	109	113	113	11:43:00
3403	109	114	114	12:03:00
3404	109	115	115	12:23:00
3405	109	116	116	12:43:00
3406	109	117	117	13:03:00
3407	109	112	112	13:23:00
3408	109	113	113	13:43:00
3409	109	114	114	14:03:00
3410	109	115	115	14:23:00
3411	109	116	116	14:43:00
3412	109	117	117	15:03:00
3413	109	112	112	15:23:00
3414	109	113	113	15:43:00
3415	109	114	114	16:03:00
3416	109	115	115	16:23:00
3417	109	116	116	16:43:00
3418	109	117	117	17:03:00
3419	109	112	112	17:23:00
3420	109	113	113	17:43:00
3421	109	114	114	18:03:00
3422	109	115	115	18:23:00
3423	109	116	116	18:43:00
3424	109	117	117	19:03:00
3425	109	112	112	19:23:00
3426	109	113	113	19:43:00
3427	109	114	114	20:03:00
3428	109	115	115	20:23:00
3429	109	116	116	20:43:00
3430	109	112	112	21:03:00
3431	109	113	113	21:23:00
3432	109	114	114	21:45:00
3433	109	115	115	22:03:00
3434	109	116	116	22:25:00
3435	91	52	52	04:42:00
3436	91	93	93	05:12:00
3437	91	92	92	05:42:00
3438	91	53	53	06:12:00
3439	91	52	52	06:42:00
3440	91	93	93	07:12:00
3441	91	92	92	07:41:00
3442	91	53	53	08:10:00
3443	91	52	52	08:35:00
3444	91	48	48	08:55:00
3445	91	47	47	09:15:00
3446	91	67	67	09:35:00
3447	91	51	51	09:55:00
3448	91	53	53	10:15:00
3449	91	52	52	10:35:00
3450	91	48	48	10:55:00
3451	91	47	47	11:15:00
3452	91	67	67	11:35:00
3453	91	51	51	11:55:00
3454	91	53	53	12:15:00
3455	91	52	52	12:35:00
3456	91	48	48	12:55:00
3457	91	47	47	13:15:00
3458	91	67	67	13:35:00
3459	91	51	51	13:55:00
3460	91	53	53	14:15:00
3461	91	52	52	14:35:00
3462	91	48	48	14:55:00
3463	91	47	47	15:15:00
3464	91	67	67	15:35:00
3465	91	51	51	15:55:00
3466	91	53	53	16:15:00
3467	91	52	52	16:35:00
3468	91	48	48	16:55:00
3469	91	47	47	17:15:00
3470	91	67	67	17:35:00
3471	91	51	51	17:55:00
3472	91	53	53	18:15:00
3473	91	52	52	18:35:00
3474	91	48	48	18:55:00
3475	91	47	47	19:15:00
3476	91	67	67	19:36:00
3477	91	51	51	19:56:00
3478	91	53	53	20:16:00
3479	91	52	52	20:36:00
3480	91	48	48	20:56:00
3481	91	47	47	21:16:00
3482	91	67	67	21:36:00
3483	91	51	51	21:56:00
3484	91	53	53	22:16:00
3485	91	52	52	22:38:00
3486	110	53	53	05:13:00
3487	110	52	52	05:43:00
3488	110	93	93	06:13:00
3489	110	92	92	06:43:00
3490	110	53	53	07:13:00
3491	110	52	52	07:43:00
3492	110	47	47	08:11:00
3493	110	67	67	08:39:00
3494	110	51	51	08:59:00
3495	110	53	53	09:19:00
3496	110	52	52	09:39:00
3497	110	48	48	09:59:00
3498	110	47	47	10:19:00
3499	110	67	67	10:39:00
3500	110	51	51	10:59:00
3501	110	53	53	11:19:00
3502	110	52	52	11:39:00
3503	110	48	48	11:59:00
3504	110	47	47	12:19:00
3505	110	67	67	12:39:00
3506	110	51	51	12:59:00
3507	110	53	53	13:19:00
3508	110	52	52	13:39:00
3509	110	48	48	13:59:00
3510	110	47	47	14:19:00
3511	110	67	67	14:39:00
3512	110	51	51	14:59:00
3513	110	53	53	15:19:00
3514	110	52	52	15:39:00
3515	110	48	48	15:59:00
3516	110	47	47	16:19:00
3517	110	67	67	16:39:00
3518	110	51	51	16:59:00
3519	110	53	53	17:19:00
3520	110	52	52	17:39:00
3521	110	48	48	17:59:00
3522	110	47	47	18:19:00
3523	110	67	67	18:39:00
3524	110	51	51	18:59:00
3525	110	53	53	19:19:00
3526	110	52	52	19:39:00
3527	110	48	48	20:00:00
3528	110	47	47	20:20:00
3529	110	67	67	20:40:00
3530	110	51	51	21:00:00
3531	110	53	53	21:20:00
3532	110	52	52	21:40:00
3533	110	48	48	22:00:00
3534	110	92	92	22:30:00
3535	92	86	86	04:57:00
3536	92	91	91	05:27:00
3537	92	27	27	05:57:00
3538	92	87	87	06:27:00
3539	92	86	86	06:57:00
3540	92	91	91	07:27:00
3541	92	27	27	07:56:00
3542	92	87	87	08:20:00
3543	92	85	85	08:40:00
3544	92	86	86	08:50:00
3546	92	84	84	09:10:00
3547	92	91	91	09:20:00
3548	92	94	94	09:30:00
3549	92	27	27	09:40:00
3550	92	89	89	09:50:00
3551	92	87	87	10:00:00
3552	92	88	88	10:10:00
3553	92	85	85	10:20:00
3554	92	86	86	10:30:00
3556	92	84	84	10:50:00
3557	92	91	91	11:00:00
3558	92	94	94	11:10:00
3559	92	27	27	11:20:00
3560	92	89	89	11:30:00
3561	92	87	87	11:40:00
3562	92	88	88	11:50:00
3563	92	85	85	12:00:00
3564	92	86	86	12:10:00
3566	92	84	84	12:30:00
3567	92	91	91	12:40:00
3568	92	94	94	12:50:00
3569	92	27	27	13:00:00
3570	92	89	89	13:10:00
3571	92	87	87	13:20:00
3572	92	88	88	13:30:00
3573	92	85	85	13:40:00
3574	92	86	86	13:50:00
3576	92	84	84	14:10:00
3577	92	91	91	14:20:00
3578	92	94	94	14:30:00
3579	92	27	27	14:40:00
3580	92	89	89	14:50:00
3581	92	87	87	15:00:00
3582	92	88	88	15:10:00
3583	92	85	85	15:20:00
3584	92	86	86	15:30:00
3586	92	84	84	15:50:00
3587	92	91	91	16:00:00
3588	92	94	94	16:10:00
3589	92	27	27	16:20:00
3590	92	89	89	16:30:00
3591	92	87	87	16:40:00
3592	92	88	88	16:50:00
3593	92	85	85	17:00:00
3594	111	27	27	05:01:00
3595	111	87	87	05:31:00
3596	111	86	86	06:01:00
3597	111	91	91	06:31:00
3598	111	27	27	07:01:00
3599	111	87	87	07:31:00
3600	111	86	86	08:00:00
3601	111	91	91	08:31:00
3602	111	27	27	08:55:00
3603	111	87	87	09:15:00
3604	111	88	88	09:25:00
3605	111	85	85	09:35:00
3606	111	86	86	09:45:00
3608	111	84	84	10:05:00
3609	111	91	91	10:15:00
3610	111	94	94	10:25:00
3611	111	27	27	10:35:00
3612	111	89	89	10:45:00
3613	111	87	87	10:55:00
3614	111	88	88	11:05:00
3615	111	85	85	11:15:00
3616	111	86	86	11:25:00
3618	111	84	84	11:45:00
3619	111	91	91	11:55:00
3620	111	94	94	12:05:00
3621	111	27	27	12:15:00
3622	111	89	89	12:25:00
3623	111	87	87	12:35:00
3624	111	88	88	12:45:00
3625	111	85	85	12:55:00
3626	111	86	86	13:05:00
3628	111	84	84	13:25:00
3629	111	91	91	13:35:00
3630	111	94	94	13:45:00
3631	111	27	27	13:55:00
3632	111	89	89	14:05:00
3633	111	87	87	14:15:00
3634	111	88	88	14:25:00
3635	111	85	85	14:35:00
3636	111	86	86	14:45:00
3638	111	84	84	15:05:00
3639	111	91	91	15:15:00
3640	111	94	94	15:25:00
3641	111	27	27	15:35:00
3642	111	89	89	15:45:00
3643	111	87	87	15:55:00
3644	111	88	88	16:05:00
3645	111	85	85	16:15:00
3646	111	86	86	16:25:00
3648	111	84	84	16:45:00
3649	111	91	91	16:55:00
3650	111	94	94	17:05:00
3651	111	27	27	17:15:00
3652	111	89	89	17:25:00
3653	93	41	41	04:40:00
3654	93	42	42	05:10:00
3655	93	44	44	05:40:00
3656	93	45	45	06:10:00
3657	93	46	46	06:40:00
3658	93	41	41	07:10:00
3659	93	42	42	07:41:00
3660	93	44	44	08:11:00
3661	93	45	45	08:38:00
3662	93	46	46	08:58:00
3663	93	40	40	09:18:00
3664	93	41	41	09:38:00
3665	93	42	42	09:58:00
3666	93	43	43	10:18:00
3667	93	44	44	10:38:00
3668	93	45	45	10:58:00
3669	93	46	46	11:18:00
3670	93	40	40	11:38:00
3671	93	41	41	11:58:00
3672	93	42	42	12:18:00
3673	93	43	43	12:38:00
3674	93	44	44	12:58:00
3675	93	45	45	13:18:00
3676	93	46	46	13:38:00
3677	93	40	40	13:58:00
3678	93	41	41	14:18:00
3679	93	42	42	14:38:00
3680	93	43	43	14:58:00
3681	93	44	44	15:18:00
3682	93	45	45	15:38:00
3683	93	46	46	15:58:00
3684	93	40	40	16:18:00
3685	93	41	41	16:38:00
3686	93	42	42	16:58:00
3687	93	43	43	17:18:00
3688	93	44	44	17:38:00
3689	93	45	45	17:58:00
3690	93	46	46	18:19:00
3691	93	40	40	18:39:00
3692	93	41	41	18:59:00
3693	93	42	42	19:19:00
3694	93	75	75	19:39:00
3695	93	74	74	19:59:00
3696	93	45	45	20:19:00
3697	93	46	46	20:39:00
3698	93	73	73	20:59:00
3699	93	41	41	21:19:00
3700	93	42	42	21:40:00
3701	93	75	75	22:00:00
3702	93	74	74	22:21:00
3703	93	76	76	22:41:00
3704	112	44	44	04:24:00
3705	112	45	45	04:54:00
3706	112	46	46	05:24:00
3707	112	41	41	05:54:00
3708	112	42	42	06:24:00
3709	112	44	44	06:54:00
3710	112	45	45	07:24:00
3711	112	46	46	07:53:00
3712	112	41	41	08:19:00
3713	112	42	42	08:49:00
3714	112	43	43	09:10:00
3715	112	44	44	09:30:00
3716	112	45	45	09:50:00
3717	112	46	46	10:10:00
3718	112	40	40	10:30:00
3719	112	41	41	10:50:00
3720	112	42	42	11:10:00
3721	112	43	43	11:30:00
3722	112	44	44	11:50:00
3723	112	45	45	12:10:00
3724	112	46	46	12:30:00
3725	112	40	40	12:50:00
3726	112	41	41	13:10:00
3727	112	42	42	13:30:00
3728	112	43	43	13:50:00
3729	112	44	44	14:10:00
3730	112	45	45	14:30:00
3731	112	46	46	14:50:00
3732	112	40	40	15:10:00
3733	112	41	41	15:30:00
3734	112	42	42	15:50:00
3735	112	43	43	16:10:00
3736	112	44	44	16:30:00
3737	112	45	45	16:50:00
3738	112	46	46	17:10:00
3739	112	40	40	17:30:00
3740	112	41	41	17:50:00
3741	112	42	42	18:10:00
3742	112	75	75	18:30:00
3743	112	74	74	18:50:00
3744	112	45	45	19:10:00
3745	112	46	46	19:30:00
3746	112	73	73	19:50:00
3747	112	41	41	20:10:00
3748	112	42	42	20:30:00
3749	112	75	75	20:50:00
3750	112	74	74	21:10:00
3751	112	76	76	21:30:00
3752	112	73	73	22:00:00
3753	112	41	41	22:33:00
3754	112	75	75	23:03:00
3162	88	1	138	15:55:00
3167	88	1	138	17:35:00
3172	88	1	138	19:15:00
3176	88	1	138	20:35:00
3180	88	1	138	21:55:00
3182	107	1	138	04:55:00
3185	107	1	138	06:25:00
3637	111	83	1	14:55:00
3647	111	83	1	16:35:00
3189	107	1	138	08:16:00
3193	107	1	138	09:37:00
3197	107	1	138	10:57:00
3202	107	1	138	12:37:00
3206	107	1	138	13:57:00
3210	107	1	138	15:17:00
3215	107	1	138	16:57:00
3220	107	1	138	18:37:00
3224	107	1	138	19:57:00
3228	107	1	138	21:17:00
3134	88	1	138	05:43:00
3137	88	1	138	07:13:00
3141	88	1	138	08:56:00
3145	88	1	138	10:16:00
3149	88	1	138	11:36:00
3154	88	1	138	13:16:00
3158	88	1	138	14:36:00
2285	79	21	155	04:43:00
2289	79	21	155	06:43:00
2293	79	21	155	08:38:00
2298	79	21	155	10:18:00
2303	79	21	155	11:58:00
2308	79	21	155	13:38:00
2313	79	21	155	15:18:00
2318	79	21	155	16:58:00
2323	79	21	155	18:38:00
2328	79	21	155	20:19:00
2333	79	21	155	21:58:00
2336	98	21	155	05:46:00
2340	98	21	155	07:47:00
2344	98	21	155	09:30:00
2349	98	21	155	11:10:00
2354	98	21	155	12:50:00
2359	98	21	155	14:30:00
2364	98	21	155	16:10:00
2369	98	21	155	17:50:00
2374	98	21	155	19:30:00
2379	98	21	155	21:08:00
2384	98	21	155	22:51:00
2380	98	20	217	21:28:00
3545	92	83	1	09:00:00
3555	92	83	1	10:40:00
3565	92	83	1	12:20:00
3575	92	83	1	14:00:00
3585	92	83	1	15:40:00
3607	111	83	1	09:55:00
3617	111	83	1	11:35:00
3627	111	83	1	13:15:00
3769	124	409	293	04:55:00
3770	124	416	302	05:20:00
3771	124	415	301	05:40:00
3772	124	413	300	06:02:00
3773	124	409	293	07:20:00
3774	124	409	293	07:30:00
3775	124	409	293	08:52:00
3776	124	409	293	09:44:00
3777	124	409	293	10:11:00
3778	124	1	1	19:19:00
3779	124	1	1	19:56:00
\.


--
-- Name: wyjazdy_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('wyjazdy_id_seq', 3779, true);


--
-- Data for Name: zajezdnia; Type: TABLE DATA; Schema: public; Owner: u2mical
--

COPY zajezdnia (id, nazwa) FROM stdin;
1	Podgórze
2	Nowa Huta
\.


--
-- Name: zajezdnia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: u2mical
--

SELECT pg_catalog.setval('zajezdnia_id_seq', 2, true);


--
-- Name: admin_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY admin
    ADD CONSTRAINT admin_pkey PRIMARY KEY (id);


--
-- Name: czasy_miedzy_przystankami_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY czasy_miedzy_przystankami
    ADD CONSTRAINT czasy_miedzy_przystankami_pkey PRIMARY KEY (id);


--
-- Name: kierowcy_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY kierowcy
    ADD CONSTRAINT kierowcy_pkey PRIMARY KEY (id);


--
-- Name: linie_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY linie
    ADD CONSTRAINT linie_pkey PRIMARY KEY (id);


--
-- Name: przystanki_na_trasie_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY przystanki_na_trasie
    ADD CONSTRAINT przystanki_na_trasie_pkey PRIMARY KEY (id);


--
-- Name: przystanki_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY przystanki
    ADD CONSTRAINT przystanki_pkey PRIMARY KEY (id);


--
-- Name: skargi_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY skargi
    ADD CONSTRAINT skargi_pkey PRIMARY KEY (id);


--
-- Name: tramwaje_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY tramwaje
    ADD CONSTRAINT tramwaje_pkey PRIMARY KEY (id);


--
-- Name: wyjazdy_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY wyjazdy
    ADD CONSTRAINT wyjazdy_pkey PRIMARY KEY (id);


--
-- Name: zajezdnia_pkey; Type: CONSTRAINT; Schema: public; Owner: u2mical; Tablespace: 
--

ALTER TABLE ONLY zajezdnia
    ADD CONSTRAINT zajezdnia_pkey PRIMARY KEY (id);


--
-- Name: ifk_rel_przystankinatrasie_prz; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_przystankinatrasie_prz ON przystanki_na_trasie USING btree (przystanki_id);


--
-- Name: ifk_rel_rzystankinatrasie_lini; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_rzystankinatrasie_lini ON przystanki_na_trasie USING btree (linie_id);


--
-- Name: ifk_rel_skargi_kierowcy; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_skargi_kierowcy ON skargi USING btree (kierowcy_id);


--
-- Name: ifk_rel_tramwaje_zajezdnie; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_tramwaje_zajezdnie ON tramwaje USING btree (zajezdnia_id);


--
-- Name: ifk_rel_wyjazdy_kierowcy; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_wyjazdy_kierowcy ON wyjazdy USING btree (kierowcy_id);


--
-- Name: ifk_rel_wyjazdy_linie; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_wyjazdy_linie ON wyjazdy USING btree (linie_id);


--
-- Name: ifk_rel_wyjazdy_tramwaje; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX ifk_rel_wyjazdy_tramwaje ON wyjazdy USING btree (tramwaje_id);


--
-- Name: przystanki_na_trasie_linie_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX przystanki_na_trasie_linie_fk ON przystanki_na_trasie USING btree (linie_id);


--
-- Name: przystanki_na_trasie_przystanki_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX przystanki_na_trasie_przystanki_fk ON przystanki_na_trasie USING btree (przystanki_id);


--
-- Name: skargi_kierowcy_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX skargi_kierowcy_fk ON skargi USING btree (kierowcy_id);


--
-- Name: tramwaje_zajezdnie_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX tramwaje_zajezdnie_fk ON tramwaje USING btree (zajezdnia_id);


--
-- Name: wyjazdy_kierowcy_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX wyjazdy_kierowcy_fk ON wyjazdy USING btree (kierowcy_id);


--
-- Name: wyjazdy_linie_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX wyjazdy_linie_fk ON wyjazdy USING btree (linie_id);


--
-- Name: wyjazdy_tramwaje_fk; Type: INDEX; Schema: public; Owner: u2mical; Tablespace: 
--

CREATE INDEX wyjazdy_tramwaje_fk ON wyjazdy USING btree (tramwaje_id);


--
-- Name: usun_skargi_kierowcy; Type: TRIGGER; Schema: public; Owner: u2mical
--

CREATE TRIGGER usun_skargi_kierowcy BEFORE DELETE ON kierowcy FOR EACH ROW EXECUTE PROCEDURE usun_skargi();


--
-- Name: przystanki_na_trasie_linie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY przystanki_na_trasie
    ADD CONSTRAINT przystanki_na_trasie_linie_id_fkey FOREIGN KEY (linie_id) REFERENCES linie(id);


--
-- Name: przystanki_na_trasie_przystanki_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY przystanki_na_trasie
    ADD CONSTRAINT przystanki_na_trasie_przystanki_id_fkey FOREIGN KEY (przystanki_id) REFERENCES przystanki(id);


--
-- Name: skargi_kierowcy_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY skargi
    ADD CONSTRAINT skargi_kierowcy_id_fkey FOREIGN KEY (kierowcy_id) REFERENCES kierowcy(id);


--
-- Name: tramwaje_zajezdnia_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY tramwaje
    ADD CONSTRAINT tramwaje_zajezdnia_id_fkey FOREIGN KEY (zajezdnia_id) REFERENCES zajezdnia(id);


--
-- Name: wyjazdy_kierowcy_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY wyjazdy
    ADD CONSTRAINT wyjazdy_kierowcy_id_fkey FOREIGN KEY (kierowcy_id) REFERENCES kierowcy(id);


--
-- Name: wyjazdy_linie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY wyjazdy
    ADD CONSTRAINT wyjazdy_linie_id_fkey FOREIGN KEY (linie_id) REFERENCES linie(id);


--
-- Name: wyjazdy_tramwaje_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: u2mical
--

ALTER TABLE ONLY wyjazdy
    ADD CONSTRAINT wyjazdy_tramwaje_id_fkey FOREIGN KEY (tramwaje_id) REFERENCES tramwaje(id);


--
-- Name: public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM postgres;
GRANT ALL ON SCHEMA public TO postgres;
GRANT ALL ON SCHEMA public TO PUBLIC;


--
-- PostgreSQL database dump complete
--

