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

A name left out of the only place that says so is another model. No parser could tell.

  $ sed 's/dear: emma, dracula/dear: emma/' good.shop > fewer.shop
  $ transform parse fewer.shop shop | grep dear
    south / emma is dear

A name that is there twice, and names in another order than elsewhere.

  $ sed 's/dear: emma, dracula/dear: emma, dracula, emma/' good.shop > twice.shop
  $ transform parse twice.shop shop
  twice.shop as shop
  
  Does not agree with itself (1)
    - One book is here more than once. [line 8]
  [1]
  $ sed 's/dear: emma, dracula/dear: dracula, emma/' good.shop > turned.shop
  $ transform parse turned.shop shop
  turned.shop as shop
  
  Does not agree with itself (1)
    - The books here are not in the order in which they are first written: "south / emma" and "south / dracula". [line 8]
  [1]

A grammar can say that a list has no order.

  $ sed 's/{b: book}, with ", " between/{b: book}, in any order, with ", " between/; s/^grammar: shop/grammar: loose/' shop.grammar > loose.grammar
  $ transform check loose.grammar
  loose (a grammar of shop): 4 parts
  
  Sound.
  $ transform parse turned.shop loose > turned.model
  $ transform same good.model turned.model
  The same, but for what things are called here.
  $ transform parse twice.shop loose
  twice.shop as loose
  
  Does not agree with itself (1)
    - One book is here more than once. [line 8]
  [1]

What is first written has the order that it is written in.

  $ sed 's/{b: book}, on a line/{b: book}, in any order, on a line/' shop.grammar > first.grammar
  $ transform check first.grammar
  shop (a grammar of shop): 4 parts
  
  Problems (1)
    - `in any order` is for what is named again, by a `where:`. What is first written here gives the order. [line 15]
  
  Not sound: 1 problem to fix.
  [1]

A line that is there or not by what is said elsewhere, and a choice between two.

  $ sed '/" on " the name/i\    either: "dear "\n      where: {n} is about {d: book}\n      where: {d} is dear\n    or: "cheap "' shop.grammar | sed 's/^    "note " the name/    "of " the name/; s/^  the note {n: note}:/&\n    "note "/' > marked.grammar
  $ transform check marked.grammar
  shop (a grammar of shop): 4 parts
  
  Sound.
  $ transform print good.model marked | tee good.marked | tail -2
  note dear of emma on south
  note cheap of emma on north re ulysses
  $ sed 's/note dear of emma on south/note cheap of emma on south/' good.marked > cheap.marked
  $ transform parse cheap.marked marked
  cheap.marked as shop
  
  Does not agree with itself (1)
    - Something is left out here. Elsewhere the text says that "note 1" is about "south / emma" and "south / emma" is dear. [line 12]
  [1]
  $ sed '/dear:/d' good.marked > unsaid.marked
  $ transform parse unsaid.marked marked
  unsaid.marked as shop
  
  Problems (1)
    - The text does not say that "south / emma" is dear. [line 11]
  
  Not a valid model of shop.
  [1]

A name that goes on from a text is one word with it: in any case, but with nothing
between the two, and not without a name.

  $ sed 's/"note " the name of {b: book}/"note for_" the name of {b: book}/; s/name: small letters/name: a small letter, then small letters or "_"/' shop.grammar > joined.grammar
  $ transform check joined.grammar
  shop (a grammar of shop): 4 parts
  
  Sound.
  $ transform print good.model joined | tee good.joined | tail -2
  note for_emma on south
  note for_emma on north re ulysses
  $ transform parse good.joined joined > joined.model
  $ transform same good.model joined.model
  The same, but for what things are called here.
  $ sed 's/note for_emma/NOTE For_Emma/' good.joined > loud.joined
  $ transform parse loud.joined joined > loud.model
  $ transform same good.model loud.model
  The same, but for what things are called here.
  $ sed 's/for_emma on south/for_ emma on south/' good.joined > apart.joined
  $ transform parse apart.joined joined
  apart.joined cannot be read.
    Here there is "for_", where the grammar has "for_" and a name right after it. [line 12]
  [2]
  $ sed 's/for_emma on south/for_ on south/' good.joined > nobody.joined
  $ transform parse nobody.joined joined
  nobody.joined cannot be read.
    Here there is "for_", where the grammar has "for_" and a name right after it. [line 12]
  [2]

The name can begin as the text does.

  $ sed 's/emma/for_emma/g' good.joined | sed 's/for_for_emma/for_for_emma/' > twofold.joined
  $ transform parse twofold.joined joined | grep about
    note 1 is about south / for_emma
    note 2 is about north / for_emma

Faults in a grammar.

  $ transform check broken.grammar
  broken (a grammar of shop): 3 parts
  
  Problems (7)
    - With `in any case`, a name is read in small letters, so a capital in one would be lost. Say `small letters` where `name:` says "letters". [line 1]
    - I can't read "note". `but not:` lists the words that no name can be, in double quotes: `"order", "table"`. [line 6]
    - Nothing belongs under this line. [line 12]
    - How `each` is laid out goes before its colon: `each {f: field}, on a line of its own: ...`. [line 13]
    - With `where:`, `each` names again what is written elsewhere. Write `the name of {b}` here, or a value that a `where:` finds it by. Without these it goes by place: then its one `where:` is a fact `in order`, that puts {b} in what was named before. [line 18]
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
