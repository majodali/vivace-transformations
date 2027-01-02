create table a (
  id integer not null,
  primary key (id)
);

create table b (
  id integer not null,
  a integer not null,
  data jsonb not null,
  primary key (id)
);

alter table b add foreign key (a) references a (id);
