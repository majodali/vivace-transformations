The change of docs/proposal.md, 20.2: the text comes of the choices, and is parsed back.

  $ E=../../examples/library
  $ for f in ../../metamodels/sql-change.domain $E/sql-change.transform ../../grammars/sql-change.grammar; do transform check $f; done
  sql-change (a metamodel): 26 kinds of thing, 95 facts, 8 constraints
  
  Sound.
  sql change (a transformation from old sql-schema and new sql-schema to sql-change): 5 choices, 125 definitions, 30 requirements, 33 rules
  
  Sound.
  sql-change (a grammar of sql-change): 46 parts
  
  Sound.
  $ transform parse $E/library-next.sql sql > library-next.model
  $ transform same library-next.model $E/library-next.model
  The same, but for what things are called here.
  $ transform apply $E/library-change.apply > library-change.model
  $ transform print library-change.model sql-change | diff - $E/library-change.sql
  $ transform parse $E/library-change.sql sql-change > back.model
  $ transform same library-change.model back.model
  The same, but for what things are called here.

A step of every sort.

  $ cp $E/sql-change.transform .
  $ for f in was now; do transform parse $f.sql sql > $f.model; done
  $ transform apply full.apply > full.model
  $ transform print full.model sql-change | tee full.sql
  begin;
  
  set constraints all immediate;
  
  alter table clerk drop constraint clerk_boss;
  alter table poster drop constraint poster_clerk_fkey;
  alter table shop drop constraint shop_place;
  alter table shop drop constraint shop_phone_key;
  alter table shelf drop constraint shelf_place;
  
  drop index clerk_by_boss;
  
  alter table shop rename to store;
  
  alter table clerk rename column shop to store;
  
  create table shift (
    clerk text not null,
    day date not null,
    shelf_shop bigint,
    constraint shift_day unique (day, shelf_shop),
    constraint shift_clerk primary key (clerk, day)
  );
  
  alter table store add column open boolean default 'true' not null;
  alter table store add column number bigint not null generated always as identity;
  alter table shelf add column row bigint default '1' not null;
  
  alter table store alter column open drop default;
  alter table shelf alter column row drop default;
  
  alter table store alter column size type text;
  alter table shelf alter column height type numeric;
  
  update store set street = 'it''s not known' where street is null;
  
  alter table store alter column street set not null;
  
  alter table store alter column opened drop not null;
  
  alter table shelf add constraint shelf_row primary key (shop, code, row);
  alter table store add unique (town);
  alter table clerk add constraint clerk_place unique (name, store);
  
  alter table shift add constraint shift_of foreign key (clerk) references clerk (name);
  alter table shift add foreign key (shelf_shop) references store (id);
  
  create index shelf_by_row on shelf (row);
  
  alter table shelf drop column note;
  alter table clerk drop column badge;
  
  drop table poster;
  
  commit;
  $ transform parse full.sql sql-change > back.model
  $ transform same full.model back.model
  The same, but for what things are called here.

What the tool cannot tell, it asks.

  $ sed '/^choices/,$d' full.apply > unsaid.apply
  $ transform apply unsaid.apply
  sql change applied to was and now
  
  Requirements not met (7)
    - "a table that is no longer there was renamed, or is dropped" fails where {o} is "poster": one of these must hold: "poster" stays; or "poster" is dropped.
    - "a table that is no longer there was renamed, or is dropped" fails where {o} is "shop": one of these must hold: "shop" stays; or "shop" is dropped.
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "clerk / badge" and {t} is "clerk": one of these must hold: "clerk / badge" stays; or "clerk / badge" is dropped.
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "clerk / shop" and {t} is "clerk": one of these must hold: "clerk / shop" stays; or "clerk / shop" is dropped.
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "shelf / note" and {t} is "shelf": one of these must hold: "shelf / note" stays; or "shelf / note" is dropped.
    - "a new column that is required is filled" fails where {n} is "clerk / store" and {t} is "clerk": this must hold: "clerk / store" is filled with some {text}.
    - "a new column that is required is filled" fails where {n} is "shelf / row" and {t} is "shelf": this must hold: "shelf / row" is filled with some {text}.
  
  Not applied.
  [1]

From one schema to itself there is nothing to do.

  $ sed 's/new: now/new: was/; /^choices/,$d' full.apply > none.apply
  $ transform apply none.apply > none.model
  $ transform print none.model sql-change
  begin;
  
  set constraints all immediate;
  
  commit;

Choices that do not hold together.

  $ change() { sed "$1" was.sql > next.sql; transform parse next.sql sql > next.model; printf 'apply: sql change\nto:\n  old: was\n  new: next\nchoices:\n' > next.apply; shift; for c in "$@"; do echo "  $c" >> next.apply; done; transform apply next.apply > next.out; grep '^  - ' next.out || (transform print next.out sql-change | grep -v '^$'); }

Dropped, and there.

  $ change '' 'clerk is dropped' 'shop / phone is dropped'
    - "a table that is no longer there was renamed, or is dropped" fails where {o} is "clerk": these must not both hold: "clerk" stays; and "clerk" is dropped.
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "shop / phone" and {t} is "shop": these must not both hold: "shop / phone" stays; and "shop / phone" is dropped.

Two from one, and one from another table.

  $ change 's/  note text/  remark text,\n  hint text/' 'shelf / remark was shelf / note' 'shelf / hint was shelf / note'
    - "a column was one column" fails where {o} is "shelf / note", {a} is "shelf / hint" and {b} is "shelf / remark" (and the other way round): this must hold: "shelf / hint" is "shelf / remark".
  $ change 's/  note text/  remark text/' 'shelf / remark was clerk / badge' 'shelf / note is dropped'
    - "a column stays in its table" fails where {o} is "clerk / badge", {n} is "shelf / remark", {t} is "shelf" and {s} is "clerk": this must hold: "shelf" goes on from "clerk".
  $ change 's/poster/bill/g; 1s/^/create table bill_two (\n  a text not null,\n  primary key (a)\n);\n/' 'bill was poster' 'bill_two was poster'
    - "a table was one table" fails where {o} is "poster", {a} is "bill" and {b} is "bill_two" (and the other way round): this must hold: "bill" is "bill_two".
    - "a new column that is required is filled" fails where {n} is "bill_two / a" and {t} is "bill_two": this must hold: "bill_two / a" is filled with some {text}.

A name that another has. A name that is free again can be taken.

  $ change 's/  street text/  STREET text/; s/  phone text/  street text/; s/STREET/phone/' 'shop / phone was shop / street' 'shop / street was shop / phone'
    - "a column does not take a name that another has" fails where {n} is "shop / phone", {o} is "shop / street", {p} is "shop / phone" and {t} is "shop": this must hold: "shop / phone" is "shop / street".
    - "a column does not take a name that another has" fails where {n} is "shop / street", {o} is "shop / phone", {p} is "shop / street" and {t} is "shop": this must hold: "shop / street" is "shop / phone".
  $ change 's/poster/P/g; s/clerk/poster/g; s/create table P /create table clerk /; s/table P /table clerk /; s/on P /on clerk /' 'poster was clerk' 'clerk was poster'
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "poster / clerk" and {t} is "poster": one of these must hold: "poster / clerk" stays; or "poster / clerk" is dropped.
    - "a table does not take a name that another has" fails where {n} is "clerk", {o} is "poster" and {p} is "clerk": this must hold: "clerk" is "poster".
    - "a table does not take a name that another has" fails where {n} is "poster", {o} is "clerk" and {p} is "poster": this must hold: "poster" is "clerk".
    - "a foreign key that stays keeps its name" fails where {k} is "foreign key 3", {l} is "foreign key 3" and {n} is "poster_boss": this must hold: "foreign key 3" is called "poster_boss".
    - "an index that stays keeps its name" fails where {i} is "index 2", {j} is "index 2" and {n} is "poster_by_boss": this must hold: "index 2" is called "poster_by_boss".
  $ change 's/  note text/  remark text,\n  note date/' 'shelf / remark was shelf / note'
  begin;
  set constraints all immediate;
  alter table shelf rename column note to remark;
  alter table shelf add column note date;
  commit;

Types that would lose something.

  $ change 's/opened date/opened bigint/; s/size numeric/size bigint/; s/height bigint/height date/; s/note text/note date/'
    - "what is neither text nor a whole number keeps its type, or becomes text" fails where {n} is "shop / opened" and {o} is "shop / opened": this must hold: "shop / opened" is text.
    - "what is neither text nor a whole number keeps its type, or becomes text" fails where {n} is "shop / size" and {o} is "shop / size": this must hold: "shop / size" is text.
    - "a whole number becomes a number or text" fails where {n} is "shelf / height" and {o} is "shelf / height": one of these must hold: "shelf / height" holds numeric; or "shelf / height" holds double precision; or "shelf / height" is text.
    - "text becomes a number, a truth or a uuid" fails where {n} is "shelf / note" and {o} is "shelf / note": one of these must hold: "shelf / note" holds numeric; or "shelf / note" holds boolean; or "shelf / note" holds uuid.
  $ change 's/note text/note bigint/; s/opened date/opened text/'
  begin;
  set constraints all immediate;
  alter table shop alter column opened type text;
  alter table shelf alter column note type bigint using note::bigint;
  commit;

Numbers for what had none, and none for what had them.

  $ change 's/height bigint/height bigint not null generated always as identity/'
    - "what was not numbered is not numbered now" fails where {n} is "shelf / height" and {o} is "shelf / height": this must hold: "shelf / height" is numbered.
  $ change 's/ generated always as identity//'
    - "what was numbered is numbered still" fails where {n} is "shop / id" and {o} is "shop / id": this must hold: "shop / id" is numbered.

What is new and required has to be filled, but not in a new table.

  $ change 's/  note text/  note text,\n  row bigint not null/'
    - "a new column that is required is filled" fails where {n} is "shelf / row" and {t} is "shelf": this must hold: "shelf / row" is filled with some {text}.
  $ change '1s/^/create table bill (\n  a text not null,\n  primary key (a)\n);\n/' 'bill / a is filled with "x"'
    - "only a table that was there has rows to fill" fails where {n} is "bill / a" and {t} is "bill": this must hold: "bill" was there.

A unique key of several columns has a name that has to be said.

  $ change '/unique (town, street)/d'
  begin;
  set constraints all immediate;
  alter table shop drop constraint shop_place;
  commit;
  $ sed 's/constraint shop_place //' was.sql > bare.sql
  $ transform parse bare.sql sql > bare.model
  $ sed 's/old: was/old: bare/' next.apply > bare.apply
  $ transform apply bare.apply
  sql change applied to bare and next
  
  Requirements not met (1)
    - "a unique key of several columns that is dropped has its name said" fails where {u} is "shop / unique key 1", {a} is "shop / street" and {b} is "shop / town" (and the other way round): this must hold: "shop / unique key 1" is called some {text}.
  
  Not applied.
  [1]

A table can have another key, unless something points to it. What points there would mean
other rows from then on.

  $ change 's/  primary key (title)/  primary key (clerk)/; s/  clerk text,/  clerk text not null,/'
  begin;
  set constraints all immediate;
  alter table poster drop constraint poster_pkey;
  alter table poster alter column clerk set not null;
  alter table poster add primary key (clerk);
  commit;
  $ change 's/  badge text,/  badge text not null,/; s/  unique (badge),/  unique (name),/; s/  primary key (name)/  primary key (badge)/; s/references clerk (name)/references clerk (badge)/'
    - "what is still pointed to keeps its key" fails where {k} is "foreign key 3", {l} is "foreign key 3", {p} is "foreign key 3 / pair 1", {q} is "foreign key 3 / pair 1", {c} is "clerk / boss", {d} is "clerk / boss", {t} is "clerk" and {s} is "clerk": this must hold: "clerk" keeps its key.
    - "what is still pointed to keeps its key" fails where {k} is "foreign key 4", {l} is "foreign key 4", {p} is "foreign key 4 / pair 1", {q} is "foreign key 4 / pair 1", {c} is "poster / clerk", {d} is "poster / clerk", {t} is "clerk" and {s} is "clerk": this must hold: "clerk" keeps its key.

What stays keeps its name, and a new schema need not say it.

  $ change 's/shop_place/place/; s/shelf_place/place_two/; s/constraint clerk_boss/constraint boss/; s/clerk_by_boss/by_boss/; s/  unique (phone)/  constraint one_phone unique (phone)/'
    - "a primary key that stays keeps its name" fails where {t} is "shelf", {o} is "shelf" and {n} is "place_two": this must hold: "shelf" has a key called "place_two".
    - "a unique key that stays keeps its name" fails where {u} is "shop / unique key 1", {v} is "shop / unique key 1" and {n} is "place": this must hold: "shop / unique key 1" is called "place".
    - "a unique key that stays keeps its name" fails where {u} is "shop / unique key 2", {v} is "shop / unique key 2" and {n} is "one_phone": this must hold: "shop / unique key 2" is called "one_phone".
    - "a foreign key that stays keeps its name" fails where {k} is "foreign key 3", {l} is "foreign key 3" and {n} is "boss": this must hold: "foreign key 3" is called "boss".
    - "an index that stays keeps its name" fails where {i} is "index 2", {j} is "index 2" and {n} is "by_boss": this must hold: "index 2" is called "by_boss".
  $ change 's/constraint [a-z_]* //; s/clerk_by_boss //'
  begin;
  set constraints all immediate;
  commit;

After a table and a column were renamed, the names in the database are still the old ones
(docs/proposal.md, 21.1). The old schema can say them.

  $ sed '/kept_for) references/d; /on copy (kept_for)/d' $E/library-next.sql > plain.sql
  $ sed 's/add foreign key (kept_for)/add constraint copy_set_aside_for_fkey foreign key (kept_for)/; s/index on copy (kept_for)/index copy_set_aside_for_idx on copy (kept_for)/' $E/library-next.sql > said.sql
  $ for f in plain said; do transform parse $f.sql sql > $f.model; transform print $f.model sql | diff - $f.sql; done
  $ printf 'apply: sql change\nto:\n  old: said\n  new: plain\n' > said.apply
  $ transform apply said.apply > steps.model
  $ transform print steps.model sql-change
  begin;
  
  set constraints all immediate;
  
  alter table copy drop constraint copy_set_aside_for_fkey;
  
  drop index copy_set_aside_for_idx;
  
  commit;

Keys of several columns, other indexes and checks (23.5). The names that PostgreSQL gives
are not guessed where there could be two.

  $ cat > plain.sql <<'E'
  > create table a (
  >   x integer not null,
  >   y integer not null,
  >   primary key (x, y)
  > );
  > 
  > create table b (
  >   id integer not null,
  >   x integer,
  >   y integer,
  >   z text,
  >   primary key (id)
  > );
  > E
  $ (cat plain.sql; cat <<'E') | sed 's/^  z text,/&\n  constraint up check (y >= 0),\n  constraint kinds check (z in ('"'a', 'b'"')),/' > later.sql
  > 
  > alter table b add constraint a_of_b foreign key (x, y) references a (x, y) on delete cascade;
  > 
  > create index on b (x);
  > create index b_down on b (x desc);
  > create unique index b_two on b (y, x);
  > create index b_z on b (z);
  > create index b_like on b (z text_pattern_ops);
  > E
  $ steps() { for f in old new; do transform parse $f.sql sql > $f.model; done; (printf 'apply: sql change\nto:\n  old: old\n  new: new\n\n'; echo "$1") > x.apply; transform apply x.apply > x.model && transform print x.model sql-change > x.sql && transform parse x.sql sql-change > y.model && transform same x.model y.model > z || cat x.model; sed '/^begin;$/d; /^commit;$/d; /^set constr/d; /^$/d' x.sql; }
  $ cp plain.sql old.sql; cp later.sql new.sql; steps
  alter table b add constraint up check (y >= 0);
  alter table b add constraint kinds check (z in ('a', 'b'));
  alter table b add constraint a_of_b foreign key (x, y) references a (x, y) on delete cascade;
  create index on b (x);
  create index b_down on b (x desc);
  create unique index b_two on b (y, x);
  create index b_z on b (z);
  create index b_like on b (z text_pattern_ops);
  $ cp later.sql old.sql; cp plain.sql new.sql; steps
  alter table b drop constraint a_of_b;
  alter table b drop constraint up;
  alter table b drop constraint kinds;
  drop index b_x_idx;
  drop index b_down;
  drop index b_two;
  drop index b_z;
  drop index b_like;
  $ cp later.sql new.sql; steps

Another order, another answer, another number, other texts. A list in another order is the same.

  $ change2() { cp later.sql old.sql; sed "$1" later.sql > new.sql; steps "$2"; }
  $ change2 's/(y, x)/(x, y)/; s/on delete cascade/on update cascade on delete set null deferrable initially deferred/; s/>= 0/>= 1/'
  alter table b drop constraint a_of_b;
  alter table b drop constraint up;
  drop index b_two;
  alter table b add constraint up check (y >= 1);
  alter table b add constraint a_of_b foreign key (x, y) references a (x, y) on update cascade on delete set null deferrable initially deferred;
  create unique index b_two on b (x, y);
  $ change2 's/(x, y) ref\(.*\) (x, y)/(y, x) ref\1 (y, x)/; '"s/'a', 'b'/'b', 'a'/"
  $ change2 's/(x desc)/(x)/; s/unique index/index/; s/y >= 0/y >= 0 and y <= 9/; '"s/, 'b'/, 'c'/; s/ text_pattern_ops/ varchar_pattern_ops/"
  alter table b drop constraint up;
  alter table b drop constraint kinds;
  drop index b_x_idx;
  drop index b_down;
  drop index b_two;
  drop index b_like;
  alter table b add constraint up check (y >= 0 and y <= 9);
  alter table b add constraint kinds check (z in ('a', 'c'));
  create index on b (x);
  create index b_down on b (x);
  create index b_two on b (y, x);
  create index b_like on b (z varchar_pattern_ops);

A column with another type: its checks go and come back. Its index stays, and PostgreSQL
makes it anew.

  $ change2 's/^  z text/  z character varying(9)/'
  alter table b drop constraint kinds;
  alter table b alter column z type character varying(9);
  alter table b add constraint kinds check (z in ('a', 'b'));

A column that goes takes its checks with it, and each index that has it. What should stay of
those is made anew, by the same name.

  $ change2 '/^  y integer,/d; /constraint up/d; /a_of_b/d; s/(y, x)/(x)/; s/(x desc)/(z)/' 'choices:
  >   b / y is dropped'
  alter table b drop constraint a_of_b;
  alter table b drop constraint up;
  drop index b_down;
  drop index b_two;
  create index b_down on b (z);
  create unique index b_two on b (x);
  alter table b drop column y;

Two indexes that say the same are told apart by their names.

  $ printf 'create index one on b (z);\ncreate index two on b (z);\n' > both
  $ (cat plain.sql; echo; cat both) > old.sql; (cat plain.sql; echo; sed 1d both) > new.sql; steps
  drop index one;
  $ cp old.sql new.sql; steps
  $ sed 's/ one / /; s/ two / /' old.sql > x; mv x old.sql; sed '/ two /d' new.sql > x; mv x new.sql; steps | grep '^  - ' | cut -c1-110
    - "an index that is dropped has its name said, if another is of its column" fails where {i} is "index 1", {j

An old name goes with the one that has it, also where another says what the old one said.

  $ (cat plain.sql; echo; sed 1d both) > old.sql; (cat plain.sql; echo; echo 'create unique index two on b (z);'; echo 'create index on b (z);') > new.sql; steps
  drop index two;
  create unique index two on b (z);
  create index on b (z);

Two that say the same, one of them without a name, are not matched: one is made anew.

  $ (cat plain.sql; echo; cat both) > old.sql; sed 's/ two / /' old.sql > new.sql; steps
  drop index two;
  create index on b (z);

Names that PostgreSQL gives to what is dropped.

  $ cat >> plain.sql <<'E'
  > 
  > alter table b add foreign key (x, y) references a (x, y);
  > 
  > create index on b (x);
  > create index on b (x desc);
  > create index on b (y, x);
  > E
  $ sed 's/^  z text,/&\n  check (y >= 0),\n  check (x >= 0),\n  check (x <= 5),/' plain.sql > old.sql; sed '/^alter/,$d' plain.sql > new.sql
  $ steps | grep '^  - ' | cut -c1-150
    - "a foreign key of several columns that is dropped has its name said" fails where {k} is "foreign key 1", {p} is "foreign key 1 / pair 1" and {q} i
    - "an index of several columns that is dropped has its name said" fails where {i} is "index 3", {p} is "index 3 / index part 1", {q} is "index 3 / i
    - "an index that is dropped has its name said, if another is of its column" fails where {i} is "index 1", {j} is "index 2", {p} is "index 1 / index 
    - "an index that is dropped has its name said, if another is of its column" fails where {i} is "index 3", {j} is "index 1", {p} is "index 3 / index 
    - "an index that is dropped has its name said, if another is of its column" fails where {i} is "index 3", {j} is "index 2", {p} is "index 3 / index 
    - "a check that is dropped has its name said, if another is of its column" fails where {k} is "b / check 2", {l} is "b / check 3" and {c} is "b / x"
  $ sed '/(x desc)/d; /(y, x)/d; /^alter/d; /(x <= 5)/d' old.sql > x; mv x old.sql; steps
  alter table b drop constraint b_y_check;
  alter table b drop constraint b_x_check;
  drop index b_x_idx;

What does not fit when a change is parsed.

  $ parse() { printf '%s\n' "$1" > x.sql; transform parse x.sql sql-change; }
  $ parse 'begin; set constraints all immediate; drop table order; commit;'
  x.sql cannot be read.
    Here there is "order", a word that no name can be, where the grammar has a name. [line 1]
  [2]
  $ parse 'begin; set constraints all immediate; drop table a;'
  x.sql cannot be read.
    Here the text ends, where the grammar has "drop" or "commit". [line 2]
  [2]
  $ parse 'begin; set constraints all immediate; drop table a; drop index b; commit;'
  x.sql cannot be read.
    Here there is "index", where the grammar has "table". [line 1]
  [2]
  $ parse 'begin; set constraints all immediate; alter table a alter column b type text using c::text; commit;'
  x.sql as sql-change
  
  Does not hold (1)
    - For the changed sort "changed sort 1": `{changed sort} is of the column {text}` has exactly one {text}, and here it has 2: "b" and "c".
  
  Not a valid model of sql-change.
  [1]

Every type to every other (docs/proposal.md, 22.5): one table for each, with a column for every
type that it is to become. These are the ones that are taken.

  $ cat > sorts <<'END'
  > smallint
  > integer
  > bigint
  > numeric
  > numeric(8, 2)
  > numeric(8, 1)
  > double precision
  > text
  > character varying
  > character varying(9)
  > boolean
  > date
  > timestamp with time zone
  > uuid
  > jsonb
  > json
  > END
  $ pairs() { awk -v old=$1 '{ t[NR] = $0 } END { for (i = 1; i <= NR; i++) { printf "create table f%d (\n  id bigint not null,\n", i; for (j = 1; j <= NR; j++) if (i != j) printf "  c%d %s,\n", j, (old ? t[i] : t[j]); print "  primary key (id)\n);\n" } }' sorts > $2.sql; transform parse $2.sql sql > $2.model; }
  $ pairs 1 from; pairs 0 into
  $ printf 'apply: sql change\nto:\n  old: from\n  new: into\n' > pairs.apply
  $ transform apply pairs.apply | sed -n 's/.*{n} is "f\([0-9]*\) \/ c\([0-9]*\)".*/\1 \2/p' | sort -u > refused
  $ awk 'FNR == 1 { file++ } file == 1 { t[++n] = $0 } file == 2 { no[$1, $2] = 1 } END { for (i = 1; i <= n; i++) { printf "%s ->", t[i]; for (j = 1; j <= n; j++) if (i != j && !((i, j) in no)) printf " %s;", t[j]; print "" } }' sorts refused
  smallint -> integer; bigint; numeric; numeric(8, 2); numeric(8, 1); double precision; text; character varying; character varying(9);
  integer -> smallint; bigint; numeric; numeric(8, 2); numeric(8, 1); double precision; text; character varying; character varying(9);
  bigint -> smallint; integer; numeric; numeric(8, 2); numeric(8, 1); text; character varying; character varying(9);
  numeric -> text; character varying; character varying(9);
  numeric(8, 2) -> numeric; text; character varying; character varying(9);
  numeric(8, 1) -> numeric; numeric(8, 2); text; character varying; character varying(9);
  double precision -> text; character varying; character varying(9);
  text -> smallint; integer; bigint; numeric; character varying; character varying(9); boolean; uuid;
  character varying -> smallint; integer; bigint; numeric; text; character varying(9); boolean; uuid;
  character varying(9) -> smallint; integer; bigint; numeric; text; character varying; boolean; uuid;
  boolean -> text; character varying; character varying(9);
  date -> text; character varying; character varying(9);
  timestamp with time zone -> text; character varying; character varying(9);
  uuid -> text; character varying; character varying(9);
  jsonb -> text; character varying; character varying(9);
  json -> text; character varying; character varying(9);

Only text that is read as something else has `using`. Elsewhere it would cut a value short, or
round it, without a word.

  $ retype() { for s in old new; do printf 'create table t (\n  id bigint not null,\n  x %s,\n  primary key (id)\n);\n' "$1" > $s.sql; transform parse $s.sql sql > $s.model; shift; done; printf 'apply: sql change\nto:\n  old: old\n  new: new\n' > retype.apply; transform apply retype.apply > retype.model; grep '^  - ' retype.model || transform print retype.model sql-change | grep alter; }
  $ retype 'text' 'integer'
  alter table t alter column x type integer using x::integer;
  $ retype 'text' 'character varying(4)'
  alter table t alter column x type character varying(4);
  $ retype 'character varying(9)' 'character varying(4)'
  alter table t alter column x type character varying(4);
  $ retype 'numeric(8, 2)' 'numeric(9, 3)'
  alter table t alter column x type numeric(9, 3);
  $ retype 'numeric(8, 2)' 'numeric(9, 1)'
    - "no digits after the point are lost" fails where {n} is "t / x" and {o} is "t / x": this must hold: "t / x" has the digits after the point of "t / x".
  $ retype 'numeric(8, 2)' 'numeric'
  alter table t alter column x type numeric;
  $ retype 'timestamp with time zone' 'date'
    - "what is neither text nor a whole number keeps its type, or becomes text" fails where {n} is "t / x" and {o} is "t / x": this must hold: "t / x" is text.
  $ retype 'bigint' 'double precision'
    - "a bigint does not become a double precision" fails where {n} is "t / x" and {o} is "t / x": this must hold: it is not so that "t / x" holds double precision.

A default is set, changed and dropped. With another type it goes before, and comes after.

  $ retype 'text' "text default 'a'"
  alter table t alter column x set default 'a';
  $ retype "text default 'a'" "text default 'b'"
  alter table t alter column x drop default;
  alter table t alter column x set default 'b';
  $ retype "text default 'a'" 'text'
  alter table t alter column x drop default;
  $ retype "text default '5'" 'text default 5'
  alter table t alter column x drop default;
  alter table t alter column x set default 5;
  $ retype 'integer default 5' 'bigint default 5'
  alter table t alter column x drop default;
  alter table t alter column x type bigint;
  alter table t alter column x set default 5;
  $ retype 'timestamp with time zone' 'timestamp with time zone default now() not null'
  alter table t alter column x set default now();
  alter table t alter column x set not null;
  $ retype 'integer not null generated always as identity' 'bigint not null generated always as identity'
  alter table t alter column x type bigint;
  $ retype 'integer not null generated always as identity' 'integer not null generated by default as identity'
    - "how a number can be given was so" fails where {n} is "t / x" and {o} is "t / x": this must hold: "t / x" can be given its number.
  $ retype 'integer not null generated by default as identity' 'integer not null generated always as identity'
    - "how a number can be given stays" fails where {n} is "t / x" and {o} is "t / x": this must hold: "t / x" can be given its number.

A new column that has a default needs nothing to fill it. If it is given something, that is for
the rows that are there.

  $ cat > new.sql <<'END'
  > create table t (
  >   id bigint not null,
  >   at timestamp with time zone default now() not null,
  >   fee numeric(8, 2) default 1.5 not null,
  >   number integer not null generated by default as identity,
  >   primary key (id)
  > );
  > 
  > create table u (
  >   id smallint not null generated by default as identity,
  >   name character varying(9) default 'none' not null,
  >   open boolean default true,
  >   primary key (id)
  > );
  > END
  $ printf 'create table t (\n  id bigint not null,\n  primary key (id)\n);\n' > old.sql
  $ for f in old new; do transform parse $f.sql sql > $f.model; done
  $ printf '\nchoices:\n  t / fee is filled with "0"\n' >> retype.apply
  $ transform apply retype.apply > retype.model
  $ transform print retype.model sql-change | tee retype.sql
  begin;
  
  set constraints all immediate;
  
  create table u (
    id smallint not null generated by default as identity,
    name character varying(9) default 'none' not null,
    open boolean default true,
    primary key (id)
  );
  
  alter table t add column at timestamp with time zone default now() not null;
  alter table t add column fee numeric(8, 2) default '0' not null;
  alter table t add column number integer not null generated by default as identity;
  
  alter table t alter column fee drop default;
  
  alter table t alter column fee set default 1.5;
  
  commit;
  $ transform parse retype.sql sql-change > back.model
  $ transform same retype.model back.model
  The same, but for what things are called here.
  $ parse 'begin; set constraints all immediate; alter table t alter column x set; commit;'
  x.sql as sql-change
  
  Does not hold (1)
    - "a new default is one thing" fails where {d} is "new default 1": one of these must hold: "new default 1" starts as the text some {text}; or "new default 1" starts as the number some {number}; or "new default 1" starts as some {start}.
  
  Not a valid model of sql-change.
  [1]
