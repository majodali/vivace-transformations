create table a (
  id bigint not null,
  primary key (id)
);

create table b (
  id bigint not null,
  a_id bigint not null,
  unique (a, id),
  primary key (id, a_id)
);

alter table a add foreign key (a_id) references b;
alter table b add foreign key (a_id) references c;
alter table c add foreign key (id) references a;
