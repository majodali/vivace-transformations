Things in an order (docs/proposal.md, 23.2): the stops of a trip.

  $ transform check trips.domain
  trips (a metamodel): 3 kinds of thing, 3 facts, 1 constraint
  
  Sound.
  $ transform check trips.grammar
  trips (a grammar of trips): 4 parts
  
  Sound.

A second list goes by place, and a name stands in double quotes where it needs them.

  $ cat plan.txt
  towns pisa, lucca, "Le Mans", "towns"
    trip north sees pisa, lucca, "Le Mans" sleeps lucca, lucca, "towns"
    trip "2-day" sees lucca, pisa sleeps pisa, pisa
  $ transform parse plan.txt trips | tee plan.model
  model: plan
  metamodel: trips
  
  towns:
    pisa
    lucca
    Le Mans
    towns
  
  trips:
    north
    2-day
  
  stops:
    north / stop 1
    north / stop 2
    north / stop 3
    2-day / stop 1
    2-day / stop 2
  
  facts:
    north / stop 1 is at pisa
    north / stop 1 is in north
    north / stop 2 is at lucca
    north / stop 2 is in north
    north / stop 3 is at Le Mans
    north / stop 3 is in north
    north / stop 1 sleeps in lucca
    north / stop 2 sleeps in lucca
    north / stop 3 sleeps in towns
    2-day / stop 1 is at lucca
    2-day / stop 1 is in 2-day
    2-day / stop 2 is at pisa
    2-day / stop 2 is in 2-day
    2-day / stop 1 sleeps in pisa
    2-day / stop 2 sleeps in pisa
  $ transform print plan.model trips | diff - plan.txt

Too few in the second list, and too many.

  $ sed 's/lucca, lucca, "towns"/lucca, lucca/' plan.txt > few.txt
  $ transform parse few.txt trips
  few.txt cannot be read.
    Here there is "trip", a word that no name can be, where the grammar has ",". [line 3]
  [2]
  $ sed 's/lucca, lucca, "towns"/lucca, lucca, lucca, pisa/' plan.txt > many.txt
  $ transform parse many.txt trips
  many.txt cannot be read.
    Here there is ",", where the grammar has "trip" or the end. [line 2]
  [2]

Quotes that are not needed, those that are missing, and what is no name in them either.

  $ sed 's/trip north/trip "north"/' plan.txt > needless.txt
  $ transform parse needless.txt trips
  needless.txt cannot be read.
    Here there is "north" in double quotes, a name that needs none, where the grammar has the name of a trip. [line 2]
  [2]
  $ sed '1s/, "towns"/, towns/' plan.txt > missing.txt
  $ transform parse missing.txt trips
  missing.txt cannot be read.
    Here there is "towns", a word that no name can be, where the grammar has the name of a town. [line 1]
  [2]
  $ sed '1s/"towns"/"a, b"/' plan.txt > no-name.txt
  $ transform parse no-name.txt trips
  no-name.txt cannot be read.
    Here there is "a, b" in double quotes, which is no name here, where the grammar has the name of a town. [line 1]
  [2]
  $ sed 's/^  Le Mans$/  mans named "L(e) Mans"/; s/ at Le Mans/ at mans/' plan.model > odd.model
  $ transform print odd.model trips
  plan as trips
  
  Cannot be printed (1)
    - The town "L(e) Mans" has a name that trips cannot write. A name is a small letter, then small letters or "_"; or, in double quotes, letters, digits, single spaces, "_", "-" and "$".
  [1]

Two trips are not the same if their stops are in another order. In what order the trips are
listed does not matter.

  $ sed 's/lucca, pisa sleeps/pisa, lucca sleeps/' plan.txt > turned.txt
  $ transform parse turned.txt trips > turned.model
  $ transform same plan.model turned.model
  Not the same.
  
  In plan.model, with no equal in the other (2)
    - The stop "2-day / stop 2": 2-day / stop 2 is at pisa; 2-day / stop 2 is in 2-day; 2-day / stop 2 sleeps in pisa; 2-day / stop 1 is listed before 2-day / stop 2.
    - The stop "2-day / stop 1": 2-day / stop 1 is at lucca; 2-day / stop 1 is in 2-day; 2-day / stop 1 sleeps in pisa; 2-day / stop 1 is listed before 2-day / stop 2.
  
  In turned.model, with no equal in the other (2)
    - The stop "2-day / stop 2": 2-day / stop 2 is at lucca; 2-day / stop 2 is in 2-day; 2-day / stop 2 sleeps in pisa; 2-day / stop 1 is listed before 2-day / stop 2.
    - The stop "2-day / stop 1": 2-day / stop 1 is at pisa; 2-day / stop 1 is in 2-day; 2-day / stop 1 sleeps in pisa; 2-day / stop 1 is listed before 2-day / stop 2.
  [1]
  $ (sed -n '1p; 3p' plan.txt; sed -n 2p plan.txt) > other.txt
  $ transform parse other.txt trips > other.model
  $ transform same plan.model other.model
  The same, but for what things are called here.

A constraint and a transformation can ask for the order.

  $ sed 's/lucca, "Le Mans" sleeps/lucca, pisa sleeps/' plan.txt > twice.txt
  $ transform parse twice.txt trips
  twice.txt as trips
  
  Does not hold (1)
    - "no town is seen again" fails where {a} is "north / stop 1", {b} is "north / stop 3" and {t} is "pisa": this must hold: it is not so that "north / stop 3" is at "pisa".
  
  Not a valid model of trips.
  [1]
  $ transform check legs-of-trips.transform
  legs of trips (a transformation from trips to legs): 0 choices, 2 definitions, 0 requirements, 2 rules
  
  Sound.
  $ transform apply legs.apply
  # Made by applying legs of trips to plan.
  
  model: plan
  metamodel: legs
  
  towns:
    the town pisa named "pisa"
    the town lucca named "lucca"
    the town Le Mans named "Le Mans"
    the town towns named "towns"
  
  legs:
    the leg from north / stop 1 to north / stop 2
    the leg from north / stop 2 to north / stop 3
    the leg from 2-day / stop 1 to 2-day / stop 2
  
  facts:
    the leg from north / stop 1 to north / stop 2 leaves the town pisa
    the leg from north / stop 1 to north / stop 2 reaches the town lucca
    the leg from north / stop 2 to north / stop 3 leaves the town lucca
    the leg from north / stop 2 to north / stop 3 reaches the town Le Mans
    the leg from 2-day / stop 1 to 2-day / stop 2 leaves the town lucca
    the leg from 2-day / stop 1 to 2-day / stop 2 reaches the town pisa

What it cannot be said of, or asked of.

  $ transform check faults.domain
  faults (a metamodel): 2 kinds of thing, 3 facts, 0 constraints
  
  Problems (3)
    - `in order` is for a fact that puts things in one other: two slots, both for things, and `exactly one` or `at most one` of the second. "{town} is in {trip}" is not like that. [line 9]
    - `in order` is for a fact that puts things in one other: two slots, both for things, and `exactly one` or `at most one` of the second. "{town} has the sign {text}" is not like that. [line 13]
    - `in order` is said twice. It is said once. [line 18]
  
  Not sound: 3 problems to fix.
  [1]
  $ transform check unordered.domain
  unordered (a metamodel): 2 kinds of thing, 1 fact, 1 constraint
  
  Problems (2)
    - In "{a} is not listed before {b}": The trips have no order: no fact that puts them in something is `in order`. [line 19]
    - In "{a} is listed before {b}": This compares a trip with a town. [line 22]
  
  Not sound: 2 problems to fix.
  [1]
  $ sed 's/  about: So the two/  in order\n    about: So the two/' legs-of-trips.transform > ordered.transform
  $ transform check ordered.transform
  legs of trips (a transformation from trips to legs): 0 choices, 0 requirements, 0 rules
  
  Problems (2)
    - I don't understand "in order" under a definition. A definition can have `about:`, `not so:`, `at most one {SLOT}`, `exactly one {SLOT}`, `no circles`, `when:` and `called:`. [line 8]
    - This and what follows were not read, because of the problems above. [line 20]
  
  Not sound: 2 problems to fix.
  [1]

In a grammar: another order than that of the text, and a list by place without an order.

  $ sed 's/{s: stop}, with ", " between: the seeing/{s: stop}, in any order, with ", " between: the seeing/; s/^grammar: trips/grammar: loose/' trips.grammar > loose.grammar
  $ transform check loose.grammar
  loose (a grammar of trips): 4 parts
  
  Problems (2)
    - `in any order` is for what is named again, by a `where:`. What is first written here gives the order. [line 19]
    - The stops keep their order, by a fact that is `in order`, so they cannot be `in any order`. [line 19]
  
  Not sound: 2 problems to fix.
  [1]
  $ sed 's/^    each {s: stop}, with ", " between: the seeing {s}/    in any order, with ", " between:\n      each {r: stop}: the seeing {r}\n        when: {r} is in {t}\n      each {s: stop}: the seeing {s}/; s/^      when: {s} is in {t}/        when: {s} is in {t}/; s/^grammar: trips/grammar: mixed/' trips.grammar > mixed.grammar
  $ transform check mixed.grammar
  mixed (a grammar of trips): 4 parts
  
  Problems (1)
    - The stops keep their order, by a fact that is `in order`, so they stand under `in any order:` once. [line 22]
  
  Not sound: 1 problem to fix.
  [1]
  $ mkdir plain
  $ grep -v 'in order' trips.domain | sed '/^must hold/,$d' > plain/trips.domain
  $ cp trips.grammar plain/trips.grammar
  $ transform check plain/trips.grammar
  trips (a grammar of trips): 4 parts
  
  Problems (1)
    - With `where:`, `each` names again what is written elsewhere. Write `the name of {s}` here, or a value that a `where:` finds it by. Without these it goes by place: then its one `where:` is a fact `in order`, that puts {s} in what was named before. [line 22]
  
  Not sound: 1 problem to fix.
  [1]
