The library's database after a change, as pg_dump writes it (docs/proposal.md, 21.2).

  $ E=../../examples/library
  $ for f in ../../metamodels/pg-dump.domain ../../grammars/pg-dump.grammar $E/sql-from-dump.transform; do transform check $f; done
  pg-dump (a metamodel): 7 kinds of thing, 23 facts, 2 constraints
  
  Sound.
  pg-dump (a grammar of pg-dump): 10 parts
  
  Sound.
  sql from dump (a transformation from pg-dump to sql-schema): 0 choices, 1 definition, 3 requirements, 5 rules
  
  Sound.
  $ transform parse $E/library-dump.sql pg-dump > dump.model
  $ transform same dump.model $E/library-dump.model
  The same, but for what things are called here.
  $ transform apply $E/library-dump.apply > made.model
  $ transform print made.model sql | diff - $E/library-now.sql
  $ transform parse $E/library-now.sql sql > now.model

It is what its file says: from the one to the other there is nothing to do.

  $ cp $E/sql-change.transform $E/sql-from-dump.transform .
  $ transform parse $E/library-next.sql sql > next.model
  $ change() { printf 'apply: sql change\nto:\n  old: %s\n  new: %s\n' $1 $2 > c.apply; transform apply c.apply > c.model; transform print c.model sql-change; }
  $ change now next
  begin;
  
  commit;

The next change drops a key and an index by the names that they have there.

  $ sed '/kept_for) references/d; /on copy (kept_for)/d' $E/library-next.sql > plain.sql
  $ transform parse plain.sql sql > plain.model
  $ change now plain
  begin;
  
  alter table copy drop constraint copy_set_aside_for_fkey;
  
  drop index copy_set_aside_for_idx;
  
  commit;

Every sort of statement, names in quotes, and keys of both kinds mixed.

  $ transform parse shop.sql pg-dump > shop.model
  $ printf 'apply: sql from dump\nto: shop\n' > shop.apply
  $ transform apply shop.apply > read.model
  $ transform print read.model sql
  create table clerk (
    name text not null,
    shop bigint not null,
    position text,
    constraint one_place unique (shop, position),
    constraint clerk_pkey primary key (name)
  );
  
  create table shop (
    id bigint not null generated always as identity,
    town text not null,
    size numeric,
    opened date,
    open boolean,
    constraint shop_pkey primary key (id)
  );
  
  create table values (
    row bigint not null,
    shop bigint not null,
    constraint values_pkey primary key (row, shop)
  );
  
  alter table clerk add constraint clerk_shop_fkey foreign key (shop) references shop;
  
  create index clerk_by_place on clerk (position);
  $ transform print shop.model pg-dump > again.sql
  $ transform parse again.sql pg-dump > again.model
  $ transform same shop.model again.model
  The same, but for what things are called here.

Every type, limit and default (22.2). typed.sql is what PostgreSQL 16 made of typed-schema.sql,
and that comes back as it was written.

  $ transform parse typed.sql pg-dump > typed.model
  $ sed 's/to: shop/to: typed/' shop.apply > typed.apply
  $ transform apply typed.apply > typed-made.model
  $ transform print typed-made.model sql | diff - typed-schema.sql
  $ transform print typed.model pg-dump > typed-again.sql
  $ transform parse typed-again.sql pg-dump > typed-again.model
  $ transform same typed.model typed-again.model
  The same, but for what things are called here.

What our schemas do not have is refused, and not passed over.

  $ try() { sed "$1" shop.sql > x.sql; transform parse x.sql pg-dump | tail -n +2; }
  $ try 's/size numeric/size bytea/'
    Here there is "bytea", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 33]
  $ try 's/size numeric/size integer[]/'
    Here there is "[", where the grammar has "DEFAULT", "NOT", "," or ")". [line 33]
  $ try 's/size numeric/size character varying(9) COLLATE pg_catalog."C"/'
    Here there is "COLLATE", a word that no name can be, where the grammar has "DEFAULT", "NOT", "," or ")". [line 33]
  $ try 's/opened date/opened timestamp without time zone/'
    Here there is "timestamp", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 34]
  $ try 's/opened date/opened timestamp(3) with time zone/'
    Here there is "timestamp", where the grammar has "character", "numeric(" or a sort (timestamp with time zone, character varying, double precision, smallint, numeric, integer, boolean, bigint, jsonb, text, date, uuid, json). [line 34]
  $ try "s/opened date/opened date DEFAULT CURRENT_DATE/"
    Here there is "CURRENT_DATE", a word that no name can be, where the grammar has a text in single quotes, a number or a start (gen_random_uuid(), false, now(), true). [line 34]
  $ try "s/opened date/opened timestamp with time zone DEFAULT (now() + '1 day'::interval)/"
    Here there is "(", where the grammar has a text in single quotes, a number or a start (gen_random_uuid(), false, now(), true). [line 34]
  $ try "s/opened date/opened date DEFAULT '2027-01-02'::text/"
  
  Does not hold (1)
    - For the column "shop / opened": `{column} holds {sort}` has exactly one {sort}, and here it has 2: "date" and "text".
  
  Not a valid model of pg-dump.
  $ try 's/opened date/total numeric GENERATED ALWAYS AS (size) STORED/'
    Here there is "GENERATED", where the grammar has "DEFAULT", "NOT", "," or ")". [line 34]
  $ try 's/^    open boolean/&,\n    CONSTRAINT big CHECK ((size > 1))/'
    Here there is "CONSTRAINT", a word that no name can be, where the grammar has the name of a column. [line 36]
  $ try 's/^CREATE INDEX/CREATE VIEW public.v AS\n SELECT 1;\n\n&/'
    Here there is "VIEW", where the grammar has "INDEX". [line 79]
  $ try 's/^CREATE INDEX/CREATE UNIQUE INDEX/'
    Here there is "UNIQUE", a word that no name can be, where the grammar has "INDEX". [line 79]
  $ try 's/btree ("position")/btree ("position", shop)/'
    Here there is ",", where the grammar has ");". [line 79]
  $ try 's/btree ("position")/btree (lower("position"))/'
    Here there is "(", where the grammar has ");". [line 79]
  $ try 's/public.shop(id);/public.shop(id) ON DELETE CASCADE;/'
    Here there is ")", where the grammar has ");". [line 83]
  $ try 's/START WITH 1/START WITH 100/'
    Here there is "100", where the grammar has "1". [line 45]
  $ try 's/"position"/"Position"/'
    Here there is "Position" in double quotes, which is no name here, where the grammar has the name of a column. [line 22]
  $ try 's/public."values"/public."table"/'
    Here there is "table" in double quotes, a word that no name can be, where the grammar has the name of a table. [line 57]
  $ try 's/public."values"/app."values"/'
    Here there is "app", where the grammar has "public.". [line 57]
  $ try 's/^CREATE INDEX/ALTER TABLE public.shop OWNER TO ann;\n\n&/'
    Here there is "public", where the grammar has "ONLY". [line 79]
  $ try 's/^CREATE INDEX/COPY public.shop (id) FROM stdin;\n\n&/'
    Here there is "COPY", where the grammar has "ALTER", "CREATE" or the end. [line 79]
  $ try 's/^CREATE INDEX/SET ROLE ann;\n\n&/'
    Here there is "SET", where the grammar has "ALTER", "CREATE" or the end. [line 79]

What a dump can say, and a schema of ours cannot hold.

  $ hold() { transform parse x.sql pg-dump > x.model; sed 's/to: shop/to: x/' shop.apply > x.apply; transform apply x.apply; }
  $ sed '/ADD CONSTRAINT shop_pkey/s/PRIMARY KEY/UNIQUE/; s/^CREATE INDEX.*/&\n\nCREATE INDEX two ON public.clerk USING btree ("position");/' shop.sql > x.sql
  $ hold
  sql from dump applied to x
  
  Requirements not met (3)
    - "every table has a primary key" fails where {t} is "shop": this must hold: some {p: primary key} is on "shop".
    - "a foreign key leads to a primary key of one column" fails where {k} is "foreign key 1" and {d} is "shop / id": this must hold: "shop / id" is a key by itself.
    - "a column has one index" fails where {i} is "index 1", {j} is "index 2" and {c} is "clerk / position" (and the other way round): this must hold: "index 1" is "index 2".
  
  Not applied.
  [1]
