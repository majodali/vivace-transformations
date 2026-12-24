# Transformation metamodel: proposal

> **Status: proposed 2026-12-20; ruled the same day (§8). Steps 1 to 4 of §9 are built ([reference](reference.md)). §7 is built.** The example in §5 was
> worked by hand. §8 records the rulings.

## 1. Purpose and scope

A transformation is a model that defines a function from models of one
metamodel to models of another. Both metamodels exist before it is written.

Agreed so far:

- **Derivation first.** One input model gives one new output model. Checking two
  existing models against each other, and keeping them in step, come later.
- **First cases.** Domain model to data model, then data model to a GraphQL schema and
  its text (§7). Other schemas, types and clients follow.
- **Parameters.** A transformation describes a class of transformations. Fixing
  every choice gives one member of the class.
- **Valid input.** The input satisfies its metamodel's constraints before a
  transformation runs. So `.domain` gains constraints.
- **Incomplete transformations.** Where possible the input is checked first for
  whether the transformation can succeed. Otherwise evaluation finds out.
- **Separate from Vivace.** This is a prototype of the metamodel and language. It
  reuses Vivace's OCaml where that is practical.

Not now: several inputs, updating an existing output, running backwards,
performance.

## 2. What `.domain` needs

In the first case the input is a `.domain` document, so the input metamodel is
`.domain` described in itself (§5.1). That and the data model need five
additions.

| # | Addition | Example | Why |
|---|---|---|---|
| E1 | Constraints | `must hold:` (§3) | Valid input can be assumed |
| E2 | `exactly one {SLOT}`, beside `at most one` | each slot is in exactly one fact form | The most common constraint, kept short |
| E3 | Named slots | `{a: field}` and `{b: field}` | Constraints and rules speak of two things of one kind |
| E4 | A thing's name apart from its identity | two record types each have a field `title` | Today a thing is its name |
| E5 | `not so:` optional | `it is not so that ...` is made when absent | Metamodels deny facts less often than plans do |

**What is not stated is not so.** In a plan, an unstated fact is "not known". A
model given to a transformation is read as complete, or no constraint of the form
"every" or "none" could be decided. This agrees with D27: "not yet known" is not
part of a core metamodel.

## 3. Constraints

A constraint has a name, the things it is about, and a condition made of the
metamodel's own facts. The name is used when it fails.

    must hold:
      a slot is filled in one way
        for each: {s: slot}
        either: {s} takes some {kind}
        or: {s} holds some {value kind}
        not both

      field names differ within a record type
        for each: {a: field}, {b: field}, {r: record type}
        when: {a} is in {r}
        when: {b} is in {r}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

The conditions are first-order statements over a finite model, so each can always
be decided. A failure names the constraint and the things that break it.

## 4. The transformation metamodel

| Element | What it is |
|---|---|
| **Transformation** | A name, an input metamodel (`from:`), an output metamodel (`to:`), choices, requirements and rules |
| **Choice** | A fact form over input things and values, settled by whoever applies the transformation. It may have a default |
| **Requirement** | A constraint over the input and the choices together |
| **Rule** | For each match in the input, one output thing and the facts that hold of it |
| **Application** | An input model with its choices settled |
| **Trace** | For every output thing, the rule and the input things it came from |

**A rule is a named value.** Its heading is a phrase with slots, such as
`the record of {k: kind}`. For each kind that matches there is exactly one such
thing. Any rule may mention `the record of {k}`, wherever it is written. The
phrase gives the output thing its identity, lets rules refer to each other without
an order, and is the trace.

**Choices are facts.** A choice can be made for the whole transformation or for
one input thing, such as "this fact becomes a record". No second parameter
language is needed, and constraints apply to choices as they do to anything else.

### Meaning

1. Rules match the input and the choices. They never match the output.
2. The output is everything the matching rules say, taken together. Order has no
   effect.
3. Because the input is finite and rules do not feed each other, evaluation always
   ends.
4. Two rules that give different values where the output allows one are in
   conflict. Neither wins (as D49).
5. The output is checked against its metamodel's constraints. If anything fails
   there is no output, only the explanation.

## 5. The first case, by hand

### 5.1 The input metamodel: `.domain` in itself

    domain: domain-model
    kinds: kind, value kind, fact form, slot

    facts:
      {slot} is in {fact form}
        exactly one {fact form}
      {slot} takes {kind}
        at most one {kind}
      {slot} holds {value kind}
        at most one {value kind}
      {slot} is single
        about: The fact form says "at most one" of this slot.
      {slot} is required
        about: With single, the fact form says "exactly one".

    must hold:
      a slot is filled in one way        (as in §3)
      what is required is single

Not yet described here: `called:`, `not so:`, `about:`, the words of a kind of value,
the order of slots, and constraints themselves.

### 5.2 The output metamodel

    domain: data-model
    kinds: record type, field
    values:
      simple: text, number, date, yes/no

    facts:
      {field} is in {record type}
        exactly one {record type}
      {field} holds {simple}
        at most one {simple}
      {field} points to {record type}
        at most one {record type}
      {field} may be missing
      {field} identifies its record

    must hold:
      a field has one sort of content
      field names differ within a record type        (as in §3)
      every record type can be identified
      what identifies a record is never missing

Only the names are shown here. Written out as in §3, they are in
[`metamodels/data-model.domain`](../metamodels/data-model.domain). The fourth was
added while building step 2: without it a field could identify its record and yet
be missing.

### 5.3 The transformation

As built, in
[`records-from-facts.transform`](../examples/library/records-from-facts.transform),
here without its `about:` lines.

    transformation: records from facts
    from: domain-model
    to: data-model

    values:
      shape: field, record

    choices:
      {f: fact form} is kept as {shape}
        exactly one {shape}
        default: field
          when: {s: slot} is in {f}
          when: {s} is single
        default: field
          when: only {s: slot} is in {f}
        default: record

      {f: fact form} is given the name {text}
        at most one {text}

    requires:
      every slot takes a kind
        for each: {s: slot}
        then: {s} takes some {kind}

      a fact kept as a field has a slot
        for each: {f: fact form}
        when: {f} is kept as field
        then: some {slot} is in {f}

      a fact with three slots is kept as a record
        for each: {a: slot}, {b: slot}, {c: slot}, {f: fact form}
        when: {a} is in {f}
        when: {b} is in {f}
        when: {c} is in {f}
        when: {a} is not {b}
        when: {b} is not {c}
        when: {a} is not {c}
        then: {f} is kept as record

      of two slots in a fact kept as a field, one is single
        for each: {a: slot}, {b: slot}, {f: fact form}
        when: {f} is kept as field
        when: {a} is in {f}
        when: {b} is in {f}
        when: {a} is not {b}
        either: {a} is single
        or: {b} is single
        not both

      a fact kept as a record has a slot that is not single
        for each: {f: fact form}
        when: {f} is kept as record
        then: some {s: slot} is in {f}
        then: it is not so that {s} is single

      a fact kept as a record is given a name
        for each: {f: fact form}
        when: {f} is kept as record
        then: {f} is given the name some {text}

      a fact with one slot is given a name
        for each: {f: fact form}
        when: only {s: slot} is in {f}
        then: {f} is given the name some {text}

    rules:
      the record of {k: kind}: a record type
        named: the name of {k}

      the name field of {k: kind}: a field
        named: "name"
        so that:
          it is in the record of {k}
          it holds text
          it identifies its record

      the flag of {f: fact form}: a field
        when: {f} is kept as field
        when: only {s: slot} is in {f}
        when: {s} takes {k: kind}
        when: {f} is given the name {n: text}
        named: {n}
        so that:
          it is in the record of {k}
          it holds yes/no

      the pointer of {f: fact form}: a field
        when: {f} is kept as field
        when: {s: slot} is in {f}
        when: {s} is single
        when: {s} takes {target: kind}
        when: {o: slot} is in {f}
        when: {o} is not {s}
        when: {o} takes {owner: kind}
        named: {n}
          when: {f} is given the name {n: text}
        named: the name of {target}
        so that:
          it is in the record of {owner}
          it points to the record of {target}
          it may be missing

      the record for {f: fact form}: a record type
        when: {f} is kept as record
        when: {f} is given the name {n: text}
        named: {n}

      the part for {s: slot}: a field
        when: {s} is in {f: fact form}
        when: {f} is kept as record
        when: {s} takes {k: kind}
        named: the name of {k}
        so that:
          it is in the record for {f}
          it points to the record of {k}
          it identifies its record
            when: it is not so that {s} is single

Each `when:` line holds one condition, as in constraints. Slots that hold values
are refused by a requirement for now. The library domain has
none.

Writing it out in step 3 changed the first sketch in four places, open to change:

| Sketch | As built | Why |
|---|---|---|
| `{s} is the only slot in {f}` | `only {s} is in {f}` | The first is not a fact of `domain-model`. `only` works with any fact, beside `some` and `no` |
| `default: field when ..., or ...` | Several `default:` lines, each with its own `when:` lines. The first that holds is taken | One condition per line |
| `named: the name given to {f}, or else ...` | Several `named:` lines, in the same way. The given name is found by a `when:` | The same, and a choice is read like any other fact |
| `it identifies its record, unless {s} is single` | The fact, with `when: it is not so that {s} is single` under it | The same, with no new word |

The requirements became seven. One is new: a fact kept as a record has a slot that is
not single, or nothing would identify the record. So a fact with `at most one` on
both its slots can be kept neither as a field nor as a record.

### 5.4 Applied to Vivace's `library.domain`

As built, in [`library-records.apply`](../examples/library/library-records.apply):

    apply: records from facts
    to: library

    choices:
      {copy} is on the shelf is given the name "on the shelf"

      {copy} is lent to {member}:
        it is kept as record
        it is given the name "loan"

      {member} has a hold on {title} is given the name "hold"
      {copy} is set aside for {member} is given the name "set aside for"
      {member} has been reminded that {copy} is waiting is given the name "reminder"

The sketch had a short form, `{copy} is lent to {member}: record, named "loan"`.
Choices are facts (§8, Q3), so they are written as facts. Several of one thing can
go beneath it, with "it", as in a rule.

| Record type | Fields | Comes from |
|---|---|---|
| member | **name** | kind `member` |
| title | **name** | kind `title` |
| copy | **name**; title, if any; on the shelf: yes/no; set aside for: a member, if any | kind `copy` and three facts |
| loan | **copy**; member | `{copy} is lent to {member}`, kept as a record by choice |
| hold | **member**, **title** | `{member} has a hold on {title}`, a record by default |
| reminder | **member**, **copy** | `{member} has been reminded ...`, a record by default |

Bold fields identify the record.

### 5.5 What the example shows

- **A bad choice can look harmless.** Leave "lent to" and "set aside for" as
  unnamed fields, and `copy` gets two fields called `member`. The output constraint
  catches it, and the trace names the two facts and the choice that fixes it.
- **Requirements are checked before running.** A fact kept as a record with no name
  is reported as a choice still to make.
- **The result is a first draft.** The hand-written `library.data` also has due
  dates, barcodes and addresses. The domain says nothing of them, so no
  transformation could derive them.
- **`exactly one` earns its place.** Every copy is of some title, but the domain can
  only say `at most one`, so the field is "if any". With E2 it could be required.

## 6. What is checked, and when

| When | Checked |
|---|---|
| The transformation is read | Every fact and kind belongs to the right metamodel; each slot is bound; each mention of another rule's thing has a rule that makes it |
| Before it is applied | The input's constraints; all choices settled; the requirements |
| While it is applied | A mentioned thing that was not made; conflicting values |
| After | The output's constraints |

The first two rows are the check that a transformation can succeed. A failure in the
last two means a requirement is missing, and the message should say so. Proving
before any input is seen that valid input always gives valid output is out of scope
(§8, Q1).

**Opinion on guarantees** (asked for by Q1, not yet ruled). Some of the output's
metamodel can be checked from the rules alone, before any input is seen: the kind of
everything a rule makes, and many `exactly one` and `at most one` limits, such as a
field made by a rule whose `so that:` puts it in exactly one record type. Other
output constraints, such as names that differ within a record type, depend on the
input and the choices. They can only be checked on a result, so they are reported as
"tested, not proved".

## 7. Schemas and their text

> **Status: proposed and ruled 2026-12-23 (Q6 to Q12 in §8). All of it is
> built.** It replaces "data model to schema",
> which meant SQL.

### 7.1 Many targets, two layers

The aim is a set of schema metamodels, and later types and database clients in
several languages. Each target has two layers, kept apart:

| Layer | Written as | Decides |
|---|---|---|
| Model to model | A transformation (§4) | Everything: names, what is embedded or referred to, which way a relation is seen |
| Model to text and back | A grammar, one for each metamodel (§7.6) | Nothing, so that it can run both ways |

What each target would ask of the system:

| Target | Asks for |
|---|---|
| **GraphQL schema** | Names in a given style, relations seen from both ends, a small syntax of its own |
| JSON Schema | Embedding or reference, which needs recursion. The JSON grammar is small and serves every JSON format |
| SQL schema | Foreign keys through identifying pointers, which needs recursion |
| Property graph | Vertices, edges and properties. Gremlin is a language of queries with no standard schema, so its text is that of one database |
| Types in a language | Order, imports, a grammar for part of the language |
| Database clients | A metamodel of operations that no language owns, then as for types |

**GraphQL comes first.** It is near to `data-model`, its syntax is small but real, and
it needs the least that is new. It puts the weight on the grammar, which every later
target uses.

`data-model` need not be the source of every target. `{copy} is lent to {member}` is an
edge as it stands, and `data-model` makes a field or a record of it. A property graph
may be better derived from `domain-model`.

### 7.2 What the language needs

| # | Addition | Example | Why |
|---|---|---|---|
| E6 | Definitions | `defines:` (§7.4) | A condition that is itself several conditions, so that it can be denied |
| E7 | Names in a style | `named: the name of {r} in PascalCase` | Every target limits what a name can be |
| E8 | Grammars | §7.6 | Text, both ways |

**Definitions.** A defined fact holds when its `when:` lines do. It may use the input,
the choices, and definitions above it, but not itself. So evaluation still ends.

**Styles.** `camelCase`, `PascalCase`, `snake_case`. The name is cut into words at
whatever is not a letter or a digit, and where a small letter meets a capital. Two names
may become one: the output's constraints catch that.

**Not needed yet**, and left out until a target asks:

- **Order.** The order of fields has no meaning in GraphQL. Text is printed in the order
  in which the model lists its things. SQL is much the same; a program is not.
- **Recursion.** A foreign key copies the identifying columns of the record it points
  to, and those may be pointers themselves. Then a definition would use itself, allowed
  only along a relation that the input metamodel declares free of circles, and the
  constraints supply the proof that evaluation ends. A grammar for nested values, as in
  JSON, needs the same declaration.

### 7.3 The output metamodel

    domain: graphql-schema
    kinds: object type, field
    values:
      scalar: String, Int, Float, Boolean, ID

    facts:
      {field} is in {object type}
        exactly one {object type}
      {field} holds {scalar}
        at most one {scalar}
      {field} leads to {object type}
        at most one {object type}
      {field} is a list
      {field} is required

    must hold:
      a field has one sort of content
      field names differ within a type
      type names differ
      every type has a field
      no type has the name of a scalar
      there is a query type
        then: some {f: field} is in some {t: object type}
        then: the name of {t} is "Query"

The constraints are shown by name, but for the last. This is a subset. Left out:
arguments, mutations, subscriptions, enums, interfaces, unions, inputs, custom scalars,
directives, descriptions, and lists whose items may be null.

### 7.4 The transformation

    transformation: graphql from records
    from: data-model
    to: graphql-schema

    choices:
      {f: field} is seen from the other end as {text}
        at most one {text}
      {r: record type} is listed as {text}
        at most one {text}

    defines:
      something other than {f: field} identifies its record
        when: {f} is in {r: record type}
        when: {o: field} is in {r}
        when: {o} is not {f}
        when: {o} identifies its record

    requires:
      only a pointer is seen from the other end
        for each: {f: field}
        when: {f} is seen from the other end as {n: text}
        then: {f} points to some {record type}
      no field holds a date
        for each: {f: field}
        then: it is not so that {f} holds date
      some record type is listed
        then: some {record type} is listed as some {text}

    rules:
      the type of {r: record type}: an object type
        named: the name of {r} in PascalCase

      the query type: an object type
        named: "Query"

      the field of {f: field}: a field
        when: {f} is in {r: record type}
        named: the name of {f} in camelCase
        so that:
          it is in the type of {r}
          it holds String
            when: {f} holds text
          it holds Float
            when: {f} holds number
          it holds Boolean
            when: {f} holds yes/no
          it leads to the type of {target}
            when: {f} points to {target: record type}
          it is required
            when: it is not so that {f} may be missing

      the other end of {f: field}: a field
        when: {f} is seen from the other end as {n: text}
        when: {f} is in {r: record type}
        when: {f} points to {target: record type}
        named: {n} in camelCase
        so that:
          it is in the type of {target}
          it leads to the type of {r}
          it is a list
            when: something other than {f} identifies its record
          it is required
            when: something other than {f} identifies its record

      the listing of {r: record type}: a field
        when: {r} is listed as {n: text}
        named: {n} in camelCase
        so that:
          it is in the query type
          it leads to the type of {r}
          it is a list
          it is required

- **The other end is a choice**, with a name and no default. A name such as "loans" is a
  plural, which `data-model` does not keep, and not every relation is wanted both ways.
- **Whether the other end is a list follows from identity.** A loan is identified by its
  copy alone, so a copy has at most one loan. A hold needs its member and its title, so a
  member has any number.

### 7.5 Applied to the library

    apply: graphql from records
    to: library-records

    choices:
      copy / title is seen from the other end as "copies"
      copy / set aside for is seen from the other end as "set aside"
      loan / copy is seen from the other end as "loan"
      loan / member is seen from the other end as "loans"
      hold / member is seen from the other end as "holds"
      hold / title is seen from the other end as "holds"
      reminder / member is seen from the other end as "reminders"
      reminder / copy is seen from the other end as "reminders"
      member is listed as "members"
      title is listed as "titles"
      copy is listed as "copies"

This is [`library-graphql.apply`](../examples/library/library-graphql.apply). The text,
written by hand:

```graphql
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
```

`graphql-js` finds no fault in it. As a model it is
[`library-graphql.model`](../examples/library/library-graphql.model), set down from the
text, and the transformation makes that model. The grammar below prints it as this text, and
parses this text back to it.

This input is the model written by hand, whose labels are short. In the model that step
4 makes, `copy / title` is `the pointer of {copy} is a copy of {title}`, and each choice
would have to say so (Q12).

### 7.6 The grammar

A grammar belongs to one metamodel, and says how each kind of thing is written.

    grammar: graphql
    of: graphql-schema

    words:
      name: a letter or "_", then letters, digits or "_"

    skip: spaces, line ends, commas, "#" to the end of its line

    text:
      the schema:
        each {t: object type}, with a blank line between: the type {t}

      the type {t: object type}:
        "type " the name of {t} " {"
        each {f: field}, on a line of its own: the field {f}
          when: {f} is in {t}
        "}"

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

This is [`graphql.grammar`](../grammars/graphql.grammar), as built.

Each line reads both ways:

| Line | Printing | Parsing |
|---|---|---|
| `"type "` | Written as it stands | Expected, however it is spaced |
| `the name of {t}` | The name, if it fits `name`. If not, refused | In the lines that write a `{t}`, its name. Elsewhere, the thing of that name |
| `each {f: field}` | Every one for which the `when:` holds, in the order the model lists them | As many as there are. Each is a new thing |
| `when: {f} is in {t}` | A condition | A fact to state |
| `either:`, `or:` | The first whose conditions hold | The first that fits |
| `maybe:` | If its condition holds | If it is there |

**What keeps it reversible.**

- A `when:` is a plain fact of the metamodel: no denial, comparison or `only`.
- A grammar computes nothing. `onTheShelf` is made by the transformation, and comes
  back from the text as `onTheShelf`.
- **A text says the whole model.** If the text chosen for a thing leaves out one of its
  facts, printing is refused, because parsing would lose it. A fact that no line of the
  grammar mentions is found when the grammar is read.
- What is printed is parsed again and compared with the model, as an output is checked
  after a run: tested, not proved. Two models can have one text in a grammar that is
  sound: if a dish may be named `with`, `Soup with Mint` is three dishes or one.

**What building it settled**, open to change: a part writes one thing, named at the end
of its first line; a line's pieces follow each other with nothing between, so a space is
written in quotes; a quoted text is broken by space only where it has a space itself, so
`"!" "]"` allows one between and `"!]"` does not; every grammar says what a name can
be, and skips at least spaces and line ends; and a part may not come round to itself, until a metamodel can declare
a relation free of circles. JSON will ask for that, and for a way to write a double quote.

The other way, a text that is parsed and printed again may change its spacing, and loses
its comments. A text outside the subset of §7.3 is refused, with its line.

### 7.7 What is checked, and when

| When | Checked |
|---|---|
| The grammar is read | Every fact and kind belongs to its metamodel; every fact is said somewhere; each part mentioned is there |
| A model is printed | It is valid; names fit; no fact is left out; the text parses back to the same model |
| A text is parsed | It fits; every name spoken of is the name of one thing; the result is a valid model |

## 8. Rulings

Ruled by the maintainer 2026-12-20.

| # | Question | Ruling |
|---|---|---|
| Q1 | May rules match the output? | No. A transformation should guarantee that its output satisfies the output metamodel. For now the output is checked after the transformation, as a test. Proving it in general is out of scope, though the project should form an opinion (§6) |
| Q2 | Is an unstated input fact false? | Yes. The input is a complete value and every fact is resolvable |
| Q3 | How are parameters written? | As facts, for the whole transformation or for one input thing |
| Q4 | What if an output constraint fails? | No output, only the explanation |
| Q5 | Sentence notation for rules? | Start with sentences and see how it travels. Whether there are two distinct written forms, or two styles that mix, is the question Vivace's other models face too |

Ruled 2026-12-23, on §7. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q6 | Is GraphQL the first target, with the subset of §7.3? | Yes. `Query` lists things and takes no arguments, which is the least that makes a valid schema |
| Q7 | May a transformation define facts (E6)? | Yes, not in terms of themselves until a target needs recursion |
| Q8 | How are names put in a style? | A few styles built in (E7), as part of `named:`. No other computing of text |
| Q9 | Does a grammar decide anything? | No. What it cannot say both ways belongs in a transformation |
| Q10 | What if the text cannot say a fact of the model? | Printing is refused |
| Q11 | Is a grammar in sentences, like the rest, or in a usual grammar notation? | Sentences first, as in §7.6, since its `when:` lines are facts. It is the hardest test yet of Q5 |
| Q12 | How does one application feed the next? | For now, through a file. If the long labels of step 4 hurt, allow short labels to be given in a rule |

## 9. Building it

**Reuse from Vivace** (CC0):

| Module | Use |
|---|---|
| `Source` (outline reader), `Phrase` (sentences with slots) | Copy as they are; neither depends on the rest |
| `Model` (the `.domain` reader) | Copy and change. It refuses words reserved by plans, and needs E1 to E5 |
| `Expr`, `Data_model` | Not reused. Both depend on the system model's reader |

**Order.** Each step ends with examples whose output is pinned, including broken ones.

1. `.domain` with E1 to E5, and a model document checked against its constraints.
   *Built 2026-12-20.*
2. The two metamodels of §5, and `library.domain` read as a model of the first.
   *Built 2026-12-20.*
3. Transformations read and checked, with nothing run.
   *Built 2026-12-22.*
4. Application, with the trace. §5.4 is the acceptance test.
   *Built 2026-12-23.*
5. Definitions and name styles (E6, E7), then the transformation of §7.4. Applied as in
   §7.5, it is to give a model written by hand.
   *Built 2026-12-23.*
6. Grammars read and checked, and models printed. The text of §7.5 is the acceptance
   test, and `graphql-js` accepts it.
   *Built 2026-12-23.*
7. Texts parsed with the same grammar. The text of §7.5 is to give back the model it was
   printed from.
   *Built 2026-12-24.*

Then, each to be proposed in its turn: JSON Schema, SQL, property graphs, and types and
clients in one language.
