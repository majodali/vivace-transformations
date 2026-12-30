A domain document as a model of `domain-model`: the input of the first
transformation.

  $ transform describe ../../examples/library/library.domain
  # Not in this model of ../../examples/library/library.domain: 6 `not so:` sentences and 6 `about:` of facts.
  
  model: library
  metamodel: domain-model
  about: titles, the copies of them a library lends, and the members who borrow and wait for them
  
  kinds:
    member
    title
    copy
  
  fact forms:
    {copy} is a copy of {title}
    {copy} is on the shelf
    {copy} is lent to {member}
    {member} has a hold on {title}
    {copy} is set aside for {member}
    {member} has been reminded that {copy} is waiting
  
  slots:
    copy of {copy} is a copy of {title} named "copy"
    title of {copy} is a copy of {title} named "title"
    copy of {copy} is on the shelf named "copy"
    copy of {copy} is lent to {member} named "copy"
    member of {copy} is lent to {member} named "member"
    member of {member} has a hold on {title} named "member"
    title of {member} has a hold on {title} named "title"
    copy of {copy} is set aside for {member} named "copy"
    member of {copy} is set aside for {member} named "member"
    member of {member} has been reminded that {copy} is waiting named "member"
    copy of {member} has been reminded that {copy} is waiting named "copy"
  
  facts:
    copy of {copy} is a copy of {title} is in {copy} is a copy of {title}
    copy of {copy} is a copy of {title} takes copy
    copy of {copy} is a copy of {title} comes before title of {copy} is a copy of {title}
    title of {copy} is a copy of {title} is in {copy} is a copy of {title}
    title of {copy} is a copy of {title} takes title
    title of {copy} is a copy of {title} is single
    copy of {copy} is on the shelf is in {copy} is on the shelf
    copy of {copy} is on the shelf takes copy
    copy of {copy} is lent to {member} is in {copy} is lent to {member}
    copy of {copy} is lent to {member} takes copy
    copy of {copy} is lent to {member} comes before member of {copy} is lent to {member}
    member of {copy} is lent to {member} is in {copy} is lent to {member}
    member of {copy} is lent to {member} takes member
    member of {copy} is lent to {member} is single
    member of {member} has a hold on {title} is in {member} has a hold on {title}
    member of {member} has a hold on {title} takes member
    member of {member} has a hold on {title} comes before title of {member} has a hold on {title}
    title of {member} has a hold on {title} is in {member} has a hold on {title}
    title of {member} has a hold on {title} takes title
    copy of {copy} is set aside for {member} is in {copy} is set aside for {member}
    copy of {copy} is set aside for {member} takes copy
    copy of {copy} is set aside for {member} comes before member of {copy} is set aside for {member}
    member of {copy} is set aside for {member} is in {copy} is set aside for {member}
    member of {copy} is set aside for {member} takes member
    member of {copy} is set aside for {member} is single
    member of {member} has been reminded that {copy} is waiting is in {member} has been reminded that {copy} is waiting
    member of {member} has been reminded that {copy} is waiting takes member
    member of {member} has been reminded that {copy} is waiting comes before copy of {member} has been reminded that {copy} is waiting
    copy of {member} has been reminded that {copy} is waiting is in {member} has been reminded that {copy} is waiting
    copy of {member} has been reminded that {copy} is waiting takes copy

Every sort of slot, and what is left out.

  $ transform describe plot.domain
  # Not in this model of plot.domain: 1 constraint and 1 list of words.
  
  model: plot
  metamodel: domain-model
  about: every sort of slot
  
  kinds:
    bed
    person
  
  value kinds:
    date
    size
  
  fact forms:
    {bed} is {size}
    {bed} is next to {bed}
    {a: bed} shades {b: bed}
    {bed} is kept by {person}
    {bed} was dug on {date}
    the gate is locked
  
  slots:
    bed of {bed} is {size} named "bed"
    size of {bed} is {size} named "size"
    bed 1 of {bed} is next to {bed} named "bed"
    bed 2 of {bed} is next to {bed} named "bed"
    a of {a: bed} shades {b: bed} named "a"
    b of {a: bed} shades {b: bed} named "b"
    bed of {bed} is kept by {person} named "bed"
    person of {bed} is kept by {person} named "person"
    bed of {bed} was dug on {date} named "bed"
    date of {bed} was dug on {date} named "date"
  
  facts:
    bed of {bed} is {size} is in {bed} is {size}
    bed of {bed} is {size} takes bed
    bed of {bed} is {size} comes before size of {bed} is {size}
    size of {bed} is {size} is in {bed} is {size}
    size of {bed} is {size} holds size
    size of {bed} is {size} is single
    size of {bed} is {size} is required
    bed 1 of {bed} is next to {bed} is in {bed} is next to {bed}
    bed 1 of {bed} is next to {bed} takes bed
    bed 1 of {bed} is next to {bed} comes before bed 2 of {bed} is next to {bed}
    bed 2 of {bed} is next to {bed} is in {bed} is next to {bed}
    bed 2 of {bed} is next to {bed} takes bed
    a of {a: bed} shades {b: bed} is in {a: bed} shades {b: bed}
    a of {a: bed} shades {b: bed} takes bed
    a of {a: bed} shades {b: bed} comes before b of {a: bed} shades {b: bed}
    b of {a: bed} shades {b: bed} is in {a: bed} shades {b: bed}
    b of {a: bed} shades {b: bed} takes bed
    bed of {bed} is kept by {person} is in {bed} is kept by {person}
    bed of {bed} is kept by {person} takes bed
    bed of {bed} is kept by {person} comes before person of {bed} is kept by {person}
    person of {bed} is kept by {person} is in {bed} is kept by {person}
    person of {bed} is kept by {person} takes person
    person of {bed} is kept by {person} is single
    bed of {bed} was dug on {date} is in {bed} was dug on {date}
    bed of {bed} was dug on {date} takes bed
    bed of {bed} was dug on {date} comes before date of {bed} was dug on {date}
    date of {bed} was dug on {date} is in {bed} was dug on {date}
    date of {bed} was dug on {date} holds date

What is written reads back, and is valid.

  $ for d in ../../examples/library/library ../../examples/vivace/trip ../../examples/vivace/website ../../metamodels/domain-model ../../metamodels/data-model plot; do
  >   transform describe $d.domain > out.model || cat out.model
  >   transform check out.model
  > done
  library (a model of domain-model): 20 things, 30 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.
  trip (a model of domain-model): 47 things, 56 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.
  website (a model of domain-model): 21 things, 13 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.
  domain-model (a model of domain-model): 20 things, 28 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.
  data-model (a model of domain-model): 16 things, 23 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.
  plot (a model of domain-model): 20 things, 28 facts
  
  Valid: every limit and all 2 constraints of domain-model hold.

What cannot be described, and a metamodel that is not there.

  $ transform describe unsound.domain
  unsound (a metamodel): 1 kind of thing, 0 facts, 0 constraints
  
  Problems (1)
    - "{bed} is in {garden}" has a slot for "garden", which is not a kind of thing (bed) nor a kind of value (date, number, text). [line 4]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform describe orphan.model
  orphan.model is not a metamodel (NAME.domain).
  [2]
  $ transform check orphan.model
  orphan.model names the metamodel "nowhere", and there is none: no file ./nowhere.domain, and the tool carries only domain-model, data-model, graphql-schema, json-schema, json, sql-schema, sql-change, pg-dump, graph-schema, client and types.
  [2]
