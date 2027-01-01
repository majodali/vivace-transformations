create table member (
  name text not null,
  joined date not null,
  primary key (name)
);

create table title (
  name text not null,
  pages bigint,
  primary key (name)
);

create table copy (
  name text not null,
  title text,
  on_the_shelf boolean not null,
  kept_for text,
  primary key (name)
);

create table loan (
  copy text not null,
  member text not null,
  primary key (copy)
);

create table hold (
  member text not null,
  title text not null,
  primary key (member, title)
);

create table visit (
  member text not null,
  day date not null,
  primary key (member, day)
);

alter table copy add foreign key (title) references title (name);
alter table copy add foreign key (kept_for) references member (name);
alter table loan add foreign key (copy) references copy (name);
alter table loan add foreign key (member) references member (name);
alter table hold add foreign key (member) references member (name);
alter table hold add foreign key (title) references title (name);
alter table visit add foreign key (member) references member (name);

create index on copy (title);
create index on copy (kept_for);
create index on loan (member);
create index on hold (title);
