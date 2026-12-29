A transformation with two inputs, of different metamodels. Each kind of the inputs has a
word before it, and the facts keep their words.

  $ transform check notes-for-the-week.transform
  notes for the week (a transformation from grown garden and sold shop to notes): 2 choices, 1 definition, 1 requirement, 1 rule
  
  Sound.
  $ transform apply week.apply
  # Made by applying notes for the week to green and corner.
  # The choices:
  #   bean is what we call bean
  #   pea is what we call pea
  
  model: green and corner
  metamodel: notes
  
  notes:
    the note on bean from bean
    the note on pea from pea
  
  facts:
    the note on bean from bean is about "bean"
    the note on bean from bean says "pick the runner bean of North"
    the note on pea from pea is about "pea"
    the note on pea from pea says "pick the pea of South"
    the note on pea from pea is late

Things of the two can be called the same here. The kinds of a line tell them apart, also
beneath a thing.

  $ cat > beneath.apply <<EOF
  > apply: notes for the week
  > to:
  >   sold: corner
  >   grown: green
  > choices:
  >   bean is what we call pea
  >   North:
  >     it is left alone
  > EOF
  $ transform apply beneath.apply
  # Made by applying notes for the week to green and corner.
  # The choices:
  #   bean is what we call pea
  #   North is left alone
  
  model: green and corner
  metamodel: notes
  
  notes:
    the note on bean from pea
  
  facts:
    the note on bean from pea is about "bean"
    the note on bean from pea says "pick the pea of South"
    the note on bean from pea is late

What the choices lack, and a choice that the kinds do not fit.

  $ sed '/^choices/,$d' week.apply > none.apply
  $ transform apply none.apply
  notes for the week applied to green and corner
  
  Requirements not met (1)
    - "what is on a shelf is grown" fails where {s} is "bean" and {h} is "North": one of these must hold: "bean" is what we call some {grown crop}; or "bean" is some {grown crop} by its name.
  
  Not applied.
  [1]
  $ sed 's/pea is what we call pea/South is what we call pea/' week.apply > misfit.apply
  $ transform apply misfit.apply
  notes for the week applied to green and corner
  
  Problems (1)
    - In "South is what we call pea": "South" is not one of this model's sold crops (bean, pea). [line 7]
  
  Not applied.
  [1]

Each input is valid by itself, before anything else.

  $ sed '/pea is ripe/d' green.model > unripe.model
  $ sed 's/green/unripe/' week.apply > unripe.apply
  $ transform apply unripe.apply
  unripe.apply is not applied, because its input is not valid.
  
  green (a model of garden): 4 things, 4 facts
  
  Does not hold (1)
    - "what is sown is ripe some time" fails where {c} is "pea" and {b} is "South": this must hold: "pea" is ripe in some {season}.
  
  Not a valid model of garden.
  [1]
  $ sed 's/green/corner/' week.apply > mixed.apply
  $ transform apply mixed.apply
  mixed.apply is not applied: ./corner.model is a model of shop, and the transformation is from garden.
  [1]

One input where there are two, two where there is one, and other words.

  $ sed '/^to:/,/sold:/d' week.apply > rest
  $ (echo 'to: green'; cat rest) > single.apply
  $ (echo 'to:'; echo '  grown: green'; cat rest) > half.apply
  $ (echo 'to:'; echo '  grown: green'; echo '  bought: corner'; cat rest) > other.apply
  $ for f in single half other; do transform apply $f.apply; done
  single.apply cannot be read.
    The transformation has two inputs. Give both under `to:`, as `grown: NAME` and `sold: NAME`. [line 1]
  half.apply cannot be read.
    Two inputs go under `to:`, not 1. One is written on the line itself: `to: NAME`. [line 1]
  other.apply cannot be read.
    The inputs of the transformation are called "grown" and "sold". [line 1]
  [2]
  $ sed '/^from:/,/sold:/d; s/^to: notes/from: garden\nto: notes/' notes-for-the-week.transform > one.transform
  $ sed 's/notes for the week/one/' week.apply > one.apply
  $ sed -i '/^choices/,$d' one.transform
  $ cat >> one.transform <<EOF
  > rules:
  >   the note on {c: crop}: a note
  >     so that:
  >       it is about the name of {c}
  >       it says "pick"
  > EOF
  $ sed -i '/^choices/,$d' one.apply
  $ transform apply one.apply
  one.apply cannot be read.
    The transformation has one input. Give it as `to: NAME`. [line 2]
  [2]

Words that will not do.

  $ for s in 's/  sold: shop/  grown: shop/' 's/  sold: shop/  sold by us: shop/' 's/  sold: shop/  shop/' '/  sold: shop/d'; do
  >   sed "$s" notes-for-the-week.transform > bad.transform; transform check bad.transform; done
  bad.transform cannot be read.
    Both inputs are called "grown". [line 3]
  bad.transform cannot be read.
    "sold by us" is not one word of letters. The word is put before the kinds of its input, as in `{old bed}`. [line 5]
  bad.transform cannot be read.
    I can't read "shop". Under `from:` goes a word for each input, and its name: `old: NAME`. [line 5]
  bad.transform cannot be read.
    Two inputs go under `from:`, not 1. One is written on the line itself: `from: NAME`. [line 3]
  [2]

Two inputs share their kinds of value, so one name has the same words in both.

  $ sed -i 's/summer, spring, autumn/summer, winter/' shop.domain
  $ transform check notes-for-the-week.transform
  notes-for-the-week.transform cannot be read.
    "season" is a kind of value in both garden and shop, with other words in each. Two inputs share their kinds of value. [line 3]
  [2]

Texts written in single quotes, and as names. A name goes on from the text before it.

  $ transform check said.grammar
  said (a grammar of said): 2 parts
  
  Sound.
  $ transform print good.model said > good.said
  $ cat good.said
  dish soup as 'the chef''s own -- hot \ ''fresh''' in box_s1 for 4.5, once broth;
  dish pie as '' in box_p for 3;
  $ transform parse good.said said > back.model
  $ transform same good.model back.model
  The same, but for what things are called here.
  $ tr a-z A-Z < good.said | sed 's/AS .* IN/as '"'x'"' in/' > loud.said
  $ transform parse loud.said said
  model: loud
  metamodel: said
  
  dishes:
    soup
    pie
  
  facts:
    soup is told as "x"
    soup is kept under "s1"
    soup costs 4.5
    soup was "broth"
    pie is told as "x"
    pie is kept under "p"
    pie costs 3

A text that is no name, one that is kept, and a name that is not a text.

  $ sed 's/"broth"/"old broth"/; s/"p"/"menu"/; s/"s1"/""/' good.model > names.model
  $ transform print names.model said
  good as said
  
  Cannot be printed (3)
    - The text "" is written as a name, and is not one. A name in said is a small letter or "_", then small letters, digits or "_".
    - The text "old broth" is written as a name, and is not one. A name in said is a small letter or "_", then small letters, digits or "_".
    - The text "menu" is written as a name, and is a word that said keeps for itself.
  [1]
  $ sed 's/{t: text} in single/{d} in single/' said.grammar > thing.grammar
  $ transform check thing.grammar
  said (a grammar of said): 2 parts
  
  Problems (1)
    - {d} is a dish. Write `the name of {d}`, or a part that writes it. [line 12]
  
  Not sound: 1 problem to fix.
  [1]
  $ sed 's/{n: number}/{n: number} as a name/' said.grammar > number.grammar
  $ transform check number.grammar
  said (a grammar of said): 2 parts
  
  Problems (1)
    - {n} is a number. Only a text is written as a name. [line 12]
  
  Not sound: 1 problem to fix.
  [1]

What does not fit when it is parsed.

  $ parse() { printf '%s\n' "$1" > x.said; transform parse x.said said; }
  $ parse "dish soup as 'the chef's' in box_s for 4;"
  x.said cannot be read.
    Here there is "s", where the grammar has "in". [line 1]
  [2]
  $ parse "dish soup as 'the chef"
  x.said cannot be read.
    This text is not closed. [line 1]
  [2]
  $ parse "dish soup as 'a \"hot\" one' in box_s for 4;"
  x.said cannot be read.
    This text has a double quote, a line end or another control character in it, and a text of a model cannot hold one yet. [line 1]
  [2]
  $ parse "dish soup as \"hot\" in box_s for 4;"
  x.said cannot be read.
    Here there is """, where the grammar has a text in single quotes. [line 1]
  [2]
  $ parse "dish soup as 'hot' in box_ s for 4;"
  x.said cannot be read.
    Here there is "box_", where the grammar has "box_" and a name right after it. [line 1]
  [2]
  $ parse "dish soup as 'hot' in box_s for 4, once menu;"
  x.said cannot be read.
    Here there is "menu", a word that no name can be, where the grammar has a name. [line 1]
  [2]
