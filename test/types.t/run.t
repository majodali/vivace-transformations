The types of a program, from the data model: what docs/proposal.md, 15.2, shows, set down by
hand.

  $ E=../../examples/library
  $ cp $E/types-from-records.transform $E/library-records.model .
  $ transform check ../../metamodels/types.domain
  types (a metamodel): 3 kinds of thing, 7 facts, 10 constraints
  
  Sound.
  $ transform check types-from-records.transform
  types from records (a transformation from data-model to types): 3 choices, 2 definitions, 0 requirements, 3 rules
  
  Sound.
  $ transform apply $E/library-types.apply > library.model
  $ transform check library.model
  library records (a model of types): 24 things, 40 facts
  
  Valid: every limit and all 10 constraints of types hold.
  $ transform same library.model $E/library-types.model
  The same, but for what things are called here.

As text, and back.

  $ transform check ../../grammars/typescript-types.grammar
  typescript-types (a grammar of types): 5 parts
  
  Sound.
  $ transform print library.model typescript-types | diff - $E/library-types.ts
  $ transform print $E/library-types.model typescript-types | diff - $E/library-types.ts
  $ transform parse $E/library-types.ts typescript-types > library-back.model
  $ transform same library-back.model $E/library-types.model
  The same, but for what things are called here.

A harder case.

  $ transform apply works.apply > works-types.model
  $ transform print works-types.model typescript-types | tee works.ts
  export type Day = string;
  
  export type Person = {
    number: number;
    bornOn?: Day;
    boss?: PersonKey;
    team: TeamKey;
  };
  
  export type Team = {
    town: string;
    name: string;
  };
  
  export type Badge = {
    holder: PersonKey;
  };
  
  export type ShiftReport = {
    badge: BadgeKey;
    date: Day;
    hoursWorked: number;
    done: boolean;
    earlierReport?: ShiftReportKey;
  };
  
  export type CalendarDay = {
    when: Day;
  };
  
  export type PersonKey = Person["number"];
  export type TeamKey = Pick<Team, "town" | "name">;
  export type BadgeKey = Badge["holder"];
  export type ShiftReportKey = Pick<ShiftReport, "badge" | "date">;
  export type CalendarDayKey = CalendarDay["when"];
  $ transform parse works.ts typescript-types > works-back.model
  $ transform same works-back.model works-types.model
  The same, but for what things are called here.

A record type cannot have the name of a type that the text uses, and a key cannot go round
in a circle.

  $ transform apply day.apply > day.model
  $ transform print day.model typescript-types
  works as typescript-types
  
  Cannot be printed (1)
    - The record type "Day" has a name that typescript-types keeps for itself. Give it another.
  [1]
  $ transform apply ring.apply
  types from records applied to ring
  
  Requirements not met (1)
    - `{a: record type} is identified through {b: record type}` has no circles, and here one leads back: egg is identified through hen; hen is identified through egg.
  
  Not applied.
  [1]

A text that somebody changed: a key by what is not in the record, a key that nothing
declares, and a key that may be missing.

  $ sed 's/Loan\["copy"\]/Loan["title"]/' $E/library-types.ts > changed.ts
  $ transform parse changed.ts typescript-types
  changed.ts as typescript-types
  
  Problems (1)
    - The text does not say that "title" is in "Loan". [line 36]
  
  Not a valid model of types.
  [1]
  $ sed '/^export type TitleKey/d' $E/library-types.ts > changed.ts
  $ transform parse changed.ts typescript-types
  changed.ts as typescript-types
  
  Problems (2)
    - "TitleKey" is not the name of a key type in this text. [line 13]
    - "TitleKey" is not the name of a key type in this text. [line 25]
  
  Not a valid model of types.
  [1]
  $ sed 's/  copy: CopyKey/  copy?: CopyKey/' $E/library-types.ts > changed.ts
  $ transform parse changed.ts typescript-types
  changed.ts as typescript-types
  
  Does not hold (2)
    - "a key that is one value is in its record, and never missing" fails where {k} is "LoanKey", {p} is "Loan / copy" and {r} is "Loan": this must hold: "Loan / copy" is in "Loan"; and it is not so that "Loan / copy" may be missing.
    - "what a key is made of is in its record, and never missing" fails where {k} is "ReminderKey", {p} is "Reminder / copy" and {r} is "Reminder": this must hold: "Reminder / copy" is in "Reminder"; and it is not so that "Reminder / copy" may be missing.
  
  Not a valid model of types.
  [1]

What a model of types must hold.

  $ transform check bad.model
  bad (a model of types): 12 things, 20 facts
  
  Does not hold (8)
    - "every record type has something in it" fails where {r} is "Empty": this must hold: some {property} is in "Empty".
    - "a record type has one key type at most" fails where {a} is "one", {b} is "other" and {r} is "Loan" (and the other way round): this must hold: "one" is "other".
    - "a property has one sort of content" fails where {p} is "copy": these must not both hold: "copy" holds some {sort}; and "copy" holds some {key type}.
    - "a property has one sort of content" fails where {p} is "nothing": one of these must hold: "nothing" holds some {sort}; or "nothing" holds some {key type}.
    - "a key is one value, or is made of some" fails where {k} is "both": these must not both hold: "both" is the value of some {property}; and "both" has some {property}.
    - "a key is one value, or is made of some" fails where {k} is "neither": one of these must hold: "neither" is the value of some {property}; or "neither" has some {property}.
    - "a key that is one value is in its record, and never missing" fails where {k} is "one", {p} is "member" and {r} is "Loan": this must hold: "member" is in "Loan"; and it is not so that "member" may be missing.
    - "what a key is made of is in its record, and never missing" fails where {k} is "both", {p} is "day" and {r} is "Hold": this must hold: "day" is in "Hold"; and it is not so that "day" may be missing.
  
  Not a valid model of types.
  [1]
  $ transform check names.model
  names (a model of types): 7 things, 10 facts
  
  Does not hold (7)
    - "type names differ" fails where {a} is "a" and {b} is "b" (and the other way round): this must hold: the name of "a" is not the name of "b".
    - "key type names differ" fails where {a} is "k" and {b} is "l" (and the other way round): this must hold: the name of "k" is not the name of "l".
    - "no key type has the name of a record type" fails where {k} is "k" and {r} is "a": this must hold: the name of "k" is not the name of "a".
    - "no key type has the name of a record type" fails where {k} is "k" and {r} is "b": this must hold: the name of "k" is not the name of "b".
    - "no key type has the name of a record type" fails where {k} is "l" and {r} is "a": this must hold: the name of "l" is not the name of "a".
    - "no key type has the name of a record type" fails where {k} is "l" and {r} is "b": this must hold: the name of "l" is not the name of "b".
    - "property names differ within a record type" fails where {a} is "p", {b} is "q" and {r} is "a" (and the other way round): this must hold: the name of "p" is not the name of "q".
  
  Not a valid model of types.
  [1]
