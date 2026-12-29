[@@@warning {|-30|}]

type day = string

type
  member_key = (* Member.name *) string and
  title_key = (* Title.name *) string and
  copy_key = (* Copy.name *) string and
  loan_key = (* Loan.copy *) copy_key and
  hold_key = (* Hold *) { member : member_key; title : title_key } and
  reminder_key = (* Reminder *) { member : member_key; copy : copy_key }

module Member = struct
  type t = {
    name : string;
  }
end

module Title = struct
  type t = {
    name : string;
  }
end

module Copy = struct
  type t = {
    name : string;
    title : title_key option;
    on_the_shelf : bool;
    set_aside_for : member_key option;
  }
end

module Loan = struct
  type t = {
    copy : copy_key;
    member : member_key;
  }
end

module Hold = struct
  type t = {
    member : member_key;
    title : title_key;
  }
end

module Reminder = struct
  type t = {
    member : member_key;
    copy : copy_key;
  }
end
