# Reference: metamodels, models, transformations and grammars

A metamodel says what its models are made of and what must hold of them. It is
written as `NAME.domain`. A model is written as `NAME.model` and names its
metamodel: the file `NAME.domain` beside it, or else one that the tool carries
(`domain-model`, `data-model`, `graphql-schema`, `json-schema`, `json`,
`sql-schema`, `sql-change`, `pg-dump`, `graph-schema`, `client` and `types`, from `metamodels/`). A transformation is written as
`NAME.transform` and names two metamodels, found in the same way. A grammar is written
as `NAME.grammar` and names one.

| Command | Does |
|---|---|
| `transform check FILE` | Says what is wrong with a metamodel, a model, a transformation or a grammar |
| `transform describe NAME.domain` | Writes a metamodel as a model of `domain-model` |
| `transform apply NAME.apply` | Applies a transformation, and writes the model it makes |
| `transform print NAME.model GRAMMAR` | Writes a model as text, by `GRAMMAR.grammar` beside it or one that the tool carries (`graphql`, `json`, `sql`, `sql-change`, `pg-dump`, `janusgraph`, `typescript`, `ocaml`, `typescript-types` and `ocaml-types`) |
| `transform parse FILE GRAMMAR` | Reads a text as a model, by the same grammar |
| `transform same A.model B.model` | Says whether two models are the same but for the labels of their things |

The exit code is 0 when the document is sound, the model is made or the two are the
same; 1 when there are problems or differences; and 2 when something cannot
be read.

## A metamodel

The notation is Vivace's, with the additions marked **new**. Indentation shows what
belongs to what, and `#` starts a comment.

| Line | Meaning |
|---|---|
| `domain: NAME` | Its name. Required |
| `about: ...` | What it covers |
| `kinds: bed, person (people)` | The kinds of thing, each with its plural if that is not the name with an s |
| `nameless kinds: note` | **New.** Kinds whose things have no name. A model still calls each something, to speak of it, and `transform same` tells two apart by what is said of them. `the name of` one is refused, and so is `named` |
| `values:` | Kinds of value that are one of a list of words: `size: small, large`. `date`, `number` and `text` are built in |
| `facts:` | The forms of fact, one to a line |
| `must hold:` | **New.** The constraints |

A fact is a sentence with slots: `{field} is in {record type}`. A slot may be named
(**new**): `{a: bed} is next to {b: bed}`. Under a fact:

| Line | Meaning |
|---|---|
| `about: ...` | What it means |
| `not so: ...` | How it is denied. Optional (**new**): `it is not so that ...` always works |
| `at most one {SLOT}` | For the other slots as filled, at most one |
| `exactly one {SLOT}` | **New.** One for every thing in the other slot. The fact has no other slot, or one that is a kind of thing |
| `no circles` | **New.** Following the fact never leads back: not from `a` to `a`, nor by way of others. For a fact with two slots, both for one kind of thing |
| `in order` | **New.** The things in the first slot have an order within the one in the second: that in which the model lists them. For a fact with two slots, both for things, and `exactly one` or `at most one` of the second |
| `called: ...` | Accepted, so that Vivace's documents can be read. Nothing uses it yet |

## Constraints

    must hold:
      field names differ within a record type
        for each: {a: field}, {b: field}, {r: record type}
        when: {a} is in {r}
        when: {b} is in {r}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

| Line | Meaning |
|---|---|
| `for each:` | The things it is about. `{bed}` alone is named `bed` |
| `when:` | A condition. All of them must hold for the constraint to apply |
| `then:` | What must then hold. Several lines hold together, of the same things |
| `either:`, `or:` | In place of `then:`. At least one must hold |
| `not both` | After one `either:` and one `or:`. Exactly one must hold |
| `only one` | **New.** The same after an `either:` and two `or:` or more |

A condition is one of:

| Condition | Example |
|---|---|
| A fact | `{f} is in {r}`, `{f} holds text` |
| A fact of something unnamed | `{f} holds some {simple}`, `no {crop} is sown in {bed}` |
| A fact of one thing and no other | `only {s} is in {f}`: of the slots, only this one is in the fact form |
| A denial | `{crop} is not sown in {bed}`, `it is not so that {f} may be missing` |
| An order | `{a} is listed before {b}`, `{a} is not listed before {b}`: a fact that is `in order` puts both in one thing, and `{a}` comes first |
| A comparison | `{a} is not {b}`, `{n} is at most 3`, `the name of {a} is the name of {b}` |

A line can name what it finds. Under `when:`, `{n: number}` stands for every match.
Under `then:`, `some {f: field}` stands for one that must exist, and later `then:`
lines can speak of `{f}`. A name is given before it is used.

A line with two readings is refused. So are `some` or `only` inside a
denial, and any two of `some`, `no` and `only` together.

## A model

    model: garden plan
    metamodel: garden
    beds: North, South

    facts:
      North is next to South

Things are listed under the plural of their kind, on that line or one to a line
beneath. A thing is spoken of by its label. Its name is the label unless another is
given, so two things can have one name:

    fields:
      copy / title named "title"
      hold / title named "title"

A model is complete: what is not stated is not so. A denial is therefore refused,
since leaving the fact out already says it.

The order in which things are listed says something only where a fact is `in order`. There `transform
same` tells two models apart by it, and shows which thing `is listed before` which.

## A metamodel as a model

A transformation from a domain model takes a `.domain` document as its input.
`transform describe` shows that input: the document's kinds, fact forms and slots as
things, and what it says of them as facts.

- A fact form is called by its sentence, `{copy} is lent to {member}`.
- A slot is called by its name and that sentence,
  `member of {copy} is lent to {member}`. Its own name is `member`. Two slots of one
  name are numbered: `bed 1 of ...`, `bed 2 of ...`.
- `at most one` makes a slot single. `exactly one` makes it single and required.
- Each slot of a sentence comes before each one after it:
  `copy of ... comes before member of ...`.

`domain-model` cannot yet say a domain's constraints, the words of its kinds of
value, `not so:`, `called:`, or `about:` of a fact. The first line of the output counts
those that were left out.

## A transformation

It is read and checked against both metamodels before it is applied. The whole of
the first one is in
[`records-from-facts.transform`](../examples/library/records-from-facts.transform).

| Line | Meaning |
|---|---|
| `transformation: NAME` | Its name. Required |
| `about: ...` | What it does |
| `from: NAME`, `to: NAME` | The input and the output metamodel. Required |
| `values:` | Kinds of value for its choices, written as in a metamodel |
| `choices:` | Facts that whoever applies it settles |
| `defines:` | Facts that follow from the input and the choices |
| `requires:` | Constraints on the input, the choices and the definitions together |
| `rules:` | What it makes. Required |

**Two inputs.** In place of `from: NAME` there can be two, each with a word of letters:

    from:
      old: garden
      new: garden

The word goes before the kinds of its input: `{b: old bed}`, `{new bed}`. Facts keep their
words, and the kinds in their slots say which input is meant: `{c: old crop} is sown in
{b: old bed}`. The two metamodels can be the same or not. They share their kinds of value, so
one that is in both has the same words in each. Each input must be valid by itself.

**Conditions** are those of constraints. They speak of the input, the
choices and the definitions, never of the output. The requirements and rules are read once the lines above them
have no problems.

### Choices

    {f: fact form} is kept as {shape}
      about: A field of the kind it speaks of, or a record of its own.
      exactly one {shape}
      default: field
        when: only {s: slot} is in {f}
      default: record

A choice is a form of fact over the input's kinds, with everything a fact can have.
`default:` gives the value of its limited slot. The first default whose `when:` lines
all hold is taken, and one with no `when:` always holds. A default speaks of the
input only, not of other choices.

### Definitions

    something other than {f: field} identifies its record
      about: So the field alone does not tell one record from another.
      when: {f} is in {r: record type}
      when: {o: field} is in {r}
      when: {o} is not {f}
      when: {o} identifies its record

A defined fact holds when all its `when:` lines do, for some choice of the things they
name. It gives a name to several conditions, so that a rule can use them in one line, or
deny them. Its slots are for things of the input. It can have `no circles`, which is then
checked with the requirements, but not `in order`. A definition uses only those above it,
and not itself. It cannot be stated as a choice.

### Rules

    the part for {s: slot}: a field
      when: {s} is in {f: fact form}
      when: {s} takes {k: kind}
      named: the name of {k}
      so that:
        it is in the record for {f}
        it identifies its record
          when: it is not so that {s} is single

The first line says what is made and its kind. There is one such thing for each
thing, or few things, of the input in its slots. The same words elsewhere, with names
in the slots, mean that thing: `the record for {f}`. Two rules cannot begin with the
same words, even if their slots differ in kind.

| Line | Meaning |
|---|---|
| `about: ...` | What it is for |
| `when:` | A condition. All must hold for the thing to be made. They come first |
| `named:` | Its name: `"a text"`, `the name of {k}`, a text found by a condition, `{n}`, or several of these joined: `the name of {r} " key"`. It can end with a style, put on the whole: `in camelCase`, `in PascalCase` or `in snake_case`. Several are tried in order, each with its `when:` lines beneath. With none, its name is its label |
| `so that:` | The facts that hold of it, one to a line, each with its `when:` lines beneath |

A style cuts a name into words at whatever is not a letter or a digit, and where a small
letter meets a capital, and puts them in small letters but for the capitals of the
style: `ISBN number` is `isbnNumber`. Letters outside ASCII are kept as they are.

A fact under `so that:` is one of the output metamodel's and speaks of `it`, the
thing made. Its other slots hold what a rule makes, a value as written, a value
found by a condition, or `the name of {k}` for a text. Texts are joined by writing them
one after another, with nothing put between: `it says "#/$defs/" the name of {d}`. What no rule says is not so,
so a denial is refused.

## Applying a transformation

    apply: records from facts
    to: library

    choices:
      {copy} is on the shelf is given the name "on the shelf"

      {copy} is lent to {member}:
        it is kept as record
        it is given the name "loan"

| Line | Meaning |
|---|---|
| `apply: NAME` | The transformation: `NAME.transform` beside this file, with hyphens for the spaces if need be. Required |
| `to: NAME` | The input, beside this file: `NAME.model`. For a transformation from `domain-model`, `NAME.domain` if there is one, described. Required. With two inputs, both go beneath `to:`, as `old: NAME` and `new: NAME` |
| `about: ...` | What it is for |
| `choices:` | The choices, as facts, one to a line. Beneath a thing of the input, `it` stands for that thing |

What is stated wins over a default. Then, in this order, and stopping at the first
that fails:

1. The transformation is sound, and the input is valid.
2. The choices keep their limits, and have no circles where that is asked: an `exactly one` with neither a statement nor a
   default is still to be made.
3. The requirements hold, and definitions with `no circles` have none.
4. The rules run. A rule that speaks of a thing that was not made, or gives a thing
   two names or none, is a failure.
5. What was made is a valid model of the output metamodel. Two rules that give two
   values where one is allowed fail here.

On a failure there is no output, only what is wrong. For the last two there are also
the choices that the things concerned rest on, and those left open.

Otherwise the output is a `.model`. It opens with a comment that lists the choices.
**The label of each thing is its trace**: the first line of the rule that made it,
with the things of the input in its slots, as `the part for copy of {copy} is lent to
{member}`.

## A grammar

A grammar says how the models of one metamodel are written as text. It is
read both ways, to print and to parse. The ten that the tool carries are
[`graphql.grammar`](../grammars/graphql.grammar),
[`json.grammar`](../grammars/json.grammar), which serves every JSON file,
[`sql.grammar`](../grammars/sql.grammar),
[`sql-change.grammar`](../grammars/sql-change.grammar), for the steps from one SQL schema to
another, [`pg-dump.grammar`](../grammars/pg-dump.grammar), for what PostgreSQL's `pg_dump`
writes,
[`janusgraph.grammar`](../grammars/janusgraph.grammar), for the schema of a property graph
in JanusGraph, [`typescript.grammar`](../grammars/typescript.grammar), for types and a
PostgreSQL client in TypeScript, [`ocaml.grammar`](../grammars/ocaml.grammar), for the
same in OCaml, and [`typescript-types.grammar`](../grammars/typescript-types.grammar) and
[`ocaml-types.grammar`](../grammars/ocaml-types.grammar), for the types of a program without
a database.

| Line | Meaning |
|---|---|
| `grammar: NAME` | Its name. Required |
| `of: NAME` | Its metamodel. Required |
| `about: ...` | What it covers |
| `words:` | Required. `name:` says what a name can be: `a letter or "_", then letters, digits or "_"`. There are letters (of ASCII), `small letters`, digits, and characters in double quotes. Without `then`, a name is one or more of what is listed. `in any case`, on a line of its own, reads capitals as small letters, in names and in the grammar's words. `or in double quotes`, on a line of its own, lets a text have any name in them as well. What is in them must be a name as it stands: a capital there is not read as a small letter. Printing writes none. `or in double quotes where needed` prints them around what is no name without them: `"order"`, `"Le Mans"`. In them a name can have letters, digits, single spaces, `_`, `-` and `$`, and a text with quotes that are not needed is refused. `but not:` lists words that no name can be, in double quotes, after it or on lines beneath |
| `skip:` | What parsing passes over between words. Required: `spaces` (tabs too) and `line ends`. There are also `commas`, `"#" to the end of its line` |
| `text:` | The parts. The first writes the whole model. Required |

    the field {f: field}:
      the name of {f} ": "
      either: "[" the name of {t: object type} "!" "]"
        when: {f} leads to {t}
        when: {f} is a list
      or: {s: scalar}
        when: {f} holds {s}
      or: the name of {t: object type}
        when: {f} leads to {t}
      maybe: "!"
        when: {f} is required

A part writes one thing, named at the end of its first line. Its lines are:

| Line | Printed |
|---|---|
| Pieces to write | Always. If it has `when:` lines, they must hold |
| `either:`, `or:` | The first whose `when:` lines hold. One must |
| `maybe:` | If its `when:` lines hold |
| `a blank line` | A blank line, if there is something before and after it |
| `each {f: field}: ...` | Once for each such thing for which its `when:` lines hold, in the order the model lists them |
| `in any order:` | What the `each` lines beneath it write, one after the other |

After `each {f: field}`, and before the colon, there can be `, on a line of its own` (each
further in by two spaces, and what follows on a new line), `, with a line end between`,
`, with a blank line between`, `, with ", " between`, or `, on a line of its own, with "," between`.

**Things of several kinds can stand mixed**, as statements do in many texts:

    in any order, with a blank line between:
      each {p: primary key}: the primary key {p}
      each {u: unique key}: the unique key {u}

Printing writes all of the first, then all of the second. Parsing takes at each place the first
that fits, for as long as one does, and the model does not keep how they were mixed. The layout is
said once, after `in any order`, as it is after an `each`. Beneath it are two or more `each` with no
layout and no `where:`.

The pieces of a line are texts in double quotes, `the name of {t}`, values as `{s}`, a text
as JSON writes one, with its escapes, `{t} in double quotes`, a text as SQL writes one, with
each `'` in it doubled, `{t} in single quotes`, a text written as a name, `{t} as a name`,
`the name of {f} in double quotes`, and other parts, as `the field {f}`. A text written as a
name must be what `words:` says of names, and is no name of a thing: parsing looks for none. They follow each other with nothing between. A name with
its kind, `{t: object type}`, is first given there, and a `when:` beneath finds it.

A `when:` is a plain fact of the metamodel, for parsing to state: no denial, comparison,
`some` or `only`.

Any other line can begin with `on a line of its own:`, and is then laid out as such a
thing: `maybe: on a line of its own: "x"`. Line ends that meet make one, and a text does
not begin or end with one.

**`where:` is a fact that is said elsewhere in the text.** Printing asks that it holds, as
with `when:`. Parsing does not state it, and finds by it the thing that a name means:

    the primary key of {t: table}:
      each {c: column}, with ", " between: the name of {c}
        where: {c} is in {t}
        when: {c} is in the primary key

- An `each` with a `where:` names again things that are written elsewhere. It writes `the
  name of {c}`, or a value that a `where:` finds the thing by: `{t: text} in double quotes`,
  with `where: {c} is kept in the column {t}`.
- Beside that can be a value that a `when:` finds: `the name of {c} ": " {t: text} in double
  quotes`, with `when: {c} says {t}`. There must be one such value.
- There can also be a part for the same thing: `the sort of {c} " " the name of {c}`. Such
  a part, and those that it writes, do not write that name too, and have no `each` and no
  `where:`. They can write the names of other things.
- **A list can go by place.** If it writes neither the name nor such a value, its one `where:` is a fact `in
  order`, that puts `{p}` in what was named before: `each {p: pair}, with ", " between: the target {p}`, `where:
  {p} is in {k}`. Parsing takes the pairs that an earlier list has put in `{k}`, one after the other. One too few or too
  many is refused. The part can be any part.
- What is `in order` cannot be `in any order`.
- With no `when:`, such a list says nothing new. All that the facts put in it must still be
  there when it is parsed.
- Its names are in the order in which they are first written. `each {c: column}, in any
  order, with ", " between` lets a text have them in another, which the model does not keep.
- It can name something that the line does not write: `where: {u} is on {t: table}`. If a
  `when:` speaks of that, there must be one such thing.
- What a name means is found once the facts that it is found by are settled. A grammar in
  which those rest on each other is not sound.

**A part may come round to itself**, as a value in JSON has values in it. Each turn then
passes one `each {x: ...}` whose `when:` is a fact with `no circles`, between `{x}` and
what the part writes, and the same fact in the same direction every time. So printing
ends. The part must also write something before it comes round, or parsing would not.

**A text says the whole model.** A grammar in which some kind, name or fact has no place
is not sound. Printing is refused when a name does not fit, when a thing would be left out
or written twice, when two things are spoken of by one name, or when the text would not
say one of the facts. What is printed is parsed again, and refused if it gives another
model.

**Parsing** (`transform parse FILE GRAMMAR`) takes the lines in order. Of `either:` and
`or:` it takes the first that fits; `maybe:` and `each` take what there is. A line that
fits states the facts beneath it.

- What is skipped may stand between two pieces, and wherever a quoted text has a space.
  `"!" "]"` allows a space between the two, and `"!]"` does not. A word ends where a name
  would: `"type"` does not fit `typed`.
- A name, or a text as a name, can go on from a text: `"first_" the name of {l}` is one
  word, `first_by_member`.
  It is so whenever the text ends in what a name can have in it, and the name comes right
  after. Nothing can stand between the two. `"type " the name of {t}` is two words.
- A name first given on a line, `{t: object type}`, speaks of a thing written anywhere in
  the text. It must be the name of exactly one, or of one for which each `where:` holds.
- A text that does not fit is refused, with the line of the furthest place reached and
  what the grammar has there.
- The model is named after the file. A thing is called by its name, after that of the
  thing it is written within: `Copy / title`. One without a name is numbered: `value 1.2`
  is the second in `value 1`. The model must be valid.
- **A text must agree with itself.** Once all of it is read, each place is held against what
  the whole text says. It is refused, with the line, where an `each` has left out a thing,
  has one twice, or has another order than the text elsewhere; and where a line of `maybe:`
  or `either:` is not there, though its facts are said elsewhere. What a text says in one
  place only cannot be missed: without it, it is the text of another model.
