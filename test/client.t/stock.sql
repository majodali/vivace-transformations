create table shop (
  town text not null,
  number integer not null,
  name text not null,
  primary key (town, number)
);

create table sale (
  id bigint not null generated always as identity,
  town text not null,
  number integer not null,
  next_town text,
  next_number integer,
  day date not null,
  primary key (id)
);

create table opening (
  town text not null,
  number integer not null,
  opens text not null,
  primary key (town, number)
);

alter table sale add foreign key (town, number) references shop (town, number);
alter table sale add foreign key (next_town, next_number) references shop (town, number) deferrable initially deferred;
alter table opening add foreign key (town, number) references shop (town, number) on delete cascade;
