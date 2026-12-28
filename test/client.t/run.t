A client for the library's tables, from their SQL schema: what docs/proposal.md, 13.2,
can ask, set down by hand.

  $ E=../../examples/library
  $ cp $E/client-from-sql.transform $E/library-sql.model .
  $ transform check ../../metamodels/client.domain
  client (a metamodel): 3 kinds of thing, 14 facts, 10 constraints
  
  Sound.
  $ transform check client-from-sql.transform
  client from sql (a transformation from sql-schema to client): 4 choices, 4 definitions, 0 requirements, 4 rules
  
  Sound.
  $ transform apply $E/library-client.apply > library.model
  $ transform check library.model
  library sql (a model of client): 25 things, 103 facts
  
  Valid: every limit and all 10 constraints of client hold.
  $ transform same library.model $E/library-client.model
  The same, but for what things are called here.

It is the same from the text of the tables.

  $ rm -f library-sql.model
  $ transform parse $E/library.sql sql > library-sql.model
  $ cp $E/library-client.apply .
  $ transform apply library-client.apply > from-text.model
  $ transform same from-text.model $E/library-client.model
  The same, but for what things are called here.

From an SQL file alone, made to be hard.

  $ transform parse shop.sql sql > shop.model
  $ transform apply shop.apply > shop-client.model
  $ transform check shop-client.model
  shop (a model of client): 19 things, 81 facts
  
  Valid: every limit and all 10 constraints of client hold.
  $ cat shop-client.model
  # Made by applying client from sql to shop.
  # The choices:
  #   class is called "course"
  #   class / unique key 1 is looked up as "by code"
  #   country is only read
  
  model: shop
  metamodel: client
  
  record types:
    the record type of class named "Course"
    the record type of ticket named "Ticket"
    the record type of seat named "Seat"
    the record type of country named "Country"
  
  properties:
    the property of class / id named "id"
    the property of class / code named "code"
    the property of class / year named "year"
    the property of class / begins named "begins"
    the property of class / open named "open"
    the property of ticket / id named "id"
    the property of seat / class_id named "classId"
    the property of seat / number named "number"
    the property of seat / constructor named "constructor"
    the property of seat / next_class_id named "nextClassId"
    the property of country / code named "code"
    the property of country / title named "title"
  
  lookups:
    the lookup by seat / class_id named "byClassId"
    the lookup by seat / next_class_id named "byNextClassId"
    the lookup for class / unique key 1 named "byCode"
  
  facts:
    the record type of class is kept in the table "class"
    the record type of class can be added to
    the record type of class can be changed
    the record type of class can be removed from
    the record type of ticket is kept in the table "ticket"
    the record type of ticket can be removed from
    the record type of seat is kept in the table "seat"
    the record type of seat can be added to
    the record type of seat can be changed
    the record type of seat can be removed from
    the record type of country is kept in the table "country"
    the property of class / id is in the record type of class
    the property of class / id is kept in the column "id"
    the property of class / id holds bigint
    the property of class / id is in the key
    the property of class / code is in the record type of class
    the property of class / code is kept in the column "code"
    the property of class / code holds text
    the property of class / code is given
    the property of class / code can be other
    the property of class / year is in the record type of class
    the property of class / year is kept in the column "year"
    the property of class / year holds numeric
    the property of class / year is given
    the property of class / year can be other
    the property of class / begins is in the record type of class
    the property of class / begins is kept in the column "begins"
    the property of class / begins holds date
    the property of class / begins may be null
    the property of class / begins is given
    the property of class / begins can be other
    the property of class / open is in the record type of class
    the property of class / open is kept in the column "open"
    the property of class / open holds boolean
    the property of class / open may be null
    the property of class / open is given
    the property of class / open can be other
    the property of ticket / id is in the record type of ticket
    the property of ticket / id is kept in the column "id"
    the property of ticket / id holds bigint
    the property of ticket / id is in the key
    the property of seat / class_id is in the record type of seat
    the property of seat / class_id is kept in the column "class_id"
    the property of seat / class_id holds bigint
    the property of seat / class_id is in the key
    the property of seat / class_id is given
    the property of seat / number is in the record type of seat
    the property of seat / number is kept in the column "number"
    the property of seat / number holds numeric
    the property of seat / number is in the key
    the property of seat / number is given
    the property of seat / constructor is in the record type of seat
    the property of seat / constructor is kept in the column "constructor"
    the property of seat / constructor holds text
    the property of seat / constructor may be null
    the property of seat / constructor is given
    the property of seat / constructor can be other
    the property of seat / next_class_id is in the record type of seat
    the property of seat / next_class_id is kept in the column "next_class_id"
    the property of seat / next_class_id holds bigint
    the property of seat / next_class_id may be null
    the property of seat / next_class_id is given
    the property of seat / next_class_id can be other
    the property of country / code is in the record type of country
    the property of country / code is kept in the column "code"
    the property of country / code holds text
    the property of country / code is in the key
    the property of country / title is in the record type of country
    the property of country / title is kept in the column "title"
    the property of country / title holds text
    the property of country / title may be null
    the lookup by seat / class_id is of the record type of seat
    the lookup by seat / class_id goes by the property of seat / class_id
    the lookup by seat / class_id finds many
    the lookup by seat / next_class_id is of the record type of seat
    the lookup by seat / next_class_id goes by the property of seat / next_class_id
    the lookup by seat / next_class_id finds many
    the lookup for class / unique key 1 is of the record type of class
    the lookup for class / unique key 1 goes by the property of class / code
    the lookup for class / unique key 1 goes by the property of class / year
    the lookup for class / unique key 1 finds one

Names that clash.

  $ for f in one-name one-column always two-lookups; do echo "-- $f"; transform apply $f.apply; done
  -- one-name
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "record type names differ" fails where {a} is "the record type of class" and {b} is "the record type of seat" (and the other way round): this must hold: the name of "the record type of class" is not the name of "the record type of seat".
  
  The choices behind it (2)
    - "the record type of class": It rests on `class is called "seat"`. Nothing is chosen for `class is only read`.
    - "the record type of seat": Nothing is chosen for `seat is called {text}` and `seat is only read`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- one-column
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "property names differ within a record type" fails where {a} is "the property of seat / class_id", {b} is "the property of seat / number" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the property of seat / class_id" is not the name of "the property of seat / number".
  
  The choices behind it (3)
    - "the record type of seat": Nothing is chosen for `seat is called {text}` and `seat is only read`.
    - "the property of seat / class_id": Nothing is chosen for `seat / class_id is called {text}` and `seat is only read`.
    - "the property of seat / number": It rests on `seat / number is called "class id"`. Nothing is chosen for `seat is only read`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- always
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "no lookup has the name of what is always there" fails where {l} is "the lookup for class / unique key 1": this must hold: the name of "the lookup for class / unique key 1" is not "all"; and the name of "the lookup for class / unique key 1" is not "get"; and the name of "the lookup for class / unique key 1" is not "add"; and the name of "the lookup for class / unique key 1" is not "change"; and the name of "the lookup for class / unique key 1" is not "remove".
  
  The choices behind it (1)
    - "the lookup for class / unique key 1": It rests on `class / unique key 1 is looked up as "get"`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- two-lookups
  client from sql applied to shop
  
  What it makes is not a valid model of client (2)
    - "property names differ within a record type" fails where {a} is "the property of seat / class_id", {b} is "the property of seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the property of seat / class_id" is not the name of "the property of seat / next_class_id".
    - "lookup names differ within a record type" fails where {a} is "the lookup by seat / class_id", {b} is "the lookup by seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the lookup by seat / class_id" is not the name of "the lookup by seat / next_class_id".
  
  The choices behind it (5)
    - "the record type of seat": Nothing is chosen for `seat is called {text}` and `seat is only read`.
    - "the property of seat / class_id": It rests on `seat / class_id is called "x_y"`. Nothing is chosen for `seat is only read`.
    - "the property of seat / next_class_id": It rests on `seat / next_class_id is called "x y"`. Nothing is chosen for `seat is only read`.
    - "the lookup by seat / class_id": It rests on `seat / class_id is called "x_y"`.
    - "the lookup by seat / next_class_id": It rests on `seat / next_class_id is called "x y"`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  [1]

Every constraint on clients, broken.

  $ transform check bad.model
  bad (a model of client): 9 things, 28 facts
  
  Does not hold (13)
    - "record type names differ" fails where {a} is "A" and {b} is "B" (and the other way round): this must hold: the name of "A" is not the name of "B".
    - "property names differ within a record type" fails where {a} is "A.p", {b} is "A.q" and {r} is "A" (and the other way round): this must hold: the name of "A.p" is not the name of "A.q".
    - "lookup names differ within a record type" fails where {a} is "one", {b} is "two" and {r} is "A" (and the other way round): this must hold: the name of "one" is not the name of "two".
    - "no lookup has the name of what is always there" fails where {l} is "one": this must hold: the name of "one" is not "all"; and the name of "one" is not "get"; and the name of "one" is not "add"; and the name of "one" is not "change"; and the name of "one" is not "remove".
    - "no lookup has the name of what is always there" fails where {l} is "three": this must hold: the name of "three" is not "all"; and the name of "three" is not "get"; and the name of "three" is not "add"; and the name of "three" is not "change"; and the name of "three" is not "remove".
    - "no lookup has the name of what is always there" fails where {l} is "two": this must hold: the name of "two" is not "all"; and the name of "two" is not "get"; and the name of "two" is not "add"; and the name of "two" is not "change"; and the name of "two" is not "remove".
    - "every record type has a key" fails where {r} is "C": this must hold: some {p: property} is in "C"; and {p} is in the key.
    - "what is in the key is not null, and stays" fails where {p} is "A.p": this must hold: it is not so that "A.p" may be null; and it is not so that "A.p" can be other.
    - "what can be added to has something given" fails where {r} is "A": this must hold: some {p: property} is in "A"; and {p} is given.
    - "what can be added to has something given" fails where {r} is "B": this must hold: some {p: property} is in "B"; and {p} is given.
    - "what can be changed has something that can be other" fails where {r} is "B": this must hold: some {p: property} is in "B"; and {p} can be other.
    - "a lookup goes by something" fails where {l} is "three": this must hold: "three" goes by some {property}.
    - "a lookup goes by properties of its own record type" fails where {l} is "one", {p} is "B.p" and {r} is "A": this must hold: "B.p" is in "A".
  
  Not a valid model of client.
  [1]
