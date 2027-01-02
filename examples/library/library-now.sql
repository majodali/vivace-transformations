create table copy (
  name text not null,
  title text,
  on_the_shelf boolean not null,
  kept_for text,
  constraint copy_pkey primary key (name)
);

create table hold (
  member text not null,
  title text not null,
  constraint hold_pkey primary key (member, title)
);

create table loan (
  copy text not null,
  member text not null,
  constraint loan_pkey primary key (copy)
);

create table member (
  name text not null,
  joined date not null,
  constraint member_pkey primary key (name)
);

create table title (
  name text not null,
  pages bigint,
  constraint title_pkey primary key (name)
);

create table visit (
  member text not null,
  day date not null,
  constraint visit_pkey primary key (member, day)
);

alter table copy add constraint copy_set_aside_for_fkey foreign key (kept_for) references member (name);
alter table copy add constraint copy_title_fkey foreign key (title) references title (name);
alter table hold add constraint hold_member_fkey foreign key (member) references member (name);
alter table hold add constraint hold_title_fkey foreign key (title) references title (name);
alter table loan add constraint loan_copy_fkey foreign key (copy) references copy (name);
alter table loan add constraint loan_member_fkey foreign key (member) references member (name);
alter table visit add constraint visit_member_fkey foreign key (member) references member (name);

create index copy_set_aside_for_idx on copy (kept_for);
create index copy_title_idx on copy (title);
create index hold_title_idx on hold (title);
create index loan_member_idx on loan (member);
