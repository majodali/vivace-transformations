create table store (
  id bigint not null generated always as identity,
  town text not null,
  street text not null,
  phone text,
  opened date,
  size text,
  open boolean not null,
  number bigint not null generated always as identity,
  unique (town),
  primary key (id)
);

create table shelf (
  shop bigint not null,
  code text not null,
  height numeric,
  row bigint not null,
  constraint shelf_row primary key (shop, code, row)
);

create table clerk (
  name text not null,
  store bigint not null,
  boss text,
  constraint clerk_place unique (store, name),
  primary key (name)
);

create table shift (
  clerk text not null,
  day date not null,
  shelf_shop bigint,
  constraint shift_day unique (day, shelf_shop),
  constraint shift_clerk primary key (clerk, day)
);

alter table shelf add foreign key (shop) references store (id);
alter table clerk add foreign key (store) references store (id);
alter table shift add constraint shift_of foreign key (clerk) references clerk (name);
alter table shift add foreign key (shelf_shop) references store (id);

create index on clerk (store);
create index shelf_by_row on shelf (row);
