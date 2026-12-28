A client for the library's tables, from their SQL schema: what docs/proposal.md, 13.2,
can ask, set down by hand.

  $ E=../../examples/library
  $ cp $E/client-from-sql.transform $E/library-sql.model .
  $ transform check ../../metamodels/client.domain
  client (a metamodel): 3 kinds of thing, 14 facts, 10 constraints
  
  Sound.
  $ transform check client-from-sql.transform
  client from sql (a transformation from sql-schema to client): 5 choices, 4 definitions, 0 requirements, 4 rules
  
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

Its text, in TypeScript.

  $ transform check ../../grammars/typescript.grammar
  typescript (a grammar of client): 22 parts
  
  Sound.
  $ transform print library.model typescript | diff - $E/library.ts
  $ transform print $E/library-client.model typescript | diff - $E/library.ts
  $ transform parse $E/library.ts typescript > back.model
  $ transform same back.model $E/library-client.model
  The same, but for what things are called here.
  $ transform print shop-client.model typescript | tee shop.ts
  import type { ISql } from 'postgres';
  
  export type Numeric = string;
  
  export type Bigint = string;
  
  type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };
  
  export type Course = {
    id: Bigint;
    code: string;
    year: Numeric;
    begins: Date | null;
    open: boolean | null;
  };
  
  export const Course = (sql: ISql) => {
    const table = sql("class");
    const column = {
      id: sql("id"),
      code: sql("code"),
      year: sql("year"),
      begins: sql("begins"),
      open: sql("open"),
    };
    const all = sql`${column.id} as "id", ${column.code} as "code", ${column.year} as "year", ${column.begins} as "begins", ${column.open} as "open"`;
    return {
      all: async (): Promise<Course[]> =>
        await sql<Course[]>`select ${all} from ${table}`,
      get: async (key: Key<Course, "id">): Promise<Course | undefined> =>
        (await sql<Course[]>`select ${all} from ${table} where ${column.id} = ${key.id}`)[0],
      byCode: async (key: Key<Course, "code" | "year">): Promise<Course | undefined> =>
        (await sql<Course[]>`select ${all} from ${table} where ${column.code} = ${key.code} and ${column.year} = ${key.year}`)[0],
      add: async (row: Pick<Course, "code" | "year" | "begins" | "open">): Promise<Course> =>
        (await sql<Course[]>`insert into ${table} (${column.code}, ${column.year}, ${column.begins}, ${column.open}) values (${row.code}, ${row.year}, ${row.begins}, ${row.open}) returning ${all}`)[0]!,
      change: async (row: Course): Promise<Course | undefined> =>
        (await sql<Course[]>`update ${table} set ${column.code} = ${row.code}, ${column.year} = ${row.year}, ${column.begins} = ${row.begins}, ${column.open} = ${row.open} where ${column.id} = ${row.id} returning ${all}`)[0],
      remove: async (key: Key<Course, "id">): Promise<Course | undefined> =>
        (await sql<Course[]>`delete from ${table} where ${column.id} = ${key.id} returning ${all}`)[0],
    };
  };
  
  export type Ticket = {
    id: Bigint;
  };
  
  export const Ticket = (sql: ISql) => {
    const table = sql("ticket");
    const column = {
      id: sql("id"),
    };
    const all = sql`${column.id} as "id"`;
    return {
      all: async (): Promise<Ticket[]> =>
        await sql<Ticket[]>`select ${all} from ${table}`,
      get: async (key: Key<Ticket, "id">): Promise<Ticket | undefined> =>
        (await sql<Ticket[]>`select ${all} from ${table} where ${column.id} = ${key.id}`)[0],
      remove: async (key: Key<Ticket, "id">): Promise<Ticket | undefined> =>
        (await sql<Ticket[]>`delete from ${table} where ${column.id} = ${key.id} returning ${all}`)[0],
    };
  };
  
  export type Seat = {
    classId: Bigint;
    number: Numeric;
    constructor: string | null;
    nextClassId: Bigint | null;
  };
  
  export const Seat = (sql: ISql) => {
    const table = sql("seat");
    const column = {
      classId: sql("class_id"),
      number: sql("number"),
      constructor: sql("constructor"),
      nextClassId: sql("next_class_id"),
    };
    const all = sql`${column.classId} as "classId", ${column.number} as "number", ${column.constructor} as "constructor", ${column.nextClassId} as "nextClassId"`;
    return {
      all: async (): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table}`,
      get: async (key: Key<Seat, "classId" | "number">): Promise<Seat | undefined> =>
        (await sql<Seat[]>`select ${all} from ${table} where ${column.classId} = ${key.classId} and ${column.number} = ${key.number}`)[0],
      byClassId: async (key: Key<Seat, "classId">): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} where ${column.classId} = ${key.classId}`,
      byNextClassId: async (key: Key<Seat, "nextClassId">): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} where ${column.nextClassId} = ${key.nextClassId}`,
      add: async (row: Pick<Seat, "classId" | "number" | "constructor" | "nextClassId">): Promise<Seat> =>
        (await sql<Seat[]>`insert into ${table} (${column.classId}, ${column.number}, ${column.constructor}, ${column.nextClassId}) values (${row.classId}, ${row.number}, ${row.constructor}, ${row.nextClassId}) returning ${all}`)[0]!,
      change: async (row: Seat): Promise<Seat | undefined> =>
        (await sql<Seat[]>`update ${table} set ${column.constructor} = ${row.constructor}, ${column.nextClassId} = ${row.nextClassId} where ${column.classId} = ${row.classId} and ${column.number} = ${row.number} returning ${all}`)[0],
      remove: async (key: Key<Seat, "classId" | "number">): Promise<Seat | undefined> =>
        (await sql<Seat[]>`delete from ${table} where ${column.classId} = ${key.classId} and ${column.number} = ${key.number} returning ${all}`)[0],
    };
  };
  
  export type Country = {
    code: string;
    title: string | null;
  };
  
  export const Country = (sql: ISql) => {
    const table = sql("country");
    const column = {
      code: sql("code"),
      title: sql("title"),
    };
    const all = sql`${column.code} as "code", ${column.title} as "title"`;
    return {
      all: async (): Promise<Country[]> =>
        await sql<Country[]>`select ${all} from ${table}`,
      get: async (key: Key<Country, "code">): Promise<Country | undefined> =>
        (await sql<Country[]>`select ${all} from ${table} where ${column.code} = ${key.code}`)[0],
    };
  };
  $ transform parse shop.ts typescript > shop-back.model
  $ transform same shop-back.model shop-client.model
  The same, but for what things are called here.

A table whose type would have the name of one that the text uses, and a list that leaves
a property out.

  $ transform parse day.sql sql > day.model
  $ transform apply day.apply > day-client.model
  $ transform print day-client.model typescript
  day as typescript
  
  Cannot be printed (1)
    - The record type "Date" has a name that typescript keeps for itself. Give it another.
  [1]
  $ grep -v 'title: sql("title")' $E/library.ts > less.ts
  $ transform parse less.ts typescript
  less.ts as typescript
  
  Does not hold (2)
    - For the property "Copy / title": `{property} is kept in the column {text}` has exactly one {text}, and here it has none.
    - For the property "Hold / title": `{property} is kept in the column {text}` has exactly one {text}, and here it has none.
  
  Not a valid model of client.
  [1]

Names in the style of another language.

  $ transform apply snake.apply | sed -n '/^record/,/^facts/p'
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
    the property of class / open named "is_open"
    the property of ticket / id named "id"
    the property of seat / class_id named "class_id"
    the property of seat / number named "number"
    the property of seat / constructor named "constructor"
    the property of seat / next_class_id named "next_class_id"
    the property of country / code named "code"
    the property of country / title named "title"
  
  lookups:
    the lookup by seat / class_id named "by_class_id"
    the lookup by seat / next_class_id named "by_next_class_id"
    the lookup for class / unique key 1 named "by_code"
  
  facts:

The same in OCaml.

  $ cp $E/library-ocaml.apply .
  $ transform check ../../grammars/ocaml.grammar
  ocaml (a grammar of client): 40 parts
  
  Sound.
  $ transform apply library-ocaml.apply > ocaml.model
  $ transform same ocaml.model $E/library-ocaml.model
  The same, but for what things are called here.
  $ transform print ocaml.model ocaml | diff - $E/library.ml
  $ transform print $E/library-ocaml.model ocaml | diff - $E/library.ml
  $ transform parse $E/library.ml ocaml > ocaml-back.model
  $ transform same ocaml-back.model $E/library-ocaml.model
  The same, but for what things are called here.
  $ transform apply shop-ocaml.apply > shop-ocaml.model
  $ transform print shop-ocaml.model ocaml | tee shop.ml
  open Caqti.Templater
  
  module Row = Caqti.Template.Row_type
  
  type numeric = string
  
  let numeric : numeric Row.t = Row.string
  
  module Course = struct
    type t = {
      id : int64;
      code : string;
      year : numeric;
      begins : Ptime.t option;
      is_open : bool option;
    }
  
    let t =
      Row.product (fun id code year begins is_open -> Ok ({ id; code; year; begins; is_open } : t))
        @@ Row.proj Row.int64 (fun (r : t) -> r.id)
        @@ Row.proj Row.string (fun (r : t) -> r.code)
        @@ Row.proj numeric (fun (r : t) -> r.year)
        @@ Row.proj (Row.option Row.pdate) (fun (r : t) -> r.begins)
        @@ Row.proj (Row.option Row.bool) (fun (r : t) -> r.is_open)
        @@ Row.proj_end
  
    type key = {
      id : int64;
    }
  
    let key =
      Row.product (fun id -> Ok ({ id } : key))
        @@ Row.proj Row.int64 (fun (r : key) -> r.id)
        @@ Row.proj_end
  
    let table = {|"class"|}
  
    let columns = {|"id" as "id", "code" as "code", "year" as "year", "begins" as "begins", "open" as "is_open"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| where "id" = ?::bigint|}
  
    type fresh = {
      code : string;
      year : numeric;
      begins : Ptime.t option;
      is_open : bool option;
    }
  
    let fresh =
      Row.product (fun code year begins is_open -> Ok ({ code; year; begins; is_open } : fresh))
        @@ Row.proj Row.string (fun (r : fresh) -> r.code)
        @@ Row.proj numeric (fun (r : fresh) -> r.year)
        @@ Row.proj (Row.option Row.pdate) (fun (r : fresh) -> r.begins)
        @@ Row.proj (Row.option Row.bool) (fun (r : fresh) -> r.is_open)
        @@ Row.proj_end
  
    let add =
      static T.(fresh -->! t) @@
      {|insert into |} ^ table ^ {| ("code", "year", "begins", "open") select ?::text as "code", ?::numeric as "year", ?::date as "begins", ?::boolean as "open" returning |} ^ columns
  
    let changed =
      Row.product (fun code year begins is_open (* by *) id -> Ok ({ id; code; year; begins; is_open } : t))
        @@ Row.proj Row.string (fun (r : t) -> r.code)
        @@ Row.proj numeric (fun (r : t) -> r.year)
        @@ Row.proj (Row.option Row.pdate) (fun (r : t) -> r.begins)
        @@ Row.proj (Row.option Row.bool) (fun (r : t) -> r.is_open)
        (* by *)
        @@ Row.proj Row.int64 (fun (r : t) -> r.id)
        @@ Row.proj_end
  
    let change =
      static T.(changed -->? t) @@
      {|update |} ^ table ^ {| set "code" = ?::text, "year" = ?::numeric, "begins" = ?::date, "open" = ?::boolean where "id" = ?::bigint returning |} ^ columns
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| where "id" = ?::bigint returning |} ^ columns
  
    type by_code = {
      code : string;
      year : numeric;
    }
  
    let by_code =
      Row.product (fun code year -> Ok ({ code; year } : by_code))
        @@ Row.proj Row.string (fun (r : by_code) -> r.code)
        @@ Row.proj numeric (fun (r : by_code) -> r.year)
        @@ Row.proj_end
  
    let by_code =
      static T.(by_code -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "code" = ?::text and "year" = ?::numeric|}
  end
  
  module Ticket = struct
    type t = {
      id : int64;
    }
  
    let t =
      Row.product (fun id -> Ok ({ id } : t))
        @@ Row.proj Row.int64 (fun (r : t) -> r.id)
        @@ Row.proj_end
  
    type key = {
      id : int64;
    }
  
    let key =
      Row.product (fun id -> Ok ({ id } : key))
        @@ Row.proj Row.int64 (fun (r : key) -> r.id)
        @@ Row.proj_end
  
    let table = {|"ticket"|}
  
    let columns = {|"id" as "id"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| where "id" = ?::bigint|}
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| where "id" = ?::bigint returning |} ^ columns
  
  end
  
  module Seat = struct
    type t = {
      class_id : int64;
      number : numeric;
      constructor : string option;
      next_class_id : int64 option;
    }
  
    let t =
      Row.product (fun class_id number constructor next_class_id -> Ok ({ class_id; number; constructor; next_class_id } : t))
        @@ Row.proj Row.int64 (fun (r : t) -> r.class_id)
        @@ Row.proj numeric (fun (r : t) -> r.number)
        @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.constructor)
        @@ Row.proj (Row.option Row.int64) (fun (r : t) -> r.next_class_id)
        @@ Row.proj_end
  
    type key = {
      class_id : int64;
      number : numeric;
    }
  
    let key =
      Row.product (fun class_id number -> Ok ({ class_id; number } : key))
        @@ Row.proj Row.int64 (fun (r : key) -> r.class_id)
        @@ Row.proj numeric (fun (r : key) -> r.number)
        @@ Row.proj_end
  
    let table = {|"seat"|}
  
    let columns = {|"class_id" as "class_id", "number" as "number", "constructor" as "constructor", "next_class_id" as "next_class_id"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| where "class_id" = ?::bigint and "number" = ?::numeric|}
  
    type fresh = {
      class_id : int64;
      number : numeric;
      constructor : string option;
      next_class_id : int64 option;
    }
  
    let fresh =
      Row.product (fun class_id number constructor next_class_id -> Ok ({ class_id; number; constructor; next_class_id } : fresh))
        @@ Row.proj Row.int64 (fun (r : fresh) -> r.class_id)
        @@ Row.proj numeric (fun (r : fresh) -> r.number)
        @@ Row.proj (Row.option Row.string) (fun (r : fresh) -> r.constructor)
        @@ Row.proj (Row.option Row.int64) (fun (r : fresh) -> r.next_class_id)
        @@ Row.proj_end
  
    let add =
      static T.(fresh -->! t) @@
      {|insert into |} ^ table ^ {| ("class_id", "number", "constructor", "next_class_id") select ?::bigint as "class_id", ?::numeric as "number", ?::text as "constructor", ?::bigint as "next_class_id" returning |} ^ columns
  
    let changed =
      Row.product (fun constructor next_class_id (* by *) class_id number -> Ok ({ class_id; number; constructor; next_class_id } : t))
        @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.constructor)
        @@ Row.proj (Row.option Row.int64) (fun (r : t) -> r.next_class_id)
        (* by *)
        @@ Row.proj Row.int64 (fun (r : t) -> r.class_id)
        @@ Row.proj numeric (fun (r : t) -> r.number)
        @@ Row.proj_end
  
    let change =
      static T.(changed -->? t) @@
      {|update |} ^ table ^ {| set "constructor" = ?::text, "next_class_id" = ?::bigint where "class_id" = ?::bigint and "number" = ?::numeric returning |} ^ columns
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| where "class_id" = ?::bigint and "number" = ?::numeric returning |} ^ columns
  
    type by_class_id = {
      class_id : int64;
    }
  
    let by_class_id =
      Row.product (fun class_id -> Ok ({ class_id } : by_class_id))
        @@ Row.proj Row.int64 (fun (r : by_class_id) -> r.class_id)
        @@ Row.proj_end
  
    let by_class_id =
      static T.(by_class_id -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "class_id" = ?::bigint|}
  
    type by_next_class_id = {
      next_class_id : int64;
    }
  
    let by_next_class_id =
      Row.product (fun next_class_id -> Ok ({ next_class_id } : by_next_class_id))
        @@ Row.proj Row.int64 (fun (r : by_next_class_id) -> r.next_class_id)
        @@ Row.proj_end
  
    let by_next_class_id =
      static T.(by_next_class_id -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "next_class_id" = ?::bigint|}
  end
  
  module Country = struct
    type t = {
      code : string;
      title : string option;
    }
  
    let t =
      Row.product (fun code title -> Ok ({ code; title } : t))
        @@ Row.proj Row.string (fun (r : t) -> r.code)
        @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
        @@ Row.proj_end
  
    type key = {
      code : string;
    }
  
    let key =
      Row.product (fun code -> Ok ({ code } : key))
        @@ Row.proj Row.string (fun (r : key) -> r.code)
        @@ Row.proj_end
  
    let table = {|"country"|}
  
    let columns = {|"code" as "code", "title" as "title"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| where "code" = ?::text|}
  
  end
  $ transform parse shop.ml ocaml > shop-ocaml-back.model
  $ transform same shop-ocaml-back.model shop-ocaml.model
  The same, but for what things are called here.

A field that would have the name of one of OCaml's words, and a file in which one thing is
no longer so: the key of a loan is not among the columns that find it.

  $ transform apply snake.apply > snake.model
  $ sed 's/named "is_open"/named "open"/' snake.model > open.model
  $ transform print open.model ocaml
  shop as ocaml
  
  Cannot be printed (1)
    - The property "open" has a name that ocaml keeps for itself. Give it another.
  [1]
  $ sed '/^module Loan/,/^end/s/where "copy" = /where "cpoy" = /' $E/library.ml > cpoy.ml
  $ transform parse cpoy.ml ocaml
  cpoy.ml as ocaml
  
  Problems (3)
    - The text does not say that {p} is kept in the column "cpoy". [line 240]
    - The text does not say that {p} is kept in the column "cpoy". [line 266]
    - The text does not say that {p} is kept in the column "cpoy". [line 270]
  
  Not a valid model of client.
  [1]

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
    - "the property of seat / class_id": Nothing is chosen for `seat / class_id is called {text}`, `seat is only read` and `names are in snake_case`.
    - "the property of seat / number": It rests on `seat / number is called "class id"`. Nothing is chosen for `seat is only read` and `names are in snake_case`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- always
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "no lookup has the name of what is always there" fails where {l} is "the lookup for class / unique key 1": this must hold: the name of "the lookup for class / unique key 1" is not "all"; and the name of "the lookup for class / unique key 1" is not "get"; and the name of "the lookup for class / unique key 1" is not "add"; and the name of "the lookup for class / unique key 1" is not "change"; and the name of "the lookup for class / unique key 1" is not "remove".
  
  The choices behind it (1)
    - "the lookup for class / unique key 1": It rests on `class / unique key 1 is looked up as "get"`. Nothing is chosen for `names are in snake_case`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- two-lookups
  client from sql applied to shop
  
  What it makes is not a valid model of client (2)
    - "property names differ within a record type" fails where {a} is "the property of seat / class_id", {b} is "the property of seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the property of seat / class_id" is not the name of "the property of seat / next_class_id".
    - "lookup names differ within a record type" fails where {a} is "the lookup by seat / class_id", {b} is "the lookup by seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the lookup by seat / class_id" is not the name of "the lookup by seat / next_class_id".
  
  The choices behind it (5)
    - "the record type of seat": Nothing is chosen for `seat is called {text}` and `seat is only read`.
    - "the property of seat / class_id": It rests on `seat / class_id is called "x_y"`. Nothing is chosen for `seat is only read` and `names are in snake_case`.
    - "the property of seat / next_class_id": It rests on `seat / next_class_id is called "x y"`. Nothing is chosen for `seat is only read` and `names are in snake_case`.
    - "the lookup by seat / class_id": It rests on `seat / class_id is called "x_y"`. Nothing is chosen for `names are in snake_case`.
    - "the lookup by seat / next_class_id": It rests on `seat / next_class_id is called "x y"`. Nothing is chosen for `names are in snake_case`.
  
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
