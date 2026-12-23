The two metamodels of the first case are sound, and the hand-written
output of the first transformation is a valid data model.

  $ E=../../examples/library
  $ transform check ../../metamodels/domain-model.domain
  domain-model (a metamodel): 4 kinds of thing, 5 facts, 2 constraints
  
  Sound.
  $ transform check ../../metamodels/data-model.domain
  data-model (a metamodel): 2 kinds of thing, 5 facts, 4 constraints
  
  Sound.
  $ transform check $E/library-records.model
  library records (a model of data-model): 18 things, 34 facts
  
  Valid: every limit and all 4 constraints of data-model hold.

Vivace's own domains are read as they stand.

  $ for d in vivace/trip vivace/website library/library; do transform check ../../examples/$d.domain; done
  trip (a metamodel): 4 kinds of thing, 18 facts, 0 constraints
  
  Sound.
  website (a metamodel): 2 kinds of thing, 13 facts, 0 constraints
  
  Sound.
  library (a metamodel): 3 kinds of thing, 6 facts, 0 constraints
  
  Sound.

A model that breaks the limits and the constraints.

  $ transform check broken-records.model
  broken records (a model of data-model): 9 things, 15 facts
  
  Does not hold (8)
    - For the field "stray": `{field} is in {record type}` has exactly one {record type}, and here it has none.
    - For the field "member / name": `{field} is in {record type}` has exactly one {record type}, and here it has 2: "member" and "copy".
    - "a field has one sort of content" fails where {f} is "copy / both": these must not both hold: "copy / both" holds some {simple}; and "copy / both" points to some {record type}.
    - "a field has one sort of content" fails where {f} is "stray": one of these must hold: "stray" holds some {simple}; or "stray" points to some {record type}.
    - "field names differ within a record type" fails where {a} is "copy / lent to", {b} is "copy / set aside for" and {r} is "copy" (and the other way round): this must hold: the name of "copy / lent to" is not the name of "copy / set aside for".
    - "field names differ within a record type" fails where {a} is "copy / name", {b} is "member / name" and {r} is "copy" (and the other way round): this must hold: the name of "copy / name" is not the name of "member / name".
    - "every record type can be identified" fails where {r} is "loose": this must hold: some {f: field} is in "loose"; and {f} identifies its record.
    - "what identifies a record is never missing" fails where {f} is "copy / name": this must hold: it is not so that "copy / name" may be missing.
  
  Not a valid model of data-model.
  [1]

Facts that do not fit the metamodel.

  $ transform check unreadable-facts.model
  facts that do not fit (a model of data-model): 3 things, 1 fact
  
  Problems (6)
    - The field "name" is listed twice. [line 4]
    - In "name is in cpy": "cpy" is not one of this model's record types (copy). [line 7]
    - In "name holds txt": "txt" is not a simple. It is one of: text, number, date, yes/no. [line 8]
    - "name belongs in copy" is not a fact of data-model. Closest: `{field} is in {record type}`. [line 9]
    - "due is in copy" is stated twice. [line 11]
    - "it is not so that due may be missing" denies a fact. A model is complete: what is not stated is not so. Leave the line out. [line 12]
  
  Not checked against the constraints, because of the problems above.
  [1]

Every form of condition, held and broken.

  $ transform check garden.domain
  garden (a metamodel): 2 kinds of thing, 5 facts, 5 constraints
  
  Suggestions (5)
    - "{bed} is {size}" has no `about:`. [line 7]
    - "{crop} is sown in {bed}" has no `about:`. [line 9]
    - "{bed} is {number} metres long" has no `about:`. [line 11]
    - "{a: bed} is next to {b: bed}" has no `about:`. [line 13]
    - "{crop} is sown on {date}" has no `about:`. [line 14]
  
  Sound.
  $ transform check good.model
  good (a model of garden): 5 things, 9 facts
  
  Valid: every limit and all 5 constraints of garden hold.
  $ transform check bad.model
  bad (a model of garden): 5 things, 8 facts
  
  Does not hold (7)
    - For the bed "South": `{bed} is {size}` has exactly one {size}, and here it has 2: "large" and "small".
    - For the bed "East": `{bed} is {size}` has exactly one {size}, and here it has none.
    - "next to goes both ways" fails where {a} is "North" and {b} is "South": this must hold: "South" is next to "North".
    - "a small bed is short" fails where {bed} is "North" and {n} is 3.5: this must hold: 3.5 is at most 3.
    - "an empty bed is small" fails where {bed} is "East": this must hold: "East" is small.
    - "neighbours do not share a crop" fails where {a} is "North", {b} is "South" and {c} is "Garlic": this must hold: "Garlic" is not sown in "South".
    - "nothing is sown before March" fails where {crop} is "Peas" and {d} is 2027-02-28: this must hold: 2027-02-28 is on or after 2027-03-01.
  
  Not a valid model of garden.
  [1]

Faults in a metamodel: in its constraints, then in its facts.

  $ transform check faults.domain
  faults (a metamodel): 2 kinds of thing, 4 facts, 0 constraints
  
  Problems (11)
    - In "{crop} is sown in {bed}": {crop} is a kind, and nothing here has that name. For any one of them write `some {crop}`; to name one, give it a name, as in `{x: crop}`. The names here are: {bed}. [line 22]
    - In "{c: crop} is sown in {bed}": {c: crop} gives a name to something that must exist. Write `some {c: crop}`. [line 25]
    - In "{a} is next to {b}": {a}, a crop, stands where the fact has a bed. [line 28]
    - In "no {crop} is not sown in {bed}": This denies twice: a denial, and `no {crop}`. Say it once. [line 31]
    - In "some {crop} is not sown in {bed}": A denial of `some {crop}` can be read two ways: of one of them, or of all. Write the fact itself with `no {crop}`. [line 34]
    - In "some {crop} is sown in no {bed}": `some` and `no` in one sentence can be read two ways. Say it in two lines. [line 37]
    - In "{s} is huge": "huge" is not a size. It is one of: small, large. [line 41]
    - In "{n} is before 3": A number is not compared with `is before`. It takes: is less than, is not less than, is more than, is not more than, is at most, is not at most, is at least, is not at least, is, is not. [line 45]
    - The constraint "says nothing" says nothing that must hold. Add `then:` or `either:`. [line 46]
    - The constraint "one alternative" has `either:` without `or:`. [line 48]
    - "{bed} is dug over" is not a fact of faults or a comparison. [line 53]
  
  Not sound: 11 problems to fix.
  [1]
  $ transform check shape.domain
  shape (a metamodel): 3 kinds of thing, 3 facts, 0 constraints
  
  Problems (6)
    - A model lists its things under the plural of their kind, and `facts:` begins another line of a model. Give the kind "fact" another plural. [line 2]
    - "{bed} is next to {bed}" has {bed} more than once, so which is limited cannot be told. Name the slots: `{a: bed}`. [line 6]
    - `exactly one {number}` asks for one for each thing in the other slot, so the fact can have only one other slot, for a kind of thing. Say `at most one {number}`, and under `must hold:` when there must be one. [line 8]
    - "{bed} is in {garden}" has a slot for "garden", which is not a kind of thing (bed, model, fact) nor a kind of value (date, number, text). [line 9]
    - "{a: bed} is next to {b: bed}" reads the same as the sentence on line 5. Reword one. [line 10]
    - The constraints were not read, because of the problems above. [line 13]
  
  Suggestions (3)
    - "{bed} is next to {bed}" has no `about:`. [line 5]
    - "{bed} joins {fact} at {number}" has no `about:`. [line 7]
    - "{a: bed} is next to {b: bed}" has no `about:`. [line 10]
  
  Not sound: 6 problems to fix.
  [1]

A text with two readings is refused, in a constraint and in a model.

  $ transform check two-readings.domain
  two-readings (a metamodel): 1 kind of thing, 1 fact, 0 constraints
  
  Problems (1)
    - "{a} is {b}" can be read in more than one way, and nothing is chosen between them. Reword one of the facts it fits. [line 11]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform check two-readings.model
  two readings (a model of garden): 4 things, 0 facts
  
  Problems (1)
    - "Garlic is sown in North is sown in South" can be read in more than one way, and nothing is chosen between them. Change what one of the things is called here. [line 7]
  
  Not checked against the constraints, because of the problems above.
  [1]

What cannot be read.

  $ transform check absent.model
  absent.model cannot be read.
    absent.model: No such file or directory
  [2]
  $ transform check run.t
  run.t is not a metamodel (NAME.domain), a model (NAME.model), a transformation (NAME.transform) or a grammar (NAME.grammar).
  [2]
