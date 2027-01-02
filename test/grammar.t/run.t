The library's GraphQL schema, printed from the model written by hand: the text of
docs/proposal.md, 7.5.

  $ E=../../examples/library
  $ transform check ../../grammars/graphql.grammar
  graphql (a grammar of graphql-schema): 3 parts
  
  Sound.
  $ transform print $E/library-graphql.model graphql | tee library.graphql
  type Member {
    name: String!
    setAside: [Copy!]!
    loans: [Loan!]!
    holds: [Hold!]!
    reminders: [Reminder!]!
  }
  
  type Title {
    name: String!
    copies: [Copy!]!
    holds: [Hold!]!
  }
  
  type Copy {
    name: String!
    title: Title
    onTheShelf: Boolean!
    setAsideFor: Member
    loan: Loan
    reminders: [Reminder!]!
  }
  
  type Loan {
    copy: Copy!
    member: Member!
  }
  
  type Hold {
    member: Member!
    title: Title!
  }
  
  type Reminder {
    member: Member!
    copy: Copy!
  }
  
  type Query {
    members: [Member!]!
    titles: [Title!]!
    copies: [Copy!]!
  }
  $ diff library.graphql $E/library.graphql

The same text from what the second transformation makes of the data model.

  $ cp $E/*.transform $E/library-records.model .
  $ cp $E/library-graphql.apply .
  $ transform apply library-graphql.apply > made.model
  $ transform print made.model graphql | diff - $E/library.graphql

A small grammar of its own, beside the model.

  $ transform check menu.grammar
  menu (a grammar of menu): 2 parts
  
  Sound.
  $ transform print good.model menu
  Mint, Lime; 
    Soup 4.5
    Curry 9 with Mint (hot)

What cannot be printed: a name that does not fit, one name for two things that
are spoken of by it, no price where one must be, and room for one of two.

  $ transform print bad.model menu
  bad as menu
  
  Cannot be printed (4)
    - There is room for one, and the facts give 2, where line 15 of menu writes the dish "Curry".
    - Two sauces are named "Mint", and the text speaks of one of them by that name alone.
    - The dish "Hot stew" has a name that menu cannot write. A name is letters.
    - Menu has no way to write the dish "Pie": nothing from line 13 holds.
  [1]
  $ transform print clash.model graphql
  clash as graphql
  
  Cannot be printed (1)
    - The object type "on the shelf" has a name that graphql cannot write. A name is a letter or "_", then letters, digits or "_".
  [1]

A text must say the whole model.

  $ transform print plain.model partial
  plain as partial
  
  Cannot be printed (1)
    - The text would not say that Curry costs 9.
  [1]
  $ transform print mild.model partial
  plain as partial
  
  Cannot be printed (1)
    - The text would leave out the dish "Curry".
  [1]

Faults in a grammar.

  $ transform check broken.grammar
  broken (a grammar of menu): 3 parts
  
  Problems (23)
    - A grammar says what a name can be, or a text could not be parsed: under `words:`, `name: a letter, then letters or digits`. [line 1]
    - A grammar has `skip: spaces, line ends`, and more if need be. Printing lays a text out with them, and parsing passes over them. [line 1]
    - I don't understand "colour: red" at the top of a grammar. The top can hold: `grammar:`, `of:`, `about:`, `words:`, `skip:`, `text:`. [line 3]
    - I can't read "runes" as a sort of character. There are letters, small letters, digits, and characters in double quotes: `a letter or "_", then letters, digits or "_"`. [line 5]
    - Under `words:` there is `name:`, which says what a name can be. There can also be `in any case`, `or in double quotes`, with or without `where needed`, and `but not:`. [line 6]
    - I can't read "tabs" as something to skip. There are `spaces`, `line ends`, `commas`, and `"#" to the end of its line`. [line 7]
    - I can't read this line. It is `each {f: field}`, then nothing, `, on a line of its own`, `, with a line end between`, `, with a blank line between`, `, with ", " between` or `, on a line of its own, with "," between`, then a colon and what to write. What is named again can be `, in any order` before these. [line 10]
    - "plate" is not a kind of thing in menu. [line 11]
    - `the sauce {s: sauce}` writes a sauce, and {d} is a dish. [line 12]
    - Nothing here is called {q}. To give a name on this line, add its kind, as in `{x: q}`, and a `when:` that finds it. [line 13]
    - {d} is a dish. Write `the name of {d}`, or a part that writes it. [line 14]
    - `or:` follows `either:`. [line 15]
    - `the name of` is followed by a name in braces: {t}. [line 17]
    - A text in double quotes is not closed, or is empty. [line 18]
    - {n} is a number, a value, and has no name. [line 19]
    - No `when:` under this line finds {s}. [line 21]
    - `maybe:` needs a `when:`, the fact that it says. [line 22]
    - A grammar runs both ways, so a condition is a plain fact that parsing can state, of things and values named before or on the line above. A denial, a comparison, `some`, `only` and new names belong in a transformation. [line 24]
    - In "{d} comes without some {sauce}": A denial of `some {sauce}` can be read two ways: of one of them, or of all. Write the fact itself with `no {sauce}`. [line 26]
    - A grammar runs both ways, so a condition is a plain fact that parsing can state, of things and values named before or on the line above. A denial, a comparison, `some`, `only` and new names belong in a transformation. [line 28]
    - What comes after this is never reached: it has no `when:`, so it always holds. [line 29]
    - I don't understand "if: {d} is hot" here. Only `when:` and `where:` go under this line. [line 31]
    - `either:` has no `or:` after it. [line 32]
  
  Not sound: 23 problems to fix.
  [1]
  $ transform check headings.grammar
  headings (a grammar of menu): 0 parts
  
  Problems (5)
    - The first part writes the whole model, so it has no slot: `the schema:`. [line 7]
    - What the parts say was not read, because of problems in their first lines. [line 7]
    - A part begins with what it writes and a colon: `the type {t: object type}:`. [line 9]
    - A part writes one thing, named at its end: `the type {t: object type}:`. (`the name of` is taken.) [line 11]
    - A part writes one thing, named at its end: `the type {t: object type}:`. (`the name of` is taken.) [line 13]
  
  Not sound: 5 problems to fix.
  [1]
  $ transform check lossy.grammar
  lossy (a grammar of menu): 3 parts
  
  Problems (5)
    - No `each` writes the sauces of menu. [line 7]
    - Nothing says `{dish} comes with {sauce}`, so a text could not say it and parsing would lose it. [line 7]
    - Nothing says `{dish} costs {number}`, so a text could not say it and parsing would lose it. [line 7]
    - The name of each dish is not written, so parsing would lose it. [line 8]
    - "the leftover {d: dish}" comes round to itself, and printing might never end. Each turn has to pass one `each {x: ...}` whose `when:` is a fact with `no circles`, from {x} to what the part writes, and the same one every time. [line 13]
  
  Not sound: 5 problems to fix.
  [1]
  $ transform check nowhere.grammar
  nowhere.grammar cannot be read.
    A grammar names its metamodel: `of: NAME`. [line 1]
  [2]

A grammar that is not sound, of another metamodel, or not there.

  $ transform print good.model lossy
  good.model is not printed, because the grammar is not sound.
  
  lossy (a grammar of menu): 3 parts
  
  Problems (5)
    - No `each` writes the sauces of menu. [line 7]
    - Nothing says `{dish} comes with {sauce}`, so a text could not say it and parsing would lose it. [line 7]
    - Nothing says `{dish} costs {number}`, so a text could not say it and parsing would lose it. [line 7]
    - The name of each dish is not written, so parsing would lose it. [line 8]
    - "the leftover {d: dish}" comes round to itself, and printing might never end. Each turn has to pass one `each {x: ...}` whose `when:` is a fact with `no circles`, from {x} to what the part writes, and the same one every time. [line 13]
  
  Not sound: 5 problems to fix.
  [1]
  $ transform print good.model graphql
  good.model is not printed: it is a model of menu, and graphql is a grammar of graphql-schema.
  [1]
  $ transform print good.model french
  There is no grammar "french": no file ./french.grammar, and the tool carries only graphql, json, sql, sql-change, pg-dump, janusgraph, typescript, ocaml, typescript-types and ocaml-types.
  [2]
