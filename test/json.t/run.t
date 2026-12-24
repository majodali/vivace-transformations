A JSON Schema for the library, from its data model: the schema that was set down by
hand from the text of docs/proposal.md, 10.2.

  $ E=../../examples/library
  $ cp $E/*.transform $E/library-records.model .
  $ transform check json-schema-from-records.transform
  json schema from records (a transformation from data-model to json-schema): 3 choices, 4 definitions, 3 requirements, 7 rules
  
  Sound.
  $ transform check json-from-json-schema.transform
  json from json schema (a transformation from json-schema to json): 0 choices, 1 definition, 0 requirements, 16 rules
  
  Sound.
  $ transform apply $E/library-json-schema.apply > schema.model
  $ transform check schema.model
  library records (a model of json-schema): 25 things, 51 facts
  
  Valid: every limit and all 7 constraints of json-schema hold.
  $ transform same schema.model $E/library-json-schema.model
  The same, but for what things are called here.

That schema as JSON: what a JSON reader other than this tool's makes of the text.

  $ transform apply $E/library-json.apply > json.model
  $ transform check json.model
  library json schema (a model of json): 89 things, 254 facts
  
  Valid: every limit and all 7 constraints of json hold.
  $ transform same json.model $E/library-json.model
  The same, but for what things are called here.
  $ sed -n '/facts/,$p' json.model | grep 'setAside\|set aside'
    the content of Copy.setAsideFor is an object
    the content of Copy.setAsideFor is in the properties of Copy
    the content of Copy.setAsideFor has the key "setAsideFor"
    the target of Copy.setAsideFor is in the content of Copy.setAsideFor
    the target of Copy.setAsideFor has the key "$ref"
    the target of Copy.setAsideFor says "#/$defs/MemberKey"

One transformation after the other, with keys of several fields, and keys that go
through another record.

  $ transform apply shop.apply > shop-schema.model
  $ grep 'the key' shop-schema.model
    the key of shop named "ShopKey"
    the key of shelf named "ShelfKey"
    the key of slot named "SlotKey"
    the key of badge named "BadgeKey"
    the key part of shelf shop named "shop"
    the key part of shelf code named "code"
    the key part of slot shelf named "shelf"
    the key part of slot place named "place"
    the property of shelf shop refers to the key of shop
    the property of slot shelf refers to the key of shelf
    the property of badge slot refers to the key of slot
    the property of visit badge refers to the key of badge
    the key of shop holds number
    the key of badge stands for the key of slot
    the key part of shelf shop is in the key of shelf
    the key part of shelf shop is required
    the key part of shelf shop refers to the key of shop
    the key part of shelf code is in the key of shelf
    the key part of shelf code is required
    the key part of shelf code holds string
    the key part of slot shelf is in the key of slot
    the key part of slot shelf is required
    the key part of slot shelf refers to the key of shelf
    the key part of slot place is in the key of slot
    the key part of slot place is required
    the key part of slot place holds number
  $ transform apply shop-json.apply > shop-json.model
  $ transform check shop-json.model
  shop (a model of json): 104 things, 294 facts
  
  Valid: every limit and all 7 constraints of json hold.
  $ grep '\$defs/' shop-json.model
    the reference of the key of badge says "#/$defs/SlotKey"
    the target of the listing of shop says "#/$defs/Shop"
    the target of the listing of shelf says "#/$defs/Shelf"
    the target of the listing of slot says "#/$defs/Slot"
    the target of the listing of badge says "#/$defs/Badge"
    the target of the listing of visit says "#/$defs/Visit"
    the target of the property of shelf shop says "#/$defs/ShopKey"
    the target of the property of slot shelf says "#/$defs/ShelfKey"
    the target of the property of badge slot says "#/$defs/SlotKey"
    the target of the property of visit badge says "#/$defs/BadgeKey"
    the target of the key part of shelf shop says "#/$defs/ShopKey"
    the target of the key part of slot shelf says "#/$defs/ShelfKey"

Every sort of content.

  $ transform apply sorts.apply | sed -n '/^facts/,$p'
  facts:
    the schema of Sorts is an object
    the schema of Sorts is the whole
    the schema of Day is an object
    the schema of Day is in the definitions
    the schema of Day has the key "Day"
    the schema of Flag is an object
    the schema of Flag is in the definitions
    the schema of Flag has the key "Flag"
    the schema of Size is an object
    the schema of Size is in the definitions
    the schema of Size has the key "Size"
    the schema of Alias is an object
    the schema of Alias is in the definitions
    the schema of Alias has the key "Alias"
    the schema of Nothing is an object
    the schema of Nothing is in the definitions
    the schema of Nothing has the key "Nothing"
    the dialect of Sorts is in the schema of Sorts
    the dialect of Sorts has the key "$schema"
    the dialect of Sorts says "https://json-schema.org/draft/2020-12/schema"
    the title of Sorts is in the schema of Sorts
    the title of Sorts has the key "title"
    the title of Sorts says "Sorts"
    the type of Sorts is in the schema of Sorts
    the type of Sorts has the key "type"
    the type of Sorts says "object"
    the type of Day is in the schema of Day
    the type of Day has the key "type"
    the type of Day says "string"
    the type of Flag is in the schema of Flag
    the type of Flag has the key "type"
    the type of Flag says "boolean"
    the type of Size is in the schema of Size
    the type of Size has the key "type"
    the type of Size says "number"
    the type of Nothing is in the schema of Nothing
    the type of Nothing has the key "type"
    the type of Nothing says "object"
    the format of Day is in the schema of Day
    the format of Day has the key "format"
    the format of Day says "date"
    the reference of Alias is in the schema of Alias
    the reference of Alias has the key "$ref"
    the reference of Alias says "#/$defs/Day"
    the properties of Sorts is an object
    the properties of Sorts is in the schema of Sorts
    the properties of Sorts has the key "properties"
    the content of its days is an object
    the content of its days is in the properties of Sorts
    the content of its days has the key "days"
    the content of its day is an object
    the content of its day is in the properties of Sorts
    the content of its day has the key "day"
    the content of its sizes is an object
    the content of its sizes is in the properties of Sorts
    the content of its sizes has the key "sizes"
    the content of its flag is an object
    the content of its flag is in the properties of Sorts
    the content of its flag has the key "flag"
    the content of its alias is an object
    the content of its alias is in the properties of Sorts
    the content of its alias has the key "alias"
    the content of its self is an object
    the content of its self is in the properties of Sorts
    the content of its self has the key "self"
    the list type of its days is in the content of its days
    the list type of its days has the key "type"
    the list type of its days says "array"
    the list type of its sizes is in the content of its sizes
    the list type of its sizes has the key "type"
    the list type of its sizes says "array"
    the items of its days is an object
    the items of its days is in the content of its days
    the items of its days has the key "items"
    the items of its sizes is an object
    the items of its sizes is in the content of its sizes
    the items of its sizes has the key "items"
    the plain type of its days is in the items of its days
    the plain type of its days has the key "type"
    the plain type of its days says "string"
    the plain type of its day is in the content of its day
    the plain type of its day has the key "type"
    the plain type of its day says "string"
    the plain type of its flag is in the content of its flag
    the plain type of its flag has the key "type"
    the plain type of its flag says "boolean"
    the plain format of its days is in the items of its days
    the plain format of its days has the key "format"
    the plain format of its days says "date"
    the plain format of its day is in the content of its day
    the plain format of its day has the key "format"
    the plain format of its day says "date"
    the target of its sizes is in the items of its sizes
    the target of its sizes has the key "$ref"
    the target of its sizes says "#/$defs/Size"
    the target of its alias is in the content of its alias
    the target of its alias has the key "$ref"
    the target of its alias says "#/$defs/Alias"
    the target of its self is in the content of its self
    the target of its self has the key "$ref"
    the target of its self says "#"
    the required list of Sorts is a list
    the required list of Sorts is in the schema of Sorts
    the required list of Sorts has the key "required"
    the requirement of its flag is in the required list of Sorts
    the requirement of its flag says "flag"
    the definitions is an object
    the definitions is in the schema of Sorts
    the definitions has the key "$defs"

Choices that are refused before anything is made: no title; a thing listed twice, one
that is nowhere, a value embedded, and one embedded in two places; and keys that never
end.

  $ transform apply untitled.apply
  json schema from records applied to library records
  
  Choices to settle (1)
    - `the document is called {text}` has exactly one {text}, and here it has none.
  
  Not applied.
  [1]
  $ transform apply careless.apply
  json schema from records applied to library records
  
  Choices to settle (1)
    - For the record type "title": `{r: record type} is listed as {text}` has at most one {text}, and here it has 2: "titles" and "books".
  
  Not applied.
  [1]
  $ transform apply crossed.apply
  json schema from records applied to library records
  
  Requirements not met (9)
    - "only a pointer is embedded, and one that is never missing" fails where {f} is "copy / name" and {n} is "name": this must hold: "copy / name" points to some {record type}; and it is not so that "copy / name" may be missing.
    - "only a pointer is embedded, and one that is never missing" fails where {f} is "copy / title" and {n} is "copies": this must hold: "copy / title" points to some {record type}; and it is not so that "copy / title" may be missing.
    - "a record type is embedded through one field" fails where {a} is "copy / name", {b} is "copy / title", {r} is "copy", {x} is "name" and {y} is "copies": this must hold: "copy / name" is "copy / title".
    - "a record type is embedded through one field" fails where {a} is "copy / title", {b} is "copy / name", {r} is "copy", {x} is "copies" and {y} is "name": this must hold: "copy / title" is "copy / name".
    - "a record type is embedded through one field" fails where {a} is "loan / copy", {b} is "loan / member", {r} is "loan", {x} is "loan" and {y} is "loans": this must hold: "loan / copy" is "loan / member".
    - "a record type is embedded through one field" fails where {a} is "loan / member", {b} is "loan / copy", {r} is "loan", {x} is "loans" and {y} is "loan": this must hold: "loan / member" is "loan / copy".
    - "a record type is listed or embedded" fails where {r} is "copy": these must not both hold: "copy" is listed as some {text}; and "copy" is kept within some {record type}.
    - "a record type is listed or embedded" fails where {r} is "hold": one of these must hold: "hold" is listed as some {text}; or "hold" is kept within some {record type}.
    - "a record type is listed or embedded" fails where {r} is "reminder": one of these must hold: "reminder" is listed as some {text}; or "reminder" is kept within some {record type}.
  
  Not applied.
  [1]
  $ transform apply ring.apply
  json schema from records applied to ring
  
  Requirements not met (1)
    - `{a: record type} is identified through {b: record type}` has no circles, and here one leads back: a is identified through b; b is identified through a.
  
  Not applied.
  [1]

And one that only the output shows: a loan called `name` in a copy that has a name.

  $ transform apply same-name.apply
  json schema from records applied to library records
  
  What it makes is not a valid model of json-schema (1)
    - "property names differ within a definition" fails where {a} is "the place of loan / copy", {b} is "the property of copy / name" and {d} is "the object of copy" (and the other way round): this must hold: the name of "the place of loan / copy" is not the name of "the property of copy / name".
  
  The choices behind it (2)
    - "the property of copy / name": Nothing is chosen for `copy / name is embedded as {text}`.
    - "the place of loan / copy": It rests on `loan / copy is embedded as "name"`.
  
  Nothing is made. The input and the choices met every requirement of json schema from records, so it lacks one that would have caught this.
  [1]

What is no schema, and what is no JSON.

  $ transform check bad-schema.model
  bad schema (a model of json-schema): 7 things, 10 facts
  
  Does not hold (10)
    - `{a: definition} stands for {b: definition}` has no circles, and here one leads back: A stands for B; B stands for A.
    - "a property has one sort of content" fails where {p} is "p": these must not both hold: "p" holds some {plain}; and "p" refers to some {definition}.
    - "a property has one sort of content" fails where {p} is "r": one of these must hold: "r" holds some {plain}; or "r" refers to some {definition}.
    - "what has properties is an object" fails where {p} is "p" and {d} is "D": this must hold: "D" holds no {plain}; and "D" stands for no {definition}.
    - "what has properties is an object" fails where {p} is "q" and {d} is "D": this must hold: "D" holds no {plain}; and "D" stands for no {definition}.
    - "what has properties is an object" fails where {p} is "r" and {d} is "A": this must hold: "A" holds no {plain}; and "A" stands for no {definition}.
    - "a definition does not both hold and stand for something" fails where {a} is "A" and {b} is "B": this must hold: "A" holds no {plain}.
    - "property names differ within a definition" fails where {a} is "p", {b} is "q" and {d} is "D" (and the other way round): this must hold: the name of "p" is not the name of "q".
    - "names under $defs differ" fails where {a} is "B" and {b} is "C" (and the other way round): this must hold: the name of "B" is not the name of "C".
    - "there is a whole document" fails: this must hold: some {definition} is the whole document.
  
  Not a valid model of json-schema.
  [1]
  $ transform check bad-json.model
  bad json (a model of json): 10 things, 24 facts
  
  Does not hold (7)
    - `{a: value} is in {b: value}` has no circles, and here one leads back: x is in y; y is in x.
    - "a value has one sort" fails where {v} is "both": only one of these can hold: "both" is true; and "both" is false.
    - "there is one whole" fails where {a} is "twin" and {b} is "whole" (and the other way round): this must hold: "twin" is "whole".
    - "what is in an object has a key" fails where {a} is "nothing" and {b} is "whole": this must hold: "nothing" has the key some {text}.
    - "what has a key is in an object" fails where {a} is "item" and {k} is "b": this must hold: "item" is in some {b: value}; and {b} is an object.
    - "keys differ within an object" fails where {a} is "one", {b} is "other", {o} is "whole" and {k} is "a" (and the other way round): this must hold: "one" is "other".
    - "only an object or a list has something in it" fails where {a} is "inside" and {b} is "one": one of these must hold: "one" is an object; or "one" is a list.
  
  Not a valid model of json.
  [1]

That a value has one sort is a choice among seven, of which `only one` holds.

  $ transform check count.domain
  count (a metamodel): 1 kind of thing, 3 facts, 0 constraints
  
  Problems (3)
    - `only one` comes after an `either:` and two `or:` or more. For two, write `not both`. [line 15]
    - `not both` speaks of two: one `either:` and one `or:` before it. For more, write `only one`. [line 21]
    - That only one can hold is said twice. Say it once. [line 28]
  
  Not sound: 3 problems to fix.
  [1]
