A client for the library's tables, from their SQL schema: what docs/proposal.md, 13.2,
can ask, set down by hand.

  $ E=../../examples/library
  $ cp $E/client-from-sql.transform $E/library-sql.model .
  $ transform check ../../metamodels/client.domain
  client (a metamodel): 3 kinds of thing, 24 facts, 21 constraints
  
  Sound.
  $ transform check client-from-sql.transform
  client from sql (a transformation from sql-schema to client): 10 choices, 9 definitions, 11 requirements, 8 rules
  
  Sound.
  $ transform apply $E/library-client.apply > library.model
  $ transform check library.model
  library sql (a model of client): 28 things, 127 facts
  
  Valid: every limit and all 21 constraints of client hold.
  $ transform same library.model $E/library-client.model
  The same, but for what things are called here.

It is the same from the text of the tables, where a foreign key has a number.

  $ rm -f library-sql.model
  $ transform parse $E/library.sql sql > library-sql.model
  $ sed 's|loan to copy brings copy.title|foreign key 3 brings copy / title|; s|loan to copy then copy to title brings title.name|foreign key 3 then foreign key 1 brings title / name|; s|loan to member gathers loan.copy|foreign key 4 gathers loan / copy|' $E/library-client.apply > library-client.apply
  $ transform apply library-client.apply > from-text.model
  $ transform same from-text.model $E/library-client.model
  The same, but for what things are called here.

From an SQL file alone, made to be hard.

  $ transform parse shop.sql sql > shop.model
  $ transform apply shop.apply > shop-client.model
  $ transform check shop-client.model
  shop (a model of client): 19 things, 81 facts
  
  Valid: every limit and all 21 constraints of client hold.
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
  typescript (a grammar of client): 33 parts
  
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
  
  export type Double = number;
  
  export type Timestamptz = string;
  
  export type Uuid = string;
  
  export type Jsonb = string;
  
  export type Json = string;
  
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
    const all = sql`this.${column.id} as "id", this.${column.code} as "code", this.${column.year} as "year", this.${column.begins} as "begins", this.${column.open} as "open"`;
    return {
      all: async (): Promise<Course[]> =>
        await sql<Course[]>`select ${all} from ${table} as this`,
      page: async (limit: number, after?: Key<Course, "id">): Promise<Course[]> =>
        await sql<Course[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.id}) > (${after.id})` : sql``} order by this.${column.id} limit ${limit}`,
      get: async (key: Key<Course, "id">): Promise<Course | undefined> =>
        (await sql<Course[]>`select ${all} from ${table} as this where this.${column.id} = ${key.id}`)[0],
      byCode: async (key: Key<Course, "code" | "year">): Promise<Course | undefined> =>
        (await sql<Course[]>`select ${all} from ${table} as this where this.${column.code} = ${key.code} and this.${column.year} = ${key.year}`)[0],
      add: async (row: Pick<Course, "code" | "year" | "begins" | "open">): Promise<Course> =>
        (await sql<Course[]>`insert into ${table} as this (${column.code}, ${column.year}, ${column.begins}, ${column.open}) values (${row.code}, ${row.year}, ${row.begins}, ${row.open}) returning ${all}`)[0]!,
      change: async (row: Key<Course, "id"> & Partial<Pick<Course, "code" | "year" | "begins" | "open">>): Promise<Course | undefined> =>
        (await sql<Course[]>`update ${table} as this set ${column.code} = ${row.code === undefined ? column.code : sql`${row.code}`}, ${column.year} = ${row.year === undefined ? column.year : sql`${row.year}`}, ${column.begins} = ${row.begins === undefined ? column.begins : sql`${row.begins}`}, ${column.open} = ${row.open === undefined ? column.open : sql`${row.open}`} where this.${column.id} = ${row.id} returning ${all}`)[0],
      remove: async (key: Key<Course, "id">): Promise<Course | undefined> =>
        (await sql<Course[]>`delete from ${table} as this where this.${column.id} = ${key.id} returning ${all}`)[0],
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
    const all = sql`this.${column.id} as "id"`;
    return {
      all: async (): Promise<Ticket[]> =>
        await sql<Ticket[]>`select ${all} from ${table} as this`,
      page: async (limit: number, after?: Key<Ticket, "id">): Promise<Ticket[]> =>
        await sql<Ticket[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.id}) > (${after.id})` : sql``} order by this.${column.id} limit ${limit}`,
      get: async (key: Key<Ticket, "id">): Promise<Ticket | undefined> =>
        (await sql<Ticket[]>`select ${all} from ${table} as this where this.${column.id} = ${key.id}`)[0],
      remove: async (key: Key<Ticket, "id">): Promise<Ticket | undefined> =>
        (await sql<Ticket[]>`delete from ${table} as this where this.${column.id} = ${key.id} returning ${all}`)[0],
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
    const all = sql`this.${column.classId} as "classId", this.${column.number} as "number", this.${column.constructor} as "constructor", this.${column.nextClassId} as "nextClassId"`;
    return {
      all: async (): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} as this`,
      page: async (limit: number, after?: Key<Seat, "classId" | "number">): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.classId}, this.${column.number}) > (${after.classId}, ${after.number})` : sql``} order by this.${column.classId}, this.${column.number} limit ${limit}`,
      get: async (key: Key<Seat, "classId" | "number">): Promise<Seat | undefined> =>
        (await sql<Seat[]>`select ${all} from ${table} as this where this.${column.classId} = ${key.classId} and this.${column.number} = ${key.number}`)[0],
      byClassId: async (key: Key<Seat, "classId">, limit?: number, after?: Key<Seat, "classId" | "number">): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} as this where this.${column.classId} = ${key.classId} ${after ? sql`and (this.${column.classId}, this.${column.number}) > (${after.classId}, ${after.number})` : sql``} order by this.${column.classId}, this.${column.number} limit ${limit ?? null}`,
      byNextClassId: async (key: Key<Seat, "nextClassId">, limit?: number, after?: Key<Seat, "classId" | "number">): Promise<Seat[]> =>
        await sql<Seat[]>`select ${all} from ${table} as this where this.${column.nextClassId} = ${key.nextClassId} ${after ? sql`and (this.${column.classId}, this.${column.number}) > (${after.classId}, ${after.number})` : sql``} order by this.${column.classId}, this.${column.number} limit ${limit ?? null}`,
      add: async (row: Pick<Seat, "classId" | "number" | "constructor" | "nextClassId">): Promise<Seat> =>
        (await sql<Seat[]>`insert into ${table} as this (${column.classId}, ${column.number}, ${column.constructor}, ${column.nextClassId}) values (${row.classId}, ${row.number}, ${row.constructor}, ${row.nextClassId}) returning ${all}`)[0]!,
      change: async (row: Key<Seat, "classId" | "number"> & Partial<Pick<Seat, "constructor" | "nextClassId">>): Promise<Seat | undefined> =>
        (await sql<Seat[]>`update ${table} as this set ${column.constructor} = ${row.constructor === undefined ? column.constructor : sql`${row.constructor}`}, ${column.nextClassId} = ${row.nextClassId === undefined ? column.nextClassId : sql`${row.nextClassId}`} where this.${column.classId} = ${row.classId} and this.${column.number} = ${row.number} returning ${all}`)[0],
      remove: async (key: Key<Seat, "classId" | "number">): Promise<Seat | undefined> =>
        (await sql<Seat[]>`delete from ${table} as this where this.${column.classId} = ${key.classId} and this.${column.number} = ${key.number} returning ${all}`)[0],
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
    const all = sql`this.${column.code} as "code", this.${column.title} as "title"`;
    return {
      all: async (): Promise<Country[]> =>
        await sql<Country[]>`select ${all} from ${table} as this`,
      page: async (limit: number, after?: Key<Country, "code">): Promise<Country[]> =>
        await sql<Country[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.code}) > (${after.code})` : sql``} order by this.${column.code} limit ${limit}`,
      get: async (key: Key<Country, "code">): Promise<Country | undefined> =>
        (await sql<Country[]>`select ${all} from ${table} as this where this.${column.code} = ${key.code}`)[0],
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
  
  Problems (2)
    - The text does not say that "title" is kept in the column {c: text}. [line 82]
    - The text does not say that "title" is kept in the column {c: text}. [line 145]
  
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

  $ cp $E/library-ocaml.apply $E/library-sql.model .
  $ transform check ../../grammars/ocaml.grammar
  ocaml (a grammar of client): 51 parts
  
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
  
  type uuid = string
  
  let uuid : uuid Row.t = Row.string
  
  type jsonb = string
  
  let jsonb : jsonb Row.t = Row.string
  
  type json = string
  
  let json : json Row.t = Row.string
  
  let or_same c =
    Row.product (fun changed v -> Ok (if changed then v else None))
    @@ Row.proj Row.bool Option.is_some
    @@ Row.proj (Row.option c) Fun.id
    @@ Row.proj_end
  
  let list of_text =
    let byte s i = Char.chr (int_of_string ({|0x|} ^ String.sub s (2 * i) 2)) in
    let text s = String.init (String.length s / 2) (byte s) in
    let read s = List.map (fun s -> of_text (text s)) (String.split_on_char ',' s) in
    Row.product (fun s -> Ok (Option.fold ~none:[] ~some:read s))
    @@ Row.proj (Row.option Row.string) (fun _ -> invalid_arg {|A list is only read.|})
    @@ Row.proj_end
  
  let day s = Scanf.sscanf s {|%d-%d-%d|} (fun y m d -> Option.get (Ptime.of_date (y, m, d)))
  
  type time = Ptime.t
  
  let time s = match Ptime.of_rfc3339 s with Ok (t, _, _) -> t | Error _ -> invalid_arg s
  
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
  
    let columns = {|this."id" as "id", this."code" as "code", this."year" as "year", this."begins" as "begins", this."open" as "is_open"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}
  
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."id" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."id") > (?::bigint /* "id" */) order by this."id" limit ?::integer|}
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."id" = ?::bigint|}
  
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
      {|insert into |} ^ table ^ {| as this ("code", "year", "begins", "open") select ?::text as "code", ?::numeric as "year", ?::date as "begins", ?::boolean as "open" returning |} ^ columns
  
    type changes = {
      id : int64;
      code : string option;
      year : numeric option;
      begins : Ptime.t option option;
      is_open : bool option option;
    }
  
    let changes ?code ?year ?begins ?is_open ({ id } : key) : changes =
      { code; year; begins; is_open; (* by *) id }
  
    let changed =
      Row.product (fun code year begins is_open (* by *) id -> Ok ({ code; year; begins; is_open; (* by *) id } : changes))
        @@ Row.proj (or_same Row.string) (fun (r : changes) -> r.code)
        @@ Row.proj (or_same numeric) (fun (r : changes) -> r.year)
        @@ Row.proj (or_same (Row.option Row.pdate)) (fun (r : changes) -> r.begins)
        @@ Row.proj (or_same (Row.option Row.bool)) (fun (r : changes) -> r.is_open)
        (* by *)
        @@ Row.proj Row.int64 (fun (r : changes) -> r.id)
        @@ Row.proj_end
  
    let change =
      static T.(changed -->? t) @@
      {|update |} ^ table ^ {| as this set "code" = case when ?::boolean then ?::text else this."code" end, "year" = case when ?::boolean then ?::numeric else this."year" end, "begins" = case when ?::boolean then ?::date else this."begins" end, "open" = case when ?::boolean then ?::boolean else this."open" end where this."id" = ?::bigint returning |} ^ columns
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| as this where this."id" = ?::bigint returning |} ^ columns
  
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
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."code" = ?::text and this."year" = ?::numeric|}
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
  
    let columns = {|this."id" as "id"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}
  
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."id" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."id") > (?::bigint /* "id" */) order by this."id" limit ?::integer|}
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."id" = ?::bigint|}
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| as this where this."id" = ?::bigint returning |} ^ columns
  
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
  
    let columns = {|this."class_id" as "class_id", this."number" as "number", this."constructor" as "constructor", this."next_class_id" as "next_class_id"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}
  
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."class_id", this."number" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."class_id", this."number") > (?::bigint /* "class_id" */, ?::numeric /* "number" */) order by this."class_id", this."number" limit ?::integer|}
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."class_id" = ?::bigint and this."number" = ?::numeric|}
  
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
      {|insert into |} ^ table ^ {| as this ("class_id", "number", "constructor", "next_class_id") select ?::bigint as "class_id", ?::numeric as "number", ?::text as "constructor", ?::bigint as "next_class_id" returning |} ^ columns
  
    type changes = {
      class_id : int64;
      number : numeric;
      constructor : string option option;
      next_class_id : int64 option option;
    }
  
    let changes ?constructor ?next_class_id ({ class_id; number } : key) : changes =
      { constructor; next_class_id; (* by *) class_id; number }
  
    let changed =
      Row.product (fun constructor next_class_id (* by *) class_id number -> Ok ({ constructor; next_class_id; (* by *) class_id; number } : changes))
        @@ Row.proj (or_same (Row.option Row.string)) (fun (r : changes) -> r.constructor)
        @@ Row.proj (or_same (Row.option Row.int64)) (fun (r : changes) -> r.next_class_id)
        (* by *)
        @@ Row.proj Row.int64 (fun (r : changes) -> r.class_id)
        @@ Row.proj numeric (fun (r : changes) -> r.number)
        @@ Row.proj_end
  
    let change =
      static T.(changed -->? t) @@
      {|update |} ^ table ^ {| as this set "constructor" = case when ?::boolean then ?::text else this."constructor" end, "next_class_id" = case when ?::boolean then ?::bigint else this."next_class_id" end where this."class_id" = ?::bigint and this."number" = ?::numeric returning |} ^ columns
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| as this where this."class_id" = ?::bigint and this."number" = ?::numeric returning |} ^ columns
  
    type by_class_id = {
      class_id : int64;
    }
  
    let by_class_id =
      Row.product (fun class_id -> Ok ({ class_id } : by_class_id))
        @@ Row.proj Row.int64 (fun (r : by_class_id) -> r.class_id)
        @@ Row.proj_end
  
    let first_by_class_id =
      static T.(t2 by_class_id int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."class_id" = ?::bigint order by this."class_id", this."number" limit ?::integer|}
  
    let after_by_class_id =
      static T.(t3 by_class_id key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."class_id" = ?::bigint and (this."class_id", this."number") > (?::bigint /* "class_id" */, ?::numeric /* "number" */) order by this."class_id", this."number" limit ?::integer|}
  
    let by_class_id =
      static T.(by_class_id -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."class_id" = ?::bigint order by this."class_id", this."number"|}
  
    type by_next_class_id = {
      next_class_id : int64;
    }
  
    let by_next_class_id =
      Row.product (fun next_class_id -> Ok ({ next_class_id } : by_next_class_id))
        @@ Row.proj Row.int64 (fun (r : by_next_class_id) -> r.next_class_id)
        @@ Row.proj_end
  
    let first_by_next_class_id =
      static T.(t2 by_next_class_id int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."next_class_id" = ?::bigint order by this."class_id", this."number" limit ?::integer|}
  
    let after_by_next_class_id =
      static T.(t3 by_next_class_id key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."next_class_id" = ?::bigint and (this."class_id", this."number") > (?::bigint /* "class_id" */, ?::numeric /* "number" */) order by this."class_id", this."number" limit ?::integer|}
  
    let by_next_class_id =
      static T.(by_next_class_id -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."next_class_id" = ?::bigint order by this."class_id", this."number"|}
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
  
    let columns = {|this."code" as "code", this."title" as "title"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}
  
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."code" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."code") > (?::text /* "code" */) order by this."code" limit ?::integer|}
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."code" = ?::text|}
  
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
  $ sed '/^module Loan/,/^end/s/where this."copy" = /where this."cpoy" = /' $E/library.ml > cpoy.ml
  $ transform parse cpoy.ml ocaml
  cpoy.ml as ocaml
  
  Problems (3)
    - The text does not say that {p} is kept in the column "cpoy". [line 336]
    - The text does not say that {p} is kept in the column "cpoy". [line 370]
    - The text does not say that {p} is kept in the column "cpoy". [line 374]
  
  Not a valid model of client.
  [1]

Values brought along a foreign key: two of them from one row, and one by another key to the
same table.

  $ transform apply brought.apply > brought.model
  $ transform print brought.model typescript > brought.ts
  $ sed -n '/^export type Seat/,/^};/p; /^export const Seat/,/const all/p' brought.ts
  export type Seat = {
    class_id: Bigint;
    number: Numeric;
    constructor: string | null;
    next_class_id: Bigint | null;
    year: Numeric;
    begins: Date | null;
    next_code: string | null;
  };
  export const Seat = (sql: ISql) => {
    const table = sql("seat");
    const column = {
      class_id: sql("class_id"),
      number: sql("number"),
      constructor: sql("constructor"),
      next_class_id: sql("next_class_id"),
    };
    const all = sql`this.${column.class_id} as "class_id", this.${column.number} as "number", this.${column.constructor} as "constructor", this.${column.next_class_id} as "next_class_id", (select other.${sql("year")} from ${sql("class")} as other where other.${sql("id")} = this.${sql("class_id")}) as "year", (select other.${sql("begins")} from ${sql("class")} as other where other.${sql("id")} = this.${sql("class_id")}) as "begins", (select other.${sql("code")} from ${sql("class")} as other where other.${sql("id")} = this.${sql("next_class_id")}) as "next_code"`;
  $ transform parse brought.ts typescript > brought-back.model
  $ transform same brought-back.model brought.model
  The same, but for what things are called here.
  $ transform print brought.model ocaml > brought.ml
  $ sed -n '/^module Seat/,/let t =/p' brought.ml
  module Seat = struct
    type t = {
      class_id : int64;
      number : numeric;
      constructor : string option;
      next_class_id : int64 option;
      year : numeric;
      begins : Ptime.t option;
      next_code : string option;
    }
  
    let t =
  $ grep other brought.ml
    let columns = {|this."class_id" as "class_id", this."number" as "number", this."constructor" as "constructor", this."next_class_id" as "next_class_id", (select other."year" from "class" as other where other."id" = this."class_id") as "year", (select other."begins" from "class" as other where other."id" = this."class_id") as "begins", (select other."code" from "class" as other where other."id" = this."next_class_id") as "next_code"|}
  $ transform parse brought.ml ocaml > brought-back.model
  $ transform same brought-back.model brought.model
  The same, but for what things are called here.

Lists of every sort, and values two steps off, one of them never null.

  $ transform parse trips.sql sql > trips.model
  $ transform apply trips.apply > trips-client.model
  $ transform print trips-client.model typescript > trips.ts
  $ sed -n '/^export type/,/^};/p' trips.ts
  export type Numeric = string;
  
  export type Bigint = string;
  
  export type Double = number;
  
  export type Timestamptz = string;
  
  export type Uuid = string;
  
  export type Jsonb = string;
  
  export type Json = string;
  
  type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };
  
  export type Country = {
    id: Bigint;
    name: string;
    founded: Date | null;
    towns: string[];
  };
  export type Town = {
    name: string;
    country_id: Bigint;
    days: Date[];
    numbers: Numeric[];
    wets: boolean[];
    notes: string[];
    walks: Bigint[];
  };
  export type Visit = {
    day: Date;
    number: Numeric;
    town: string;
    wet: boolean;
    note: string;
    steps: Bigint;
    seen_from: string | null;
    country: string;
    founded: Date | null;
    seen_from_country: string | null;
  };
  $ grep 'const all' trips.ts
    const all = sql`this.${column.id} as "id", this.${column.name} as "name", this.${column.founded} as "founded", array(select other.${sql("name")} from ${sql("town")} as other where other.${sql("country_id")} = this.${sql("id")} order by 1) as "towns"`;
    const all = sql`this.${column.name} as "name", this.${column.country_id} as "country_id", array(select other.${sql("day")} from ${sql("visit")} as other where other.${sql("town")} = this.${sql("name")} order by 1) as "days", array(select other.${sql("number")} from ${sql("visit")} as other where other.${sql("town")} = this.${sql("name")} order by 1) as "numbers", array(select other.${sql("wet")} from ${sql("visit")} as other where other.${sql("town")} = this.${sql("name")} order by 1) as "wets", array(select other.${sql("note")} from ${sql("visit")} as other where other.${sql("town")} = this.${sql("name")} order by 1) as "notes", array(select other.${sql("steps")} from ${sql("visit")} as other where other.${sql("town")} = this.${sql("name")} order by 1) as "walks"`;
    const all = sql`this.${column.day} as "day", this.${column.number} as "number", this.${column.town} as "town", this.${column.wet} as "wet", this.${column.note} as "note", this.${column.steps} as "steps", this.${column.seen_from} as "seen_from", (select other.${sql("name")} from ${sql("country")} as other where other.${sql("id")} = (select other.${sql("country_id")} from ${sql("town")} as other where other.${sql("name")} = this.${sql("town")})) as "country", (select other.${sql("founded")} from ${sql("country")} as other where other.${sql("id")} = (select other.${sql("country_id")} from ${sql("town")} as other where other.${sql("name")} = this.${sql("town")})) as "founded", (select other.${sql("name")} from ${sql("country")} as other where other.${sql("id")} = (select other.${sql("country_id")} from ${sql("town")} as other where other.${sql("name")} = this.${sql("seen_from")})) as "seen_from_country"`;
  $ transform parse trips.ts typescript > trips-back.model
  $ transform same trips-back.model trips-client.model
  The same, but for what things are called here.
  $ transform print trips-client.model ocaml > trips.ml
  $ sed -n '/^let list/,/^let day/p' trips.ml
  let list of_text =
    let byte s i = Char.chr (int_of_string ({|0x|} ^ String.sub s (2 * i) 2)) in
    let text s = String.init (String.length s / 2) (byte s) in
    let read s = List.map (fun s -> of_text (text s)) (String.split_on_char ',' s) in
    Row.product (fun s -> Ok (Option.fold ~none:[] ~some:read s))
    @@ Row.proj (Row.option Row.string) (fun _ -> invalid_arg {|A list is only read.|})
    @@ Row.proj_end
  
  let day s = Scanf.sscanf s {|%d-%d-%d|} (fun y m d -> Option.get (Ptime.of_date (y, m, d)))
  $ grep ' list;\|let columns\|proj (list' trips.ml
      towns : string list;
        @@ Row.proj (list Fun.id) (fun (r : t) -> r.towns)
    let columns = {|this."id" as "id", this."name" as "name", this."founded" as "founded", (select string_agg(encode(convert_to(to_json(other."name") #>> '{}', 'UTF8'), 'hex'), ',' order by other."name") from "town" as other where other."country_id" = this."id") as "towns"|}
      days : Ptime.t list;
      numbers : numeric list;
      wets : bool list;
      notes : string list;
      walks : int64 list;
        @@ Row.proj (list day) (fun (r : t) -> r.days)
        @@ Row.proj (list (Fun.id : string -> numeric)) (fun (r : t) -> r.numbers)
        @@ Row.proj (list bool_of_string) (fun (r : t) -> r.wets)
        @@ Row.proj (list Fun.id) (fun (r : t) -> r.notes)
        @@ Row.proj (list Int64.of_string) (fun (r : t) -> r.walks)
    let columns = {|this."name" as "name", this."country_id" as "country_id", (select string_agg(encode(convert_to(to_json(other."day") #>> '{}', 'UTF8'), 'hex'), ',' order by other."day") from "visit" as other where other."town" = this."name") as "days", (select string_agg(encode(convert_to(to_json(other."number") #>> '{}', 'UTF8'), 'hex'), ',' order by other."number") from "visit" as other where other."town" = this."name") as "numbers", (select string_agg(encode(convert_to(to_json(other."wet") #>> '{}', 'UTF8'), 'hex'), ',' order by other."wet") from "visit" as other where other."town" = this."name") as "wets", (select string_agg(encode(convert_to(to_json(other."note") #>> '{}', 'UTF8'), 'hex'), ',' order by other."note") from "visit" as other where other."town" = this."name") as "notes", (select string_agg(encode(convert_to(to_json(other."steps") #>> '{}', 'UTF8'), 'hex'), ',' order by other."steps") from "visit" as other where other."town" = this."name") as "walks"|}
    let columns = {|this."day" as "day", this."number" as "number", this."town" as "town", this."wet" as "wet", this."note" as "note", this."steps" as "steps", this."seen_from" as "seen_from", (select other."name" from "country" as other where other."id" = (select other."country_id" from "town" as other where other."name" = this."town")) as "country", (select other."founded" from "country" as other where other."id" = (select other."country_id" from "town" as other where other."name" = this."town")) as "founded", (select other."name" from "country" as other where other."id" = (select other."country_id" from "town" as other where other."name" = this."seen_from")) as "seen_from_country"|}
  $ transform parse trips.ml ocaml > trips-back.model
  $ transform same trips-back.model trips-client.model
  The same, but for what things are called here.

What two keys cannot bring, and what cannot be gathered.

  $ far() { sed "/^choices:/,\$d" trips.apply; printf 'choices:\n  %s as "x"\n' "$1"; }
  $ for c in 'foreign key 1 then foreign key 2 brings town / name' 'foreign key 2 then foreign key 1 brings town / name' 'foreign key 2 gathers town / name' 'foreign key 3 gathers visit / seen_from'; do far "$c" > far.apply; transform apply far.apply | sed '/^Not applied/d;/^$/d'; done
  client from sql applied to trips
  Requirements not met (1)
    - "a second foreign key goes on from where the first leads" fails where {k} is "foreign key 1", {j} is "foreign key 2", {c} is "town / name", {t} is "country" and {o} is "visit / town": this must hold: "visit / town" is in "country".
  client from sql applied to trips
  Requirements not met (1)
    - "two foreign keys bring what is in the table the second leads to" fails where {k} is "foreign key 2", {j} is "foreign key 1", {c} is "town / name" and {t} is "country": this must hold: "town / name" is in "country".
  client from sql applied to trips
  Requirements not met (1)
    - "a foreign key gathers what is in the table it is from" fails where {k} is "foreign key 2", {c} is "town / name", {o} is "visit / town" and {t} is "visit": this must hold: "town / name" is in "visit".
  client from sql applied to trips
  Requirements not met (1)
    - "what is gathered is never null" fails where {k} is "foreign key 3" and {c} is "visit / seen_from": this must hold: "visit / seen_from" is required.

What must hold of a list, and of what is two steps off.

  $ transform check far-wrong.model
  far wrong (a model of client): 8 things, 46 facts
  
  Does not hold (7)
    - "what is two records away says by which" fails where {p} is "halfway": this must hold: "halfway" passes through the table some {text}; and "halfway" is met there in the column some {text}; and "halfway" goes on from the column some {text}.
    - "what leads two records away is a column of the same one" fails where {p} is "off", {r} is "Loan" and {c} is "elsewhere": this must hold: some {q: property} is in "Loan"; and {q} is kept in the column "elsewhere".
    - "what gathers a list is a column of the same one" fails where {p} is "astray", {r} is "Loan" and {c} is "elsewhere": this must hold: some {q: property} is in "Loan"; and {q} is kept in the column "elsewhere".
    - "what is gathered is a list" fails where {p} is "maybe": this must hold: "maybe" is a list; and it is not so that "maybe" may be null.
    - "what is gathered is a list" fails where {p} is "unlisted": this must hold: "unlisted" is a list; and it is not so that "unlisted" may be null.
    - "a list is gathered" fails where {p} is "alone": this must hold: "alone" is gathered by the column some {text}.
    - "what is found in another record is only read" fails where {p} is "maybe": this must hold: it is not so that "maybe" is in the key; and it is not so that "maybe" is given; and it is not so that "maybe" can be other.
  
  Not a valid model of client.
  [1]

What a foreign key cannot bring, and what must hold of what is brought.

  $ transform apply astray.apply
  client from sql applied to shop
  
  Requirements not met (1)
    - "a foreign key brings what is in the table it leads to" fails where {k} is "foreign key 1", {c} is "country / title" and {t} is "class": this must hold: "country / title" is in "class".
  
  Not applied.
  [1]
  $ transform check brought-wrong.model
  brought wrong (a model of client): 8 things, 32 facts
  
  Does not hold (7)
    - "a property is kept in a column, or found in another record" fails where {p} is "both": only one of these can hold: "both" is kept in the column some {text}; and "both" is found through the column some {text}.
    - "a property is kept in a column, or found in another record" fails where {p} is "neither": one of these must hold: "neither" is kept in the column some {text}; or "neither" is found through the column some {text}; or "neither" is found by way of the column some {text}; or "neither" is gathered by the column some {text}.
    - "what is found in another record says where" fails where {p} is "lost": this must hold: "lost" is read from the table some {text}; and "lost" is read from the column some {text}; and "lost" is looked for in the column some {text}.
    - "what is found in another record says where" fails where {p} is "neither": this must hold: "neither" is read from the table some {text}; and "neither" is read from the column some {text}; and "neither" is looked for in the column some {text}.
    - "what leads to another record is a column of the same one" fails where {p} is "lost", {r} is "Loan" and {c} is "elsewhere": this must hold: some {q: property} is in "Loan"; and {q} is kept in the column "elsewhere".
    - "what is found in another record is only read" fails where {p} is "title": this must hold: it is not so that "title" is in the key; and it is not so that "title" is given; and it is not so that "title" can be other.
    - "no lookup goes by what is found in another record" fails where {l} is "byTitle" and {p} is "title": this must hold: "title" is kept in the column some {text}.
  
  Not a valid model of client.
  [1]
  $ sed 's/this\.\${sql("copy")}) as "title"/this.${sql("copies")}) as "title"/' $E/library.ts > astray.ts
  $ transform parse astray.ts typescript
  astray.ts as typescript
  
  Does not hold (1)
    - "what leads to another record is a column of the same one" fails where {p} is "Loan / title", {r} is "Loan" and {c} is "copies": this must hold: some {q: property} is in "Loan"; and {q} is kept in the column "copies".
  
  Not a valid model of client.
  [1]

Half of a key in one place, and two values that changed places.

  $ sed 's/ order by this.${column.member}, this.${column.title} limit/ order by this.${column.member} limit/' $E/library.ts > half.ts
  $ transform parse half.ts typescript
  half.ts as typescript
  
  Does not agree with itself (3)
    - The property "Hold / title" is left out here. Elsewhere the text says that it belongs. [line 152]
    - The property "Hold / title" is left out here. Elsewhere the text says that it belongs. [line 156]
    - The property "Hold / title" is left out here. Elsewhere the text says that it belongs. [line 158]
  [1]
  $ sed 's/values (${row.member}, ${row.title}/values (${row.title}, ${row.member}/' $E/library.ts > placed.ts
  $ transform parse placed.ts typescript
  placed.ts as typescript
  
  Does not agree with itself (1)
    - The properties here are not in the order in which they are first written: "Hold / member" and "Hold / title". [line 160]
  [1]
  $ sed 's|where (this."member", this."title") >|where (this."title", this."member") >|' $E/library.ml > placed.ml
  $ transform parse placed.ml ocaml
  placed.ml as ocaml
  
  Does not agree with itself (1)
    - The properties here are not in the order in which they are first written: "Hold / member" and "Hold / title". [line 435]
  [1]

Pages of a lookup.

  $ sed -n '/^export const Loan/,/^};/p' $E/library.ts | grep -A 1 byMember:
      byMember: async (key: Key<Loan, "member">, limit?: number, after?: Key<Loan, "copy">): Promise<Loan[]> =>
        await sql<Loan[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} ${after ? sql`and (this.${column.copy}) > (${after.copy})` : sql``} order by this.${column.copy} limit ${limit ?? null}`,
  $ sed -n '/^module Loan/,/^end/p' $E/library.ml | sed -n '/let first_by/,$p'
    let first_by_member =
      static T.(t2 by_member int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."copy" limit ?::integer|}
  
    let after_by_member =
      static T.(t3 by_member key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and (this."copy") > (?::text /* "copy" */) order by this."copy" limit ?::integer|}
  
    let by_member =
      static T.(by_member -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."copy"|}
  end
  $ sed 's/this."member" = ?::text order by this."copy" limit/this."member" = ?::text order by this."member" limit/' $E/library.ml > other-order.ml
  $ transform parse other-order.ml ocaml
  other-order.ml as ocaml
  
  Does not hold (1)
    - "what is in the key is not null, and stays" fails where {p} is "Loan / member": this must hold: it is not so that "Loan / member" may be null; and it is not so that "Loan / member" can be other.
  
  Not a valid model of client.
  [1]

Pages, by a key of two columns, and a page in the order of what is not the key.

  $ sed -n '/^export const Hold/,/^};/p' $E/library.ts | grep -A 1 page:
      page: async (limit: number, after?: Key<Hold, "member" | "title">): Promise<Hold[]> =>
        await sql<Hold[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.member}, this.${column.title}) > (${after.member}, ${after.title})` : sql``} order by this.${column.member}, this.${column.title} limit ${limit}`,
  $ sed -n '/^module Hold/,/^end/p' $E/library.ml | sed -n '/let first/,/let get/p'
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."member", this."title" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."member", this."title") > (?::text /* "member" */, ?::text /* "title" */) order by this."member", this."title" limit ?::integer|}
  
    let get =
    let first_by_member =
      static T.(t2 by_member int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."member", this."title" limit ?::integer|}
  
    let after_by_member =
      static T.(t3 by_member key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and (this."member", this."title") > (?::text /* "member" */, ?::text /* "title" */) order by this."member", this."title" limit ?::integer|}
  
    let by_member =
      static T.(by_member -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."member", this."title"|}
  
    type by_title = {
      title : string;
    }
  
    let by_title =
      Row.product (fun title -> Ok ({ title } : by_title))
        @@ Row.proj Row.string (fun (r : by_title) -> r.title)
        @@ Row.proj_end
  
    let first_by_title =
      static T.(t2 by_title int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text order by this."member", this."title" limit ?::integer|}
  
    let after_by_title =
      static T.(t3 by_title key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text and (this."member", this."title") > (?::text /* "member" */, ?::text /* "title" */) order by this."member", this."title" limit ?::integer|}
  
    let by_title =
      static T.(by_title -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text order by this."member", this."title"|}
  end
  $ sed 's/order by this."copy" limit/order by this."member" limit/' $E/library.ml > disorder.ml
  $ transform parse disorder.ml ocaml
  disorder.ml as ocaml
  
  Does not hold (1)
    - "what is in the key is not null, and stays" fails where {p} is "Loan / member": this must hold: it is not so that "Loan / member" may be null; and it is not so that "Loan / member" can be other.
  
  Not a valid model of client.
  [1]
  $ sed 's/looked up as "get"/looked up as "page"/' always.apply > page.apply
  $ transform apply page.apply
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "no lookup has the name of what is always there" fails where {l} is "the lookup for class / unique key 1": this must hold: the name of "the lookup for class / unique key 1" is not "all"; and the name of "the lookup for class / unique key 1" is not "page"; and the name of "the lookup for class / unique key 1" is not "first"; and the name of "the lookup for class / unique key 1" is not "after"; and the name of "the lookup for class / unique key 1" is not "get"; and the name of "the lookup for class / unique key 1" is not "add"; and the name of "the lookup for class / unique key 1" is not "change"; and the name of "the lookup for class / unique key 1" is not "remove"; and the name of "the lookup for class / unique key 1" is not "numeric"; and the name of "the lookup for class / unique key 1" is not "time"; and the name of "the lookup for class / unique key 1" is not "uuid"; and the name of "the lookup for class / unique key 1" is not "jsonb"; and the name of "the lookup for class / unique key 1" is not "json".
  
  The choices behind it (1)
    - "the lookup for class / unique key 1": It rests on `class / unique key 1 is looked up as "page"`. Nothing is chosen for `names are in snake_case`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  [1]

Names that clash.

  $ for f in one-name one-column always two-lookups; do echo "-- $f"; transform apply $f.apply; done
  -- one-name
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "record type names differ" fails where {a} is "the record type of class" and {b} is "the record type of seat" (and the other way round): this must hold: the name of "the record type of class" is not the name of "the record type of seat".
  
  The choices behind it (2)
    - "the record type of class": It rests on `class is called "seat"`. Nothing is chosen for `class is only read` and `{column} is left to the database`.
    - "the record type of seat": Nothing is chosen for `seat is called {text}`, `seat is only read` and `{column} is left to the database`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- one-column
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "property names differ within a record type" fails where {a} is "the property of seat / class_id", {b} is "the property of seat / number" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the property of seat / class_id" is not the name of "the property of seat / number".
  
  The choices behind it (3)
    - "the record type of seat": Nothing is chosen for `seat is called {text}`, `seat is only read` and `{column} is left to the database`.
    - "the property of seat / class_id": Nothing is chosen for `seat / class_id is called {text}`, `seat is only read`, `seat / class_id is left to the database` and `names are in snake_case`.
    - "the property of seat / number": It rests on `seat / number is called "class id"`. Nothing is chosen for `seat is only read`, `seat / number is left to the database` and `names are in snake_case`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- always
  client from sql applied to shop
  
  What it makes is not a valid model of client (1)
    - "no lookup has the name of what is always there" fails where {l} is "the lookup for class / unique key 1": this must hold: the name of "the lookup for class / unique key 1" is not "all"; and the name of "the lookup for class / unique key 1" is not "page"; and the name of "the lookup for class / unique key 1" is not "first"; and the name of "the lookup for class / unique key 1" is not "after"; and the name of "the lookup for class / unique key 1" is not "get"; and the name of "the lookup for class / unique key 1" is not "add"; and the name of "the lookup for class / unique key 1" is not "change"; and the name of "the lookup for class / unique key 1" is not "remove"; and the name of "the lookup for class / unique key 1" is not "numeric"; and the name of "the lookup for class / unique key 1" is not "time"; and the name of "the lookup for class / unique key 1" is not "uuid"; and the name of "the lookup for class / unique key 1" is not "jsonb"; and the name of "the lookup for class / unique key 1" is not "json".
  
  The choices behind it (1)
    - "the lookup for class / unique key 1": It rests on `class / unique key 1 is looked up as "get"`. Nothing is chosen for `names are in snake_case`.
  
  Nothing is made. The input and the choices met every requirement of client from sql, so it lacks one that would have caught this.
  -- two-lookups
  client from sql applied to shop
  
  What it makes is not a valid model of client (2)
    - "property names differ within a record type" fails where {a} is "the property of seat / class_id", {b} is "the property of seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the property of seat / class_id" is not the name of "the property of seat / next_class_id".
    - "lookup names differ within a record type" fails where {a} is "the lookup by seat / class_id", {b} is "the lookup by seat / next_class_id" and {r} is "the record type of seat" (and the other way round): this must hold: the name of "the lookup by seat / class_id" is not the name of "the lookup by seat / next_class_id".
  
  The choices behind it (5)
    - "the record type of seat": Nothing is chosen for `seat is called {text}`, `seat is only read` and `{column} is left to the database`.
    - "the property of seat / class_id": It rests on `seat / class_id is called "x_y"`. Nothing is chosen for `seat is only read`, `seat / class_id is left to the database` and `names are in snake_case`.
    - "the property of seat / next_class_id": It rests on `seat / next_class_id is called "x y"`. Nothing is chosen for `seat is only read`, `seat / next_class_id is left to the database` and `names are in snake_case`.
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
    - "no lookup has the name of what is always there" fails where {l} is "one": this must hold: the name of "one" is not "all"; and the name of "one" is not "page"; and the name of "one" is not "first"; and the name of "one" is not "after"; and the name of "one" is not "get"; and the name of "one" is not "add"; and the name of "one" is not "change"; and the name of "one" is not "remove"; and the name of "one" is not "numeric"; and the name of "one" is not "time"; and the name of "one" is not "uuid"; and the name of "one" is not "jsonb"; and the name of "one" is not "json".
    - "no lookup has the name of what is always there" fails where {l} is "three": this must hold: the name of "three" is not "all"; and the name of "three" is not "page"; and the name of "three" is not "first"; and the name of "three" is not "after"; and the name of "three" is not "get"; and the name of "three" is not "add"; and the name of "three" is not "change"; and the name of "three" is not "remove"; and the name of "three" is not "numeric"; and the name of "three" is not "time"; and the name of "three" is not "uuid"; and the name of "three" is not "jsonb"; and the name of "three" is not "json".
    - "no lookup has the name of what is always there" fails where {l} is "two": this must hold: the name of "two" is not "all"; and the name of "two" is not "page"; and the name of "two" is not "first"; and the name of "two" is not "after"; and the name of "two" is not "get"; and the name of "two" is not "add"; and the name of "two" is not "change"; and the name of "two" is not "remove"; and the name of "two" is not "numeric"; and the name of "two" is not "time"; and the name of "two" is not "uuid"; and the name of "two" is not "jsonb"; and the name of "two" is not "json".
    - "every record type has a key" fails where {r} is "C": this must hold: some {p: property} is in "C"; and {p} is in the key.
    - "what is in the key is not null, and stays" fails where {p} is "A.p": this must hold: it is not so that "A.p" may be null; and it is not so that "A.p" can be other.
    - "what can be added to has something given" fails where {r} is "A": this must hold: some {p: property} is in "A"; and {p} is given.
    - "what can be added to has something given" fails where {r} is "B": this must hold: some {p: property} is in "B"; and {p} is given.
    - "what can be changed has something that can be other" fails where {r} is "B": this must hold: some {p: property} is in "B"; and {p} can be other.
    - "a lookup goes by something" fails where {l} is "three": this must hold: "three" goes by some {property}.
    - "a lookup goes by properties of its own record type" fails where {l} is "one", {p} is "B.p" and {r} is "A": this must hold: "B.p" is in "A".
  
  Not a valid model of client.
  [1]

Every type a column can have, and columns left to the database (docs/proposal.md, 22.6). In
TypeScript a time and JSON are read and written as text, so that nothing of them is lost.

  $ transform parse every.sql sql > every.model
  $ transform apply every.apply > every-ts.model
  $ transform print every-ts.model typescript > every.ts
  $ sed -n '/^export type Event/,/^  return/p; /^    add/,/^    change/p' every.ts
  export type Event = {
    id: Uuid;
    at: Timestamptz;
    small: number;
    whole: number | null;
    big: Bigint | null;
    part: Double | null;
    price: Numeric | null;
    code: string;
    note: string | null;
    open: boolean | null;
    day: Date | null;
    data: Jsonb;
    raw: Json | null;
  };
  
  export const Event = (sql: ISql) => {
    const table = sql("event");
    const column = {
      id: sql("id"),
      at: sql("at"),
      small: sql("small"),
      whole: sql("whole"),
      big: sql("big"),
      part: sql("part"),
      price: sql("price"),
      code: sql("code"),
      note: sql("note"),
      open: sql("open"),
      day: sql("day"),
      data: sql("data"),
      raw: sql("raw"),
    };
    const all = sql`this.${column.id} as "id", this.${column.at}::timestamp with time zone::text as "at", this.${column.small} as "small", this.${column.whole} as "whole", this.${column.big} as "big", this.${column.part} as "part", this.${column.price} as "price", this.${column.code} as "code", this.${column.note} as "note", this.${column.open} as "open", this.${column.day} as "day", this.${column.data}::jsonb::text as "data", this.${column.raw}::json::text as "raw"`;
    return {
      add: async (row: Pick<Event, "at" | "small" | "big" | "part" | "price" | "code" | "note" | "open" | "day" | "data" | "raw">): Promise<Event> =>
        (await sql<Event[]>`insert into ${table} as this (${column.at}, ${column.small}, ${column.big}, ${column.part}, ${column.price}, ${column.code}, ${column.note}, ${column.open}, ${column.day}, ${column.data}, ${column.raw}) values (${row.at}::text::timestamp with time zone, ${row.small}, ${row.big}, ${row.part}, ${row.price}, ${row.code}, ${row.note}, ${row.open}, ${row.day}, ${row.data}::text::jsonb, ${row.raw}::text::json) returning ${all}`)[0]!,
      change: async (row: Key<Event, "id" | "at"> & Partial<Pick<Event, "small" | "whole" | "big" | "part" | "price" | "code" | "note" | "open" | "day" | "data" | "raw">>): Promise<Event | undefined> =>
      add: async (row: Pick<Visit, "ref" | "at" | "part" | "n" | "code">): Promise<Visit> =>
        (await sql<Visit[]>`insert into ${table} as this (${column.ref}, ${column.at}, ${column.part}, ${column.n}, ${column.code}) values (${row.ref}, ${row.at}::text::timestamp with time zone, ${row.part}, ${row.n}, ${row.code}) returning ${all}`)[0]!,
      change: async (row: Key<Visit, "id"> & Partial<Pick<Visit, "ref" | "at" | "part" | "n" | "code">>): Promise<Visit | undefined> =>
      add: async (row: Pick<Tag, "body" | "extra">): Promise<Tag> =>
        (await sql<Tag[]>`insert into ${table} as this (${column.body}, ${column.extra}) values (${row.body}::text::json, ${row.extra}::text::jsonb) returning ${all}`)[0]!,
      change: async (row: Key<Tag, "key"> & Partial<Pick<Tag, "made" | "body" | "extra">>): Promise<Tag | undefined> =>
      add: async (row: Pick<Tick, "at" | "n">): Promise<Tick> =>
        (await sql<Tick[]>`insert into ${table} as this (${column.at}, ${column.n}) values (${row.at}::text::timestamp with time zone, ${row.n}) returning ${all}`)[0]!,
      change: async (row: Key<Tick, "at"> & Partial<Pick<Tick, "n">>): Promise<Tick | undefined> =>
  $ grep 'as "visitsAt"' every.ts
    const all = sql`this.${column.key} as "key", this.${column.made}::timestamp with time zone::text as "made", this.${column.body}::json::text as "body", this.${column.extra}::jsonb::text as "extra", array(select other.${sql("ref")} from ${sql("visit")} as other where other.${sql("ref")} = this.${sql("key")} order by 1) as "refs", array(select other.${sql("at")} from ${sql("visit")} as other where other.${sql("ref")} = this.${sql("key")} order by 1)::timestamp with time zone[]::text[] as "visitsAt", array(select other.${sql("part")} from ${sql("visit")} as other where other.${sql("ref")} = this.${sql("key")} order by 1) as "parts", array(select other.${sql("n")} from ${sql("visit")} as other where other.${sql("ref")} = this.${sql("key")} order by 1) as "numbers", array(select other.${sql("code")} from ${sql("visit")} as other where other.${sql("ref")} = this.${sql("key")} order by 1) as "codes"`;
  $ transform parse every.ts typescript > every-back.model
  $ transform same every-back.model every-ts.model
  The same, but for what things are called here.
  $ transform apply every-ocaml.apply > every-ml.model
  $ transform print every-ml.model ocaml > every.ml
  $ sed -n '/^module Tag/,/^end/p' every.ml
  module Tag = struct
    type t = {
      key : uuid;
      made : time;
      body : json option;
      extra : jsonb option;
      refs : uuid list;
      visits_at : time list;
      parts : float list;
      numbers : int list;
      codes : string list;
    }
  
    let t =
      Row.product (fun key made body extra refs visits_at parts numbers codes -> Ok ({ key; made; body; extra; refs; visits_at; parts; numbers; codes } : t))
        @@ Row.proj uuid (fun (r : t) -> r.key)
        @@ Row.proj Row.ptime (fun (r : t) -> r.made)
        @@ Row.proj (Row.option json) (fun (r : t) -> r.body)
        @@ Row.proj (Row.option jsonb) (fun (r : t) -> r.extra)
        @@ Row.proj (list (Fun.id : string -> uuid)) (fun (r : t) -> r.refs)
        @@ Row.proj (list time) (fun (r : t) -> r.visits_at)
        @@ Row.proj (list float_of_string) (fun (r : t) -> r.parts)
        @@ Row.proj (list int_of_string) (fun (r : t) -> r.numbers)
        @@ Row.proj (list Fun.id) (fun (r : t) -> r.codes)
        @@ Row.proj_end
  
    type key = {
      key : uuid;
    }
  
    let key =
      Row.product (fun key -> Ok ({ key } : key))
        @@ Row.proj uuid (fun (r : key) -> r.key)
        @@ Row.proj_end
  
    let table = {|"tag"|}
  
    let columns = {|this."key" as "key", this."made" as "made", this."body" as "body", this."extra" as "extra", (select string_agg(encode(convert_to(to_json(other."ref") #>> '{}', 'UTF8'), 'hex'), ',' order by other."ref") from "visit" as other where other."ref" = this."key") as "refs", (select string_agg(encode(convert_to(to_json(other."at") #>> '{}', 'UTF8'), 'hex'), ',' order by other."at") from "visit" as other where other."ref" = this."key") as "visits_at", (select string_agg(encode(convert_to(to_json(other."part") #>> '{}', 'UTF8'), 'hex'), ',' order by other."part") from "visit" as other where other."ref" = this."key") as "parts", (select string_agg(encode(convert_to(to_json(other."n") #>> '{}', 'UTF8'), 'hex'), ',' order by other."n") from "visit" as other where other."ref" = this."key") as "numbers", (select string_agg(encode(convert_to(to_json(other."code") #>> '{}', 'UTF8'), 'hex'), ',' order by other."code") from "visit" as other where other."ref" = this."key") as "codes"|}
  
    let all =
      static T.(unit -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}
  
    let first =
      static T.(int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."key" limit ?::integer|}
  
    let after =
      static T.(t2 key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."key") > (?::uuid /* "key" */) order by this."key" limit ?::integer|}
  
    let get =
      static T.(key -->? t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."key" = ?::uuid|}
  
    type fresh = {
      body : json option;
      extra : jsonb option;
    }
  
    let fresh =
      Row.product (fun body extra -> Ok ({ body; extra } : fresh))
        @@ Row.proj (Row.option json) (fun (r : fresh) -> r.body)
        @@ Row.proj (Row.option jsonb) (fun (r : fresh) -> r.extra)
        @@ Row.proj_end
  
    let add =
      static T.(fresh -->! t) @@
      {|insert into |} ^ table ^ {| as this ("body", "extra") select ?::json as "body", ?::jsonb as "extra" returning |} ^ columns
  
    type changes = {
      key : uuid;
      made : time option;
      body : json option option;
      extra : jsonb option option;
    }
  
    let changes ?made ?body ?extra ({ key } : key) : changes =
      { made; body; extra; (* by *) key }
  
    let changed =
      Row.product (fun made body extra (* by *) key -> Ok ({ made; body; extra; (* by *) key } : changes))
        @@ Row.proj (or_same Row.ptime) (fun (r : changes) -> r.made)
        @@ Row.proj (or_same (Row.option json)) (fun (r : changes) -> r.body)
        @@ Row.proj (or_same (Row.option jsonb)) (fun (r : changes) -> r.extra)
        (* by *)
        @@ Row.proj uuid (fun (r : changes) -> r.key)
        @@ Row.proj_end
  
    let change =
      static T.(changed -->? t) @@
      {|update |} ^ table ^ {| as this set "made" = case when ?::boolean then ?::timestamp with time zone else this."made" end, "body" = case when ?::boolean then ?::json else this."body" end, "extra" = case when ?::boolean then ?::jsonb else this."extra" end where this."key" = ?::uuid returning |} ^ columns
  
    let remove =
      static T.(key -->? t) @@
      {|delete from |} ^ table ^ {| as this where this."key" = ?::uuid returning |} ^ columns
  
  end
  $ sed -n '/^  type fresh/,/^  }/p' every.ml
    type fresh = {
      at : time;
      small : int;
      big : int64 option;
      part : float option;
      price : numeric option;
      code : string;
      note : string option;
      is_open : bool option;
      day : Ptime.t option;
      data : jsonb;
      raw : json option;
    }
    type fresh = {
      ref : uuid;
      at : time;
      part : float;
      n : int;
      code : string;
    }
    type fresh = {
      body : json option;
      extra : jsonb option;
    }
    type fresh = {
      at : time;
      n : int;
    }
  $ transform parse every.ml ocaml > every-ml-back.model
  $ transform same every-ml-back.model every-ml.model
  The same, but for what things are called here.

A column that a record must say, and a list of JSON, which has no order.

  $ transform apply unsaid.apply
  client from sql applied to every
  
  Requirements not met (1)
    - "what is left to the database has a default, or may be null" fails where {c} is "event / code": one of these must hold: "event / code" starts as the text some {text}; or "event / code" starts as the number some {number}; or "event / code" starts as some {start}; or "event / code" is numbered; or it is not so that "event / code" is required.
  
  Not applied.
  [1]
  $ transform parse json-list.sql sql > json-list.model
  $ transform apply json-list.apply
  client from sql applied to json-list
  
  Requirements not met (1)
    - "what is gathered is not JSON" fails where {k} is "foreign key 1" and {c} is "b / data": this must hold: it is not so that "b / data" holds jsonb; and it is not so that "b / data" holds json.
  
  Not applied.
  [1]

A foreign key of two columns gives one lookup, which asks for both (23.6). What is the whole key
of its table gives none. Values are not brought along such a key, and lists not gathered.

  $ transform parse stock.sql sql > stock.model
  $ transform apply stock.apply > stock-ts.model
  $ transform print stock-ts.model typescript | grep -A1 'by[A-Z]'
      byShop: async (key: Key<Sale, "town" | "number">, limit?: number, after?: Key<Sale, "id">): Promise<Sale[]> =>
        await sql<Sale[]>`select ${all} from ${table} as this where this.${column.town} = ${key.town} and this.${column.number} = ${key.number} ${after ? sql`and (this.${column.id}) > (${after.id})` : sql``} order by this.${column.id} limit ${limit ?? null}`,
      byNextShop: async (key: Key<Sale, "nextTown" | "nextNumber">, limit?: number, after?: Key<Sale, "id">): Promise<Sale[]> =>
        await sql<Sale[]>`select ${all} from ${table} as this where this.${column.nextTown} = ${key.nextTown} and this.${column.nextNumber} = ${key.nextNumber} ${after ? sql`and (this.${column.id}) > (${after.id})` : sql``} order by this.${column.id} limit ${limit ?? null}`,
  $ transform apply stock-ocaml.apply > stock-ml.model
  $ transform print stock-ml.model ocaml > stock.ml
  $ sed -n '/type by_next_shop/,/^ *let first_by_next_shop/p; /let after_by_next_shop/,/^$/p' stock.ml
    type by_next_shop = {
      next_town : string;
      next_number : int;
    }
  
    let by_next_shop =
      Row.product (fun next_town next_number -> Ok ({ next_town; next_number } : by_next_shop))
        @@ Row.proj Row.string (fun (r : by_next_shop) -> r.next_town)
        @@ Row.proj Row.int (fun (r : by_next_shop) -> r.next_number)
        @@ Row.proj_end
  
    let first_by_next_shop =
    let after_by_next_shop =
      static T.(t3 by_next_shop key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."next_town" = ?::text and this."next_number" = ?::integer and (this."id") > (?::bigint /* "id" */) order by this."id" limit ?::integer|}
  
  $ transform parse stock.ml ocaml > stock-back.model
  $ transform same stock-back.model stock-ml.model
  The same, but for what things are called here.
  $ sed '/by next shop/d' stock.apply > unnamed.apply
  $ transform apply unnamed.apply | head -5
  client from sql applied to stock
  
  What it makes is not a valid model of client (1)
    - "lookup names differ within a record type" fails where {a} is "the lookup by all of foreign key 1", {b} is "the lookup by all of foreign key 2" and {r} is "the record type of sale" (and the other way round): this must hold: the name of "the lookup by all of foreign key 1" is not the name of "the lookup by all of foreign key 2".
  
  $ for c in 'foreign key 1 brings shop / name as "x"' 'foreign key 1 then foreign key 3 brings shop / name as "x"' 'foreign key 1 gathers sale / day as "x"'; do echo "$(cat stock.apply)
  >   $c" > far.apply; transform apply far.apply | grep '^  - ' | cut -c1-200; done
    - "values are brought along foreign keys of one column" fails where {k} is "foreign key 1" and {c} is "shop / name": this must hold: it is not so that "foreign key 1" takes several columns.
    - "values are brought along two foreign keys of one column each" fails where {k} is "foreign key 1", {j} is "foreign key 3" and {c} is "shop / name": this must hold: it is not so that "foreign key 1
    - "a second foreign key goes on from where the first leads" fails where {k} is "foreign key 1", {j} is "foreign key 3", {c} is "shop / name", {t} is "shop" and {o} is "opening / number": this must h
    - "a second foreign key goes on from where the first leads" fails where {k} is "foreign key 1", {j} is "foreign key 3", {c} is "shop / name", {t} is "shop" and {o} is "opening / town": this must hol
    - "lists are gathered along foreign keys of one column" fails where {k} is "foreign key 1" and {c} is "sale / day": this must hold: it is not so that "foreign key 1" takes several columns.
  $ printf 'apply: client from sql\nto: trips\nchoices:\n  foreign key 1 is looked up as "x"\n' > one-key.apply
  $ transform parse trips.sql sql > trips.model
  $ transform apply one-key.apply | grep '^  - '
    - "a foreign key of one column is looked up by the name of that" fails where {k} is "foreign key 1": this must hold: "foreign key 1" takes several columns.
