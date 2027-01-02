--
-- PostgreSQL database dump
--

\restrict abc

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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
-- Name: Part Of; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Part Of" (
    id bigint NOT NULL,
    "order" smallint DEFAULT 1 NOT NULL,
    "table" character varying(20),
    shade text NOT NULL,
    CONSTRAINT only_up CHECK (("order" >= 1)),
    CONSTRAINT some_kinds CHECK ((("table")::text = ANY ((ARRAY['a'::character varying, 'it''s'::character varying, 'x, y'::character varying])::text[]))),
    CONSTRAINT some_shades CHECK ((shade = ANY (ARRAY['dark'::text, 'light'::text])))
);


--
-- Name: sale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale (
    id bigint NOT NULL,
    region text,
    number integer,
    code character varying(9) NOT NULL,
    part bigint DEFAULT 7,
    next_part bigint,
    CONSTRAINT sale_id_check CHECK ((id <= 900)),
    CONSTRAINT sale_number_check CHECK (((number >= 1) AND (number <= 5)))
);


--
-- Name: shop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shop (
    region text NOT NULL,
    number integer NOT NULL
);


--
-- Name: Part Of Part Of_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Part Of"
    ADD CONSTRAINT "Part Of_pkey" PRIMARY KEY (id);


--
-- Name: sale sale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT sale_pkey PRIMARY KEY (id);


--
-- Name: shop shop_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.shop
    ADD CONSTRAINT shop_pkey PRIMARY KEY (number, region);


--
-- Name: sale_by_code; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sale_by_code ON public.sale USING btree (code);


--
-- Name: sale_by_code_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sale_by_code_like ON public.sale USING btree (code varchar_pattern_ops);


--
-- Name: sale_by_shop; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sale_by_shop ON public.sale USING btree (region text_pattern_ops DESC, number, id DESC);


--
-- Name: sale_by_turned; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sale_by_turned ON public.sale USING btree (number, region);


--
-- Name: sale one_part; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT one_part FOREIGN KEY (part) REFERENCES public."Part Of"(id) ON UPDATE RESTRICT ON DELETE SET DEFAULT;


--
-- Name: sale one_shop; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT one_shop FOREIGN KEY (region, number) REFERENCES public.shop(region, number) ON UPDATE CASCADE ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED;


--
-- Name: sale other_shop; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT other_shop FOREIGN KEY (number, region) REFERENCES public.shop(number, region);


--
-- Name: sale the_next; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale
    ADD CONSTRAINT the_next FOREIGN KEY (next_part) REFERENCES public."Part Of"(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict abc

