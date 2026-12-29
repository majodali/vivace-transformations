A grammar in which things are named again where they are not written: books by the
shelf that they are on.

  $ transform check shop.grammar
  shop (a grammar of shop): 4 parts
  
  Sound.
  $ transform print good.model shop | tee good.shop
  shelf north
    emma
    ulysses
  ;
  shelf south
    emma
    dracula
    dear: emma, dracula
  ;
  shelf empty;
  
  note emma on south
  note emma on north re ulysses
  $ transform parse good.shop shop > back.model
  $ transform same good.model back.model
  The same, but for what things are called here.

Capitals, comments and any layout.

  $ transform parse capitals.shop shop > capitals.model
  $ transform same good.model capitals.model
  The same, but for what things are called here.
  $ transform print capitals.model shop | diff - good.shop

Where a name could be that of two things, nothing is printed, unless the facts tell.

  $ transform print two-shelves.model shop
  two shelves as shop
  
  Cannot be printed (2)
    - Two books are named "emma", and the text speaks of one of them by that name alone.
    - Two shelves are named "north", and the text speaks of one of them by that name alone.
  [1]
  $ transform print one-dracula.model shop
  shelf north
    emma
  ;
  shelf north
    emma
    dracula
  ;
  
  note dracula on north
  $ transform parse unclear.shop shop
  unclear.shop as shop
  
  Problems (2)
    - "emma" could be any of 2 books here: "north (2) / emma" and "north / emma". [line 3]
    - "north" could be any of 2 shelves here: "north" and "north (2)". [line 3]
  
  Not a valid model of shop.
  [1]

A name that is a word of the grammar's own, and one in capitals.

  $ transform print taken.model shop
  taken as shop
  
  Cannot be printed (2)
    - The book "Ulysses" has a name that shop cannot write. A name is small letters.
    - The book "note" has a name that shop keeps for itself. Give it another.
  [1]
  $ transform parse word.shop shop
  word.shop cannot be read.
    Here there is "note", a word that no name can be, where the grammar has the name of a book, "dear:" or ";". [line 3]
  [2]

Names that find nothing.

  $ transform parse wrong.shop shop
  wrong.shop as shop
  
  Problems (3)
    - The text does not say that "dracula" is on "north". [line 7]
    - "east" is not the name of a shelf in this text. [line 8]
    - "carol" is not the name of a book in this text. [line 9]
  
  Not a valid model of shop.
  [1]

Faults in a grammar.

  $ transform check broken.grammar
  broken (a grammar of shop): 3 parts
  
  Problems (7)
    - With `in any case`, a name is read in small letters, so a capital in one would be lost. Say `small letters` where `name:` says "letters". [line 1]
    - I can't read "note". `but not:` lists the words that no name can be, in double quotes: `"order", "table"`. [line 6]
    - Nothing belongs under this line. [line 12]
    - How `each` is laid out goes before its colon: `each {f: field}, on a line of its own: ...`. [line 13]
    - With `where:`, `each` names again what is written elsewhere. Write `the name of {b}` here, or a value that a `where:` finds it by. [line 18]
    - What a `where:` finds something by is a plain fact. A denial, a comparison, `some` and `only` belong in a transformation. [line 22]
    - A grammar runs both ways, so a condition is a plain fact that parsing can state, of things and values named before or on the line above. A denial, a comparison, `some`, `only` and new names belong in a transformation. [line 23]
  
  Not sound: 7 problems to fix.
  [1]
  $ transform check circle.grammar
  circle (a grammar of shop): 2 parts
  
  Problems (3)
    - What this line says, `{book} is dear`, is needed to find what it names. A `where:` is a fact that can be known before. [line 11]
    - What this line says, `{book} is on {shelf}`, is needed to find what it names. A `where:` is a fact that can be known before. [line 15]
    - What this line says, `{note} answers {b: book}`, is needed to find what it names. A `where:` is a fact that can be known before. [line 19]
  
  Not sound: 3 problems to fix.
  [1]
  $ transform check lossy.grammar
  lossy (a grammar of shop): 2 parts
  
  Problems (1)
    - No `each` writes the books of shop. [line 7]
  
  Not sound: 1 problem to fix.
  [1]

What a line finds and says, but does not write, has to be one thing as well.

  $ transform check found.grammar
  found (a grammar of shop): 4 parts
  
  Sound.
  $ echo 'shelf north emma, dracula!, . note beside emma' > one.shop
  $ transform parse one.shop found | tee one.model | sed -n '/facts/,$p'
  facts:
    north / emma is on north
    north / dracula is dear
    north / dracula is on north
    note 1 is about north / emma
    note 1 answers north / dracula
  $ transform print one.model found
  shelf north emma, dracula!, . note beside emma
  $ echo 'shelf north emma!, dracula!, . note beside emma' > two.shop
  $ transform parse two.shop found
  two.shop as found
  
  Problems (1)
    - {t} could be any of 2 here: "north / dracula" and "north / emma". [line 1]
  
  Not a valid model of shop.
  [1]
  $ sed 's/^model: .*/model: both/; $a\  north / emma is dear' one.model > both.model
  $ transform print both.model found
  both as found
  
  Cannot be printed (1)
    - The text does not say this model to one who parses it with the same grammar. {t} could be any of 2 here: "north / dracula" and "north / emma". [line 1] The text is:
  
  shelf north emma!, dracula!, . note beside emma
  
  [1]

A list that names again with nothing more to say, a name in double quotes, and a value
beside a name.

  $ transform check store.grammar
  store (a grammar of store): 4 parts
  
  Sound.
  $ transform print jars.model store | tee jars.store
  crate "left": plum small, fig large
    all: "plum" "fig"
    labels: plum="Plum, 1999"
  ;
  crate "right": plum large
    all: "plum"
    labels: plum="no"
  ;
  $ transform parse jars.store store > jars-back.model
  $ transform same jars.model jars-back.model
  The same, but for what things are called here.
  $ transform parse mixed.store store
  mixed.store as store
  
  Problems (1)
    - The text does not say that "fig" is in "left". [line 3]
  
  Not a valid model of store.
  [1]
  $ transform print two-labels.model store
  two labels as store
  
  Cannot be printed (1)
    - There is room for one, and the facts give 2, where line 21 of store writes the jar "a".
  [1]

A value, and not another thing.

  $ transform check part.grammar
  part (a grammar of store): 1 part
  
  Problems (1)
    - `each` names one thing. Name others in the part it writes. [line 8]
  
  Not sound: 1 problem to fix.
  [1]

A part beside a name that is written again, and a thing that is found by a value.

  $ transform check shed.grammar
  shed (a grammar of shed): 6 parts
  
  Sound.
  $ transform print tools.model shed | tee tools.shed
  rack left: saw "1", drill "2"
    sorts: by hand saw, driven broken drill
    lent: "1"
  ;
  rack right: saw "1"
    sorts: driven broken saw
    lent:
  ;
  $ transform parse tools.shed shed > tools-back.model
  $ transform same tools.model tools-back.model
  The same, but for what things are called here.
  $ transform parse wrong.shed shed
  wrong.shed as shed
  
  Problems (1)
    - The text does not say that {t} has the tag "3". [line 3]
  
  Not a valid model of shed.
  [1]
  $ transform print one-tag.model shed
  one tag as shed
  
  Cannot be printed (1)
    - The text does not say this model to one who parses it with the same grammar. {t} could be any of 2 here: "left / drill" and "left / saw". [line 3] The text is:
  
  rack left: saw "1", drill "1"
    sorts: by hand saw, driven broken drill
    lent: "1"
  ;
  rack right: saw "1"
    sorts: driven broken saw
    lent:
  ;
  
  [1]

What cannot stand there, or is needed before it is known.

  $ transform check beside.grammar
  beside (a grammar of shed): 6 parts
  
  Problems (3)
    - What this line says, `{tool} is broken`, is needed to find what it names. A `where:` is a fact that can be known before. [line 16]
    - "the sort of {t: tool}" stands beside a name that is written again, so it does not write that name too, and has no `each` and no `where:`. [line 19]
    - "the rest of {t: tool}" stands beside a name that is written again, so it does not write that name too, and has no `each` and no `where:`. [line 27]
  
  Not sound: 3 problems to fix.
  [1]
