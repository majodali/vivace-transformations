create table member (
  name text not null,
  primary key (name)
);

create table title (
  name text not null,
  primary key (name)
);

create table copy (
  name text not null,
  title text,
  on_the_shelf boolean not null,
  set_aside_for text,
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

create table reminder (
  member text not null,
  copy text not null,
  primary key (member, copy)
);

alter table copy add foreign key (title) references title (name);
alter table copy add foreign key (set_aside_for) references member (name);
alter table loan add foreign key (copy) references copy (name);
alter table loan add foreign key (member) references member (name);
alter table hold add foreign key (member) references member (name);
alter table hold add foreign key (title) references title (name);
alter table reminder add foreign key (member) references member (name);
alter table reminder add foreign key (copy) references copy (name);

create index on copy (title);
create index on copy (set_aside_for);
create index on loan (member);
create index on hold (title);
create index on reminder (copy);
