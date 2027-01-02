begin;

set constraints all immediate;

alter table reminder drop constraint reminder_member_fkey;
alter table reminder drop constraint reminder_copy_fkey;

alter table copy rename column set_aside_for to kept_for;

create table visit (
  member text not null,
  day date not null,
  primary key (member, day)
);

alter table member add column joined date default '2026-01-01' not null;
alter table title add column pages bigint;

alter table member alter column joined drop default;

alter table visit add foreign key (member) references member (name);

drop table reminder;

commit;
