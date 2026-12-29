The library's tables as PostgreSQL, printed from the model written by hand: the text
of docs/proposal.md, 11.2. Parsed, that text is the model again.

  $ E=../../examples/library
  $ transform check ../../grammars/sql.grammar
  sql (a grammar of sql-schema): 7 parts
  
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
  
  alter table shop add foreign key (best_shelf_id) references shelf;
  alter table shelf add foreign key (shop) references shop;
  alter table slot add foreign key (shelf_id) references shelf;
  alter table badge add foreign key (slot_id) references slot;
  alter table sales_order add foreign key (badge_id) references badge;
  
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
  
  alter table shelf add foreign key (shop) references shop;
  alter table shop add foreign key (best_shelf_id) references shelf;

Reserved words are not names.

  $ transform apply reserved.apply > reserved.model
  $ transform print reserved.model sql
  shelves as sql
  
  Cannot be printed (2)
    - The table "order" has a name that sql keeps for itself. Give it another.
    - The column "check" has a name that sql keeps for itself. Give it another.
  [1]

What is not SQL, or not of the form that the grammar has.

  $ for f in word inline quoted sort; do echo "-- $f"; transform parse $f.sql sql; done
  -- word
  word.sql cannot be read.
    Here there is "order", a word that no name can be, where the grammar has the name of a column, "unique" or "primary". [line 3]
  -- inline
  inline.sql cannot be read.
    Here there is "primary", a word that no name can be, where the grammar has "not", "generated" or ",". [line 2]
  -- quoted
  quoted.sql cannot be read.
    Here there is """, where the grammar has the name of a table. [line 1]
  -- sort
  sort.sql cannot be read.
    Here there is "integer", where the grammar has a sort (numeric, boolean, bigint, text, date). [line 2]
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
    - "a foreign key leads to a primary key of one column" fails where {k} is "foreign key 1", {t} is "a", {a} is "a / x" and {b} is "a / y" (and the other way round): this must hold: "a / x" is "a / y".
  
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

Indexes: one to a column, with no name, and of a column that is there. A field that is the
whole key of its record has none.

  $ sed 's/^create index on loan (member);/&\n&/' $E/library.sql > two.sql
  $ sed 's/index on loan/index loan_by on loan/' $E/library.sql > named.sql
  $ sed 's/on hold (title)/on hold (title, member)/' $E/library.sql > wide.sql
  $ sed 's/on loan (member)/on loan (title)/' $E/library.sql > astray.sql
  $ for f in two named wide astray; do echo "-- $f"; transform parse $f.sql sql; done
  -- two
  two.sql as sql
  
  Does not hold (1)
    - "a column has one index" fails where {a} is "index 3", {b} is "index 4" and {c} is "loan / member" (and the other way round): this must hold: "index 3" is "index 4".
  
  Not a valid model of sql-schema.
  -- named
  named.sql cannot be read.
    Here there is "loan_by", where the grammar has "on". [line 48]
  -- wide
  wide.sql cannot be read.
    Here there is ",", where the grammar has ");". [line 49]
  -- astray
  astray.sql as sql
  
  Problems (1)
    - The text does not say that "title" is in "loan". [line 48]
  
  Not a valid model of sql-schema.
  [1]
  $ grep -v 'create index' $E/library.sql > plain.sql
  $ transform parse plain.sql sql > plain.model
  $ transform print plain.model sql | tail -1
  alter table reminder add foreign key (copy) references copy;
  $ sed '/^choices:/,$d' $E/library-sql.apply > unasked.apply
  $ cp $E/sql-from-records.transform $E/library-records.model .
  $ transform apply unasked.apply > unasked.model
  $ transform print unasked.model sql | grep index
  create index on copy (title);
  create index on copy (set_aside_for);
  create index on loan (member);
  create index on hold (member);
  create index on hold (title);
  create index on reminder (member);
  create index on reminder (copy);
