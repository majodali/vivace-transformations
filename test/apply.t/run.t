The acceptance test: the first transformation, applied to Vivace's library domain,
makes the model written by hand, but for what things are called. What it makes is
a document that reads back and is valid.

  $ cp ../../examples/library/library.domain ../../examples/library/*.transform .
  $ E=../../examples/library
  $ transform apply $E/library-records.apply > made.model
  $ cat made.model
  # Made by applying records from facts to library.
  # The choices:
  #   {copy} is lent to {member} is kept as record
  #   {copy} is a copy of {title} is kept as field (by default)
  #   {copy} is on the shelf is kept as field (by default)
  #   {member} has a hold on {title} is kept as record (by default)
  #   {copy} is set aside for {member} is kept as field (by default)
  #   {member} has been reminded that {copy} is waiting is kept as record (by default)
  #   {copy} is on the shelf is given the name "on the shelf"
  #   {copy} is lent to {member} is given the name "loan"
  #   {member} has a hold on {title} is given the name "hold"
  #   {copy} is set aside for {member} is given the name "set aside for"
  #   {member} has been reminded that {copy} is waiting is given the name "reminder"
  
  model: library
  metamodel: data-model
  
  record types:
    the record of member named "member"
    the record of title named "title"
    the record of copy named "copy"
    the record for {copy} is lent to {member} named "loan"
    the record for {member} has a hold on {title} named "hold"
    the record for {member} has been reminded that {copy} is waiting named "reminder"
  
  fields:
    the name field of member named "name"
    the name field of title named "name"
    the name field of copy named "name"
    the flag of {copy} is on the shelf named "on the shelf"
    the pointer of {copy} is a copy of {title} named "title"
    the pointer of {copy} is set aside for {member} named "set aside for"
    the part for copy of {copy} is lent to {member} named "copy"
    the part for member of {copy} is lent to {member} named "member"
    the part for member of {member} has a hold on {title} named "member"
    the part for title of {member} has a hold on {title} named "title"
    the part for member of {member} has been reminded that {copy} is waiting named "member"
    the part for copy of {member} has been reminded that {copy} is waiting named "copy"
  
  facts:
    the name field of member is in the record of member
    the name field of member holds text
    the name field of member identifies its record
    the name field of title is in the record of title
    the name field of title holds text
    the name field of title identifies its record
    the name field of copy is in the record of copy
    the name field of copy holds text
    the name field of copy identifies its record
    the flag of {copy} is on the shelf is in the record of copy
    the flag of {copy} is on the shelf holds yes/no
    the pointer of {copy} is a copy of {title} is in the record of copy
    the pointer of {copy} is a copy of {title} points to the record of title
    the pointer of {copy} is a copy of {title} may be missing
    the pointer of {copy} is set aside for {member} is in the record of copy
    the pointer of {copy} is set aside for {member} points to the record of member
    the pointer of {copy} is set aside for {member} may be missing
    the part for copy of {copy} is lent to {member} is in the record for {copy} is lent to {member}
    the part for copy of {copy} is lent to {member} points to the record of copy
    the part for copy of {copy} is lent to {member} identifies its record
    the part for member of {copy} is lent to {member} is in the record for {copy} is lent to {member}
    the part for member of {copy} is lent to {member} points to the record of member
    the part for member of {member} has a hold on {title} is in the record for {member} has a hold on {title}
    the part for member of {member} has a hold on {title} points to the record of member
    the part for member of {member} has a hold on {title} identifies its record
    the part for title of {member} has a hold on {title} is in the record for {member} has a hold on {title}
    the part for title of {member} has a hold on {title} points to the record of title
    the part for title of {member} has a hold on {title} identifies its record
    the part for member of {member} has been reminded that {copy} is waiting is in the record for {member} has been reminded that {copy} is waiting
    the part for member of {member} has been reminded that {copy} is waiting points to the record of member
    the part for member of {member} has been reminded that {copy} is waiting identifies its record
    the part for copy of {member} has been reminded that {copy} is waiting is in the record for {member} has been reminded that {copy} is waiting
    the part for copy of {member} has been reminded that {copy} is waiting points to the record of copy
    the part for copy of {member} has been reminded that {copy} is waiting identifies its record
  $ transform check made.model
  library (a model of data-model): 18 things, 34 facts
  
  Valid: every limit and all 4 constraints of data-model hold.
  $ transform same made.model $E/library-records.model
  The same, but for what things are called here.

A choice that looks harmless. The output is refused, and the explanation has the
two facts and the choice that is open.

  $ transform apply two-members.apply
  records from facts applied to library
  
  What it makes is not a valid model of data-model (1)
    - "field names differ within a record type" fails where {a} is "the pointer of {copy} is lent to {member}", {b} is "the pointer of {copy} is set aside for {member}" and {r} is "the record of copy" (and the other way round): this must hold: the name of "the pointer of {copy} is lent to {member}" is not the name of "the pointer of {copy} is set aside for {member}".
  
  The choices behind it (2)
    - "the pointer of {copy} is lent to {member}": It rests on `{copy} is lent to {member} is kept as field` (by default). Nothing is chosen for `{copy} is lent to {member} is given the name {text}`.
    - "the pointer of {copy} is set aside for {member}": It rests on `{copy} is set aside for {member} is kept as field` (by default). Nothing is chosen for `{copy} is set aside for {member} is given the name {text}`.
  
  Nothing is made. The input and the choices met every requirement of records from facts, so it lacks one that would have caught this.
  [1]

What is still to choose is found before anything runs.

  $ transform apply unnamed.apply
  records from facts applied to library
  
  Requirements not met (3)
    - "a fact kept as a record is given a name" fails where {f} is "{member} has a hold on {title}": this must hold: "{member} has a hold on {title}" is given the name some {text}.
    - "a fact kept as a record is given a name" fails where {f} is "{member} has been reminded that {copy} is waiting": this must hold: "{member} has been reminded that {copy} is waiting" is given the name some {text}.
    - "a fact with one slot is given a name" fails where {f} is "{copy} is on the shelf" and {s} is "copy of {copy} is on the shelf": this must hold: "{copy} is on the shelf" is given the name some {text}.
  
  Not applied.
  [1]
  $ transform apply no-tone.apply
  chart of garden applied to plot
  
  Choices to settle (1)
    - `notes are {tone}` has exactly one {tone}, and here it has none.
  
  Not applied.
  [1]
  $ transform apply two-shapes.apply
  records from facts applied to library
  
  Choices to settle (1)
    - For the fact form "{copy} is on the shelf": `{f: fact form} is given the name {text}` has at most one {text}, and here it has 2: "shelf" and "on the shelf".
  
  Not applied.
  [1]
  $ transform apply bad-choices.apply
  records from facts applied to library
  
  Problems (10)
    - I don't understand "with: care" at the top of an application. The top can hold: `apply:`, `to:`, `about:`, `choices:`. [line 3]
    - In "{copy} is lent to {member} is kept as table": "table" is not a shape. It is one of: field, record. [line 5]
    - In "{copy} is lent to {person} is kept as record": "{copy} is lent to {person}" is not one of this model's fact forms ({copy} is a copy of {title}, {copy} is on the shelf, {copy} is lent to {member}, {member} has a hold on {title}, {copy} is set aside for {member}, {member} has been reminded that {copy} is waiting). [line 6]
    - "{copy} is lent to {member} is dropped" is not a fact of the choices of records from facts. [line 7]
    - "{copy} is on the shelf is given the name "shelf"" is stated twice. [line 9]
    - "copy of {copy} is on the shelf is single" is not a fact of the choices of records from facts. [line 10]
    - "{copy} is mislaid" is not a thing in library. [line 11]
    - In "it is kept as wide": "wide" is not a shape. It is one of: field, record. [line 14]
    - Nothing belongs under this line. [line 15]
    - In "it is kept as field": "it" is not one of this model's fact forms ({copy} is a copy of {title}, {copy} is on the shelf, {copy} is lent to {member}, {member} has a hold on {title}, {copy} is set aside for {member}, {member} has been reminded that {copy} is waiting). [line 17]
  
  Not applied.
  [1]

A domain that this transformation cannot take: some of its slots hold values.

  $ cp ../../examples/vivace/trip.domain .
  $ transform apply trip.apply | cut -c 1-160
  records from facts applied to trip
  
  Requirements not met (22)
    - "every slot takes a kind" fails where {s} is "class of {journey} is booked in {class}": this must hold: "class of {journey} is booked in {class}" takes some
    - "every slot takes a kind" fails where {s} is "date of the trip leaves on {date}": this must hold: "date of the trip leaves on {date}" takes some {kind}.
    - "every slot takes a kind" fails where {s} is "date of the trip returns on {date}": this must hold: "date of the trip returns on {date}" takes some {kind}.
    - "every slot takes a kind" fails where {s} is "date of {stay} is reserved from {date}": this must hold: "date of {stay} is reserved from {date}" takes some {
    - "every slot takes a kind" fails where {s} is "date of {traveller}'s passport expires on {date}": this must hold: "date of {traveller}'s passport expires on 
    - "every slot takes a kind" fails where {s} is "number of {stay} costs {number} a night": this must hold: "number of {stay} costs {number} a night" takes some
    - "a fact kept as a record has a slot that is not single" fails where {f} is "the dates are agreed": this must hold: some {s: slot} is in "the dates are agree
    - "a fact kept as a record has a slot that is not single" fails where {f} is "the itinerary is agreed": this must hold: some {s: slot} is in "the itinerary is
    - "a fact kept as a record is given a name" fails where {f} is "the dates are agreed": this must hold: "the dates are agreed" is given the name some {text}.
    - "a fact kept as a record is given a name" fails where {f} is "the itinerary is agreed": this must hold: "the itinerary is agreed" is given the name some {te
    - "a fact kept as a record is given a name" fails where {f} is "{traveller} has a visa for {place}": this must hold: "{traveller} has a visa for {place}" is g
    - "a fact kept as a record is given a name" fails where {f} is "{traveller} has arrived in {place}": this must hold: "{traveller} has arrived in {place}" is g
    - "a fact with one slot is given a name" fails where {f} is "the trip leaves on {date}" and {s} is "date of the trip leaves on {date}": this must hold: "the t
    - "a fact with one slot is given a name" fails where {f} is "the trip returns on {date}" and {s} is "date of the trip returns on {date}": this must hold: "the
    - "a fact with one slot is given a name" fails where {f} is "{journey} is booked" and {s} is "journey of {journey} is booked": this must hold: "{journey} is b
    - "a fact with one slot is given a name" fails where {f} is "{journey} is paid for" and {s} is "journey of {journey} is paid for": this must hold: "{journey} 
    - "a fact with one slot is given a name" fails where {f} is "{stay} is paid for" and {s} is "stay of {stay} is paid for": this must hold: "{stay} is paid for"
    - "a fact with one slot is given a name" fails where {f} is "{stay} is reserved" and {s} is "stay of {stay} is reserved": this must hold: "{stay} is reserved"
    - "a fact with one slot is given a name" fails where {f} is "{traveller} has a valid passport" and {s} is "traveller of {traveller} has a valid passport": thi
    - "a fact with one slot is given a name" fails where {f} is "{traveller} has leave from work" and {s} is "traveller of {traveller} has leave from work": this 
    - "a fact with one slot is given a name" fails where {f} is "{traveller} has packed" and {s} is "traveller of {traveller} has packed": this must hold: "{trave
    - "a fact with one slot is given a name" fails where {f} is "{traveller} has travel insurance" and {s} is "traveller of {traveller} has travel insurance": thi
  
  Not applied.

Another pair of metamodels, with an input that is a model and a choice for the
whole transformation.

  $ transform apply loud.apply | tee loud.model
  # Made by applying chart of garden to plot.
  # The choices:
  #   notes are loud
  
  model: plot
  metamodel: chart
  
  boxs:
    the box of North named "North"
    the box of South named "South"
  
  notes:
    the note of Garlic in North named "SOWN"
    the note of Peas in North named "SOWN"
    the note of Peas in South named "SOWN"
  
  facts:
    the box of North is 4.5 wide
    the note of Garlic in North is on the box of North
    the note of Garlic in North says "Garlic"
    the note of Garlic in North says "!"
    the note of Peas in North is on the box of North
    the note of Peas in North says "Peas"
    the note of Peas in North says "!"
    the note of Peas in South is on the box of South
    the note of Peas in South says "Peas"
    the note of Peas in South says "!"
  $ transform same loud.model chart-by-hand.model
  The same, but for what things are called here.
  $ transform same loud.model moved.model
  Not the same.
  
  In loud.model, with no equal in the other (4)
    - The box "the box of North", named "North": the box of North is 4.5 wide; the note of Garlic in North is on the box of North; the note of Peas in North is on the box of North.
    - The box "the box of South", named "South": the note of Peas in South is on the box of South.
    - The note "the note of Peas in North", named "SOWN": the note of Peas in North is on the box of North; the note of Peas in North says "Peas"; the note of Peas in North says "!".
    - The note "the note of Peas in South", named "SOWN": the note of Peas in South is on the box of South; the note of Peas in South says "Peas"; the note of Peas in South says "!".
  
  In moved.model, with no equal in the other (4)
    - The box "n", named "North": 3 is on n; 1 is on n; 2 is on n; n is 4.5 wide.
    - The box "s", named "South".
    - The note "1", named "SOWN": 1 is on n; 1 says "Peas"; 1 says "!".
    - The note "2", named "SOWN": 2 is on n; 2 says "Peas"; 2 says "!".
  [1]

Things of one kind and name, told apart only by what they touch.

  $ transform same hexagon.model hexagon-too.model
  The same, but for what things are called here.
  $ transform same hexagon.model triangles.model
  Not the same. Each thing has its like in the other, but no way to pair these makes the facts agree: "a", "b", "c", "d", "e" and "f".
  [1]

What only a run can find: something mentioned that was not made, two names, no
name, and two values where the output allows one.

  $ transform apply left-out.apply
  chart of garden applied to plot
  
  Cannot be made (1)
    - "the note of Peas in South" speaks of "the box of South", which is not made: the conditions of the rule on line 13 do not hold. [line 25]
  
  The choices behind it (2)
    - "the note of Peas in South": It rests on `notes are plain`.
    - "the box of South": It rests on `South is left out`.
  
  Nothing is made. The input and the choices met every requirement of chart of garden, so it lacks one that would have caught this.
  [1]
  $ transform apply careless.apply
  careless applied to plot
  
  Cannot be made (2)
    - "the note of Peas" is given 2 names: "North" and "South". Neither is preferred. [line 6]
    - "the width of North" has no name: no `named:` line of its rule applies. [line 11]
  
  Nothing is made. The input and the choices met every requirement of careless, so it lacks one that would have caught this.
  [1]
  $ transform apply crowded.apply
  crowded applied to plot
  
  What it makes is not a valid model of chart (1)
    - For the note "the note of Peas": `{note} is on {box}` has exactly one {box}, and here it has 2: "the box of North" and "the box of South".
  
  Nothing is made. The input and the choices met every requirement of crowded, so it lacks one that would have caught this.
  [1]

An input that is not valid, not of the right metamodel or not there; and a
transformation that is not sound or not there.

  $ transform apply unsown.apply
  unsown.apply is not applied, because its input is not valid.
  
  unsown (a model of garden): 2 things, 0 facts
  
  Does not hold (1)
    - "every crop is sown" fails where {c} is "Garlic": this must hold: "Garlic" is sown in some {bed}.
  
  Not a valid model of garden.
  [1]
  $ transform apply wrong-kind.apply
  wrong-kind.apply is not applied: ./chart-by-hand.model is a model of chart, and the transformation is from garden.
  [1]
  $ transform apply nothing.apply
  nothing.apply applies to "nothing", and there is no file ./nothing.model.
  [2]
  $ transform apply broken.apply
  broken.apply is not applied, because its transformation is not sound.
  
  broken (a transformation from garden to chart): 0 choices, 0 requirements, 0 rules
  
  Problems (2)
    - "the box" makes "a crate", which is not a kind of thing in chart (box, note). [line 5]
    - What the rules say was not read, because of problems in their first lines. [line 5]
  
  Not sound: 2 problems to fix.
  [1]
  $ transform apply no-transform.apply
  no-transform.apply applies "map of garden", and there is no file ./map-of-garden.transform.
  [2]
  $ transform check loud.apply
  loud.apply is an application. Run `transform apply loud.apply`.
  [2]
