The library's GraphQL schema, parsed from the text written by hand, is the model
that the text was set down as. Printed, it is the same text again.

  $ E=../../examples/library
  $ transform parse $E/library.graphql graphql > library.model
  $ sed -n 1,20p library.model
  model: library
  metamodel: graphql-schema
  
  object types:
    Member
    Title
    Copy
    Loan
    Hold
    Reminder
    Query
  
  fields:
    Member / name named "name"
    Member / setAside named "setAside"
    Member / loans named "loans"
    Member / holds named "holds"
    Member / reminders named "reminders"
    Title / name named "name"
    Title / copies named "copies"
  $ transform check library.model
  library (a model of graphql-schema): 30 things, 76 facts
  
  Valid: every limit and all 6 constraints of graphql-schema hold.
  $ transform same library.model $E/library-graphql.model
  The same, but for what things are called here.
  $ transform print library.model graphql | diff - $E/library.graphql

Laid out in any way that the grammar passes over, it is one schema.

  $ transform parse messy.graphql graphql > messy.model
  $ transform print messy.model graphql | diff - tidy.graphql

A grammar beside the text.

  $ transform parse today.menu menu | tee today.model
  model: today
  metamodel: menu
  
  dishs:
    Soup
    Curry
  
  sauces:
    Mint
    Lime
  
  facts:
    Soup costs 4.5
    Curry costs 9
    Curry comes with Mint
    Curry is hot
  $ transform same today.model good.model
  The same, but for what things are called here.
  $ transform parse wrong.menu menu
  wrong.menu cannot be read.
    Here there is "nine", where the grammar has a number. [line 3]
  [2]

What the grammar does not have: arguments, a list whose items may be null, an
enum; a text that is cut short; two words run together; and nothing at all.

  $ transform parse arguments.graphql graphql
  arguments.graphql cannot be read.
    Here there is "(", where the grammar has ":". [line 2]
  [2]
  $ transform parse nullable.graphql graphql
  nullable.graphql cannot be read.
    Here there is "]", where the grammar has "!". [line 2]
  [2]
  $ transform parse enum.graphql graphql
  enum.graphql cannot be read.
    Here there is "enum", where the grammar has "type" or the end. [line 5]
  [2]
  $ transform parse cut-short.graphql graphql
  cut-short.graphql cannot be read.
    Here the text ends, where the grammar has "!", the name of a field or "}". [line 3]
  [2]
  $ transform parse run-together.graphql graphql
  run-together.graphql cannot be read.
    Here there is "typeQuery", where the grammar has "type" or the end. [line 1]
  [2]
  $ transform parse empty.graphql graphql
  empty.graphql as graphql
  
  Does not hold (1)
    - "there is a query type" fails: this must hold: some {f: field} is in some {t: object type}; and the name of {t} is "Query".
  
  Not a valid model of graphql-schema.
  [1]

Names that are not the name of one thing, and a text that fits but does not say
a valid model.

  $ transform parse names.graphql graphql
  names.graphql as graphql
  
  Problems (3)
    - "Shelf" is not the name of an object type in this text. [line 2]
    - "Bok" is not the name of an object type in this text. [line 3]
    - "Book" is the name of 2 object types in this text. [line 12]
  
  Not a valid model of graphql-schema.
  [1]
  $ transform parse no-query.graphql graphql
  no-query.graphql as graphql
  
  Does not hold (2)
    - "field names differ within a type" fails where {a} is "Shelf / width", {b} is "Shelf / width (2)" and {t} is "Shelf" (and the other way round): this must hold: the name of "Shelf / width" is not the name of "Shelf / width (2)".
    - "there is a query type" fails: this must hold: some {f: field} is in some {t: object type}; and the name of {t} is "Query".
  
  Not a valid model of graphql-schema.
  [1]

A text that would be parsed as another model is not printed.

  $ transform check run-on.grammar
  run-on (a grammar of menu): 2 parts
  
  Sound.
  $ transform print plain-words.model run-on
  Mint: Soup with Mint Curry hot
  $ transform print tricky.model run-on
  plain words as run-on
  
  Cannot be printed (1)
    - The text does not say this model to one who parses it with the same grammar. It would be parsed as another model. The text is:
  
  Mint: Soup with Mint Curry hot
  
  [1]

A grammar that could not be parsed by.

  $ transform check tight.grammar
  tight (a grammar of menu): 1 part
  
  Problems (1)
    - A grammar has `skip: spaces, line ends`, and more if need be. Printing lays a text out with them, and parsing passes over them. [line 1]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform parse today.menu tight | head -1
  today.menu is not parsed, because the grammar is not sound.
  $ transform parse absent.menu menu
  absent.menu cannot be read.
    absent.menu: No such file or directory
  [2]
