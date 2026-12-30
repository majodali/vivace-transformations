--
-- PostgreSQL database dump
--

\restrict tUGV2tu5WiRZ50w1IHcdWQImFcbJgnmzcfkrcuggzeuerM6R86gjCjXKqtkcrkw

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
-- Name: copy; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.copy (
    name text NOT NULL,
    title text,
    on_the_shelf boolean NOT NULL,
    kept_for text
);


--
-- Name: hold; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hold (
    member text NOT NULL,
    title text NOT NULL
);


--
-- Name: loan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.loan (
    copy text NOT NULL,
    member text NOT NULL
);


--
-- Name: member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.member (
    name text NOT NULL,
    joined date NOT NULL
);


--
-- Name: title; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.title (
    name text NOT NULL,
    pages bigint
);


--
-- Name: visit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.visit (
    member text NOT NULL,
    day date NOT NULL
);


--
-- Name: copy copy_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.copy
    ADD CONSTRAINT copy_pkey PRIMARY KEY (name);


--
-- Name: hold hold_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hold
    ADD CONSTRAINT hold_pkey PRIMARY KEY (member, title);


--
-- Name: loan loan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loan
    ADD CONSTRAINT loan_pkey PRIMARY KEY (copy);


--
-- Name: member member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_pkey PRIMARY KEY (name);


--
-- Name: title title_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.title
    ADD CONSTRAINT title_pkey PRIMARY KEY (name);


--
-- Name: visit visit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visit
    ADD CONSTRAINT visit_pkey PRIMARY KEY (member, day);


--
-- Name: copy_set_aside_for_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX copy_set_aside_for_idx ON public.copy USING btree (kept_for);


--
-- Name: copy_title_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX copy_title_idx ON public.copy USING btree (title);


--
-- Name: hold_title_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX hold_title_idx ON public.hold USING btree (title);


--
-- Name: loan_member_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX loan_member_idx ON public.loan USING btree (member);


--
-- Name: copy copy_set_aside_for_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.copy
    ADD CONSTRAINT copy_set_aside_for_fkey FOREIGN KEY (kept_for) REFERENCES public.member(name);


--
-- Name: copy copy_title_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.copy
    ADD CONSTRAINT copy_title_fkey FOREIGN KEY (title) REFERENCES public.title(name);


--
-- Name: hold hold_member_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hold
    ADD CONSTRAINT hold_member_fkey FOREIGN KEY (member) REFERENCES public.member(name);


--
-- Name: hold hold_title_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hold
    ADD CONSTRAINT hold_title_fkey FOREIGN KEY (title) REFERENCES public.title(name);


--
-- Name: loan loan_copy_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loan
    ADD CONSTRAINT loan_copy_fkey FOREIGN KEY (copy) REFERENCES public.copy(name);


--
-- Name: loan loan_member_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loan
    ADD CONSTRAINT loan_member_fkey FOREIGN KEY (member) REFERENCES public.member(name);


--
-- Name: visit visit_member_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visit
    ADD CONSTRAINT visit_member_fkey FOREIGN KEY (member) REFERENCES public.member(name);


--
-- PostgreSQL database dump complete
--

\unrestrict tUGV2tu5WiRZ50w1IHcdWQImFcbJgnmzcfkrcuggzeuerM6R86gjCjXKqtkcrkw

