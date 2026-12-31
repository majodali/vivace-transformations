Tables for the library, from its data model: those set down by hand from the SQL of
docs/proposal.md, 11.2.

  $ E=../../examples/library
  $ cp $E/*.transform $E/library-records.model .
  $ transform check ../../metamodels/sql-schema.domain
  sql-schema (a metamodel): 5 kinds of thing, 21 facts, 16 constraints
  
  Sound.
  $ transform check sql-from-records.transform
  sql from records (a transformation from data-model to sql-schema): 4 choices, 3 definitions, 2 requirements, 6 rules
  
  Sound.
  $ transform apply $E/library-sql.apply > library.model
  $ transform check library.model
  library records (a model of sql-schema): 31 things, 63 facts
  
  Valid: every limit and all 16 constraints of sql-schema hold.
  $ transform same library.model $E/library-sql.model
  The same, but for what things are called here.

Numbers by choice: the name of a copy is then a unique key, and what points to a copy
or a member is a number.

  $ transform apply numbered.apply > numbered.model
  $ transform check numbered.model
  library records (a model of sql-schema): 37 things, 77 facts
  
  Valid: every limit and all 16 constraints of sql-schema hold.
  $ grep 'copy\b.*\(named\|unique\|old key\|bigint\|primary\)' numbered.model
    the table of copy named "copy"
    the number of copy named "id"
    the column of copy / name named "name"
    the column of copy / title named "title"
    the column of copy / on the shelf named "on_the_shelf"
    the column of copy / set aside for named "set_aside_for_id"
    the column of loan / copy named "copy_id"
    the column of reminder / copy named "copy_id"
    the number of copy holds bigint
    the number of copy is in the primary key
    the column of copy / name counts in the old key of copy
    the column of copy / set aside for holds bigint
    the column of loan / copy holds bigint
    the column of loan / copy is in the primary key
    the column of reminder / copy holds bigint
    the column of reminder / copy is in the primary key

Keys of several fields, and keys that go through another record. Those that are pointed
to are numbered, and the rest are not.

  $ transform apply shelves.apply > shelves-sql.model
  $ transform check shelves-sql.model
  shelves (a model of sql-schema): 30 things, 69 facts
  
  Valid: every limit and all 16 constraints of sql-schema hold.
  $ sed '/^#/d' shelves-sql.model
  
  model: shelves
  metamodel: sql-schema
  
  tables:
    the table of shop named "shop"
    the table of shelf named "shelf"
    the table of slot named "slot"
    the table of badge named "badge"
    the table of order named "sales_order"
  
  columns:
    the number of shelf named "id"
    the number of slot named "id"
    the number of badge named "id"
    the column of shop / no named "no"
    the column of shop / best named "best_shelf_id"
    the column of shelf / shop named "shop"
    the column of shelf / code named "code"
    the column of slot / shelf named "shelf_id"
    the column of slot / place named "place"
    the column of badge / slot named "slot_id"
    the column of order / day named "day"
    the column of order / badge named "badge_id"
    the column of order / paid named "is_paid"
  
  unique keys:
    the old key of shelf
    the old key of slot
    the old key of badge
  
  foreign keys:
    the foreign key of shop / best
    the foreign key of shelf / shop
    the foreign key of slot / shelf
    the foreign key of badge / slot
    the foreign key of order / badge
  
  indexes:
    the index of shop / best
    the index of shelf / shop
    the index of slot / shelf
    the index of order / badge
  
  facts:
    the number of shelf is in the table of shelf
    the number of shelf holds bigint
    the number of shelf is required
    the number of shelf is numbered
    the number of shelf is in the primary key
    the number of slot is in the table of slot
    the number of slot holds bigint
    the number of slot is required
    the number of slot is numbered
    the number of slot is in the primary key
    the number of badge is in the table of badge
    the number of badge holds bigint
    the number of badge is required
    the number of badge is numbered
    the number of badge is in the primary key
    the column of shop / no is in the table of shop
    the column of shop / no holds numeric
    the column of shop / no is required
    the column of shop / no is in the primary key
    the column of shop / best is in the table of shop
    the column of shop / best holds bigint
    the column of shelf / shop is in the table of shelf
    the column of shelf / shop holds numeric
    the column of shelf / shop is required
    the column of shelf / shop counts in the old key of shelf
    the column of shelf / code is in the table of shelf
    the column of shelf / code holds text
    the column of shelf / code is required
    the column of shelf / code counts in the old key of shelf
    the column of slot / shelf is in the table of slot
    the column of slot / shelf holds bigint
    the column of slot / shelf is required
    the column of slot / shelf counts in the old key of slot
    the column of slot / place is in the table of slot
    the column of slot / place holds numeric
    the column of slot / place is required
    the column of slot / place counts in the old key of slot
    the column of badge / slot is in the table of badge
    the column of badge / slot holds bigint
    the column of badge / slot is required
    the column of badge / slot counts in the old key of badge
    the column of order / day is in the table of order
    the column of order / day holds date
    the column of order / day is required
    the column of order / day is in the primary key
    the column of order / badge is in the table of order
    the column of order / badge holds bigint
    the column of order / badge is required
    the column of order / badge is in the primary key
    the column of order / paid is in the table of order
    the column of order / paid holds boolean
    the column of order / paid is required
    the old key of shelf is on the table of shelf
    the old key of slot is on the table of slot
    the old key of badge is on the table of badge
    the foreign key of shop / best is from the column of shop / best
    the foreign key of shop / best leads to the table of shelf
    the foreign key of shelf / shop is from the column of shelf / shop
    the foreign key of shelf / shop leads to the table of shop
    the foreign key of slot / shelf is from the column of slot / shelf
    the foreign key of slot / shelf leads to the table of shelf
    the foreign key of badge / slot is from the column of badge / slot
    the foreign key of badge / slot leads to the table of slot
    the foreign key of order / badge is from the column of order / badge
    the foreign key of order / badge leads to the table of badge
    the index of shop / best is of the column of shop / best
    the index of shelf / shop is of the column of shelf / shop
    the index of slot / shelf is of the column of slot / shelf
    the index of order / badge is of the column of order / badge

Every sort of key, and a record that points to its own type.

  $ transform apply sorts.apply | grep 'holds\|visit before'
    the column of day / date holds date
    the column of size / id holds numeric
    the column of answer / yes holds boolean
    the column of visit / no holds numeric
    the column of visit / day holds date
    the column of visit / size holds numeric
    the column of visit / answer holds boolean
    the column of visit / before holds numeric

What cannot be: a pointer to a key of two fields or to one that is a pointer; two
records that each need the other; a second column id; and two tables of one name.

  $ transform apply own-keys.apply
  sql from records applied to shelves
  
  Requirements not met (5)
    - "what is pointed to by its own key has a key of one field" fails where {r} is "shelf", {f} is "shop / best", {i} is "shelf / code" and {j} is "shelf / shop" (and the other way round): this must hold: "shelf / code" is "shelf / shop".
    - "what is pointed to by its own key has a key of one field" fails where {r} is "shelf", {f} is "slot / shelf", {i} is "shelf / code" and {j} is "shelf / shop" (and the other way round): this must hold: "shelf / code" is "shelf / shop".
    - "what is pointed to by its own key has a key that is plain" fails where {r} is "badge", {f} is "order / badge" and {i} is "badge / slot": this must hold: "badge / slot" holds some {simple}.
    - "what is pointed to by its own key has a key that is plain" fails where {r} is "shelf", {f} is "shop / best" and {i} is "shelf / shop": this must hold: "shelf / shop" holds some {simple}.
    - "what is pointed to by its own key has a key that is plain" fails where {r} is "shelf", {f} is "slot / shelf" and {i} is "shelf / shop": this must hold: "shelf / shop" holds some {simple}.
  
  Not applied.
  [1]
  $ transform apply ring.apply
  sql from records applied to ring
  
  Requirements not met (1)
    - `{a: record type} needs {b: record type}` has no circles, and here one leads back: shop needs shelf; shelf needs shop.
  
  Not applied.
  [1]
  $ transform apply two-ids.apply
  sql from records applied to sorts
  
  What it makes is not a valid model of sql-schema (1)
    - "column names differ within a table" fails where {a} is "the column of size / id", {b} is "the number of size" and {t} is "the table of size" (and the other way round): this must hold: the name of "the column of size / id" is not the name of "the number of size".
  
  The choices behind it (3)
    - "the table of size": Nothing is chosen for `size is kept in the table {text}`.
    - "the number of size": It rests on `size is known by a number`.
    - "the column of size / id": It rests on `answer is known by its own key` (by default), `day is known by its own key` (by default), `size is known by a number` and `visit is known by its own key` (by default). Nothing is chosen for `size / id is kept in the column {text}`.
  
  Nothing is made. The input and the choices met every requirement of sql from records, so it lacks one that would have caught this.
  [1]
  $ transform apply one-id.apply | grep named
    the table of day named "day"
    the table of size named "size"
    the table of answer named "answer"
    the table of visit named "visit"
    the number of size named "id"
    the column of day / date named "date"
    the column of size / id named "size_id"
    the column of answer / yes named "yes"
    the column of visit / no named "no"
    the column of visit / day named "day"
    the column of visit / size named "size_id"
    the column of visit / answer named "answer"
    the column of visit / before named "visit_before"
  $ transform apply one-table.apply
  sql from records applied to sorts
  
  What it makes is not a valid model of sql-schema (1)
    - "table names differ" fails where {a} is "the table of size" and {b} is "the table of visit" (and the other way round): this must hold: the name of "the table of size" is not the name of "the table of visit".
  
  The choices behind it (2)
    - "the table of size": It rests on `size is kept in the table "Visit"`.
    - "the table of visit": Nothing is chosen for `visit is kept in the table {text}`.
  
  Nothing is made. The input and the choices met every requirement of sql from records, so it lacks one that would have caught this.
  [1]

Every constraint on tables, broken.

  $ transform check bad.model
  bad (a model of sql-schema): 15 things, 27 facts
  
  Does not hold (11)
    - "table names differ" fails where {a} is "a" and {b} is "another a" (and the other way round): this must hold: the name of "a" is not the name of "another a".
    - "column names differ within a table" fails where {a} is "a1", {b} is "a2" and {t} is "a" (and the other way round): this must hold: the name of "a1" is not the name of "a2".
    - "every table has a primary key" fails where {t} is "bare": this must hold: some {c: column} is in "bare"; and {c} is in the primary key.
    - "what is in the primary key is required" fails where {c} is "a1": this must hold: "a1" is required.
    - "only a whole number is numbered" fails where {c} is "a2": one of these must hold: "a2" holds bigint; or "a2" holds integer; or "a2" holds smallint.
    - "what is numbered is required" fails where {c} is "a2": this must hold: "a2" is required.
    - "a unique key has a column" fails where {u} is "empty": this must hold: some {column} counts in "empty".
    - "a unique key is of columns of its own table" fails where {c} is "b1", {u} is "strayed" and {t} is "a": this must hold: "b1" is in "a".
    - "a column has one index" fails where {a} is "first", {b} is "second" and {c} is "b1" (and the other way round): this must hold: "first" is "second".
    - "a foreign key leads to a primary key of one column" fails where {k} is "to a pair", {t} is "pair", {a} is "p1" and {b} is "p2" (and the other way round): this must hold: "p1" is "p2".
    - "a foreign key holds what the primary key holds" fails where {k} is "of another type", {t} is "a", {c} is "b1", {p} is "a1" and {s} is "bigint": this must hold: "b1" holds "bigint".
  
  Not a valid model of sql-schema.
  [1]
