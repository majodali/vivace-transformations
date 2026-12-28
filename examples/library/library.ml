open Caqti.Templater

module Row = Caqti.Template.Row_type

type numeric = string

let numeric : numeric Row.t = Row.string

module Member = struct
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

  let table = {|"member"|}

  let columns = {|"name" as "name"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "name" = ?::text|}

  type fresh = {
    name : string;
  }

  let fresh =
    Row.product (fun name -> Ok ({ name } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| ("name") select ?::text as "name" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "name" = ?::text returning |} ^ columns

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

  let columns = {|"name" as "name"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "name" = ?::text|}

  type fresh = {
    name : string;
  }

  let fresh =
    Row.product (fun name -> Ok ({ name } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| ("name") select ?::text as "name" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "name" = ?::text returning |} ^ columns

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

  let columns = {|"name" as "name", "title" as "title", "on_the_shelf" as "on_the_shelf", "set_aside_for" as "set_aside_for"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "name" = ?::text|}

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
    {|insert into |} ^ table ^ {| ("name", "title", "on_the_shelf", "set_aside_for") select ?::text as "name", ?::text as "title", ?::boolean as "on_the_shelf", ?::text as "set_aside_for" returning |} ^ columns

  let changed =
    Row.product (fun title on_the_shelf set_aside_for (* by *) name -> Ok ({ name; title; on_the_shelf; set_aside_for } : t))
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
      @@ Row.proj Row.bool (fun (r : t) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.set_aside_for)
      (* by *)
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| set "title" = ?::text, "on_the_shelf" = ?::boolean, "set_aside_for" = ?::text where "name" = ?::text returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "name" = ?::text returning |} ^ columns

  type by_title = {
    title : string;
  }

  let by_title =
    Row.product (fun title -> Ok ({ title } : by_title))
      @@ Row.proj Row.string (fun (r : by_title) -> r.title)
      @@ Row.proj_end

  let by_title =
    static T.(by_title -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "title" = ?::text|}

  type by_set_aside_for = {
    set_aside_for : string;
  }

  let by_set_aside_for =
    Row.product (fun set_aside_for -> Ok ({ set_aside_for } : by_set_aside_for))
      @@ Row.proj Row.string (fun (r : by_set_aside_for) -> r.set_aside_for)
      @@ Row.proj_end

  let by_set_aside_for =
    static T.(by_set_aside_for -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "set_aside_for" = ?::text|}
end

module Loan = struct
  type t = {
    copy : string;
    member : string;
  }

  let t =
    Row.product (fun copy member -> Ok ({ copy; member } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.copy)
      @@ Row.proj Row.string (fun (r : t) -> r.member)
      @@ Row.proj_end

  type key = {
    copy : string;
  }

  let key =
    Row.product (fun copy -> Ok ({ copy } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.copy)
      @@ Row.proj_end

  let table = {|"loan"|}

  let columns = {|"copy" as "copy", "member" as "member"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "copy" = ?::text|}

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
    {|insert into |} ^ table ^ {| ("copy", "member") select ?::text as "copy", ?::text as "member" returning |} ^ columns

  let changed =
    Row.product (fun member (* by *) copy -> Ok ({ copy; member } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.member)
      (* by *)
      @@ Row.proj Row.string (fun (r : t) -> r.copy)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| set "member" = ?::text where "copy" = ?::text returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "copy" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

  let by_member =
    static T.(by_member -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "member" = ?::text|}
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

  let columns = {|"member" as "member", "title" as "title"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "member" = ?::text and "title" = ?::text|}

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
    {|insert into |} ^ table ^ {| ("member", "title") select ?::text as "member", ?::text as "title" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "member" = ?::text and "title" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

  let by_member =
    static T.(by_member -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "member" = ?::text|}

  type by_title = {
    title : string;
  }

  let by_title =
    Row.product (fun title -> Ok ({ title } : by_title))
      @@ Row.proj Row.string (fun (r : by_title) -> r.title)
      @@ Row.proj_end

  let by_title =
    static T.(by_title -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "title" = ?::text|}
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

  let columns = {|"member" as "member", "copy" as "copy"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "member" = ?::text and "copy" = ?::text|}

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
    {|insert into |} ^ table ^ {| ("member", "copy") select ?::text as "member", ?::text as "copy" returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "member" = ?::text and "copy" = ?::text returning |} ^ columns

  type by_member = {
    member : string;
  }

  let by_member =
    Row.product (fun member -> Ok ({ member } : by_member))
      @@ Row.proj Row.string (fun (r : by_member) -> r.member)
      @@ Row.proj_end

  let by_member =
    static T.(by_member -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "member" = ?::text|}

  type by_copy = {
    copy : string;
  }

  let by_copy =
    Row.product (fun copy -> Ok ({ copy } : by_copy))
      @@ Row.proj Row.string (fun (r : by_copy) -> r.copy)
      @@ Row.proj_end

  let by_copy =
    static T.(by_copy -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "copy" = ?::text|}
end
