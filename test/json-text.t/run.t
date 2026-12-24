The library's JSON Schema, printed from its JSON model: the text written by hand.
Parsed, that text is the model again.

  $ E=../../examples/library
  $ transform check ../../grammars/json.grammar
  json (a grammar of json): 5 parts
  
  Sound.
  $ transform print $E/library-json.model json | diff - $E/library.schema.json
  $ transform parse $E/library.schema.json json > back.model
  $ transform same back.model $E/library-json.model
  The same, but for what things are called here.

All the way from the data model.

  $ cp $E/*.transform $E/library-records.model $E/library-json.apply .
  $ transform apply $E/library-json-schema.apply > library-json-schema.model
  $ transform apply library-json.apply > made.model
  $ transform print made.model json | diff - $E/library.schema.json

Any layout, every escape, and numbers to the last figure.

  $ transform parse messy.json json | tee messy.model
  model: messy
  metamodel: json
  
  values:
    value 1
    value 1.1
    value 1.2
    value 1.3
    value 1.3.1
    value 1.3.2
    value 1.3.3
    value 1.3.4
    value 1.3.5
    value 1.3.6
    value 1.3.7
    value 1.3.8
  
  facts:
    value 1.1 is a list
    value 1.1 has the key "a  b"
    value 1.1 is in value 1
    value 1.2 is an object
    value 1.2 has the key "é😀/"
    value 1.2 is in value 1
    value 1.3.1 is true
    value 1.3.1 is in value 1.3
    value 1.3.2 is false
    value 1.3.2 is in value 1.3
    value 1.3.3 is null
    value 1.3.3 is in value 1.3
    value 1.3.4 counts -0.5
    value 1.3.4 is in value 1.3
    value 1.3.5 counts 12345678901234567890
    value 1.3.5 is in value 1.3
    value 1.3.6 counts 0.00001
    value 1.3.6 is in value 1.3
    value 1.3.7 says "# {not} a  comment"
    value 1.3.7 is in value 1.3
    value 1.3.8 says ""
    value 1.3.8 is in value 1.3
    value 1.3 is a list
    value 1.3 has the key "back\slash"
    value 1.3 is in value 1
    value 1 is an object
    value 1 is the whole
  $ transform print messy.model json
  {
    "a  b": [],
    "é😀/": {},
    "back\\slash": [
      true,
      false,
      null,
      -0.5,
      12345678901234567890,
      0.00001,
      "# {not} a  comment",
      ""
    ]
  }

What is not JSON.

  $ for f in empty comma no-quotes open escape half cut word two twice; do echo "-- $f"; transform parse $f.json json; done
  -- empty
  empty.json as json
  
  Does not hold (1)
    - "there is a whole" fails: this must hold: some {value} is the whole.
  
  Not a valid model of json.
  -- comma
  comma.json cannot be read.
    Here there is "]", where the grammar has "{", "[", a text in double quotes, a number, "true", "false" or "null". [line 1]
  -- no-quotes
  no-quotes.json cannot be read.
    Here there is "a", where the grammar has a text in double quotes or "}". [line 1]
  -- open
  open.json cannot be read.
    This text has a line end or another control character in it. JSON writes those with an escape, or it is not closed. [line 1]
  -- escape
  escape.json cannot be read.
    `\x` is not one of JSON's escapes. [line 1]
  -- half
  half.json cannot be read.
    This text has half of a character in two parts (`\ud800`). [line 1]
  -- cut
  cut.json cannot be read.
    Here the text ends, where the grammar has "{", "[", a text in double quotes, a number, "true", "false" or "null". [line 2]
  -- word
  word.json cannot be read.
    Here there is "trueish", where the grammar has "{", "[", a text in double quotes, a number, "true", "false", "null" or "]". [line 1]
  -- two
  two.json as json
  
  Does not hold (1)
    - "there is one whole" fails where {a} is "value 1" and {b} is "value 2" (and the other way round): this must hold: "value 1" is "value 2".
  
  Not a valid model of json.
  -- twice
  twice.json as json
  
  Does not hold (1)
    - "keys differ within an object" fails where {a} is "value 1.1", {b} is "value 1.2", {o} is "value 1" and {k} is "a" (and the other way round): this must hold: "value 1.1" is "value 1.2".
  
  Not a valid model of json.
  [1]

What is JSON, and a model cannot hold yet.

  $ for f in line-end quote exponent; do echo "-- $f"; transform parse $f.json json; done
  -- line-end
  line-end.json cannot be read.
    This text has a double quote, a line end or another control character in it, and a text of a model cannot hold one yet. [line 1]
  -- quote
  quote.json cannot be read.
    This text has a double quote, a line end or another control character in it, and a text of a model cannot hold one yet. [line 1]
  -- exponent
  exponent.json cannot be read.
    Here there is "e5", where the grammar has "," or "]". [line 1]
  [2]

A grammar that comes round to itself, of things with names.

  $ transform check places.grammar
  places (a grammar of places): 3 parts
  
  Sound.
  $ transform print house.model places | tee house.txt
  
    House (Hall (), Kitchen (Larder ()));
    Garden by Kitchen ()
  
  $ transform parse house.txt places > house-back.model
  $ transform same house.model house-back.model
  The same, but for what things are called here.

Ones that might never end: by a fact that can go round, by one fact up and down, and
with no fact at all; and one that parsing would never get past. Only a text is
written in quotes.

  $ transform check sideways.grammar
  sideways (a grammar of places): 2 parts
  
  Problems (1)
    - "the place {p: place}" comes round to itself, and printing might never end. Each turn has to pass one `each {x: ...}` whose `when:` is a fact with `no circles`, from {x} to what the part writes, and the same one every time. [line 10]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform check both-ways.grammar
  both-ways (a grammar of places): 2 parts
  
  Problems (1)
    - "the place {p: place}" comes round to itself, and printing might never end. Each turn has to pass one `each {x: ...}` whose `when:` is a fact with `no circles`, from {x} to what the part writes, and the same one every time. [line 10]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform check level.grammar
  level (a grammar of places): 2 parts
  
  Problems (1)
    - "the place {p: place}" comes round to itself, and printing might never end. Each turn has to pass one `each {x: ...}` whose `when:` is a fact with `no circles`, from {x} to what the part writes, and the same one every time. [line 10]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform check stuck.grammar
  stuck (a grammar of places): 2 parts
  
  Problems (1)
    - "the place {p: place}" begins with itself, so parsing would never get past it. Write something before it. [line 10]
  
  Not sound: 1 problem to fix.
  [1]
  $ transform check quoted.grammar
  quoted (a grammar of json): 2 parts
  
  Problems (1)
    - {n} is a number. Only a text is written in double quotes. [line 11]
  
  Not sound: 1 problem to fix.
  [1]
