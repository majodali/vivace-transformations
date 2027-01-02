create table "Part Of" (
  id bigint not null,
  "order" smallint default 1 not null,
  "table" character varying(20),
  shade text not null,
  constraint only_up check ("order" >= 1),
  constraint some_kinds check ("table" in ('a', 'it''s', 'x, y')),
  constraint some_shades check (shade in ('dark', 'light')),
  constraint "Part Of_pkey" primary key (id)
);

create table sale (
  id bigint not null,
  region text,
  number integer,
  code character varying(9) not null,
  part bigint default 7,
  next_part bigint,
  constraint sale_id_check check (id <= 900),
  constraint sale_number_check check (number >= 1 and number <= 5),
  constraint sale_pkey primary key (id)
);

create table shop (
  region text not null,
  number integer not null,
  constraint shop_pkey primary key (region, number)
);

alter table sale add constraint one_part foreign key (part) references "Part Of" (id) on update restrict on delete set default;
alter table sale add constraint one_shop foreign key (region, number) references shop (region, number) on update cascade on delete set null deferrable initially deferred;
alter table sale add constraint other_shop foreign key (number, region) references shop (number, region);
alter table sale add constraint the_next foreign key (next_part) references "Part Of" (id) on delete cascade;

create index sale_by_code on sale (code);
create index sale_by_code_like on sale (code varchar_pattern_ops);
create unique index sale_by_shop on sale (region text_pattern_ops desc, number, id desc);
create index sale_by_turned on sale (number, region);
