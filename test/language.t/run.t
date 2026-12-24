A fact that never leads back to where it began, and a kind whose things have no
name: a note is told from another by what is said of it, and not by what a
document calls it.

  $ transform check tree.domain
  tree (a metamodel): 2 kinds of thing, 3 facts, 2 constraints
  
  Sound.
  $ transform check house.model
  house (a model of tree): 5 things, 6 facts
  
  Valid: every limit and all 2 constraints of tree hold.
  $ transform same house.model renamed.model
  The same, but for what things are called here.
  $ transform check circles.model
  circles (a model of tree): 6 things, 5 facts
  
  Does not hold (2)
    - `{a: place} is within {b: place}` has no circles, and here one leads back: a is within b; b is within c; c is within a.
    - `{a: place} is within {b: place}` has no circles, and here one leads back: e is within e.
  
  Not a valid model of tree.
  [1]
  $ transform check named-note.model
  named note (a model of tree): 2 things, 2 facts
  
  Problems (1)
    - "n1" is given a name, and note is among the nameless kinds of tree. Leave out `named`. [line 5]
  
  Not checked against the constraints, because of the problems above.
  [1]
  $ transform check broken.domain
  broken (a metamodel): 3 kinds of thing, 5 facts, 0 constraints
  
  Problems (6)
    - The kind "place", or its plural "places", is given twice. [line 3]
    - `no circles` is said twice. It is said once. [line 8]
    - `no circles` is for a fact that leads from a thing to another of its kind: two slots, both for one kind of thing. "{place} belongs to {person}" is not like that. [line 11]
    - `no circles` is for a fact that leads from a thing to another of its kind: two slots, both for one kind of thing. "{a: place} is between {b: place} and {c: place}" is not like that. [line 14]
    - `no circles` is for a fact that leads from a thing to another of its kind: two slots, both for one kind of thing. "{a: text} rhymes with {b: text}" is not like that. [line 17]
    - `no circles` is for a fact that leads from a thing to another of its kind: two slots, both for one kind of thing. "{place} is open" is not like that. [line 20]
  
  Not sound: 6 problems to fix.
  [1]
  $ transform check asks-name.domain
  asks name (a metamodel): 1 kind of thing, 1 fact, 0 constraints
  
  Problems (2)
    - In "the name of {n} is {t}": {n} is a note, and note is among the nameless kinds of asks name. [line 10]
    - In "the name of {t} is "x"": {t} is a text, a value, and has no name. [line 11]
  
  Not sound: 2 problems to fix.
  [1]
  $ transform describe tree.domain | head -20
  # Not in this model of tree.domain: 2 constraints, 1 list of words, 1 `no circles`, 1 nameless kind and 3 `about:` of facts.
  
  model: tree
  metamodel: domain-model
  about: places and what is written on them
  
  kinds:
    place
    note
  
  value kinds:
    text
    tone
  
  fact forms:
    {a: place} is within {b: place}
    {note} is on {place}
    {note} says {text}
  
  slots:

Texts are joined with nothing between them, in a name and in a fact, and a style
is put on the whole.

  $ transform check signs-from-places.transform
  signs from places (a transformation from tree to signs): 2 choices, 1 definition, 0 requirements, 3 rules
  
  Sound.
  $ transform apply signs.apply
  # Made by applying signs from places to house.
  # The choices:
  #   signs begin with "This is"
  
  model: house
  metamodel: signs
  
  signs:
    the sign of house named "HouseSign"
    the sign of hall named "HallSign"
    the sign of back door named "BackDoorSign"
  
  lines:
    the heading of house
    the heading of hall
    the heading of back door
    the way to hall
    the way to back door
  
  facts:
    the heading of house is on the sign of house
    the heading of house reads "This is: house"
    the heading of hall is on the sign of hall
    the heading of hall reads "This is: hall"
    the heading of back door is on the sign of back door
    the heading of back door reads "This is: back door"
    the way to hall is on the sign of hall
    the way to hall reads "#house/hall"
    the way to back door is on the sign of back door
    the way to back door reads "#hall/back door"
  $ transform check broken.transform
  broken (a transformation from tree to signs): 0 choices, 0 requirements, 4 rules
  
  Problems (10)
    - In `named: the name of {p} {n}`: Nothing here is called {n}. The names here are: {p}. [line 6]
    - In `named: the name of {n} " sign"`: {n} is a note, and note is among the nameless kinds of tree. [line 8]
    - In `named: {n} " sign"`: {n} is a note, not a text. [line 11]
    - line is among the nameless kinds of signs, so what this rule makes is not named. Leave `named:` out. [line 13]
    - `when:` comes before `named:` and `so that:`, so that they can use its names. [line 14]
    - In "it is on "the " "sign"": ""the " "sign"" is not a sign that a rule makes. The rules that make a sign: `the sign of {p: place}`; `the sign of note {n: note}`; `the sign for {p: place}`. [line 16]
    - In "it reads "Note " {n}": {n}, a note, stands where the fact has a text. [line 17]
    - In "it reads the name of {n} "!"": {n} is a note, and note is among the nameless kinds of tree. [line 18]
    - In "it reads {t} the note": "{t} the note" is not a text. A text is written in double quotes. [line 19]
    - In "it reads the name of {t} "!"": {t} is a text, a value, and has no name. [line 20]
  
  Not sound: 10 problems to fix.
  [1]

Circles in the choices, and in what is defined.

  $ transform apply dizzy.apply
  signs from places applied to house
  
  Choices to settle (1)
    - `{a: place} is after {b: place}` has no circles, and here one leads back: hall is after house; house is after back door; back door is after hall.
  
  Not applied.
  [1]
  $ transform apply pairs.apply
  pairs applied to house
  
  Requirements not met (1)
    - `{a: place} leans on {b: place}` has no circles, and here one leads back: house leans on hall; hall leans on house.
  
  Not applied.
  [1]

The case that asked for it (docs/proposal.md, 10.6): two record types that
identify each other have no key that ends.

  $ transform apply keys.apply
  keys applied to ring
  
  Requirements not met (1)
    - `{a: record type} is identified through {b: record type}` has no circles, and here one leads back: a is identified through b; b is identified through a.
  
  Not applied.
  [1]

A grammar cannot ask for a name that is not there.

  $ transform check signs.grammar
  signs (a grammar of signs): 3 parts
  
  Problems (1)
    - {l} is a line, and line is among the nameless kinds of signs. [line 14]
  
  Not sound: 1 problem to fix.
  [1]
