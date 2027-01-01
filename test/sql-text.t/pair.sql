create table a (
  x text not null,
  y text,
  primary key (x, y)
);

create table b (
  x text not null,
  primary key (x)
);

alter table b add foreign key (x) references a (x);
