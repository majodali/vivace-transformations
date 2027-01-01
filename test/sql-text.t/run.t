The library's tables as PostgreSQL, printed from the model written by hand: the text
of docs/proposal.md, 11.2. Parsed, that text is the model again.

  $ E=../../examples/library
  $ transform check ../../grammars/sql.grammar
  sql (a grammar of sql-schema): 22 parts
  
  Sound.
  $ transform print $E/library-sql.model sql | diff - $E/library.sql
  $ transform parse $E/library.sql sql > library.model
  $ transform same library.model $E/library-sql.model
  The same, but for what things are called here.

All the way from the data model.

  $ cp $E/*.transform $E/library-records.model .
  $ transform apply $E/library-sql.apply > made.model
  $ transform print made.model sql | diff - $E/library.sql

Numbered records, unique keys, and two tables that point to each other.

  $ transform apply shelves.apply > shelves-sql.model
  $ transform print shelves-sql.model sql | tee shelves.sql
  create table shop (
    no numeric not null,
    best_shelf_id bigint,
    primary key (no)
  );
  
  create table shelf (
    id bigint not null generated always as identity,
    shop numeric not null,
    code text not null,
    unique (shop, code),
    primary key (id)
  );
  
  create table slot (
    id bigint not null generated always as identity,
    shelf_id bigint not null,
    place numeric not null,
    unique (shelf_id, place),
    primary key (id)
  );
  
  create table badge (
    id bigint not null generated always as identity,
    slot_id bigint not null,
    unique (slot_id),
    primary key (id)
  );
  
  create table sales_order (
    day date not null,
    badge_id bigint not null,
    is_paid boolean not null,
    primary key (day, badge_id)
  );
  
  alter table shop add foreign key (best_shelf_id) references shelf (id);
  alter table shelf add foreign key (shop) references shop (no);
  alter table slot add foreign key (shelf_id) references shelf (id);
  alter table badge add foreign key (slot_id) references slot (id);
  alter table sales_order add foreign key (badge_id) references badge (id);
  
  create index on shop (best_shelf_id);
  create index on shelf (shop);
  create index on slot (shelf_id);
  create index on sales_order (badge_id);
  $ transform parse shelves.sql sql > back.model
  $ transform same shelves-sql.model back.model
  The same, but for what things are called here.

In capitals, all on one line.

  $ tr 'a-z\n' 'A-Z ' < shelves.sql > loud.sql
  $ transform parse loud.sql sql > loud.model
  $ transform same shelves-sql.model loud.model
  The same, but for what things are called here.
  $ transform apply one-id.apply > one-id.model
  $ transform print one-id.model sql > one-id.sql
  $ transform parse one-id.sql sql > one-id-back.model
  $ transform same one-id.model one-id-back.model
  The same, but for what things are called here.

By hand, in another layout.

  $ transform parse messy.sql sql > messy.model
  $ transform print messy.model sql
  create table shop (
    no numeric not null,
    best_shelf_id bigint,
    primary key (no)
  );
  
  create table shelf (
    id bigint not null generated always as identity,
    shop numeric not null,
    code text not null,
    unique (shop, code),
    unique (code),
    primary key (id)
  );
  
  alter table shelf add foreign key (shop) references shop (no);
  alter table shop add foreign key (best_shelf_id) references shelf (id);

A reserved word is a name in double quotes, and no name without them (23.2).

  $ transform apply reserved.apply > reserved.model
  $ transform print reserved.model sql
  create table shop (
    no numeric not null,
    best_shelf_id bigint,
    primary key (no)
  );
  
  create table shelf (
    id bigint not null generated always as identity,
    shop numeric not null,
    code text not null,
    unique (shop, code),
    primary key (id)
  );
  
  create table slot (
    id bigint not null generated always as identity,
    shelf_id bigint not null,
    place numeric not null,
    unique (shelf_id, place),
    primary key (id)
  );
  
  create table badge (
    id bigint not null generated always as identity,
    slot_id bigint not null,
    unique (slot_id),
    primary key (id)
  );
  
  create table "order" (
    day date not null,
    badge_id bigint not null,
    "check" boolean not null,
    primary key (day, badge_id)
  );
  
  alter table shop add foreign key (best_shelf_id) references shelf (id);
  alter table shelf add foreign key (shop) references shop (no);
  alter table slot add foreign key (shelf_id) references shelf (id);
  alter table badge add foreign key (slot_id) references slot (id);
  alter table "order" add foreign key (badge_id) references badge (id);
  
  create index on shop (best_shelf_id);
  create index on shelf (shop);
  create index on slot (shelf_id);
  create index on "order" (badge_id);

What is not SQL, or not of the form that the grammar has.

  $ for f in word inline quoted sort; do echo "-- $f"; transform parse $f.sql sql; done
  -- word
  word.sql cannot be read.
    Here there is "order", a word that no name can be, where the grammar has the name of a column, "constraint", "unique", "check" or "primary". [line 3]
  -- inline
  inline.sql cannot be read.
    Here there is "primary", a word that no name can be, where the grammar has "default", "not", "generated" or ",". [line 2]
  -- quoted
  quoted.sql cannot be read.
    Here there is "a" in double quotes, a name that needs none, where the grammar has the name of a table. [line 1]
  -- sort
  sort.sql cannot be read.
    Here there is "money", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 2]
  [2]

What fits the grammar, and is not a schema.

  $ for f in names twice pair no-key; do echo "-- $f"; transform parse $f.sql sql; done
  -- names
  names.sql as sql
  
  Problems (4)
    - "a" is not the name of a column in this text. [line 9]
    - The text does not say that "a_id" is in "a". [line 13]
    - "c" is not the name of a table in this text. [line 14]
    - "c" is not the name of a table in this text. [line 15]
  
  Not a valid model of sql-schema.
  -- twice
  twice.sql as sql
  
  Problems (1)
    - "id" could be any of 2 columns here: "a / id" and "a / id (2)". [line 4]
  
  Not a valid model of sql-schema.
  -- pair
  pair.sql as sql
  
  Does not hold (2)
    - "what is in the primary key is required" fails where {c} is "a / y": this must hold: "a / y" is required.
    - "a foreign key leads to all of the primary key" fails where {k} is "foreign key 1", {c} is "a / y" and {t} is "a": this must hold: some {p: pair} is in "foreign key 1"; and {p} leads to "a / y".
  
  Not a valid model of sql-schema.
  -- no-key
  no-key.sql as sql
  
  Does not hold (1)
    - "every table has a primary key" fails where {t} is "a": this must hold: some {c: column} is in "a"; and {c} is in the primary key.
  
  Not a valid model of sql-schema.
  [1]

The columns of a key can be in any order, and none can be there twice.

  $ cat > turned.sql <<'E'
  > create table seat (
  >   room text not null,
  >   number numeric not null,
  >   badge text not null,
  >   unique (badge, room),
  >   primary key (number, room)
  > );
  > E
  $ transform parse turned.sql sql | grep 'key'
  unique keys:
    seat / unique key 1
    seat / badge counts in seat / unique key 1
    seat / room counts in seat / unique key 1
    seat / unique key 1 is on seat
    seat / number is in the primary key
    seat / room is in the primary key
  $ sed 's/(number, room)/(number, room, number)/' turned.sql > again.sql
  $ transform parse again.sql sql
  again.sql as sql
  
  Does not agree with itself (1)
    - One column is here more than once. [line 6]
  [1]

Indexes: of a column that is there, one column or several (23.3). A field that is the whole
key of its record has none.

  $ sed 's/^create index on loan (member);/&\n&/' $E/library.sql > two.sql
  $ sed 's/on hold (title)/on hold (title, member)/' $E/library.sql > wide.sql
  $ sed 's/on loan (member)/on loan (title)/' $E/library.sql > astray.sql
  $ for f in two wide; do transform parse $f.sql sql > $f.model; transform print $f.model sql | diff - $f.sql; done
  $ transform parse astray.sql sql
  astray.sql as sql
  
  Problems (1)
    - The text does not say that "title" is in "loan". [line 48]
  
  Not a valid model of sql-schema.
  [1]
  $ grep -v 'create index' $E/library.sql > plain.sql
  $ transform parse plain.sql sql > plain.model
  $ transform print plain.model sql | tail -1
  alter table reminder add foreign key (copy) references copy (name);
  $ sed '/^choices:/,$d' $E/library-sql.apply > unasked.apply
  $ transform apply unasked.apply > unasked.model
  $ transform print unasked.model sql | grep index
  create index on copy (title);
  create index on copy (set_aside_for);
  create index on loan (member);
  create index on hold (member);
  create index on hold (title);
  create index on reminder (member);
  create index on reminder (copy);

Keys and indexes can have names (docs/proposal.md, 21.3).

  $ cat > given.sql <<'E'
  > create table shelf (
  >   room text not null,
  >   number bigint not null,
  >   place text,
  >   above bigint,
  >   constraint one_place unique (room, place),
  >   constraint shelf_key primary key (number)
  > );
  > 
  > alter table shelf add constraint stands_under foreign key (above) references shelf (number);
  > 
  > create index shelf_by_above on shelf (above);
  > E
  $ transform parse given.sql sql > given.model
  $ grep called given.model
    shelf / unique key 1 is called "one_place"
    shelf has a key called "shelf_key"
    foreign key 1 is called "stands_under"
    index 1 is called "shelf_by_above"
  $ transform print given.model sql | diff - given.sql

Foreign keys of two columns and what they answer, indexes and checks of every form.

  $ cat > every.sql <<'E'
  > create table shop (
  >   town text not null,
  >   no integer not null,
  >   primary key (town, no)
  > );
  > 
  > create table sale (
  >   id bigint not null,
  >   town text,
  >   no integer,
  >   "order" smallint not null,
  >   state character varying(9) not null,
  >   constraint counted check ("order" >= 1 and "order" <= 99),
  >   check (no >= 0),
  >   check (id <= 2147483647),
  >   check (state in ('open', 'it''s paid')),
  >   primary key (id)
  > );
  > 
  > alter table sale add foreign key (town, no) references shop (town, no) on update cascade on delete set null deferrable initially deferred;
  > alter table sale add constraint again foreign key (no, town) references shop (no, town) on delete restrict;
  > 
  > create index on sale (no, town desc);
  > create unique index no_two on sale (state varchar_pattern_ops desc, "order");
  > create index on sale (town text_pattern_ops);
  > E
  $ transform parse every.sql sql > every.model
  $ grep 'foreign key 1\|index 2\|check [14]' every.model
    foreign key 1
    foreign key 1 / pair 1
    foreign key 1 / pair 2
    index 2
    index 2 / index part 1
    index 2 / index part 2
    sale / check 1
    sale / check 4
    sale / check 4 / option 1
    sale / check 4 / option 2
    sale / check 1 is called "counted"
    sale / check 1 is of sale / order
    sale / check 1 wants at least 1
    sale / check 1 wants at most 99
    sale / check 1 is on sale
    sale / check 4 is of sale / state
    sale / check 4 / option 1 says "open"
    sale / check 4 / option 1 is of sale / check 4
    sale / check 4 / option 2 says "it's paid"
    sale / check 4 / option 2 is of sale / check 4
    sale / check 4 is on sale
    foreign key 1 is on sale
    foreign key 1 / pair 1 is from sale / town
    foreign key 1 / pair 1 is in foreign key 1
    foreign key 1 / pair 2 is from sale / no
    foreign key 1 / pair 2 is in foreign key 1
    foreign key 1 leads to shop
    foreign key 1 / pair 1 leads to shop / town
    foreign key 1 / pair 2 leads to shop / no
    foreign key 1 answers a new key with cascade
    foreign key 1 answers a deletion with set null
    foreign key 1 is looked at last
    index 2 is unique
    index 2 is called "no_two"
    index 2 is on sale
    index 2 / index part 1 is of sale / state
    index 2 / index part 1 compares by varchar_pattern_ops
    index 2 / index part 1 goes down
    index 2 / index part 1 is in index 2
    index 2 / index part 2 is of sale / order
    index 2 / index part 2 is in index 2
  $ transform print every.model sql | diff - every.sql

What PostgreSQL would refuse, or write in a form that we do not read.

  $ try() { sed "$1" every.sql > x.sql; transform parse x.sql sql | tail -n +2; }
  $ try 's/(town, no) references shop (town, no)/(town, no) references shop (no, town)/'
  
  Does not hold (2)
    - "a foreign key holds what the primary key holds" fails where {p} is "foreign key 1 / pair 1", {c} is "sale / town", {d} is "shop / no" and {s} is "integer": this must hold: "sale / town" holds "integer".
    - "a foreign key holds what the primary key holds" fails where {p} is "foreign key 1 / pair 2", {c} is "sale / no", {d} is "shop / town" and {s} is "text": this must hold: "sale / no" holds "text".
  
  Not a valid model of sql-schema.
  $ try 's/(town, no) references shop (town, no)/(town, no) references shop (town)/'
    Here there is ")", where the grammar has ",". [line 20]
  $ try 's/(town, no) references shop (town, no)/(town) references shop (town)/'
  
  Does not hold (1)
    - "a foreign key leads to all of the primary key" fails where {k} is "foreign key 1", {c} is "shop / no" and {t} is "shop": this must hold: some {p: pair} is in "foreign key 1"; and {p} leads to "shop / no".
  
  Not a valid model of sql-schema.
  $ try 's/^  no integer,/  no integer not null,/'
  
  Does not hold (1)
    - "what is set to null may be null" fails where {k} is "foreign key 1", {p} is "foreign key 1 / pair 2" and {c} is "sale / no": this must hold: it is not so that "sale / no" is required.
  
  Not a valid model of sql-schema.
  $ try 's/no >= 0/town >= 0/; s/2147483647/2147483648/; s/"order" >= 1/"order" >= -1/'
  
  Does not hold (3)
    - "a check of numbers is of a whole number" fails where {k} is "sale / check 2" and {c} is "sale / town": this must hold: "sale / check 2" wants at least no {number}; and "sale / check 2" wants at most no {number}.
    - "the smallest number of a check is not below zero, nor too large for an integer" fails where {k} is "sale / check 1" and {n} is -1: this must hold: -1 is at least 0; and -1 is at most 2147483647.
    - "the largest number of a check is not below zero, nor too large for an integer" fails where {k} is "sale / check 3" and {n} is 2147483648: this must hold: 2147483648 is at least 0; and 2147483648 is at most 2147483647.
  
  Not a valid model of sql-schema.
  $ try "s/state in (.*)/state in ('open'))/"
  
  Does not hold (1)
    - "a check of texts has two or more" fails where {o} is "sale / check 4 / option 1" and {k} is "sale / check 4": this must hold: some {p: option} is of "sale / check 4"; and {p} is not "sale / check 4 / option 1".
  
  Not a valid model of sql-schema.
  $ try "s/town text_pattern_ops/no text_pattern_ops/"
  
  Does not hold (1)
    - "only a text is found by like" fails where {p} is "index 3 / index part 1" and {c} is "sale / no": one of these must hold: "sale / no" holds text; or "sale / no" holds character varying.
  
  Not a valid model of sql-schema.
  $ try 's/"order" <= 99/no <= 99/'
  
  Does not hold (1)
    - For the check "sale / check 1": `{check} is of {column}` has exactly one {column}, and here it has 2: "sale / order" and "sale / no".
  
  Not a valid model of sql-schema.
  $ try 's/ initially deferred//'
    Here there is ";", where the grammar has "initially". [line 20]
  $ try 's/no_two/"no_two"/'
    Here there is "no_two" in double quotes, a name that needs none, where the grammar has a name or "on". [line 24]

What cannot be a name in our texts is refused.

  $ sed 's/one_place/table/' given.sql > no.sql
  $ transform parse no.sql sql
  no.sql cannot be read.
    Here there is "table", a word that no name can be, where the grammar has a name. [line 6]
  [2]
  $ sed 's/called "one_place"/called "One.place"/' given.model > no.model
  $ transform print no.model sql
  given as sql
  
  Cannot be printed (1)
    - The text "One.place" is written as a name, and is not one. A name in sql is a small letter or "_", then small letters, digits or "_"; or, in double quotes, letters, digits, single spaces, "_", "-" and "$".
  [1]

Types, what limits them, and what a column starts as (docs/proposal.md, 22.3). Only what goes
together is taken, and one spelling of each.

  $ one() { printf 'create table t (\n  id bigint not null,\n  x %s,\n  primary key (id)\n);\n' "$1" > typed.sql; transform parse typed.sql sql > typed.model && transform print typed.model sql | sed -n 3p || tail -n +2 typed.model | grep .; }
  $ one 'character varying(40)'
    x character varying(40),
  $ one "character varying(9) default 'x' not null"
    x character varying(9) default 'x' not null,
  $ one 'numeric(8, 2) default 1.50'
    x numeric(8, 2) default 1.5,
  $ one 'numeric(8,2) default -3'
    x numeric(8, 2) default -3,
  $ one 'smallint not null generated always as identity'
    x smallint not null generated always as identity,
  $ one 'integer not null generated by default as identity'
    x integer not null generated by default as identity,
  $ one 'varchar(40)'
    Here there is "varchar", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 3]
  $ one 'int'
    Here there is "int", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 3]
  $ one 'integer(4)'
    Here there is "(", where the grammar has "default", "not", "generated" or ",". [line 3]
  $ one 'numeric(8)'
    Here there is ")", where the grammar has ",". [line 3]
  $ one 'text not null generated always as identity'
  Does not hold (1)
    - "only a whole number is numbered" fails where {c} is "t / x": one of these must hold: "t / x" holds bigint; or "t / x" holds integer; or "t / x" holds smallint.
  Not a valid model of sql-schema.
  $ one 'integer generated by default as identity'
  Does not hold (1)
    - "what is numbered is required" fails where {c} is "t / x": this must hold: "t / x" is required.
  Not a valid model of sql-schema.
  $ one 'integer default 5 not null generated always as identity'
  Does not hold (1)
    - "what is numbered starts as nothing else" fails where {c} is "t / x": this must hold: "t / x" starts as the text no {text}; and "t / x" starts as the number no {number}; and "t / x" starts as no {start}.
  Not a valid model of sql-schema.
  $ one "text not null default 'x'"
    Here there is "default", a word that no name can be, where the grammar has "generated" or ",". [line 3]
  $ one 'text default lower()'
    Here there is "lower", where the grammar has a text in single quotes, a number or a start (gen_random_uuid(), false, now(), true). [line 3]

Said of a model, a limit is refused where the type has none.

  $ one 'text'
    x text,
  $ limit() { { grep -v '^$' typed.model; echo "  t / x $1"; } > limited.model; transform check limited.model | tail -n +2 | grep .; }
  $ limit 'has at most 4 characters'
  Does not hold (1)
    - "only a character varying has so many characters" fails where {c} is "t / x": this must hold: "t / x" holds character varying.
  Not a valid model of sql-schema.
  $ limit 'has at most 8 digits'
  Does not hold (1)
    - "only a numeric has so many digits" fails where {c} is "t / x": this must hold: "t / x" holds numeric; and "t / x" has some {number} digits after the point.
  Not a valid model of sql-schema.
  $ limit 'has 2 digits after the point'
  Does not hold (1)
    - "digits after the point are some of the digits" fails where {c} is "t / x": this must hold: "t / x" has at most some {number} digits.
  Not a valid model of sql-schema.
  $ limit 'can be given its number'
  Does not hold (1)
    - "only what is numbered can be given its number" fails where {c} is "t / x": this must hold: "t / x" is numbered.
  Not a valid model of sql-schema.
