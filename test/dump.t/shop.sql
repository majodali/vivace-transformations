--
-- PostgreSQL database dump
--

\restrict abc

-- Dumped from database version 16.16

SET statement_timeout = 0;
SET client_encoding = 'UTF8';
SELECT pg_catalog.set_config('search_path', '', false);

SET default_tablespace = '';

--
-- Name: clerk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clerk (
    name text NOT NULL,
    shop bigint NOT NULL,
    "position" text
);


--
-- Name: shop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.shop (
    id bigint NOT NULL,
    town text NOT NULL,
    size numeric,
    opened date,
    open boolean
);


--
-- Name: shop_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.shop ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.shop_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: values; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."values" (
    "row" bigint NOT NULL,
    shop bigint NOT NULL
);


ALTER TABLE ONLY public.clerk
    ADD CONSTRAINT clerk_pkey PRIMARY KEY (name);


ALTER TABLE ONLY public.clerk
    ADD CONSTRAINT one_place UNIQUE (shop, "position");


ALTER TABLE ONLY public.shop
    ADD CONSTRAINT shop_pkey PRIMARY KEY (id);


ALTER TABLE ONLY public."values"
    ADD CONSTRAINT values_pkey PRIMARY KEY ("row", shop);


CREATE INDEX clerk_by_place ON public.clerk USING btree ("position");


ALTER TABLE ONLY public.clerk
    ADD CONSTRAINT clerk_shop_fkey FOREIGN KEY (shop) REFERENCES public.shop(id);


--
-- PostgreSQL database dump complete
--

\unrestrict abc

