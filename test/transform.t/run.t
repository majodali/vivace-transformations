The first transformation is sound: every fact and kind belongs to the right
metamodel, every name is given before it is used, and every thing mentioned has a
rule that makes it. Nothing is run.

  $ transform check ../../examples/library/records-from-facts.transform
  records from facts (a transformation from domain-model to data-model): 2 choices, 7 requirements, 6 rules
  
  Sound.

Faults outside the rules. What speaks of the choices waits until they can be read.

  $ transform check broken-top.transform
   (a transformation from domain-model to data-model): 5 choices, 0 requirements, 0 rules
  
  Problems (16)
    - A transformation starts with its name: `transformation: NAME`. [line 1]
    - "slot" names a kind of value here, and is a kind of domain-model already. Rename it. [line 1]
    - I don't understand "form: domain-model" at the top of a transformation. The top can hold: `transformation:`, `about:`, `from:`, `to:`, `values:`, `choices:`, `defines:`, `requires:`, `rules:`. [line 4]
    - "table" is not a shape. It is one of: field, record. [line 14]
    - This is never reached: the `default:` before it has no `when:`, so it always holds. [line 15]
    - "{fact form} is kept as record" is not a fact of domain-model or a comparison. [line 16]
    - This is never reached: the `default:` before it has no `when:`, so it always holds. [line 17]
    - I don't understand "where: some {slot} is in {fact form}" here. Only `when:` goes under this line. [line 18]
    - This is never reached: the `default:` before it has no `when:`, so it always holds. [line 19]
    - This is never reached: the `default:` before it has no `when:`, so it always holds. [line 20]
    - `default:` fills the slot that has `at most one` or `exactly one`. It needs one such slot, for a kind of value. [line 23]
    - "{s: slot} takes {k: kind}" reads the same as a fact of domain-model. Reword it. [line 24]
    - "{fact form} goes under {heading}" has a slot for "heading", which is not a kind of thing (kind, value kind, fact form, slot) nor a kind of value (date, number, text, shape, slot). [line 26]
    - I don't understand "defalt: no" under a choice. A choice can have `about:`, `not so:`, `at most one {SLOT}`, `exactly one {SLOT}`, `no circles`, `default:` and `called:`. [line 29]
    - `default:` is worked out for each thing in the other slots, and one of them holds a value. [line 33]
    - This and what follows were not read, because of the problems above. [line 36]
  
  Suggestions (1)
    - "{kind} is dropped" has no `about:`. [line 28]
  
  Not sound: 16 problems to fix.
  [1]

Faults in requirements and in the conditions of a rule.

  $ transform check broken-choices-use.transform
  faults in requirements and in conditions (a transformation from domain-model to data-model): 1 choice, 1 requirement, 1 rule
  
  Problems (8)
    - "{f} holds text" is not a fact of domain-model or a comparison. Closest: `{slot} holds {value kind}`. [line 13]
    - "{f} is kept as table" is not a fact of domain-model or a comparison. Closest: `{fact form} is kept as {shape}`. [line 16]
    - In "only {s: slot} is in {f}": `only {s: slot}` gives a name here. Give the name on a line before, and write `only {s}`. [line 19]
    - In "it is not so that only {s} is in {f}": A denial of `only` can be read two ways: of none, or of more than one. Say which. [line 22]
    - In "only {s} is in some {fact form}": `only` stands once in a sentence, without `some` or `no`. Say it in two lines. [line 25]
    - Two requirements are called "not a shape". [line 26]
    - In "{r: record type} is in {k}": "record type" is not a kind. [line 31]
    - In "{s} takes {k}": Nothing here is called {s}. The names here are: {k}. [line 32]
  
  Not sound: 8 problems to fix.
  [1]

Faults in the first lines of rules, on which every mention depends.

  $ transform check broken-headings.transform
  faults in the first lines of rules (a transformation from domain-model to data-model): 0 choices, 0 requirements, 0 rules
  
  Problems (8)
    - I can't read "the record of {k: kind}" as a rule. A rule begins with what it makes and the kind of that: `the record of {k: kind}: a record type`. [line 5]
    - What the rules say was not read, because of problems in their first lines. [line 5]
    - "the table of {k: kind}" makes "a table", which is not a kind of thing in data-model (record type, field). [line 6]
    - "the field of {r: record type}" has a slot for "record type", which is not a kind of thing (kind, value kind, fact form, slot) nor a kind of value (date, number, text). [line 7]
    - {n} is a kind of value. A rule makes one thing for each thing of the input, or each few of them: find values under `when:`. [line 8]
    - "the join of {k: kind} and {k: kind}" needs a name of its own for each slot. [line 9]
    - A rule's first line needs words of its own, to tell what it makes from what other rules make. [line 10]
    - "the part of {s: slot}" reads the same as the rule on line 11. Reword one. [line 12]
  
  Not sound: 8 problems to fix.
  [1]

Faults in what rules say.

  $ transform check broken-rules.transform
  faults in rules (a transformation from domain-model to data-model): 2 choices, 0 requirements, 4 rules
  
  Problems (25)
    - In `named: {k}`: {k} is a kind, not a text. Write `the name of {k}`. [line 15]
    - This is never reached: the `named:` before it has no `when:`, so it always holds. [line 18]
    - In "it is in the table of {k}": "the table of {k}" is not a record type that a rule makes. The rules that make a record type: `the record of {k: kind}`. [line 20]
    - In "it is in the name field of {k}": `the name field of {k: kind}`, a field, stands where the fact has a record type. [line 21]
    - In "it is in {k}": {k} is a kind of the input, and the output is made of what rules make. The rules that make a record type: `the record of {k: kind}`. [line 22]
    - In "it is in the record of {q}": Nothing here is called {q}. The names here are: {k}. [line 23]
    - In "it is in the record of {s: slot}": {s: slot} gives a name, and names are given in the heading or under `when:`. Name it there, and write {s} here. [line 24]
    - In "it holds words": "words" is not a simple. It is one of: text, number, date, yes/no. [line 25]
    - In "it holds the name of {k}": the name of {k}, a text, stands where the fact has a simple. [line 26]
    - In "it is not in the record of {k}": This is not a fact of data-model. Closest: `{field} is in {record type}`; `{field} identifies its record`. [line 27]
    - In "it is not so that it may be missing": This denies a fact. What no rule says is not so: leave the line out. [line 28]
    - In "the name field of {k} may be missing": A rule speaks of what it makes. Say this of "it", or move the line to the rule that makes the thing it speaks of. [line 29]
    - In "it sits in the record of {k}": This is not a fact of data-model. Closest: `{field} is in {record type}`; `{field} identifies its record`. [line 30]
    - In "it is in it": "it", a field, stands where the fact has a record type. [line 31]
    - In `named: the name given to {f}`: This is not a name. A name is a text in double quotes, `the name of {k}`, a text found under `when:`, as {n}, or several of these one after another. It can end with a style: `in camelCase`, `in PascalCase` or `in snake_case`. [line 33]
    - Each fact goes on its own line, indented under `so that:`. [line 34]
    - `when:` comes before `named:` and `so that:`, so that they can use its names. [line 35]
    - I don't understand "colour: blue" in a rule. It can have `about:`, `when:`, `named:` and `so that:`. [line 36]
    - In `named: {x}`: {x} is a shape, not a text. [line 40]
    - This is never reached: the `named:` before it has no `when:`, so it always holds. [line 41]
    - In `named: {n}`: Nothing here is called {n}. The names here are: {s}, {f}, {x}. [line 41]
    - In "it is in the record of {f}": `the record of {k: kind}` is made of a kind, and {f} is a fact form. [line 43]
    - In "it holds {x}": {x}, a shape, stands where the fact has a simple. [line 44]
    - In "it points to the record of {k}": Nothing here is called {k}. The names here are: {s}, {f}, {x}. [line 47]
    - I don't understand "unless: {s} is required" here. Only `when:` goes under this line. [line 49]
  
  Not sound: 25 problems to fix.
  [1]

A metamodel that is not there, or not named.

  $ transform check nowhere.transform
  nowhere.transform names the metamodel "nowhere", and there is none: no file ./nowhere.domain, and the tool carries only domain-model, data-model, graphql-schema, json-schema, json, sql-schema, sql-change, pg-dump, graph-schema, client and types.
  [2]
  $ transform check no-to.transform
  no-to.transform cannot be read.
    A transformation names its output metamodel: `to: NAME`. [line 1]
  [2]

`only`, in a constraint of a metamodel: East has two crops and West none, so
neither has an only crop.

  $ transform check beds.domain
  beds (a metamodel): 2 kinds of thing, 1 fact, 1 constraint
  
  Sound.
  $ transform check beds.model
  beds (a model of beds): 6 things, 4 facts
  
  Does not hold (1)
    - "a crop alone in its bed is Garlic" fails where {b} is "South" and {c} is "Peas": this must hold: the name of "Peas" is "Garlic".
  
  Not a valid model of beds.
  [1]
