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

module Member = struct
  type t = {
    name : string;
    borrowed : string list;
  }

  let t =
    Row.product (fun name borrowed -> Ok ({ name; borrowed } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj (list Fun.id) (fun (r : t) -> r.borrowed)
      @@ Row.proj_end

  type key = {
    name : string;
  }

  let key =
    Row.product (fun name -> Ok ({ name } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.name)
      @@ Row.proj_end

  let table = {|"member"|}

  let columns = {|this."name" as "name", (select string_agg(encode(convert_to(to_json(other."copy") #>> '{}', 'UTF8'), 'hex'), ',' order by other."copy") from "loan" as other where other."member" = this."name") as "borrowed"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."name" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."name") > (?::text /* "name" */) order by this."name" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."name" = ?::text|}

  type fresh = {
    name : string;
  }

  let fresh =
    Row.product (fun name -> Ok ({ name } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("name") select ?::text as "name" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."name" = ?::text returning |} ^ columns

end

module Title = struct
  type t = {
    name : string;
  }

  let t =
    Row.product (fun name -> Ok ({ name } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj_end

  type key = {
    name : string;
  }

  let key =
    Row.product (fun name -> Ok ({ name } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.name)
      @@ Row.proj_end

  let table = {|"title"|}

  let columns = {|this."name" as "name"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."name" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."name") > (?::text /* "name" */) order by this."name" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."name" = ?::text|}

  type fresh = {
    name : string;
  }

  let fresh =
    Row.product (fun name -> Ok ({ name } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("name") select ?::text as "name" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."name" = ?::text returning |} ^ columns

end

module Copy = struct
  type t = {
    name : string;
    title : string option;
    on_the_shelf : bool;
    set_aside_for : string option;
  }

  let t =
    Row.product (fun name title on_the_shelf set_aside_for -> Ok ({ name; title; on_the_shelf; set_aside_for } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
      @@ Row.proj Row.bool (fun (r : t) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.set_aside_for)
      @@ Row.proj_end

  type key = {
    name : string;
  }

  let key =
    Row.product (fun name -> Ok ({ name } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.name)
      @@ Row.proj_end

  let table = {|"copy"|}

  let columns = {|this."name" as "name", this."title" as "title", this."on_the_shelf" as "on_the_shelf", this."set_aside_for" as "set_aside_for"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."name" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."name") > (?::text /* "name" */) order by this."name" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."name" = ?::text|}

  type fresh = {
    name : string;
    title : string option;
    on_the_shelf : bool;
    set_aside_for : string option;
  }

  let fresh =
    Row.product (fun name title on_the_shelf set_aside_for -> Ok ({ name; title; on_the_shelf; set_aside_for } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj (Row.option Row.string) (fun (r : fresh) -> r.title)
      @@ Row.proj Row.bool (fun (r : fresh) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : fresh) -> r.set_aside_for)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("name", "title", "on_the_shelf", "set_aside_for") select ?::text as "name", ?::text as "title", ?::boolean as "on_the_shelf", ?::text as "set_aside_for" returning |} ^ columns

  type changes = {
    name : string;
    title : string option option;
    on_the_shelf : bool option;
    set_aside_for : string option option;
  }

  let changes ?title ?on_the_shelf ?set_aside_for ({ name } : key) : changes =
    { title; on_the_shelf; set_aside_for; (* by *) name }

  let changed =
    Row.product (fun title on_the_shelf set_aside_for (* by *) name -> Ok ({ title; on_the_shelf; set_aside_for; (* by *) name } : changes))
      @@ Row.proj (or_same (Row.option Row.string)) (fun (r : changes) -> r.title)
      @@ Row.proj (or_same Row.bool) (fun (r : changes) -> r.on_the_shelf)
      @@ Row.proj (or_same (Row.option Row.string)) (fun (r : changes) -> r.set_aside_for)
      (* by *)
      @@ Row.proj Row.string (fun (r : changes) -> r.name)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| as this set "title" = case when ?::boolean then ?::text else this."title" end, "on_the_shelf" = case when ?::boolean then ?::boolean else this."on_the_shelf" end, "set_aside_for" = case when ?::boolean then ?::text else this."set_aside_for" end where this."name" = ?::text returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."name" = ?::text returning |} ^ columns

  type by_title = {
    title : string;
  }

  let by_title =
    Row.product (fun title -> Ok ({ title } : by_title))
      @@ Row.proj Row.string (fun (r : by_title) -> r.title)
      @@ Row.proj_end

  let first_by_title =
    static T.(t2 by_title int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text order by this."name" limit ?::integer|}

  let after_by_title =
    static T.(t3 by_title key int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text and (this."name") > (?::text /* "name" */) order by this."name" limit ?::integer|}

  let by_title =
    static T.(by_title -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."title" = ?::text order by this."name"|}

  type by_set_aside_for = {
    set_aside_for : string;
  }

  let by_set_aside_for =
    Row.product (fun set_aside_for -> Ok ({ set_aside_for } : by_set_aside_for))
      @@ Row.proj Row.string (fun (r : by_set_aside_for) -> r.set_aside_for)
      @@ Row.proj_end

  let first_by_set_aside_for =
    static T.(t2 by_set_aside_for int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."set_aside_for" = ?::text order by this."name" limit ?::integer|}

  let after_by_set_aside_for =
    static T.(t3 by_set_aside_for key int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."set_aside_for" = ?::text and (this."name") > (?::text /* "name" */) order by this."name" limit ?::integer|}

  let by_set_aside_for =
    static T.(by_set_aside_for -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."set_aside_for" = ?::text order by this."name"|}
end

module Loan = struct
  type t = {
    copy : string;
    member : string;
    title : string option;
    heading : string option;
  }

  let t =
    Row.product (fun copy member title heading -> Ok ({ copy; member; title; heading } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.copy)
      @@ Row.proj Row.string (fun (r : t) -> r.member)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.heading)
      @@ Row.proj_end

  type key = {
    copy : string;
  }

  let key =
    Row.product (fun copy -> Ok ({ copy } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.copy)
      @@ Row.proj_end

  let table = {|"loan"|}

  let columns = {|this."copy" as "copy", this."member" as "member", (select other."title" from "copy" as other where other."name" = this."copy") as "title", (select other."name" from "title" as other where other."name" = (select other."title" from "copy" as other where other."name" = this."copy")) as "heading"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."copy" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."copy") > (?::text /* "copy" */) order by this."copy" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."copy" = ?::text|}

  type fresh = {
    copy : string;
    member : string;
  }

  let fresh =
    Row.product (fun copy member -> Ok ({ copy; member } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.copy)
      @@ Row.proj Row.string (fun (r : fresh) -> r.member)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("copy", "member") select ?::text as "copy", ?::text as "member" returning |} ^ columns

  type changes = {
    copy : string;
    member : string option;
  }

  let changes ?member ({ copy } : key) : changes =
    { member; (* by *) copy }

  let changed =
    Row.product (fun member (* by *) copy -> Ok ({ member; (* by *) copy } : changes))
      @@ Row.proj (or_same Row.string) (fun (r : changes) -> r.member)
      (* by *)
      @@ Row.proj Row.string (fun (r : changes) -> r.copy)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| as this set "member" = case when ?::boolean then ?::text else this."member" end where this."copy" = ?::text returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."copy" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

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

module Hold = struct
  type t = {
    member : string;
    title : string;
  }

  let t =
    Row.product (fun member title -> Ok ({ member; title } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.member)
      @@ Row.proj Row.string (fun (r : t) -> r.title)
      @@ Row.proj_end

  type key = {
    member : string;
    title : string;
  }

  let key =
    Row.product (fun member title -> Ok ({ member; title } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.member)
      @@ Row.proj Row.string (fun (r : key) -> r.title)
      @@ Row.proj_end

  let table = {|"hold"|}

  let columns = {|this."member" as "member", this."title" as "title"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."member", this."title" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."member", this."title") > (?::text /* "member" */, ?::text /* "title" */) order by this."member", this."title" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and this."title" = ?::text|}

  type fresh = {
    member : string;
    title : string;
  }

  let fresh =
    Row.product (fun member title -> Ok ({ member; title } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.member)
      @@ Row.proj Row.string (fun (r : fresh) -> r.title)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("member", "title") select ?::text as "member", ?::text as "title" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."member" = ?::text and this."title" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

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

module Reminder = struct
  type t = {
    member : string;
    copy : string;
  }

  let t =
    Row.product (fun member copy -> Ok ({ member; copy } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.member)
      @@ Row.proj Row.string (fun (r : t) -> r.copy)
      @@ Row.proj_end

  type key = {
    member : string;
    copy : string;
  }

  let key =
    Row.product (fun member copy -> Ok ({ member; copy } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.member)
      @@ Row.proj Row.string (fun (r : key) -> r.copy)
      @@ Row.proj_end

  let table = {|"reminder"|}

  let columns = {|this."member" as "member", this."copy" as "copy"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."member", this."copy" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."member", this."copy") > (?::text /* "member" */, ?::text /* "copy" */) order by this."member", this."copy" limit ?::integer|}

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and this."copy" = ?::text|}

  type fresh = {
    member : string;
    copy : string;
  }

  let fresh =
    Row.product (fun member copy -> Ok ({ member; copy } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.member)
      @@ Row.proj Row.string (fun (r : fresh) -> r.copy)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| as this ("member", "copy") select ?::text as "member", ?::text as "copy" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| as this where this."member" = ?::text and this."copy" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

  let first_by_member =
    static T.(t2 by_member int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."member", this."copy" limit ?::integer|}

  let after_by_member =
    static T.(t3 by_member key int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and (this."member", this."copy") > (?::text /* "member" */, ?::text /* "copy" */) order by this."member", this."copy" limit ?::integer|}

  let by_member =
    static T.(by_member -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."member", this."copy"|}

  type by_copy = {
    copy : string;
  }

  let by_copy =
    Row.product (fun copy -> Ok ({ copy } : by_copy))
      @@ Row.proj Row.string (fun (r : by_copy) -> r.copy)
      @@ Row.proj_end

  let first_by_copy =
    static T.(t2 by_copy int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."copy" = ?::text order by this."member", this."copy" limit ?::integer|}

  let after_by_copy =
    static T.(t3 by_copy key int -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."copy" = ?::text and (this."member", this."copy") > (?::text /* "member" */, ?::text /* "copy" */) order by this."member", this."copy" limit ?::integer|}

  let by_copy =
    static T.(by_copy -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."copy" = ?::text order by this."member", this."copy"|}
end
