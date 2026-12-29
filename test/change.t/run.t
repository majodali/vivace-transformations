The change of docs/proposal.md, 20.2: the text comes of the choices, and is parsed back.

  $ E=../../examples/library
  $ for f in ../../metamodels/sql-change.domain $E/sql-change.transform ../../grammars/sql-change.grammar; do transform check $f; done
  sql-change (a metamodel): 19 kinds of thing, 45 facts, 2 constraints
  
  Sound.
  sql change (a transformation from old sql-schema and new sql-schema to sql-change): 9 choices, 35 definitions, 16 requirements, 23 rules
  
  Sound.
  sql-change (a grammar of sql-change): 21 parts
  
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
    unique (day, shelf_shop),
    primary key (clerk, day)
  );
  
  alter table store add column open boolean not null default 'true';
  alter table store add column number bigint not null generated always as identity;
  alter table shelf add column row bigint not null default '1';
  
  alter table store alter column open drop default;
  alter table shelf alter column row drop default;
  
  alter table store alter column size type text using size::text;
  alter table shelf alter column height type numeric using height::numeric;
  
  update store set street = 'it''s not known' where street is null;
  
  alter table store alter column street set not null;
  
  alter table store alter column opened drop not null;
  
  alter table shelf add primary key (shop, code, row);
  alter table store add unique (town);
  alter table clerk add unique (name, store);
  
  alter table shift add foreign key (clerk) references clerk;
  alter table shift add foreign key (shelf_shop) references store;
  
  create index on shelf (row);
  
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
  
  commit;

Choices that do not hold together.

  $ change() { cp was.sql next.sql; sed -i "$1" next.sql; transform parse next.sql sql > next.model; printf 'apply: sql change\nto:\n  old: was\n  new: next\nchoices:\n' > next.apply; shift; for c in "$@"; do echo "  $c" >> next.apply; done; transform apply next.apply > next.out; grep '^  - ' next.out || (transform print next.out sql-change | grep -v '^$'); }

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
    - "a unique key of several columns that is dropped has its name said" fails where {u} is "shop / unique key 1", {a} is "shop / street" and {b} is "shop / town" (and the other way round): this must hold: "shop / unique key 1" is called some {text}.
  $ change 's/poster/P/g; s/clerk/poster/g; s/create table P /create table clerk /; s/table P /table clerk /; s/on P /on clerk /' 'poster was clerk' 'clerk was poster'
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is "poster / clerk" and {t} is "poster": one of these must hold: "poster / clerk" stays; or "poster / clerk" is dropped.
    - "a table does not take a name that another has" fails where {n} is "clerk", {o} is "poster" and {p} is "clerk": this must hold: "clerk" is "poster".
    - "a table does not take a name that another has" fails where {n} is "poster", {o} is "clerk" and {p} is "poster": this must hold: "poster" is "clerk".
  $ change 's/  note text/  remark text,\n  note date/' 'shelf / remark was shelf / note'
  begin;
  alter table shelf rename column note to remark;
  alter table shelf add column note date;
  commit;

Types that would lose something.

  $ change 's/opened date/opened bigint/; s/size numeric/size bigint/; s/height bigint/height date/; s/note text/note date/'
    - "what is neither text nor a whole number stays as it is, or becomes text" fails where {n} is "shop / opened" and {o} is "shop / opened": this must hold: "shop / opened" holds text.
    - "what is neither text nor a whole number stays as it is, or becomes text" fails where {n} is "shop / size" and {o} is "shop / size": this must hold: "shop / size" holds text.
    - "a whole number becomes a number or text" fails where {n} is "shelf / height" and {o} is "shelf / height": one of these must hold: "shelf / height" holds numeric; or "shelf / height" holds text.
    - "text becomes a number" fails where {n} is "shelf / note" and {o} is "shelf / note": one of these must hold: "shelf / note" holds numeric; or "shelf / note" holds bigint.
  $ change 's/note text/note bigint/; s/opened date/opened text/'
  begin;
  alter table shop alter column opened type text using opened::text;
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
    - "a unique key of several columns that is dropped has its name said" fails where {u} is "shop / unique key 1", {a} is "shop / street" and {b} is "shop / town" (and the other way round): this must hold: "shop / unique key 1" is called some {text}.

A table can have another key, unless something points to it. What points there would mean
other rows from then on.

  $ change 's/  primary key (title)/  primary key (clerk)/; s/  clerk text,/  clerk text not null,/'
  begin;
  alter table poster drop constraint poster_pkey;
  alter table poster alter column clerk set not null;
  alter table poster add primary key (clerk);
  commit;
  $ change 's/  badge text,/  badge text not null,/; s/  unique (badge),/  unique (name),/; s/  primary key (name)/  primary key (badge)/'
    - "what is still pointed to keeps its key" fails where {k} is "foreign key 3", {l} is "foreign key 3", {c} is "clerk / boss", {d} is "clerk / boss", {t} is "clerk" and {s} is "clerk": this must hold: "clerk" keeps its key.
    - "what is still pointed to keeps its key" fails where {k} is "foreign key 4", {l} is "foreign key 4", {c} is "poster / clerk", {d} is "poster / clerk", {t} is "clerk" and {s} is "clerk": this must hold: "clerk" keeps its key.

What does not fit when a change is parsed.

  $ parse() { printf '%s\n' "$1" > x.sql; transform parse x.sql sql-change; }
  $ parse 'begin; drop table order; commit;'
  x.sql cannot be read.
    Here there is "order", a word that no name can be, where the grammar has a name. [line 1]
  [2]
  $ parse 'begin; drop table a;'
  x.sql cannot be read.
    Here the text ends, where the grammar has "drop" or "commit". [line 2]
  [2]
  $ parse 'begin; drop table a; drop index b; commit;'
  x.sql cannot be read.
    Here there is "index", where the grammar has "table". [line 1]
  [2]
  $ parse 'begin; alter table a alter column b type text using c::text; commit;'
  x.sql cannot be read.
    Here there is "type", where the grammar has "drop" or "set". [line 1]
  [2]
