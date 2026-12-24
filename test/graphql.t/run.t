The second transformation, applied to the library's data model, makes the GraphQL
schema of docs/proposal.md, 7.5, but for what things are called.

  $ cp ../../examples/library/*.domain ../../examples/library/*.transform .
  $ E=../../examples/library
  $ transform check ../../metamodels/graphql-schema.domain
  graphql-schema (a metamodel): 2 kinds of thing, 5 facts, 6 constraints
  
  Sound.
  $ transform check graphql-from-records.transform
  graphql from records (a transformation from data-model to graphql-schema): 2 choices, 1 definition, 3 requirements, 5 rules
  
  Sound.
  $ transform check $E/library-graphql.model
  library graphql (a model of graphql-schema): 30 things, 76 facts
  
  Valid: every limit and all 6 constraints of graphql-schema hold.
  $ transform apply $E/library-graphql.apply > graphql.model
  $ transform check graphql.model
  library records (a model of graphql-schema): 30 things, 76 facts
  
  Valid: every limit and all 6 constraints of graphql-schema hold.
  $ transform same graphql.model $E/library-graphql.model
  The same, but for what things are called here.

One transformation after the other: from the domain, by way of the data model.

  $ transform apply $E/library-records.apply > made.model
  $ transform apply chain.apply > chained.model
  $ transform check chained.model
  library (a model of graphql-schema): 22 things, 44 facts
  
  Valid: every limit and all 6 constraints of graphql-schema hold.
  $ grep "other end" chained.model
  #   the pointer of {copy} is a copy of {title} is seen from the other end as "copies"
  #   the part for copy of {copy} is lent to {member} is seen from the other end as "loan"
    the other end of the pointer of {copy} is a copy of {title} named "copies"
    the other end of the part for copy of {copy} is lent to {member} named "loan"
    the other end of the pointer of {copy} is a copy of {title} is in the type of the record of title
    the other end of the pointer of {copy} is a copy of {title} leads to the type of the record of copy
    the other end of the pointer of {copy} is a copy of {title} is a list
    the other end of the pointer of {copy} is a copy of {title} is required
    the other end of the part for copy of {copy} is lent to {member} is in the type of the record of copy
    the other end of the part for copy of {copy} is lent to {member} leads to the type of the record for {copy} is lent to {member}

Faults in definitions: one uses only those above it.

  $ transform check broken-defines.transform
  faults in definitions (a transformation from data-model to graphql-schema): 1 choice, 3 definitions, 0 requirements, 0 rules
  
  Problems (4)
    - A definition uses only those above it, and not itself. [line 10]
    - A definition uses only those above it, and not itself. [line 13]
    - "{f} is strange" is not a fact of data-model or a comparison. [line 16]
    - This and what follows were not read, because of the problems above. [line 18]
  
  Not sound: 4 problems to fix.
  [1]
  $ transform check broken-facts.transform
  faults in what is defined (a transformation from data-model to graphql-schema): 1 choice, 0 requirements, 0 rules
  
  Problems (6)
    - "{f: field} is hidden" reads the same as a fact of data-model or a choice. Reword it. [line 8]
    - "{f: field} may be missing" reads the same as a fact of data-model or a choice. Reword it. [line 11]
    - {number} is a kind of value. A definition is worked out for each thing of the input, or each few of them. [line 14]
    - A definition has no limit: it holds when its conditions do. Put what must be so under `requires:`. [line 17]
    - "{f: field} is nothing much" does not say when it holds. Add `when:`. [line 21]
    - This and what follows were not read, because of the problems above. [line 24]
  
  Not sound: 6 problems to fix.
  [1]
  $ transform check broken-styles.transform
  faults in styles (a transformation from data-model to graphql-schema): 0 choices, 0 requirements, 2 rules
  
  Problems (2)
    - In `named: the name of {r} in SHOUTING`: This is not a name. A name is a text in double quotes, `the name of {k}`, a text found under `when:`, as {n}, or several of these one after another. It can end with a style: `in camelCase`, `in PascalCase` or `in snake_case`. [line 6]
    - In `named: {r} in camelCase`: Nothing here is called {r}. Nothing has a name here yet. [line 8]
  
  Not sound: 2 problems to fix.
  [1]

Two names that a style makes one, and a name with nothing to make one of.

  $ transform apply shelf.apply
  graphql from records applied to shelf
  
  What it makes is not a valid model of graphql-schema (1)
    - "field names differ within a type" fails where {a} is "the field of book / title", {b} is "the field of book / title again" and {t} is "the type of book" (and the other way round): this must hold: the name of "the field of book / title" is not the name of "the field of book / title again".
  
  Nothing is made. The input and the choices met every requirement of graphql from records, so it lacks one that would have caught this.
  [1]
  $ transform apply marks.apply
  graphql from records applied to marks
  
  Cannot be made (1)
    - The name "!?" has no letter or digit to make a name of. [line 44]
  
  Nothing is made. The input and the choices met every requirement of graphql from records, so it lacks one that would have caught this.
  [1]

A requirement that is not met, and a defined fact stated as a choice.

  $ transform apply unlisted.apply
  graphql from records applied to shelf
  
  Requirements not met (2)
    - "only a pointer is seen from the other end" fails where {f} is "book / title" and {n} is "titled": this must hold: "book / title" points to some {record type}.
    - "some record type is listed" fails: this must hold: some {record type} is listed as some {text}.
  
  Not applied.
  [1]
  $ transform apply stated.apply
  graphql from records applied to shelf
  
  Problems (1)
    - "something other than page / book identifies its record" is not a fact of the choices of graphql from records. Closest: `{f: field} is seen from the other end as {text}`. [line 5]
  
  Not applied.
  [1]

A definition that rests on a choice: the explanation goes back to the choice.

  $ transform apply notes.apply
  notes applied to shelf
  
  Cannot be made (1)
    - "the field of book / title" speaks of "the type of book", which is not made: the conditions of the rule on line 16 do not hold. [line 23]
  
  The choices behind it (2)
    - "the field of book / title": Nothing is chosen for `book / title is hidden`.
    - "the type of book": It rests on `book / title again is hidden`.
  
  Nothing is made. The input and the choices met every requirement of notes, so it lacks one that would have caught this.
  [1]
