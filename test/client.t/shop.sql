-- Made to be hard: numbered rows, one table with nothing else, keys of two columns, a unique
-- key, two foreign keys to one table, and values of every sort.
create table class (
  id bigint not null generated always as identity,
  code text not null,
  year numeric not null,
  begins date,
  open boolean,
  unique (code, year),
  primary key (id)
);
create table ticket ( id bigint not null generated always as identity, primary key (id) );
create table seat (
  class_id bigint not null,
  number numeric not null,
  constructor text,
  next_class_id bigint,
  primary key (class_id, number)
);
create table country ( code text not null, title text, primary key (code) );
alter table seat add foreign key (class_id) references class (id);
alter table seat add foreign key (next_class_id) references class (id);
