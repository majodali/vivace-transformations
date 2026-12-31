Things of several kinds that stand mixed, and names in double quotes (docs/proposal.md, 21.5).

  $ transform check garden.grammar
  garden (a grammar of garden): 3 parts
  
  Sound.
  $ transform parse mixed.garden garden | tee mixed.model
  model: mixed
  metamodel: garden
  
  beds:
    roses
    herbs
  
  plants:
    mint
    row
    rue
  
  paths:
    path 1
    path 2
  
  facts:
    path 1 leads to herbs
    mint is in herbs
    path 2 leads to roses
    row is in roses
    row is tall
    rue is in herbs

Printing writes one kind after the other, and no quotes.

  $ transform print mixed.model garden | tee sorted.garden
  bed roses;
  bed herbs;
  path to herbs;
  path to roses;
  plant mint in herbs;
  plant row in roses tall;
  plant rue in herbs;
  $ transform parse sorted.garden garden > sorted.model
  $ transform same mixed.model sorted.model
  The same, but for what things are called here.

One kind alone, and none.

  $ echo 'bed a; bed b;' > one.garden
  $ transform parse one.garden garden > one.model
  $ transform print one.model garden
  bed a;
  bed b;
  $ echo '' > none.garden
  $ transform parse none.garden garden
  model: none
  metamodel: garden

What does not fit. In quotes, a capital is not read as a small letter.

  $ try() { echo "$1" > x.garden; transform parse x.garden garden; }
  $ try 'bed "Herbs";'
  x.garden cannot be read.
    Here there is "Herbs" in double quotes, which is no name here, where the grammar has the name of a bed. [line 1]
  [2]
  $ try 'bed "bed";'
  x.garden cannot be read.
    Here there is "bed" in double quotes, a word that no name can be, where the grammar has the name of a bed. [line 1]
  [2]
  $ try 'bed "a b";'
  x.garden cannot be read.
    Here there is "a b" in double quotes, which is no name here, where the grammar has the name of a bed. [line 1]
  [2]
  $ try 'bed "";'
  x.garden cannot be read.
    Here there is "" in double quotes, which is no name here, where the grammar has the name of a bed. [line 1]
  [2]
  $ try 'bed "a;'
  x.garden cannot be read.
    Here there is """, where the grammar has the name of a bed. [line 1]
  [2]
  $ try '"bed" a;'
  x.garden cannot be read.
    Here there is "bed" in double quotes, a word that no name can be, where the grammar has "bed", "path", "plant" or the end. [line 1]
  [2]
  $ try 'bed a; "a";'
  x.garden cannot be read.
    Here there is "a" in double quotes, where the grammar has "bed", "path", "plant" or the end. [line 1]
  [2]
  $ try 'bed a; pond b;'
  x.garden cannot be read.
    Here there is "pond", where the grammar has "bed", "path", "plant" or the end. [line 1]
  [2]
  $ try 'plant p in b;'
  x.garden as garden
  
  Problems (1)
    - "b" is not the name of a bed in this text. [line 1]
  
  Not a valid model of garden.
  [1]

Without that line, no name is in quotes.

  $ sed '/or in double/d' garden.grammar > bare.grammar
  $ transform parse mixed.garden bare
  mixed.garden cannot be read.
    Here there is """, where the grammar has the name of a bed. [line 3]
  [2]

With things between, on lines of their own, and in a part of a thing.

  $ cat > inner.grammar <<'E2'
  > grammar: inner
  > of: garden
  > words:
  >   name: small letters
  >   but not: "path", "tall"
  > skip: spaces, line ends
  > text:
  >   the garden:
  >     each {b: bed}: the bed {b}
  >   the bed {b: bed}:
  >     "bed " the name of {b} " {"
  >     in any order, on a line of its own, with "," between:
  >       each {p: plant}: the name of {p} the height of {p}
  >         when: {p} is in {b}
  >       each {w: path}: "path"
  >         when: {w} leads to {b}
  >     "}"
  >   the height of {p: plant}:
  >     maybe: " tall"
  >       when: {p} is tall
  > E2
  $ transform check inner.grammar
  inner (a grammar of garden): 3 parts
  
  Sound.
  $ transform print mixed.model inner
  bed roses {
    row tall,
    path
  }bed herbs {
    mint,
    rue,
    path
  }
  $ echo 'bed a { x, path, y tall, path } bed b {path}' > in.garden
  $ transform parse in.garden inner > in.model
  $ transform print in.model inner
  bed a {
    x,
    y tall,
    path,
    path
  }bed b {
    path
  }
  $ for t in 'x path' 'x,' ', x'; do echo "bed a { $t }" > x.garden; transform parse x.garden inner; done
  x.garden cannot be read.
    Here there is "path", a word that no name can be, where the grammar has "tall", "," or "}". [line 1]
  x.garden cannot be read.
    Here there is "}", where the grammar has the name of a plant or "path". [line 1]
  x.garden cannot be read.
    Here there is ",", where the grammar has the name of a plant, "path" or "}". [line 1]
  [2]

Grammars that use them wrongly.

  $ wrong() { sed "$1" garden.grammar > wrong.grammar; transform check wrong.grammar | grep '^  - '; }
  $ wrong 's/  or in double quotes/  or in double quotes\n  or in double quotes/'
    - `or in double quotes:` is said twice. It is said once. [line 8]
  $ wrong 's/  or in double quotes/  or in quotes/'
    - Under `words:` there is `name:`, which says what a name can be. There can also be `in any case`, `or in double quotes`, with or without `where needed`, and `but not:`. [line 7]
  $ wrong 's/"bed " the name of {b}/"bed " the name of {b} in double quotes/'
    - With `or in double quotes`, a name can be in them wherever it stands. Take this out, or `in double quotes` after `the name of`. [line 7]
  $ wrong 's/order, with a line end between/order, one after the other/'
    - I can't read this line. It is `in any order`, laid out as an `each` is, and a colon: `in any order, with a blank line between:`. [line 14]
  $ wrong '/each {w: path}/d; /each {p: plant}/d'
    - `in any order:` has two or more lines under it that begin with `each`. [line 14]
  $ wrong 's/each {w: path}:/each {w: path}, with "," between:/'
    - How these are laid out is said once, for all of them: `in any order, with a blank line between:`. [line 16]
  $ wrong 's/      each {w: path}: the path {w}/      "path"/'
    - Under `in any order:` there are lines that begin with `each`. [line 16]
  $ wrong 's/      each {w: path}: the path {w}/&\n      each {b: bed}: the name of {b}\n        where: {w: path} leads to {b}/'
    - What is written under `in any order:` is written here first. What a `where:` finds, and so is named again, does not belong here. [line 17]

A thing is written once, also where its kind stands twice.

  $ sed 's/      each {w: path}: the path {w}/&\n      each {q: plant}: the plant {q}/' garden.grammar > double.grammar
  $ transform print mixed.model double
  mixed as garden
  
  Cannot be printed (3)
    - The plant "mint" would be written twice, and be two things when parsed.
    - The plant "row" would be written twice, and be two things when parsed.
    - The plant "rue" would be written twice, and be two things when parsed.
  [1]
