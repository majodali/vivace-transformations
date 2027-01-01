create table country (
  id bigint not null generated always as identity,
  name text not null,
  founded date,
  primary key (id)
);

create table town (
  name text not null,
  country_id bigint not null,
  primary key (name)
);

create table visit (
  day date not null,
  number numeric not null,
  town text not null,
  wet boolean not null,
  note text not null,
  steps bigint not null,
  seen_from text,
  primary key (day, number)
);

alter table town add foreign key (country_id) references country (id);
alter table visit add foreign key (town) references town (name);
alter table visit add foreign key (seen_from) references town (name);
