create table shop (
  id bigint not null generated always as identity,
  town text not null,
  street text,
  phone text,
  opened date not null,
  size numeric,
  constraint shop_place unique (town, street),
  unique (phone),
  primary key (id)
);

create table shelf (
  shop bigint not null,
  code text not null,
  height bigint,
  note text,
  constraint shelf_place primary key (shop, code)
);

create table clerk (
  name text not null,
  shop bigint not null,
  boss text,
  badge text,
  unique (badge),
  primary key (name)
);

create table poster (
  title text not null,
  clerk text,
  primary key (title)
);

alter table shelf add foreign key (shop) references shop (id);
alter table clerk add foreign key (shop) references shop (id);
alter table clerk add constraint clerk_boss foreign key (boss) references clerk (name);
alter table poster add foreign key (clerk) references clerk (name);

create index on clerk (shop);
create index clerk_by_boss on clerk (boss);
create index on poster (clerk);
