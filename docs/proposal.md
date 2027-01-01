# Transformation metamodel: proposal

> **Status: proposed 2026-12-20; ruled the same day (§8). Steps 1 to 4 of §9 are built ([reference](reference.md)). §7 is built. §10 is ruled and built. §11, SQL, is ruled and built. §12, property graphs, is ruled and built. §13, TypeScript, is ruled and built. §14, OCaml, is ruled and built. §15, types from the data model, is ruled and built. §16, more for clients, is ruled and built. §17, stricter
> parsing, is ruled and built. §18, lists, two steps and pages of lookups, is ruled and built. §19, indexes, is ruled and built. §20, changing a database that is in use, is ruled and built. §21, reading the schema that a database has, is ruled and built. §22, more types and defaults, is ruled and built. §23, keys, indexes and checks, is ruled, and and built.** The example in §5 was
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

Not now: several inputs (§20 has since ruled for two), updating an existing output, running backwards,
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
      {a: slot} comes before {b: slot}               (E18, §12.3)
        no circles

    must hold:
      a slot is filled in one way        (as in §3)
      what is required is single

Not yet described here: `called:`, `not so:`, `about:`, the words of a kind of value,
and constraints themselves.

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
| JSON Schema | Embedding or reference (§10). The JSON grammar needs recursion. It is small and serves every JSON format |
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
| Q8 | How are names put in a style? | A few styles built in (E7), as part of `named:`. No other computing of text (widened by Q15, §10.9: texts may be joined) |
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

Then, each to be proposed in its turn: JSON Schema (§10), SQL (§11), property
graphs (§12), and types and clients, in TypeScript (§13) and OCaml (§14), types
from the data model (§15), and more that a client can be asked (§16).

## 10. JSON Schema

> **Status: proposed and ruled 2026-12-24 (§10.9). All of it is
> built.** The text
> of §10.2 was written first, by hand. The metamodels and both transformations were tried
> on the tool as it then stood, and gave that text. Where they leaned on something new,
> §10.6 says what stood in for it. The grammar was tried only when it was built.

### 10.1 Two models on the way to the text

    data model  ->  JSON Schema model  ->  JSON model  ->  text
          choices              no choices         json.grammar

A JSON Schema is written in JSON, so there are two ways to its text:

| Way | For | Against |
|---|---|---|
| **Through a model of JSON** (proposed) | One small grammar prints and parses every JSON format. Order, commas and quotes are dealt with once | One more transformation. Text is parsed to the JSON model, and going on to the JSON Schema model needs a transformation the other way, which is not proposed |
| A grammar of `json-schema` that writes braces and commas | The text is parsed straight to the JSON Schema model | JSON is written again in the grammar of every format. It would accept keys in one order only, and JSON has none |

The JSON Schema model says what a document means, with no `$ref` and no `type`. The JSON
model says what is on the page. How JSON Schema is spelled is the second transformation.

### 10.2 The text to reach

All of it is [`library.schema.json`](../examples/library/library.schema.json), for draft
2020-12. In part:

```json
{
  "$defs": {
    "Copy": {
      "type": "object",
      "properties": {
        "name": {
          "type": "string"
        },
        "title": {
          "$ref": "#/$defs/TitleKey"
        },
        "onTheShelf": {
          "type": "boolean"
        },
        "setAsideFor": {
          "$ref": "#/$defs/MemberKey"
        },
        "loan": {
          "$ref": "#/$defs/Loan"
        }
      },
      "required": [
        "name",
        "onTheShelf"
      ]
    },
    "Hold": {
      "type": "object",
      "properties": {
        "title": {
          "$ref": "#/$defs/TitleKey"
        }
      },
      "required": [
        "title"
      ]
    },
    "TitleKey": {
      "type": "string"
    }
  }
}
```

It describes one JSON document that holds the whole library: `members`, `titles` and
`copies`. The rest is embedded:

| Record type | Where it is | Why |
|---|---|---|
| loan | `loan` of a copy, one or none | The copy alone identifies it |
| hold, reminder | `holds` and `reminders` of a member, a list | Something else identifies them too |

- **An embedded record does not repeat what it is embedded in.** A hold in a member has a
  `title` and no `member`.
- **A pointer that is not embedded is written as the key of the other record.** Each key
  is a definition of its own, `TitleKey`. So one rule serves a plain key, a key of several
  fields, and a key that goes through another record. Written in place, keys would need a
  transformation that repeats itself to any depth.
- **What may be missing is left out**, and is not `null`.

`ajv` 8 compiles it in strict mode. It accepts a small library, and refuses a copy without
`onTheShelf`, a loan with no member, and a number for a title.

A schema cannot say that a key is the key of some record in the document, or that keys
differ. That is lost, as in the GraphQL schema.

### 10.3 The metamodel of JSON Schema

A small subset: objects, lists of one sort of thing, references, and plain values.

    domain: json-schema
    about: the object schemas of one JSON Schema document (draft 2020-12)

    kinds: definition, property (properties)

    values:
      plain: string, number, boolean, date

    facts:
      {definition} is the whole document
        about: The others are kept under $defs.

      {property} is in {definition}
        about: Objects of the definition have it.
        exactly one {definition}

      {definition} holds {plain}
        about: It is a plain value, not an object.
        at most one {plain}

      {a: definition} stands for {b: definition}
        about: It is another name for the other.
        at most one {b}
        no circles

      {property} holds {plain}
        about: Its value is plain.
        at most one {plain}

      {property} refers to {definition}
        about: Its value is as the definition says.
        at most one {definition}

      {property} is a list
        about: Its value is a list of such values.

      {property} is required
        about: It is always there.

    must hold:
      a property has one sort of content
        for each: {p: property}
        either: {p} holds some {plain}
        or: {p} refers to some {definition}
        not both

      what has properties is an object
        for each: {p: property}, {d: definition}
        when: {p} is in {d}
        then: {d} holds no {plain}
        then: {d} stands for no {definition}

      a definition does not both hold and stand for something
        for each: {a: definition}, {b: definition}
        when: {a} stands for {b}
        then: {a} holds no {plain}

      property names differ within a definition
        for each: {a: property}, {b: property}, {d: definition}
        when: {a} is in {d}
        when: {b} is in {d}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      names under $defs differ
        for each: {a: definition}, {b: definition}
        when: it is not so that {a} is the whole document
        when: it is not so that {b} is the whole document
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      there is a whole document
        then: some {definition} is the whole document

      there is one whole document
        for each: {a: definition}, {b: definition}
        when: {a} is the whole document
        when: {b} is the whole document
        then: {a} is {b}

It leaves out whole numbers, which `data-model` does not have, limits on values, enums,
choices between schemas, and `additionalProperties`: as JSON Schema has it, a property that
the schema does not mention is allowed.

### 10.4 The first transformation

    transformation: json schema from records
    about: one document that holds every record, listed or embedded in the one it points to
    from: data-model
    to: json-schema

    choices:
      the document is called {text}
        about: Its title.
        exactly one {text}
      {r: record type} is listed as {text}
        about: The document has a list of them, of this name.
        at most one {text}
      {f: field} is embedded as {text}
        about: The record is kept within the one pointed to, under this name.
        at most one {text}

    defines:
      something other than {f: field} identifies its record
        about: So the field alone does not tell one record from another.
        when: {f} is in {r: record type}
        when: {o: field} is in {r}
        when: {o} is not {f}
        when: {o} identifies its record
      {f: field} alone identifies {r: record type}
        about: One value of it is one record.
        when: {f} is in {r}
        when: {f} identifies its record
        when: it is not so that something other than {f} identifies its record
      {a: record type} is identified through {b: record type}
        about: The key of the one has the key of the other in it.
        no circles
        when: {f: field} is in {a}
        when: {f} identifies its record
        when: {f} points to {b}
      {a: record type} is kept within {b: record type}
        about: It is not listed itself.
        no circles
        when: {f: field} is in {a}
        when: {f} is embedded as {n: text}
        when: {f} points to {b}

    requires:
      only a pointer is embedded, and one that is never missing
        for each: {f: field}
        when: {f} is embedded as {n: text}
        then: {f} points to some {record type}
        then: it is not so that {f} may be missing
      a record type is embedded through one field
        for each: {a: field}, {b: field}, {r: record type}
        when: {a} is in {r}
        when: {b} is in {r}
        when: {a} is embedded as {x: text}
        when: {b} is embedded as {y: text}
        then: {a} is {b}
      a record type is listed or embedded
        for each: {r: record type}
        either: {r} is listed as some {text}
        or: {r} is kept within some {record type}
        not both

    rules:
      the document: a definition
        when: the document is called {n: text}
        named: {n} in PascalCase
        so that:
          it is the whole document

      the listing of {r: record type}: a property
        when: {r} is listed as {n: text}
        named: {n} in camelCase
        so that:
          it is in the document
          it refers to the object of {r}
          it is a list
          it is required

      the object of {r: record type}: a definition
        named: the name of {r} in PascalCase

      the property of {f: field}: a property
        when: {f} is in {r: record type}
        when: {f} is embedded as no {text}
        named: the name of {f} in camelCase
        so that:
          it is in the object of {r}
          it holds string
            when: {f} holds text
          it holds number
            when: {f} holds number
          it holds boolean
            when: {f} holds yes/no
          it holds date
            when: {f} holds date
          it refers to the key of {target}
            when: {f} points to {target: record type}
          it is required
            when: it is not so that {f} may be missing

      the place of {f: field}: a property
        when: {f} is embedded as {n: text}
        when: {f} is in {r: record type}
        when: {f} points to {target: record type}
        named: {n} in camelCase
        so that:
          it is in the object of {target}
          it refers to the object of {r}
          it is a list
            when: it is not so that {f} alone identifies {r}
          it is required
            when: it is not so that {f} alone identifies {r}

      the key of {r: record type}: a definition
        when: {f: field} points to {r}
        named: the name of {r} " key" in PascalCase
        so that:
          it holds string
            when: {i: field} alone identifies {r}
            when: {i} holds text
          it holds number
            when: {i: field} alone identifies {r}
            when: {i} holds number
          it holds boolean
            when: {i: field} alone identifies {r}
            when: {i} holds yes/no
          it holds date
            when: {i: field} alone identifies {r}
            when: {i} holds date
          it stands for the key of {target}
            when: {i: field} alone identifies {r}
            when: {i} points to {target: record type}

      the key part of {f: field}: a property
        when: {f} is in {r: record type}
        when: {f} identifies its record
        when: something other than {f} identifies its record
        when: {o: field} points to {r}
        named: the name of {f} in camelCase
        so that:
          it is in the key of {r}
          it is required
          it holds string
            when: {f} holds text
          it holds number
            when: {f} holds number
          it holds boolean
            when: {f} holds yes/no
          it holds date
            when: {f} holds date
          it refers to the key of {target}
            when: {f} points to {target: record type}

Applied to `library-records` with these choices, it gives 10 definitions and 15 properties:

    the document is called "library"
    member is listed as "members"
    title is listed as "titles"
    copy is listed as "copies"
    loan / copy is embedded as "loan"
    hold / member is embedded as "holds"
    reminder / member is embedded as "reminders"

It was also tried on a data model made to be hard: a shelf known by its shop and a code, a
slot by its shelf and a place, and a badge by its slot. `BadgeKey` stands for `SlotKey`,
which has `ShelfKey` in it, which has `ShopKey` in it. `ajv` accepts a document with such
keys, and refuses one with half a key.

### 10.5 JSON, and the way to it

    domain: json
    about: one JSON text. The order of a list is the order in which a model lists its values

    nameless kinds: value

    facts:
      {value} is the whole
        about: It is the text, and in no other value.

      {a: value} is in {b: value}
        about: It is a member of an object, or an item of a list.
        at most one {b}
        no circles

      {value} has the key {text}
        about: What an object calls it.
        at most one {text}

      {value} is an object
        about: It has members.

      {value} is a list
        about: It has items.

      {value} says {text}
        about: It is this text.
        at most one {text}

      {value} counts {number}
        about: It is this number.
        at most one {number}

      {value} is true
        about: It is the word true.

      {value} is false
        about: It is the word false.

      {value} is null
        about: It is the word null.

Constraints say that a value has one sort (`only one`, see §10.10), that it is in another
or is the whole, that there is one whole, and that members have keys that differ.

**The order of a list is the order in which the model lists its values.** It is not a fact.
`transform same` does not compare it, and no rule can speak of it. That is right for JSON
Schema, where no list has a meaningful order. It is not right for JSON in general.

The second transformation has 16 rules and no choices, about one for each key that is
written. The library becomes 89 values. Three of the rules:

    the target of {p: property}: a value
      when: {p} refers to {d: definition}
      so that:
        it is in the content of {p}
          when: it is not so that {p} is a list
        it is in the items of {p}
          when: {p} is a list
        it has the key "$ref"
        it says "#/$defs/" the name of {d}
          when: it is not so that {d} is the whole document
        it says "#"
          when: {d} is the whole document

    the required list of {d: definition}: a value
      when: {p: property} is in {d}
      when: {p} is required
      so that:
        it is a list
        it is in the schema of {d}
        it has the key "required"

    the requirement of {p: property}: a value
      when: {p} is required
      when: {p} is in {d: definition}
      so that:
        it is in the required list of {d}
        it says the name of {p}

### 10.6 What the language needs

| # | Addition | Why | What stood in for it |
|---|---|---|---|
| E8 | **Joined text**: `the name of {r} " key" in PascalCase`, `"#/$defs/" the name of {d}`. Pieces follow each other with nothing between, as in a grammar, and a style is put on the whole | The names of keys, and `$ref` | A choice for each key's name. The prefix was added after the run |
| E9 | **`no circles`** under a fact or a definition that relates a kind to itself: following it never leads back | See below | Nothing. A data model in which `a` and `b` identify each other was turned into a schema with no sense, and no check failed |
| E10 | **`nameless kinds:`** Their things have a label in the document and no name. `same` and printing do not ask for one | A JSON value is not called anything | Each value was named by its label |
| E11 | **A grammar's part may come round to itself**, if on the way it follows a fact with `no circles` | A value has values in it | Not tried |
| E12 | **`{t: text} in double quotes`** in a grammar: written and read as JSON writes a string, with its escapes | Strings. It is also the only place where a double quote has to be written | Not tried |
| E13 | **Two layouts at once**: `, on a line of its own, with "," between` | The usual layout of JSON | Not tried |

E9 is one line used in three places. A model is checked against it. A transformation is
stopped by it before it runs, when a definition has it. And a grammar needs it to be sure
that printing ends.

A transformation needs no recursion for any of this. §7.1 said that it would.

### 10.7 The grammar

    grammar: json
    of: json

    words:
      name: a letter, then letters or digits

    skip: spaces, line ends

    text:
      the text:
        each {v: value}: the value {v}
          when: {v} is the whole

      the value {v: value}:
        either: "{" the members of {v} "}"
          when: {v} is an object
        or: "[" the items of {v} "]"
          when: {v} is a list
        or: {t: text} in double quotes
          when: {v} says {t}
        or: {n: number}
          when: {v} counts {n}
        or: "true"
          when: {v} is true
        or: "false"
          when: {v} is false
        or: "null"
          when: {v} is null

      the members of {o: value}:
        each {v: value}, on a line of its own, with "," between: the member {v}
          when: {v} is in {o}

      the member {v: value}:
        {k: text} in double quotes ": " the value {v}
          when: {v} has the key {k}

      the items of {l: value}:
        each {v: value}, on a line of its own, with "," between: the value {v}
          when: {v} is in {l}

There are no names here. `name` only says where a word such as `true` ends.

### 10.8 Limits to know of

- A text in a model cannot hold a double quote or a line end today. A JSON string with
  one is refused when parsed, until models can write it. Files with prose in them often
  have one.
- A number with an exponent is refused. All the figures of a number are kept. `01` is read
  as 1, where JSON refuses it.
- Half of a character on its own (`"\ud83d"`) is refused. It stands for no text, though some
  JSON readers let it by.
- A name with letters outside ASCII goes into a `$ref` as it is, where a strict reader
  wants it escaped. No case has one yet.
- `ajv` reads `format: date` as a check only if it is given one.

### 10.9 Rulings

Ruled by the maintainer 2026-12-24. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q13 | Does the text go through a model of JSON, with one grammar for all of JSON? | Yes. The cost is that a JSON Schema is parsed to the JSON model and no further |
| Q14 | Is a pointer written as the key of the other record, each key a definition of its own? | Yes |
| Q15 | May a transformation join texts (E8)? This widens Q8, which allowed a style and nothing else | Yes, joining only: no cutting and no replacing |
| Q16 | Is `no circles` declared with the fact (E9)? | Yes. The alternative is a general recursive constraint, which nothing needs yet |
| Q17 | Are there kinds without names (E10)? | Yes, declared in the metamodel |
| Q18 | Is JSON's way of writing a string built into grammars (E12)? | Yes, one built-in. Escapes could be described in a grammar, at the cost of a second notation for characters |
| Q19 | Is the order of a list left out of the facts for now? | Yes, until a target gives it meaning. Types in a language may |

### 10.10 Building it

8. E8, E9 and E10, in metamodels, transformations and `transform same`, with broken
   examples. *Done when* two record types that identify each other are refused.
   *Built 2026-12-24.* With them the drafts of §10.3 to §10.5 give the JSON Schema by
   hand with nothing standing in.
9. The metamodels `json-schema` and `json`, and both transformations. *Done when* the
   library gives a JSON Schema model and a JSON model written by hand.
   *Built 2026-12-24.* The JSON Schema model was written by hand. The JSON model is what
   Python's JSON reader makes of the text by hand. The drafts lacked two things. A value could be
   both `true` and `false`, since `not both` speaks of two: constraints now have `only
   one`, for three or more. And a reference to the whole document has to be `#`, which
   `ajv` found in a schema that refers to itself.
10. E11, E12 and E13, and `json.grammar`. *Done when* that JSON model prints as
    `library.schema.json`, the text parses back to it, and other JSON files, in any
    layout, parse to what a JSON reader makes of them.
    *Built 2026-12-24.* Of the last, 850 random files with every sort of layout and escape
    were compared with what Python reads, and printed again. 1500 spoiled ones were refused
    where Python refuses them, but for the limits of §10.8. An empty file passed at first:
    `json` now says that there is a whole. A text in quotes keeps its spaces, which reading
    a model used to run together.

## 11. SQL

> **Status: proposed 2026-12-25, ruled 2026-12-26 (§11.8). Both steps of
> §11.9 are built.** The text of §11.2 was
> written first, by hand. The metamodel and the transformation below were tried on the tool
> as it stands, and need nothing new from it. A script that writes what the grammar of
> §11.6 would write gave the text by hand. The grammar was tried only when it was built.

### 11.1 The way to the text

    data model  ->  SQL schema model  ->  text
          choices              sql.grammar

It is the way of GraphQL (§7). The SQL is that of PostgreSQL, since there is no one SQL to
aim at: generated numbers and type names differ from one database to the next. Another
database would have its own sorts of value and its own grammar.

Only tables, columns and keys are described. Queries and changes to data belong with
clients, later.

### 11.2 The text to reach

(§19 has since put the indexes after it.)

```sql
create table member (
  name text not null,
  primary key (name)
);

create table title (
  name text not null,
  primary key (name)
);

create table copy (
  name text not null,
  title text,
  on_the_shelf boolean not null,
  set_aside_for text,
  primary key (name)
);

create table loan (
  copy text not null,
  member text not null,
  primary key (copy)
);

create table hold (
  member text not null,
  title text not null,
  primary key (member, title)
);

create table reminder (
  member text not null,
  copy text not null,
  primary key (member, copy)
);

alter table copy add foreign key (title) references title;
alter table copy add foreign key (set_aside_for) references member;
alter table loan add foreign key (copy) references copy;
alter table loan add foreign key (member) references member;
alter table hold add foreign key (member) references member;
alter table hold add foreign key (title) references title;
alter table reminder add foreign key (member) references member;
alter table reminder add foreign key (copy) references copy;
```

PostgreSQL 16 loads it. It takes a small library, and refuses a copy that does not say
whether it is on the shelf, a second loan of a copy, a loan of a copy that is not there, a
hold made twice, a hold by nobody, and taking out a member who still has a copy set aside.

For the first time every rule of the data model is kept. GraphQL and JSON Schema could say
neither that keys differ nor that a pointer leads to something.

### 11.3 Pointing to a record with a longer key

A copy is pointed to by its name, in one column. A shelf known by its shop and a code would
need two columns, a slot known by its shelf and a place three, and so on to any depth.

| Way | For | Against |
|---|---|---|
| **Such a record is given a number** (proposed) | A pointer is always one column. Common practice. No transformation has to repeat itself | A column that the data model does not have |
| The key is copied into each table that points to it | Nothing is added | One pointer makes any number of columns, which needs transformations that repeat themselves, and names for the columns. Keys grow long |

What identified the record is then a unique key, so it still holds:

```sql
create table shelf (
  id bigint not null generated always as identity,
  shop numeric not null,
  code text not null,
  unique (shop, code),
  primary key (id)
);

create table slot (
  id bigint not null generated always as identity,
  shelf_id bigint not null,
  place numeric not null,
  unique (shelf_id, place),
  primary key (id)
);
```

The number is given only where it is needed: where something points to a record that has a
key of several fields, or one that is itself a pointer. A choice can give one to any
record. The library needs none.

### 11.4 The metamodel

    domain: sql-schema
    about: the tables of one PostgreSQL schema, their columns and their keys

    kinds: table, column
    nameless kinds: unique key, foreign key

    values:
      sort: text, numeric, boolean, date, bigint

    facts:
      {column} is in {table}
        about: The column is one of the table's own.
        exactly one {table}

      {column} holds {sort}
        about: Its values are of this type.
        exactly one {sort}

      {column} is required
        about: It is never null.

      {column} is numbered
        about: The database gives each new row the next number.

      {column} is in the primary key
        about: With the other such columns of its table, it tells one row from another.

      {unique key} is on {table}
        about: No two rows of the table have the same values in its columns.
        exactly one {table}

      {column} counts in {unique key}
        about: It is one of the columns that differ.

      {foreign key} is from {column}
        about: Each value of the column is the primary key of a row elsewhere.
        exactly one {column}

      {foreign key} leads to {table}
        about: That is where the row is.
        exactly one {table}

    must hold:
      table names differ
        for each: {a: table}, {b: table}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      column names differ within a table
        for each: {a: column}, {b: column}, {t: table}
        when: {a} is in {t}
        when: {b} is in {t}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      every table has a primary key
        for each: {t: table}
        then: some {c: column} is in {t}
        then: {c} is in the primary key

      what is in the primary key is required
        for each: {c: column}
        when: {c} is in the primary key
        then: {c} is required

      only a required bigint is numbered
        for each: {c: column}
        when: {c} is numbered
        then: {c} holds bigint
        then: {c} is required

      a unique key has a column
        for each: {u: unique key}
        then: some {column} counts in {u}

      a unique key is of columns of its own table
        for each: {c: column}, {u: unique key}, {t: table}
        when: {c} counts in {u}
        when: {u} is on {t}
        then: {c} is in {t}

      a foreign key leads to a primary key of one column
        for each: {k: foreign key}, {t: table}, {a: column}, {b: column}
        when: {k} leads to {t}
        when: {a} is in {t}
        when: {a} is in the primary key
        when: {b} is in {t}
        when: {b} is in the primary key
        then: {a} is {b}

      a foreign key holds what the primary key holds
        for each: {k: foreign key}, {t: table}, {c: column}, {p: column}
        when: {k} is from {c}
        when: {k} leads to {t}
        when: {p} is in {t}
        when: {p} is in the primary key
        when: {p} holds {s: sort}
        then: {c} holds {s}

A foreign key is a thing of its own, and not a fact of a column, because it is written
apart from it (§11.6). A table has one primary key, and any number of unique keys.

### 11.5 The transformation

    transformation: sql from records
    about: a table for each record type, and a foreign key for each pointer
    from: data-model
    to: sql-schema

    values:
      key: its own key, a number

    choices:
      {r: record type} is kept in the table {text}
        about: The table's name, if it is not that of the record type.
        at most one {text}
      {f: field} is kept in the column {text}
        about: The column's name, if it is not that of the field.
        at most one {text}
      {r: record type} is known by {key}
        about: What the rows of its table are told apart by, and pointed to with.
        exactly one {key}
        default: a number
          when: {f: field} points to {r}
          when: {i: field} is in {r}
          when: {i} identifies its record
          when: {i} points to some {record type}
        default: a number
          when: {f: field} points to {r}
          when: {i: field} is in {r}
          when: {i} identifies its record
          when: {j: field} is in {r}
          when: {j} identifies its record
          when: {i} is not {j}
        default: its own key

    defines:
      {a: record type} needs {b: record type}
        about: There is no record of the one without one of the other.
        no circles
        when: {f: field} is in {a}
        when: {f} points to {b}
        when: it is not so that {f} may be missing

    requires:
      what is pointed to by its own key has a key of one field
        for each: {r: record type}, {f: field}, {i: field}, {j: field}
        when: {r} is known by its own key
        when: {f} points to {r}
        when: {i} is in {r}
        when: {i} identifies its record
        when: {j} is in {r}
        when: {j} identifies its record
        then: {i} is {j}
      what is pointed to by its own key has a key that is plain
        for each: {r: record type}, {f: field}, {i: field}
        when: {r} is known by its own key
        when: {f} points to {r}
        when: {i} is in {r}
        when: {i} identifies its record
        then: {i} holds some {simple}

    rules:
      the table of {r: record type}: a table
        named: {n} in snake_case
          when: {r} is kept in the table {n: text}
        named: the name of {r} in snake_case

      the number of {r: record type}: a column
        when: {r} is known by a number
        named: "id"
        so that:
          it is in the table of {r}
          it holds bigint
          it is required
          it is numbered
          it is in the primary key

      the column of {f: field}: a column
        when: {f} is in {r: record type}
        named: {n} in snake_case
          when: {f} is kept in the column {n: text}
        named: the name of {f} " id" in snake_case
          when: {f} points to {target: record type}
          when: {target} is known by a number
        named: the name of {f} in snake_case
        so that:
          it is in the table of {r}
          it holds text
            when: {f} holds text
          it holds numeric
            when: {f} holds number
          it holds boolean
            when: {f} holds yes/no
          it holds date
            when: {f} holds date
          it holds bigint
            when: {f} points to {target: record type}
            when: {target} is known by a number
          it holds text
            when: {f} points to {target: record type}
            when: {target} is known by its own key
            when: {i: field} is in {target}
            when: {i} identifies its record
            when: {i} holds text
          it holds numeric
            when: {f} points to {target: record type}
            when: {target} is known by its own key
            when: {i: field} is in {target}
            when: {i} identifies its record
            when: {i} holds number
          it holds boolean
            when: {f} points to {target: record type}
            when: {target} is known by its own key
            when: {i: field} is in {target}
            when: {i} identifies its record
            when: {i} holds yes/no
          it holds date
            when: {f} points to {target: record type}
            when: {target} is known by its own key
            when: {i: field} is in {target}
            when: {i} identifies its record
            when: {i} holds date
          it is required
            when: it is not so that {f} may be missing
          it is in the primary key
            when: {f} identifies its record
            when: {r} is known by its own key
          it counts in the old key of {r}
            when: {f} identifies its record
            when: {r} is known by a number

      the old key of {r: record type}: a unique key
        when: {r} is known by a number
        so that:
          it is on the table of {r}

      the foreign key of {f: field}: a foreign key
        when: {f} points to {r: record type}
        so that:
          it is from the column of {f}
          it leads to the table of {r}

With no choices at all, the library gives 6 tables, 12 columns and 8 foreign keys.

It was also tried on a data model made to be hard: a shop that points to its best shelf, a
shelf known by its shop and a code, a slot by its shelf and a place, a badge by its slot,
and an order by a day and a badge. PostgreSQL loads what it gives, and refuses a second
shelf with one code in one shop. Told to keep the shelf by its own key, the tool refuses,
and says which fields are in the way.

`needs` stops two records that must each point to the other. Neither row could be added
first. With one of the pointers allowed to be missing, as the best shelf is, it passes.

### 11.6 The grammar, and what the language needs

    grammar: sql
    of: sql-schema

    words:
      name: a small letter or "_", then small letters, digits or "_"
      in any case
      but not: "all", "and", "as", "check", "column", "order", "primary", "table", ...

    skip: spaces, line ends, "--" to the end of its line

    text:
      the schema:
        each {t: table}, with a blank line between: the table {t}
        a blank line
        each {k: foreign key}, with a line end between: the foreign key {k}

      the table {t: table}:
        "create table " the name of {t} " ("
        each {c: column}, on a line of its own: the column {c} ","
          when: {c} is in {t}
        each {u: unique key}, on a line of its own: the unique key {u} ","
          when: {u} is on {t}
        on a line of its own: "primary key (" the primary key of {t} ")"
        ")" ";"

      the column {c: column}:
        the name of {c} " " {s: sort}
          when: {c} holds {s}
        maybe: " not null"
          when: {c} is required
        maybe: " generated always as identity"
          when: {c} is numbered

      the unique key {u: unique key}:
        "unique ("
        each {c: column}, with ", " between: the name of {c}
          where: {u} is on {t: table}
          where: {c} is in {t}
          when: {c} counts in {u}
        ")"

      the primary key of {t: table}:
        each {c: column}, with ", " between: the name of {c}
          where: {c} is in {t}
          when: {c} is in the primary key

      the foreign key {k: foreign key}:
        "alter table " the name of {t: table} " add foreign key (" the name of {c: column} ") references " the name of {o: table} ";"
          where: {c} is in {t}
          when: {k} is from {c}
          when: {k} leads to {o}

Foreign keys come after all the tables. Within a table, each could only point to a table
above it. Tables would have to be put in order, and two that point to each other have none.

| # | Addition | Why |
|---|---|---|
| E14 | **`where:`**, a fact that is said elsewhere in the text. Printing asks that it holds, as with `when:`. Parsing uses it to find the thing meant, and does not state it. An `each` with a `where:` line names again things that are written elsewhere. It can speak of something that the line does not name, as the table of a unique key | A column is written in its table, then named in keys. Its name alone does not find it: three tables of the library have a column `name`, and three a column `member` |
| E15 | **`but not:`** under `words:`, words that no name can be | `order` as a column is an error in SQL. Parsing needs it as well, to tell `primary key` from a column |
| E16 | **Line ends**: `on a line of its own:` before any line, the line `a blank line`, and `, with a line end between`. Two that meet make one, and none begins or ends the text | The primary key follows the columns on a line, and foreign keys follow the tables |
| E17 | **`small letters`**, and **`in any case`**: `CREATE TABLE Copy` is read as `create table copy`. Printing writes small letters | SQL does not tell the two apart, and much of it is written in capitals |

The whole of `but not:` is the 101 words that PostgreSQL 16 lists as reserved.

### 11.7 Limits to know of

- A name that is a reserved word is refused when printed, and the message is to say which.
  The choices `is kept in the table` and `is kept in the column` give it another.
- The parser reads the SQL that the grammar writes, in any layout and in capitals or not.
  It does not read all SQL: not `name text primary key`, nor what `pg_dump` writes. A
  grammar writes one form, and a second one that is only read is not proposed.
- There are no defaults, checks or `on delete`. PostgreSQL makes an index for a primary key
  and a unique key, and none for a foreign key. (§19 adds those.)
- The order of the columns in a key is that of the table. It matters for speed only. (Since
  §17 the grammar says so, with `in any order`.)
- PostgreSQL cuts a name to 63 letters. A longer one is printed whole, and two that begin
  alike could then clash.
- `number` becomes `numeric`, which keeps every figure and is slower than whole numbers.
  The data model does not say which numbers are whole.
- A record given a number has a column `id`. If it has a field `id` too, the result is
  refused, and the field can be given another column name.

### 11.8 Rulings

Ruled by the maintainer 2026-12-26. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q20 | Is the first SQL that of PostgreSQL, and no other? | Yes |
| Q21 | Is a record with a longer key given a number when something points to it (§11.3)? | Yes, by default, and by choice for any other |
| Q22 | Are reserved words refused, and another name chosen? | Yes. The alternative is to write every name in double quotes. That always works, but is harder to read, and whoever writes a query must then quote such names too |
| Q23 | Do grammars get `where:` (E14)? | Yes. Property graphs, and types and clients, will also name again what is written elsewhere |
| Q24 | Do grammars get E15, E16 and E17? | Yes. Without E17 only SQL in small letters is read |
| Q25 | Are records that must each point to the other refused? | Yes. SQL has a way round it, checking at the end of a transaction, which nothing needs yet |

### 11.9 Building it

11. The metamodel and the transformation, with the library, the hard case and broken ones.
    *Done when* the library gives an SQL schema model written by hand.
    *Built 2026-12-26*, as drafted. PostgreSQL also loads tables with keys of every sort,
    and with numbers given by choice. Until step 12 a script writes the SQL for that.
12. E14 to E17, and `sql.grammar`. *Done when* that model prints as the text of §11.2,
    PostgreSQL loads it and the hard case, and both texts parse back to their models, in
    capitals and in other layouts too.
    *Built 2026-12-28.* 400 random schemas were printed and loaded by PostgreSQL 16, and what its
    catalogue then said of columns and keys was what the models say. Each text parsed back,
    also in mixed capitals, with other spaces and with comments. A `where:` cannot rest on
    what its own line says, or on what is found by way of it: the grammar is refused.

## 12. Property graphs

> **Status: proposed 2026-12-28, ruled the same day (§12.8), and built.** The text of §12.2 was
> written first, by hand. The metamodel, the transformation and the grammar below were all
> tried on the tool as it stands. They needed one thing new, the order of slots (§12.3).

### 12.1 The way to the text

    domain model  ->  graph schema model  ->  text
           choices              janusgraph.grammar

**It begins at the domain model, not at the data model.** `{copy} is lent to {member}` is
an edge as it stands. The data model has made a record of it, with a pointer each way, and
a graph would have to undo that.

| From | For | Against |
|---|---|---|
| **The domain model** (proposed) | Each fact is an edge or a property. The limits of a fact become the limits of its edge. It is a second, quite different use of one source | It makes its own choices of names, beside those of the data model |
| The data model | One set of names for all targets | A rule has to guess which records are edges: those of two pointers. Whether a hold is a thing or a relation was already lost |

**The text is that of JanusGraph.** Gremlin has queries, and no way to write a schema: one
was proposed to the makers of TinkerPop in April 2026, and is not there yet. JanusGraph is
a Gremlin database with a schema that it holds data to, written as calls in Groovy. The
other candidate was Neo4j, which is not a Gremlin database. Its graph types were a preview
in 2026, and not in its free edition.

### 12.2 The text to reach

```groovy
mgmt = graph.openManagement()

mgmt.makePropertyKey('name').dataType(String.class).cardinality(Cardinality.SINGLE).make()
mgmt.makePropertyKey('onTheShelf').dataType(Boolean.class).cardinality(Cardinality.SINGLE).make()

mgmt.makeVertexLabel('member').make()
  mgmt.addProperties(mgmt.getVertexLabel('member'), mgmt.getPropertyKey('name'))
  mgmt.buildIndex('member by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('member')).unique().buildCompositeIndex()
mgmt.makeVertexLabel('title').make()
  mgmt.addProperties(mgmt.getVertexLabel('title'), mgmt.getPropertyKey('name'))
  mgmt.buildIndex('title by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('title')).unique().buildCompositeIndex()
mgmt.makeVertexLabel('copy').make()
  mgmt.addProperties(mgmt.getVertexLabel('copy'), mgmt.getPropertyKey('name'))
  mgmt.addProperties(mgmt.getVertexLabel('copy'), mgmt.getPropertyKey('onTheShelf'))
  mgmt.buildIndex('copy by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('copy')).unique().buildCompositeIndex()

mgmt.makeEdgeLabel('copyOf').multiplicity(Multiplicity.MANY2ONE).make()
  mgmt.addConnection(mgmt.getEdgeLabel('copyOf'), mgmt.getVertexLabel('copy'), mgmt.getVertexLabel('title'))
mgmt.makeEdgeLabel('lentTo').multiplicity(Multiplicity.MANY2ONE).make()
  mgmt.addConnection(mgmt.getEdgeLabel('lentTo'), mgmt.getVertexLabel('copy'), mgmt.getVertexLabel('member'))
mgmt.makeEdgeLabel('waitsFor').multiplicity(Multiplicity.SIMPLE).make()
  mgmt.addConnection(mgmt.getEdgeLabel('waitsFor'), mgmt.getVertexLabel('member'), mgmt.getVertexLabel('title'))
mgmt.makeEdgeLabel('setAsideFor').multiplicity(Multiplicity.MANY2ONE).make()
  mgmt.addConnection(mgmt.getEdgeLabel('setAsideFor'), mgmt.getVertexLabel('copy'), mgmt.getVertexLabel('member'))
mgmt.makeEdgeLabel('remindedOf').multiplicity(Multiplicity.SIMPLE).make()
  mgmt.addConnection(mgmt.getEdgeLabel('remindedOf'), mgmt.getVertexLabel('member'), mgmt.getVertexLabel('copy'))

mgmt.commit()
```

JanusGraph 1.1 runs it, in memory. Set to hold data to its schema (`schema.default` is
`none`, `schema.constraints` is `true`), it takes a small library. It refuses a second loan
of a copy, a hold made twice, two members of one name, a title lent to a member, a member
that is on the shelf, and a kind that it does not know.

### 12.3 Which way an edge goes

An edge has a direction. A fact has the order of its sentence, and in the library that is
always the right one: a copy is lent **to** a member, a member waits **for** a title. But
`domain-model` does not say the order of slots, so no rule can see it. `transform describe`
already counts it as left out.

That was so until step 13. E18 adds one fact to `domain-model`, which `describe` then states:

    {a: slot} comes before {b: slot}
      about: Both are in one sentence, and it has them in this order.
      no circles

The limits say how many edges there can be:

| The sentence's limits | The edge is | A vertex has |
|---|---|---|
| `at most one` on the second thing | `MANY2ONE` | One going out: a copy is lent to one member |
| `at most one` on the first | `ONE2MANY` | One coming in |
| Both | `ONE2ONE` | One each way |
| Neither | `SIMPLE` | One to each other vertex |

### 12.4 The metamodel

    domain: graph-schema
    about: the labels and property keys of one JanusGraph database, and what may join what

    kinds: vertex label, edge label, property key
    nameless kinds: connection

    values:
      sort: String, Boolean, Double, Date
      multiplicity: MULTI, SIMPLE, MANY2ONE, ONE2MANY, ONE2ONE

    facts:
      {property key} holds {sort}
        about: Its values are of this type, wherever it is used.
        exactly one {sort}

      {property key} is a set
        about: A vertex can have several values of it.

      {vertex label} has {property key}
        about: Vertices of the label can have the property.

      {vertex label} is told apart by {property key}
        about: No two vertices of the label have the same value.

      {edge label} is {multiplicity}
        about: How many edges of the label a vertex can have, going out and coming in.
        exactly one {multiplicity}

      {edge label} has {property key}
        about: Edges of the label can have the property.

      {connection} is of {edge label}
        about: Edges of the label can go this way.
        exactly one {edge label}

      {connection} leaves {vertex label}
        about: That is where such an edge begins.
        exactly one {vertex label}

      {connection} reaches {vertex label}
        about: That is where such an edge ends.
        exactly one {vertex label}

    must hold:
      vertex labels differ
        for each: {a: vertex label}, {b: vertex label}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      edge labels differ
        for each: {a: edge label}, {b: edge label}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      property keys differ
        for each: {a: property key}, {b: property key}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      no edge label has the name of a property key
        for each: {e: edge label}, {k: property key}
        then: the name of {e} is not the name of {k}

      what tells vertices apart is a property of theirs, with one value
        for each: {v: vertex label}, {k: property key}
        when: {v} is told apart by {k}
        then: {v} has {k}
        then: it is not so that {k} is a set

      only vertices have sets
        for each: {e: edge label}, {k: property key}
        when: {e} has {k}
        then: it is not so that {k} is a set

      every edge label joins something
        for each: {e: edge label}
        then: some {connection} is of {e}

      every property key is used
        for each: {k: property key}
        either: some {vertex label} has {k}
        or: some {edge label} has {k}

A connection is a thing of its own. An edge label can join several pairs of labels, though
this transformation gives each one pair.

### 12.5 The transformation

    transformation: graph from facts
    about: a vertex label for each kind, and for each fact an edge label or a property
    from: domain-model
    to: graph-schema

    choices:
      {f: fact form} is given the name {text}
        about: What the edge or the property is called.
        exactly one {text}
      {s: slot} is called {text}
        about: The property that an edge has for its value, if not by the name of the slot.
        at most one {text}

    defines:
      {f: fact form} joins {a: slot} to {b: slot}
        about: It is an edge from the one to the other, in the order of the sentence.
        when: {a} is in {f}
        when: {b} is in {f}
        when: {a} comes before {b}
        when: {a} takes some {kind}
        when: {b} takes some {kind}
      {f: fact form} is an edge
        about: It speaks of two things.
        when: {f} joins {a: slot} to {b: slot}
      {f: fact form} has a value
        about: It says a number, a date, a text or a word from a list.
        when: {s: slot} is in {f}
        when: {s} holds some {value kind}

    requires:
      a fact speaks of a thing
        for each: {f: fact form}
        then: some {s: slot} is in {f}
        then: {s} takes some {kind}

      two things of a fact have an order
        about: Without it no edge would be made.
        for each: {f: fact form}, {a: slot}, {b: slot}
        when: {a} is in {f}
        when: {b} is in {f}
        when: {a} is not {b}
        when: {a} takes some {kind}
        when: {b} takes some {kind}
        either: {a} comes before {b}
        or: {b} comes before {a}

      a fact speaks of no more than two things
        for each: {f: fact form}, {a: slot}, {b: slot}, {c: slot}
        when: {f} joins {a} to {b}
        when: {f} joins {b} to {c}
        then: {a} is {c}

      a fact has no more than one value
        for each: {f: fact form}, {a: slot}, {b: slot}
        when: {a} is in {f}
        when: {b} is in {f}
        when: {a} holds some {value kind}
        when: {b} holds some {value kind}
        then: {a} is {b}

      beside a value, a thing is not limited
        about: The graph could not keep the limit.
        for each: {f: fact form}, {s: slot}, {v: slot}
        when: {v} is in {f}
        when: {v} holds some {value kind}
        when: {s} is in {f}
        when: {s} takes some {kind}
        then: it is not so that {s} is single

    rules:
      the vertex of {k: kind}: a vertex label
        named: the name of {k} in camelCase
        so that:
          it has the name key
          it is told apart by the name key
          it has the flag of {f}
            when: {s: slot} takes {k}
            when: {s} is in {f: fact form}
            when: it is not so that {f} has a value
            when: it is not so that {f} is an edge
          it has the value of {v}
            when: {s: slot} takes {k}
            when: {s} is in {f: fact form}
            when: it is not so that {f} is an edge
            when: {v: slot} is in {f}
            when: {v} holds some {value kind}

      the name key: a property key
        named: "name"
        so that:
          it holds String

      the flag of {f: fact form}: a property key
        when: it is not so that {f} has a value
        when: it is not so that {f} is an edge
        when: {f} is given the name {n: text}
        named: {n} in camelCase
        so that:
          it holds Boolean

      the value of {s: slot}: a property key
        when: {s} is in {f: fact form}
        when: {s} holds {v: value kind}
        when: {f} is given the name {n: text}
        named: {m} in camelCase
          when: {s} is called {m: text}
        named: the name of {s} in camelCase
          when: {f} is an edge
        named: {n} in camelCase
        so that:
          it holds Double
            when: the name of {v} is "number"
          it holds Date
            when: the name of {v} is "date"
          it holds String
            when: the name of {v} is not "number"
            when: the name of {v} is not "date"
          it is a set
            when: it is not so that {s} is single
            when: it is not so that {f} is an edge

      the edge of {f: fact form}: an edge label
        when: {f} is an edge
        when: {f} is given the name {n: text}
        named: {n} in camelCase
        so that:
          it is ONE2ONE
            when: {f} joins {a: slot} to {b: slot}
            when: {a} is single
            when: {b} is single
          it is ONE2MANY
            when: {f} joins {a: slot} to {b: slot}
            when: {a} is single
            when: it is not so that {b} is single
          it is MANY2ONE
            when: {f} joins {a: slot} to {b: slot}
            when: it is not so that {a} is single
            when: {b} is single
          it is SIMPLE
            when: {f} joins {a: slot} to {b: slot}
            when: it is not so that {a} is single
            when: it is not so that {b} is single
            when: it is not so that {f} has a value
          it is SIMPLE
            when: {v: slot} is in {f}
            when: {v} holds some {value kind}
            when: {v} is single
          it is MULTI
            when: {v: slot} is in {f}
            when: {v} holds some {value kind}
            when: it is not so that {v} is single
          it has the value of {v}
            when: {v: slot} is in {f}
            when: {v} holds some {value kind}

      the way of {f: fact form}: a connection
        when: {f} is an edge
        so that:
          it is of the edge of {f}
          it leaves the vertex of {k}
            when: {f} joins {a: slot} to {b: slot}
            when: {a} takes {k: kind}
          it reaches the vertex of {k}
            when: {f} joins {a: slot} to {b: slot}
            when: {b} takes {k: kind}

Applied to the library, with a name chosen for each of its six facts, it gives 3 vertex
labels, 5 edge labels and 2 property keys.

A fact with one thing is a property that is true or false. A fact with a thing and a value
is a property with that value. **A fact with two things and a value is an edge with a
property**, which no earlier target could take. `{person} trains in {sports hall} since
{date}` gives

```groovy
mgmt.makeEdgeLabel('trainsIn').multiplicity(Multiplicity.SIMPLE).make()
  mgmt.addProperties(mgmt.getEdgeLabel('trainsIn'), mgmt.getPropertyKey('since'))
  mgmt.addConnection(mgmt.getEdgeLabel('trainsIn'), mgmt.getVertexLabel('person'), mgmt.getVertexLabel('sportsHall'))
```

This was tried on a domain made to be hard: values of every sort, a set of values, a kind
joined to itself, and every limit of the table above. JanusGraph took the schema, and
refused a second teacher, a second keeper of a locker, a second locker for its keeper, and
a property on the wrong edge.

### 12.6 The grammar

    grammar: janusgraph
    of: graph-schema

    words:
      name: a letter, then letters, digits or "_"
      but not: "label", "key", "vertex", "edge", "property", "element"

    skip: spaces, line ends, "//" to the end of its line

    text:
      the schema:
        "mgmt = graph.openManagement()"
        a blank line
        each {k: property key}, with a line end between: the property key {k}
        a blank line
        each {v: vertex label}, with a line end between: the vertex label {v}
        a blank line
        each {e: edge label}, with a line end between: the edge label {e}
        a blank line
        "mgmt.commit()"

      the property key {k: property key}:
        "mgmt.makePropertyKey('" the name of {k} "').dataType(" {s: sort} ".class)"
          when: {k} holds {s}
        either: ".cardinality(Cardinality.SET).make()"
          when: {k} is a set
        or: ".cardinality(Cardinality.SINGLE).make()"

      the vertex label {v: vertex label}:
        "mgmt.makeVertexLabel('" the name of {v} "').make()"
        each {k: property key}, on a line of its own: "mgmt.addProperties(mgmt.getVertexLabel('" the name of {v} "'), mgmt.getPropertyKey('" the name of {k} "'))"
          where: {k} holds {s: sort}
          when: {v} has {k}
        each {k: property key}, on a line of its own: "mgmt.buildIndex('" the name of {v} " by " the name of {k} "', Vertex.class).addKey(mgmt.getPropertyKey('" the name of {k} "')).indexOnly(mgmt.getVertexLabel('" the name of {v} "')).unique().buildCompositeIndex()"
          where: {v} has {k}
          when: {v} is told apart by {k}

      the edge label {e: edge label}:
        "mgmt.makeEdgeLabel('" the name of {e} "').multiplicity(Multiplicity." {m: multiplicity} ").make()"
          when: {e} is {m}
        each {k: property key}, on a line of its own: "mgmt.addProperties(mgmt.getEdgeLabel('" the name of {e} "'), mgmt.getPropertyKey('" the name of {k} "'))"
          where: {k} holds {s: sort}
          when: {e} has {k}
        each {c: connection}, on a line of its own: the connection {c}
          when: {c} is of {e}

      the connection {c: connection}:
        "mgmt.addConnection(mgmt.getEdgeLabel('" the name of {e: edge label} "'), mgmt.getVertexLabel('" the name of {a: vertex label} "'), mgmt.getVertexLabel('" the name of {b: vertex label} "'))"
          when: {c} is of {e}
          when: {c} leaves {a}
          when: {c} reaches {b}

It uses `where:`, `but not:` and the line ends of §11.6, and nothing more. It printed the
library as the text by hand, and both schemas parsed back to their models. The six words
are those that JanusGraph keeps for itself.

`where: {k} holds {s: sort}` is true of every property key. It is there because an `each`
without a `where:` writes a thing for the first time, and the keys are written above.

### 12.7 Limits to know of

- **`exactly one` becomes `at most one`.** JanusGraph cannot say that a vertex must have an
  edge or a property. A member without a name is taken.
- A fact of three things is refused. A graph would make a vertex of it.
- `at most one` on a thing is refused in a fact that has a value too, as in `{person} is in
  {hall} on {date}` with one hall for each date. A graph would lose it without a word.
- A fact with no slots is refused. There is nothing in a graph to put it on.
- With a value that is not limited, an edge is `MULTI`, and the same fact can be stored
  twice.
- Property keys have one name and one type for the whole database. Two facts that both
  want `date` are refused until one is given another name.
- The words of a kind of value, as `beginner, expert`, become `String`. `domain-model` does
  not carry them.
- On a storage backend that is not consistent at once, as Cassandra, JanusGraph needs
  locks to be sure of unique names and of limits. The text does not ask for them.
- A name in quotes is read with spaces around it: `' member '` is taken for `'member'`.

### 12.8 Rulings

Ruled by the maintainer 2026-12-28. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q26 | Is the first graph text that of JanusGraph? | Yes |
| Q27 | Does it begin at the domain model? | Yes. A second transformation from the data model can come if one is wanted |
| Q28 | Does `domain-model` say the order of slots (E18), and does an edge follow it? | Yes. The alternative is to choose a direction for each fact. An edge against the sentence needs the sentence turned round |
| Q29 | Is a fact of three things refused for now? | Yes. A vertex for it can be added with a choice, as `is kept as record` is for the data model |
| Q30 | Is what a graph cannot keep refused, but for `exactly one`? | Yes. Refusing `exactly one` too would shut out most domains |

### 12.9 Building it

13. E18, `graph-schema`, the transformation, and `janusgraph.grammar`. *Done when* the
    library gives a graph schema model written by hand, that prints as the text of §12.2,
    the text parses back to it, and JanusGraph takes it and the hard case.

    *Built 2026-12-28*, with the drafts above as they stand. JanusGraph 1.1, in memory, took
    both schemas, and refused what they do not allow.

## 13. Types and a client in TypeScript

> **Status: proposed 2026-12-28, ruled 2026-12-28 (§13.8). All of
> it is built.** The metamodel, the
> transformation and the grammar below were all run, on a copy of the tool with the two
> additions of §13.6. The text was first written without them, and then changed as the
> trials showed what reads better.

### 13.1 The way to the text

    SQL schema model  ->  client model  ->  text
               choices          typescript.grammar

**It begins at the SQL schema.** A client has to use the very tables, columns and keys that
are in the database. The SQL schema has them, with every choice already made.

| From | For | Against |
|---|---|---|
| **The SQL schema** (proposed) | It cannot disagree with the tables. And since the tool reads SQL, a client can be made for a database that never had a domain model | Names have been through snake_case: `ISBN` would come back as `isbn` |
| The data model | Names as they were first written. Types for a program that has no database | The choices of tables, columns and keys are made again, and must be the same |

**The text uses one package**, `postgres`, also called Postgres.js. Its queries are written
with the values in place, `where "name" = ${key.name}`, and it sends them apart from the
SQL, so no value can be taken for SQL. The better known `pg` wants them numbered, `$1` and
`$2`, and a grammar cannot count.

### 13.2 The text to reach

(§16 has since altered it: a table is called `this`, `change` writes only what is given, and
there are pages.)

The file begins with

```ts
import type { ISql } from 'postgres';

export type Numeric = string;

export type Bigint = string;

type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };
```

and has this for each table, here `copy`:

```ts
export type Copy = {
  name: string;
  title: string | null;
  onTheShelf: boolean;
  setAsideFor: string | null;
};

export const Copy = (sql: ISql) => {
  const table = sql("copy");
  const column = {
    name: sql("name"),
    title: sql("title"),
    onTheShelf: sql("on_the_shelf"),
    setAsideFor: sql("set_aside_for"),
  };
  const all = sql`${column.name} as "name", ${column.title} as "title", ${column.onTheShelf} as "onTheShelf", ${column.setAsideFor} as "setAsideFor"`;
  return {
    all: async (): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table}`,
    get: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`select ${all} from ${table} where ${column.name} = ${key.name}`)[0],
    byTitle: async (key: Key<Copy, "title">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} where ${column.title} = ${key.title}`,
    bySetAsideFor: async (key: Key<Copy, "setAsideFor">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} where ${column.setAsideFor} = ${key.setAsideFor}`,
    add: async (row: Pick<Copy, "name" | "title" | "onTheShelf" | "setAsideFor">): Promise<Copy> =>
      (await sql<Copy[]>`insert into ${table} (${column.name}, ${column.title}, ${column.onTheShelf}, ${column.setAsideFor}) values (${row.name}, ${row.title}, ${row.onTheShelf}, ${row.setAsideFor}) returning ${all}`)[0]!,
    change: async (row: Copy): Promise<Copy | undefined> =>
      (await sql<Copy[]>`update ${table} set ${column.title} = ${row.title}, ${column.onTheShelf} = ${row.onTheShelf}, ${column.setAsideFor} = ${row.setAsideFor} where ${column.name} = ${row.name} returning ${all}`)[0],
    remove: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`delete from ${table} where ${column.name} = ${key.name} returning ${all}`)[0],
  };
};
```

`Copy` is both a type and a value, which TypeScript keeps apart. A program writes

```ts
const copy = await Copy(sql).get({ name: "c1" });
await sql.begin(async (t) => {
  await Loan(t).add({ copy: "c1", member: "Ann" });
});
```

The whole library was printed, and passed the TypeScript compiler (6.0) with its strict
checks. It then ran against PostgreSQL 16 with the tables of §11.2. It added, found, changed
and removed rows; a transaction could be undone; and a title called `Emma'; drop table copy
--` was only a title. Seven wrong uses, such as a hold asked for with half of its key, were
each refused by the compiler.

### 13.3 What can be asked

| | For | Gives |
|---|---|---|
| `all` | Every table | Every row |
| `get` | Every table, by its primary key | The row, or nothing |
| `byTitle` | Each column with a foreign key, unless it is the whole primary key | Every row with that value |
| A lookup by a unique key | Each one that is given a name | The row, or nothing |
| `add` | Every table with something to give. Columns that the database numbers are left out | The row as it was stored |
| `change` | Every table with something to change | The row, or nothing. All of it is written |
| `remove` | Every table | The row that went, or nothing |

A table can be chosen to be `only read`, and then has none of the last three.

### 13.4 The metamodel

    domain: client
    about: what a program sees of the tables of a database, and what it can ask of them

    kinds: record type, property (properties), lookup

    values:
      sort: text, numeric, boolean, date, bigint
      count: one, many

    facts:
      {record type} is kept in the table {text}
        about: Its records are the rows of that table.
        exactly one {text}

      {record type} can be added to
        about: The program can ask for a new record.

      {record type} can be changed
        about: The program can ask for other values in a record.

      {record type} can be removed from
        about: The program can ask that a record goes.

      {property} is in {record type}
        about: The property is one of the record type's own.
        exactly one {record type}

      {property} is kept in the column {text}
        about: Its values are those of that column.
        exactly one {text}

      {property} holds {sort}
        about: Its values are of this type.
        exactly one {sort}

      {property} may be null
        about: A record can be without it.

      {property} is in the key
        about: With the other such properties, it tells one record from another.

      {property} is given
        about: The program says it when it adds a record. Otherwise the database does.

      {property} can be other
        about: It is one of those that change when a record is changed.

      {lookup} is of {record type}
        about: It finds records of the type.
        exactly one {record type}

      {lookup} goes by {property}
        about: The program says the value of it, and of the other such properties.

      {lookup} finds {count}
        about: How many records there can be.
        exactly one {count}

    must hold:
      record type names differ
        for each: {a: record type}, {b: record type}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      property names differ within a record type
        for each: {a: property}, {b: property}, {r: record type}
        when: {a} is in {r}
        when: {b} is in {r}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      lookup names differ within a record type
        for each: {a: lookup}, {b: lookup}, {r: record type}
        when: {a} is of {r}
        when: {b} is of {r}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      no lookup has the name of what is always there
        for each: {l: lookup}
        then: the name of {l} is not "all"
        then: the name of {l} is not "get"
        then: the name of {l} is not "add"
        then: the name of {l} is not "change"
        then: the name of {l} is not "remove"

      every record type has a key
        for each: {r: record type}
        then: some {p: property} is in {r}
        then: {p} is in the key

      what is in the key is not null, and stays
        for each: {p: property}
        when: {p} is in the key
        then: it is not so that {p} may be null
        then: it is not so that {p} can be other

      what can be added to has something given
        for each: {r: record type}
        when: {r} can be added to
        then: some {p: property} is in {r}
        then: {p} is given

      what can be changed has something that can be other
        for each: {r: record type}
        when: {r} can be changed
        then: some {p: property} is in {r}
        then: {p} can be other

      a lookup goes by something
        for each: {l: lookup}
        then: {l} goes by some {property}

      a lookup goes by properties of its own record type
        for each: {l: lookup}, {p: property}, {r: record type}
        when: {l} goes by {p}
        when: {l} is of {r}
        then: {p} is in {r}

It says nothing of TypeScript. Another language would be another grammar. Two things would
still need a thought then: names in that language's own style, which the transformation
settles, and what the package for it can do.

### 13.5 The transformation

    transformation: client from sql
    about: a record type for each table, and a lookup for each foreign key
    from: sql-schema
    to: client

    choices:
      {t: table} is called {text}
        about: The name of its record type, if it is not that of the table.
        at most one {text}
      {c: column} is called {text}
        about: The name of its property, if it is not that of the column.
        at most one {text}
      {u: unique key} is looked up as {text}
        about: The name of the lookup that goes by it. Without one there is none.
        at most one {text}
      {t: table} is only read
        about: The program does not add, change or remove its records.

    defines:
      {c: column} shares its key
        about: It takes another column too to tell one row from another.
        when: {c} is in the primary key
        when: {c} is in {t: table}
        when: {o: column} is in {t}
        when: {o} is in the primary key
        when: {o} is not {c}
      {c: column} is all of its key
        about: There is no more than one row for each value of it.
        when: {c} is in the primary key
        when: it is not so that {c} shares its key
      {t: table} has something to change
        about: It has a column that the key does not need and the database does not number.
        when: {c: column} is in {t}
        when: it is not so that {c} is in the primary key
        when: it is not so that {c} is numbered
      {t: table} has something to give
        about: It has a column that the database does not number.
        when: {c: column} is in {t}
        when: it is not so that {c} is numbered

    rules:
      the record type of {t: table}: a record type
        named: {n} in PascalCase
          when: {t} is called {n: text}
        named: the name of {t} in PascalCase
        so that:
          it is kept in the table the name of {t}
          it can be added to
            when: it is not so that {t} is only read
            when: {t} has something to give
          it can be changed
            when: it is not so that {t} is only read
            when: {t} has something to change
          it can be removed from
            when: it is not so that {t} is only read

      the property of {c: column}: a property
        when: {c} is in {t: table}
        named: {n} in camelCase
          when: {c} is called {n: text}
        named: the name of {c} in camelCase
        so that:
          it is in the record type of {t}
          it is kept in the column the name of {c}
          it holds {s}
            when: {c} holds {s: sort}
          it may be null
            when: it is not so that {c} is required
          it is in the key
            when: {c} is in the primary key
          it is given
            when: it is not so that {c} is numbered
            when: it is not so that {t} is only read
          it can be other
            when: it is not so that {c} is in the primary key
            when: it is not so that {c} is numbered
            when: it is not so that {t} is only read

      the lookup by {c: column}: a lookup
        about: One key can lead from many rows.
        when: some {foreign key} is from {c}
        when: it is not so that {c} is all of its key
        when: {c} is in {t: table}
        named: "by " {n} in camelCase
          when: {c} is called {n: text}
        named: "by " the name of {c} in camelCase
        so that:
          it is of the record type of {t}
          it goes by the property of {c}
          it finds many

      the lookup for {u: unique key}: a lookup
        when: {u} is on {t: table}
        when: {u} is looked up as {n: text}
        named: {n} in camelCase
        so that:
          it is of the record type of {t}
          it goes by the property of {c}
            when: {c: column} counts in {u}
          it finds one

The library needs no choice at all. A table's name can be changed for the program: with
`class is called "course"`, the type is `Course` and the table is still `class`.

This was tried from an SQL file alone, made to be hard: rows that the database numbers, a
table with nothing else in it, keys of two columns, a unique key with a lookup, a table that
is only read, and every sort of value. The file was parsed, made into a client, printed,
parsed back, compiled, and run. A day came back as the same day in two time zones, and a
number of twenty decimals with all of them.

### 13.6 What the language needs

Two small things, and a repair.

**E19. A name in double quotes.** `{c: text} in double quotes` is there already. This adds
`the name of {p} in double quotes`, for `"onTheShelf"`. The text in a grammar is itself in
double quotes, so there was no way to write one.

**E20. A value beside a name that is written again.** An `each` with `where:` could write
the name alone. It can now also write a value that its `when:` finds:

    each {p: property}, on a line of its own: the name of {p} ": sql(" {c: text} in double quotes "),"
      where: {p} is in {r}
      when: {p} is kept in the column {c}

A property is first written in its type, and here its column is added.

**The repair.** An `each` with a `where:` and no `when:` writes every thing of its kind, and
not only those for which the `where:` holds. No text came out wrong: printing parses what
it wrote, and refused. No grammar in the tool has such a line.

### 13.7 The grammar

    grammar: typescript
    of: client
    about: types and a client for PostgreSQL, by way of the package postgres

    words:
      name: a letter or "_", then letters, digits or "_"
      but not: "ISql", "Numeric", "Bigint", "Date", "Key", "NonNullable", "Pick", "Promise"

    skip: spaces, line ends, "//" to the end of its line

    text:
      the client:
        "import type { ISql } from 'postgres';"
        a blank line
        "export type Numeric = string;"
        a blank line
        "export type Bigint = string;"
        a blank line
        "type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };"
        a blank line
        each {r: record type}, with a blank line between: the record type {r}

      the record type {r: record type}:
        "export type " the name of {r} " = {"
        each {p: property}, on a line of its own: the property {p}
          when: {p} is in {r}
        "}" ";"
        a blank line
        "export const " the name of {r} " = (sql: ISql) => {"
        on a line of its own: "const table = sql(" {t: text} in double quotes ");"
          when: {r} is kept in the table {t}
        on a line of its own: the columns of {r}
        on a line of its own: "const all = sql`" all of {r} "`;"
        on a line of its own: what is asked of {r}
        "}" ";"

      the property {p: property}:
        the name of {p} ": "
        either: "string"
          when: {p} holds text
        or: "Numeric"
          when: {p} holds numeric
        or: "boolean"
          when: {p} holds boolean
        or: "Date"
          when: {p} holds date
        or: "Bigint"
          when: {p} holds bigint
        maybe: " | null"
          when: {p} may be null
        ";"

      the columns of {r: record type}:
        "const column = {"
        each {p: property}, on a line of its own: the name of {p} ": sql(" {c: text} in double quotes "),"
          where: {p} is in {r}
          when: {p} is kept in the column {c}
        "}" ";"

      all of {r: record type}:
        each {p: property}, with ", " between: "${column." the name of {p} "} as " the name of {p} in double quotes
          where: {p} is in {r}

      what is asked of {r: record type}:
        "return {"
        on a line of its own: all the records of {r}
        on a line of its own: one record of {r}
        each {l: lookup}, on a line of its own: the lookup {l}
          when: {l} is of {r}
        maybe: on a line of its own: adding to {r}
          when: {r} can be added to
        maybe: on a line of its own: a change in {r}
          when: {r} can be changed
        maybe: on a line of its own: a removal from {r}
          when: {r} can be removed from
        "}" ";"

      all the records of {r: record type}:
        "all: async (): Promise<" the name of {r} "[]> =>"
        on a line of its own: "await sql<" the name of {r} "[]>`select ${all} from ${table}`,"

      one record of {r: record type}:
        "get: async (key: Key<" the name of {r} ", " the key of {r} ">): Promise<" the name of {r} " | undefined> =>"
        on a line of its own: "(await sql<" the name of {r} "[]>`select ${all} from ${table} where " the row by key of {r} "`)[0],"

      the lookup {l: lookup}:
        the name of {l} ": async (key: Key<" the name of {r: record type} ", "
          when: {l} is of {r}
        each {p: property}, with " | " between: the name of {p} in double quotes
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}
        ">): Promise<"
        either: one found by {l}
          when: {l} finds one
        or: those found by {l}
          when: {l} finds many

      one found by {l: lookup}:
        the name of {r: record type} " | undefined> =>"
          when: {l} is of {r}
        on a line of its own: "(await sql<" the name of {r: record type} "[]>`select ${all} from ${table} where " what is asked by {l} "`)[0],"
          when: {l} is of {r}

      those found by {l: lookup}:
        the name of {r: record type} "[]> =>"
          when: {l} is of {r}
        on a line of its own: "await sql<" the name of {r: record type} "[]>`select ${all} from ${table} where " what is asked by {l} "`,"
          when: {l} is of {r}

      what is asked by {l: lookup}:
        each {p: property}, with " and " between: "${column." the name of {p} "} = ${key." the name of {p} "}"
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}

      adding to {r: record type}:
        "add: async (row: Pick<" the name of {r} ", " what is given to {r} ">): Promise<" the name of {r} "> =>"
        on a line of its own: "(await sql<" the name of {r} "[]>`insert into ${table} (" the columns given to {r} ") values (" the values given to {r} ") returning ${all}`)[0]!,"

      a change in {r: record type}:
        "change: async (row: " the name of {r} "): Promise<" the name of {r} " | undefined> =>"
        on a line of its own: "(await sql<" the name of {r} "[]>`update ${table} set " what can be other in {r} " where " the row of {r} " returning ${all}`)[0],"

      a removal from {r: record type}:
        "remove: async (key: Key<" the name of {r} ", " the key of {r} ">): Promise<" the name of {r} " | undefined> =>"
        on a line of its own: "(await sql<" the name of {r} "[]>`delete from ${table} where " the row by key of {r} " returning ${all}`)[0],"

      the key of {r: record type}:
        each {p: property}, with " | " between: the name of {p} in double quotes
          where: {p} is in {r}
          when: {p} is in the key

      the row by key of {r: record type}:
        each {p: property}, with " and " between: "${column." the name of {p} "} = ${key." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is in the key

      the row of {r: record type}:
        each {p: property}, with " and " between: "${column." the name of {p} "} = ${row." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is in the key

      what is given to {r: record type}:
        each {p: property}, with " | " between: the name of {p} in double quotes
          where: {p} is in {r}
          when: {p} is given

      the columns given to {r: record type}:
        each {p: property}, with ", " between: "${column." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is given

      the values given to {r: record type}:
        each {p: property}, with ", " between: "${row." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is given

      what can be other in {r: record type}:
        each {p: property}, with ", " between: "${column." the name of {p} "} = ${row." the name of {p} "}"
          where: {p} is in {r}
          when: {p} can be other

It prints the library and parses it back to the same model.

#### Limits to know of

- `Numeric` and `Bigint` are text. That is how the package gives them, and a JavaScript
  number would round a large one.
- A `Date` for a day is midnight in UTC. A program that shows it in local time can show the
  day before.
- `all` has no order and no limit. There are no joins, and no change of only some
  properties. The parts are plain SQL, so a program can write its own beside them.
- Parsing reads what this grammar writes, in any layout. It does not read TypeScript in
  general.
- A comment cannot be printed, since parsing skips comments. So the file does not say that
  it was made by a tool.
- Lines are long, as a grammar does not break them. A formatter can.
- A foreign key is the key of the other row, not the row. Nothing in the types says whose
  key it is.
- CI checks the text, and does not compile or run it. That is done by hand, as with
  PostgreSQL and JanusGraph.

### 13.8 Rulings

Ruled by the maintainer 2026-12-28. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q31 | Does the client begin at the SQL schema? | Yes. Types for a program without a database can come from the data model later |
| Q32 | Is it written for the package `postgres`? | Yes. `pg` would need grammars that count |
| Q33 | Is `client` one metamodel for all languages, with a grammar for each? | Yes, and the next language will show whether it holds |
| Q34 | Are large and exact numbers text in the program? | Yes. The alternative is JavaScript's `number`, which is easier to use and can be wrong |
| Q35 | Are the seven rows of §13.3 what a client can be asked? | Yes. Joins, pages and partial changes wait until there is a use for them |
| Q36 | Do grammars get E19 and E20? | Yes |

### 13.9 Building it

14. `client`, and the transformation from `sql-schema`. *Done when* the library gives a
    client model written by hand, and the hard case and what must be refused are tested.
    *Built 2026-12-28*, with the drafts above as they stand.
15. E19, E20, the repair, and `typescript.grammar`. *Done when* the library's model prints as
    the text of §13.2, which parses back to it, compiles, and runs against PostgreSQL.
    *Built 2026-12-28*, with the grammar above as it stands. Where a line writes a value beside a
    name and the facts give two, printing is refused. 300 random SQL schemas were each made
    into a client, which parsed back to its model and passed the compiler.

## 14. A client in a second language, OCaml

> **Status: proposed 2026-12-28, ruled the same day (§14.7), and built.**

### 14.1 What it is for

Q33 ruled that `client` is one metamodel for all languages, and that the next language would
show whether that holds. **It does.** `client` needs no change. The transformation needs one
choice more, for the style of names. What OCaml did ask for is in the grammars.

OCaml was chosen because Vivace is written in it, and because it is far enough from
TypeScript to be a test. A TypeScript type is gone when the program runs, and the package
gives rows as they come. In OCaml a program must also say how each column is read and
written, so a table's columns are gone through many more times.

### 14.2 The text to reach

(§16 has since altered it: a table is called `this`, `change` writes only what is given, and
there are pages.)

It uses the package `caqti`, 3.1. The file begins with

```ocaml
open Caqti.Templater

module Row = Caqti.Template.Row_type

type numeric = string

let numeric : numeric Row.t = Row.string
```

and has this for each table, here `copy`:

```ocaml
module Copy = struct
  type t = {
    name : string;
    title : string option;
    on_the_shelf : bool;
    set_aside_for : string option;
  }

  let t =
    Row.product (fun name title on_the_shelf set_aside_for -> Ok ({ name; title; on_the_shelf; set_aside_for } : t))
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
      @@ Row.proj Row.bool (fun (r : t) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.set_aside_for)
      @@ Row.proj_end

  type key = {
    name : string;
  }

  let key =
    Row.product (fun name -> Ok ({ name } : key))
      @@ Row.proj Row.string (fun (r : key) -> r.name)
      @@ Row.proj_end

  let table = {|"copy"|}

  let columns = {|"name" as "name", "title" as "title", "on_the_shelf" as "on_the_shelf", "set_aside_for" as "set_aside_for"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table

  let get =
    static T.(key -->? t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| where "name" = ?::text|}

  type fresh = {
    name : string;
    title : string option;
    on_the_shelf : bool;
    set_aside_for : string option;
  }

  let fresh =
    Row.product (fun name title on_the_shelf set_aside_for -> Ok ({ name; title; on_the_shelf; set_aside_for } : fresh))
      @@ Row.proj Row.string (fun (r : fresh) -> r.name)
      @@ Row.proj (Row.option Row.string) (fun (r : fresh) -> r.title)
      @@ Row.proj Row.bool (fun (r : fresh) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : fresh) -> r.set_aside_for)
      @@ Row.proj_end

  let add =
    static T.(fresh -->! t) @@
    {|insert into |} ^ table ^ {| ("name", "title", "on_the_shelf", "set_aside_for") select ?::text as "name", ?::text as "title", ?::boolean as "on_the_shelf", ?::text as "set_aside_for" returning |} ^ columns

  let changed =
    Row.product (fun title on_the_shelf set_aside_for (* by *) name -> Ok ({ name; title; on_the_shelf; set_aside_for } : t))
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.title)
      @@ Row.proj Row.bool (fun (r : t) -> r.on_the_shelf)
      @@ Row.proj (Row.option Row.string) (fun (r : t) -> r.set_aside_for)
      (* by *)
      @@ Row.proj Row.string (fun (r : t) -> r.name)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| set "title" = ?::text, "on_the_shelf" = ?::boolean, "set_aside_for" = ?::text where "name" = ?::text returning |} ^ columns

  let remove =
    static T.(key -->? t) @@
    {|delete from |} ^ table ^ {| where "name" = ?::text returning |} ^ columns

  type by_title = {
    title : string;
  }

  let by_title =
    Row.product (fun title -> Ok ({ title } : by_title))
      @@ Row.proj Row.string (fun (r : by_title) -> r.title)
      @@ Row.proj_end

  let by_title =
    static T.(by_title -->* t) @@
    {|select |} ^ columns ^ {| from |} ^ table ^ {| where "title" = ?::text|}

  (* and by_set_aside_for in the same way *)
end
```

**It is requests, and not functions.** A request is a value that says what is asked, with
the types of what goes in and what comes back. The program runs it on its own connection:

```ocaml
Db.find_opt Copy.get { name = "c1" }
Db.find Loan.add { copy = "c1"; member = "Ann" }
Db.collect_list Copy.by_title { title = "Emma" }
```

So one file serves programs that wait, and those that use Lwt or Eio. Only the first was
tried.

| | A row has | Run with |
|---|---|---|
| `all` | | `collect_list` |
| `get`, `change`, `remove` | One or none | `find_opt` |
| `add` | One | `find` |
| A lookup | One or none, or any number | `find_opt` or `collect_list` |

`add` is written as `insert ... select ?::text as "name"`, and not with `values`. A list of
bare `?` could not be parsed back: nothing would say which column each is for.

### 14.3 What was tried

- The library's requests compiled with OCaml 5.3 without a warning, and ran against
  PostgreSQL 16. They did what the TypeScript client did (§13.2), step by step.
- So did the hard schema of §13.5, with a day that stayed the same day in Los Angeles, and a
  number of twenty decimals.
- The seven wrong uses of §13.2 were each refused by the compiler.
- 150 random SQL schemas gave files that parsed back to their models and compiled.

### 14.4 The transformation

It is that of §13.5, with one choice more, about no thing in particular:

    names are in snake_case
      about: As OCaml and Python write them. Without it they are as in TypeScript.

Each `named:` of a property and of a lookup then has a line before it:

    named: the name of {c} in snake_case
      when: names are in snake_case
    named: the name of {c} in camelCase

Types stay in PascalCase, as OCaml's modules are. Without the choice, the outcome is the one
of §13.

### 14.5 What the language needs

**E21. A part beside a name that is written again.** An `each` with `where:` writes a name,
and a value (E20). It can now have a part for the same thing beside the name:

    each {p: property}, on a line of its own: "@@ Row.proj " the codec of {p} " (fun (r : t) -> r." the name of {p} ")"
      where: {p} is in {r}

`the codec of {p}` has an `either:` for each sort of value, which a line cannot have. Such
a part writes no name, and has no `each` and no `where:`. What it says counts as said by the
line, so the check for facts that rest on each other covers it too.

**E22. Found by a value.** An `each` with `where:` had to write the name of what it goes
through. A value will do, if a `where:` finds the thing by it:

    each {p: property}, with ", " between: {c: text} in double quotes
      where: {p} is in {r}
      where: {p} is kept in the column {c}
      when: {p} is given

SQL speaks of columns, and never says what the program calls them. If two properties had
one column, printing would be refused.

On the copy of the tool these came to some twenty lines. The two checks on E21 are not among
them.

### 14.6 The grammar

    grammar: ocaml
    of: client
    about: types and typed requests for PostgreSQL, by way of the package caqti

    words:
      name: a letter or "_", then letters, digits or "_"
      but not:
        "and", "as", "assert", "asr", "begin", "class", "constraint", "do", "done"
        "downto", "else", "end", "exception", "external", "false", "for", "fun"
        "function", "functor", "if", "in", "include", "inherit", "initializer", "land"
        "lazy", "let", "lor", "lsl", "lsr", "lxor", "match", "method", "mod", "module"
        "mutable", "new", "nonrec", "object", "of", "open", "or", "private", "rec", "sig"
        "struct", "then", "to", "true", "try", "type", "val", "virtual", "when", "while"
        "with", "Caqti", "Ok", "Ptime", "Row", "T"

    skip: spaces, line ends

    text:
      the client:
        "open Caqti.Templater"
        a blank line
        "module Row = Caqti.Template.Row_type"
        a blank line
        "type numeric = string"
        a blank line
        "let numeric : numeric Row.t = Row.string"
        a blank line
        each {r: record type}, with a blank line between: the record type {r}

      the record type {r: record type}:
        "module " the name of {r} " = struct"
        on a line of its own: what is in {r}
        "end"

      what is in {r: record type}:
        "type t = {"
        each {p: property}, on a line of its own: the property {p}
          when: {p} is in {r}
        "}"
        a blank line
        the row of {r}
        a blank line
        the key of {r}
        a blank line
        "let table = {|" {t: text} in double quotes "|}"
          when: {r} is kept in the table {t}
        a blank line
        "let columns = {|" the columns of {r} "|}"
        a blank line
        "let all ="
        on a line of its own: the request for all of {r}
        a blank line
        "let get ="
        on a line of its own: the request for one of {r}
        a blank line
        maybe: what is given to {r}
          when: {r} can be added to
        a blank line
        maybe: "let add =" the request to add to {r}
          when: {r} can be added to
        a blank line
        maybe: the row to change in {r}
          when: {r} can be changed
        a blank line
        maybe: "let change =" the request to change {r}
          when: {r} can be changed
        a blank line
        maybe: "let remove =" the request to remove from {r}
          when: {r} can be removed from
        a blank line
        each {l: lookup}, with a blank line between: the lookup {l}
          when: {l} is of {r}

      the property {p: property}:
        the name of {p} " : " the type of {p} ";"

      the type of {p: property}:
        either: the plain type of {p} " option"
          when: {p} may be null
        or: the plain type of {p}

      the plain type of {p: property}:
        either: "string"
          when: {p} holds text
        or: "numeric"
          when: {p} holds numeric
        or: "bool"
          when: {p} holds boolean
        or: "Ptime.t"
          when: {p} holds date
        or: "int64"
          when: {p} holds bigint

      the codec of {p: property}:
        either: "(Row.option " the plain codec of {p} ")"
          when: {p} may be null
        or: the plain codec of {p}

      the plain codec of {p: property}:
        either: "Row.string"
          when: {p} holds text
        or: "numeric"
          when: {p} holds numeric
        or: "Row.bool"
          when: {p} holds boolean
        or: "Row.pdate"
          when: {p} holds date
        or: "Row.int64"
          when: {p} holds bigint

      the names in {r: record type}:
        each {p: property}, with " " between: the name of {p}
          where: {p} is in {r}

      the fields in {r: record type}:
        each {p: property}, with "; " between: the name of {p}
          where: {p} is in {r}

      the row of {r: record type}:
        "let t ="
        on a line of its own: the making of a row of {r}

      the making of a row of {r: record type}:
        "Row.product (fun " the names in {r} " -> Ok ({ " the fields in {r} " } : t))"
        each {p: property}, on a line of its own: "@@ Row.proj " the codec of {p} " (fun (r : t) -> r." the name of {p} ")"
          where: {p} is in {r}
        on a line of its own: "@@ Row.proj_end"

      the key of {r: record type}:
        "type key = {"
        each {p: property}, on a line of its own: the name of {p} " : " the plain type of {p} ";"
          where: {p} is in {r}
          when: {p} is in the key
        "}"
        a blank line
        "let key ="
        on a line of its own: the making of a key of {r}

      the making of a key of {r: record type}:
        "Row.product (fun " the names of a key of {r} " -> Ok ({ " the fields of a key of {r} " } : key))"
        each {p: property}, on a line of its own: "@@ Row.proj " the plain codec of {p} " (fun (r : key) -> r." the name of {p} ")"
          where: {p} is in {r}
          when: {p} is in the key
        on a line of its own: "@@ Row.proj_end"

      the names of a key of {r: record type}:
        each {p: property}, with " " between: the name of {p}
          where: {p} is in {r}
          when: {p} is in the key

      the fields of a key of {r: record type}:
        each {p: property}, with "; " between: the name of {p}
          where: {p} is in {r}
          when: {p} is in the key

      what is given to {r: record type}:
        "type fresh = {"
        each {p: property}, on a line of its own: the name of {p} " : " the type of {p} ";"
          where: {p} is in {r}
          when: {p} is given
        "}"
        a blank line
        "let fresh ="
        on a line of its own: the making of a fresh one of {r}

      the making of a fresh one of {r: record type}:
        "Row.product (fun " the names of a fresh one of {r} " -> Ok ({ " the fields of a fresh one of {r} " } : fresh))"
        each {p: property}, on a line of its own: "@@ Row.proj " the codec of {p} " (fun (r : fresh) -> r." the name of {p} ")"
          where: {p} is in {r}
          when: {p} is given
        on a line of its own: "@@ Row.proj_end"

      the names of a fresh one of {r: record type}:
        each {p: property}, with " " between: the name of {p}
          where: {p} is in {r}
          when: {p} is given

      the fields of a fresh one of {r: record type}:
        each {p: property}, with "; " between: the name of {p}
          where: {p} is in {r}
          when: {p} is given

      the row to change in {r: record type}:
        "let changed ="
        on a line of its own: the making of a changed row of {r}

      the making of a changed row of {r: record type}:
        "Row.product (fun " the names that change in {r} " (* by *) " the names of a key of {r} " -> Ok ({ " the fields in {r} " } : t))"
        each {p: property}, on a line of its own: "@@ Row.proj " the codec of {p} " (fun (r : t) -> r." the name of {p} ")"
          where: {p} is in {r}
          when: {p} can be other
        on a line of its own: "(* by *)"
        each {p: property}, on a line of its own: "@@ Row.proj " the plain codec of {p} " (fun (r : t) -> r." the name of {p} ")"
          where: {p} is in {r}
          when: {p} is in the key
        on a line of its own: "@@ Row.proj_end"

      the names that change in {r: record type}:
        each {p: property}, with " " between: the name of {p}
          where: {p} is in {r}
          when: {p} can be other

      the columns of {r: record type}:
        each {p: property}, with ", " between: {c: text} in double quotes " as " the name of {p} in double quotes
          where: {p} is in {r}
          when: {p} is kept in the column {c}

      the row by a key of {r: record type}:
        each {p: property}, with " and " between: {c: text} in double quotes " = ?::" {s: sort}
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} is in the key
          when: {p} holds {s}

      the columns given to {r: record type}:
        each {p: property}, with ", " between: {c: text} in double quotes
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} is given

      the values given to {r: record type}:
        each {p: property}, with ", " between: "?::" {s: sort} " as " {c: text} in double quotes
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} is given
          when: {p} holds {s}

      the columns that change in {r: record type}:
        each {p: property}, with ", " between: {c: text} in double quotes " = ?::" {s: sort}
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} can be other
          when: {p} holds {s}

      the request for all of {r: record type}:
        "static T.(unit -->* t) @@"
        on a line of its own: "{|select |} ^ columns ^ {| from |} ^ table"

      the request for one of {r: record type}:
        "static T.(key -->? t) @@"
        on a line of its own: "{|select |} ^ columns ^ {| from |} ^ table ^ {| where " the row by a key of {r} "|}"

      the request to add to {r: record type}:
        on a line of its own: "static T.(fresh -->! t) @@"
        on a line of its own: "{|insert into |} ^ table ^ {| (" the columns given to {r} ") select " the values given to {r} " returning |} ^ columns"

      the request to change {r: record type}:
        on a line of its own: "static T.(changed -->? t) @@"
        on a line of its own: "{|update |} ^ table ^ {| set " the columns that change in {r} " where " the row by a key of {r} " returning |} ^ columns"

      the request to remove from {r: record type}:
        on a line of its own: "static T.(key -->? t) @@"
        on a line of its own: "{|delete from |} ^ table ^ {| where " the row by a key of {r} " returning |} ^ columns"

      the lookup {l: lookup}:
        "type " the name of {l} " = {"
        each {p: property}, on a line of its own: the name of {p} " : " the plain type of {p} ";"
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}
        "}"
        a blank line
        "let " the name of {l} " ="
        on a line of its own: the making of what is asked by {l}
        a blank line
        "let " the name of {l} " ="
        either: the request for one by {l}
          when: {l} finds one
        or: the request for many by {l}
          when: {l} finds many

      the making of what is asked by {l: lookup}:
        "Row.product (fun " the names asked by {l} " -> Ok ({ " the fields asked by {l} " } : " the name of {l} "))"
        each {p: property}, on a line of its own: "@@ Row.proj " the plain codec of {p} " (fun (r : " the name of {l} ") -> r." the name of {p} ")"
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}
        on a line of its own: "@@ Row.proj_end"

      the names asked by {l: lookup}:
        each {p: property}, with " " between: the name of {p}
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}

      the fields asked by {l: lookup}:
        each {p: property}, with "; " between: the name of {p}
          where: {l} is of {r: record type}
          where: {p} is in {r}
          when: {l} goes by {p}

      the row asked by {l: lookup}:
        each {p: property}, with " and " between: {c: text} in double quotes " = ?::" {s: sort}
          where: {l} is of {r: record type}
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {l} goes by {p}
          when: {p} holds {s}

      the request for one by {l: lookup}:
        on a line of its own: "static T.(" the name of {l} " -->? t) @@"
        on a line of its own: "{|select |} ^ columns ^ {| from |} ^ table ^ {| where " the row asked by {l} "|}"

      the request for many by {l: lookup}:
        on a line of its own: "static T.(" the name of {l} " -->* t) @@"
        on a line of its own: "{|select |} ^ columns ^ {| from |} ^ table ^ {| where " the row asked by {l} "|}"

#### Limits to know of

- **Fields cannot have the name of an OCaml word.** `open`, `type`, `end` and `to` are
  likely names of columns. Printing is refused, and a choice gives another:
  `class / open is called "is open"`.
- It is long: 446 lines for the library, where TypeScript has 169.
- A lookup that is given the name `t`, `key`, `fresh`, `table` or `columns` would hide what
  the file calls so. The compiler notices only if the types then differ. The names that
  lookups have by themselves begin with `by_`.
- A `numeric` is a string, and a day is a `Ptime.t` at midnight in UTC, as in §13.7.
- In `change`, the key comes last, after a comment, `(* by *)`. Without it a parser could not
  tell where the changed columns end.
- It was tried with `caqti` 3.1 only. Older versions may need another text.
- As with TypeScript, CI checks the text and does not compile it. `caqti` would bring some
  fifty packages.

### 14.7 Rulings

Ruled by the maintainer 2026-12-28. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q37 | Is the second language OCaml? | Yes. Python would be easier, since its numbers and dates are exact and its rows need no codecs, and so would test less |
| Q38 | Is it written for the package `caqti`, version 3? | Yes |
| Q39 | Does it give requests, and leave the running to the program? | Yes. Functions would tie it to one way of waiting |
| Q40 | Is the style of names a choice of the one transformation? | Yes. The alternative is a transformation for each language, nearly all the same |
| Q41 | Do grammars get E21 and E22? | Yes |

### 14.8 Building it

16. E21 and E22, with their checks, and the choice of style. *Done when* each is tested, with
    what must be refused, and the TypeScript of §13 is unchanged.
    *Built 2026-12-28.* The grammar of §14.6 is sound on it, and gives the text of §14.2.
17. `ocaml.grammar`. *Done when* the library's text is that of §14.2, parses back to its
    model, compiles, and runs against PostgreSQL.
    *Built 2026-12-28.* The hard schema's text also compiled and ran, and what §14.3 lists was
    done again with the built tool.

## 15. Types from the data model

> **Status: proposed 2026-12-28, ruled 2026-12-28 (§15.8), and built.**

### 15.1 What it is for

The clients of §13 and §14 begin at a SQL schema, and their types are rows. Q31 left types
for a program without a database to come from the data model. Such a program may keep its
records in memory, in a file, or send them on.

    domain model  ->  data model  ->  types model  ->  text
                                choices      a grammar for each language

It is another metamodel than `client`, since there are no tables or columns to speak of. In
return, two things are kept that SQL's rows do not say: **which record a field leads to**,
and names as they were first written.

### 15.2 The text to reach

In TypeScript, the whole of it for the library:

```ts
export type Day = string;

export type Member = {
  name: string;
};

export type Title = {
  name: string;
};

export type Copy = {
  name: string;
  title?: TitleKey;
  onTheShelf: boolean;
  setAsideFor?: MemberKey;
};

export type Loan = {
  copy: CopyKey;
  member: MemberKey;
};

export type Hold = {
  member: MemberKey;
  title: TitleKey;
};

export type Reminder = {
  member: MemberKey;
  copy: CopyKey;
};

export type MemberKey = Member["name"];
export type TitleKey = Title["name"];
export type CopyKey = Copy["name"];
export type LoanKey = Loan["copy"];
export type HoldKey = Pick<Hold, "member" | "title">;
export type ReminderKey = Pick<Reminder, "member" | "copy">;
```

In OCaml, the first part of it:

```ocaml
[@@@warning {|-30|}]

type day = string

type
  member_key = (* Member.name *) string and
  title_key = (* Title.name *) string and
  copy_key = (* Copy.name *) string and
  loan_key = (* Loan.copy *) copy_key and
  hold_key = (* Hold *) { member : member_key; title : title_key } and
  reminder_key = (* Reminder *) { member : member_key; copy : copy_key }

module Member = struct
  type t = {
    name : string;
  }
end

module Title = struct
  type t = {
    name : string;
  }
end

module Copy = struct
  type t = {
    name : string;
    title : title_key option;
    on_the_shelf : bool;
    set_aside_for : member_key option;
  }
end
```

- **A field that points to a record has its key, and not the record.** So records can be
  written as JSON, compared, and changed one at a time, and circles do no harm.
- **A key is the value itself** where one field identifies the record, and otherwise a small
  record of the fields that do. The key of a loan is the key of its copy.
- In TypeScript a record can be used where its key of several fields is wanted.
- In OCaml a type must come before its use, and a grammar cannot put things in order. So the
  keys come first and all together, with `and`. Which field a key is, is a comment there,
  and is parsed.

### 15.3 What was tried

- The library, and a harder data model: numbers, dates, records that point to their own type,
  a key within a key, and a field called `done`.
- Both gave files that parsed back to their models, compiled, and served a small program.
  TypeScript was at its strictest, and OCaml had the warnings that dune makes errors.
- 200 random data models did so too, in both languages, and all compiled.
- Wrong uses were refused by both compilers: a field left out or misspelled, a record in
  place of its key, one value for a key of two, half of such a key, and a number for text.
  **One was not:** a member's key where a copy's is wanted, as both are text (Q44).

### 15.4 The metamodel and the transformation

    domain: types
    about: the records that a program keeps, and the keys by which one leads to another

    kinds: record type, key type, property (properties)

    values:
      sort: text, number, boolean, date

    facts:
      {property} is in {record type}
        about: The property is one of the record type's own.
        exactly one {record type}

      {property} holds {sort}
        about: The property has a plain value.
        at most one {sort}

      {property} holds {key type}
        about: The property has the key of another record.
        at most one {key type}

      {property} may be missing
        about: A record is complete without it.

      {key type} is of {record type}
        about: It tells one record of the type from another.
        exactly one {record type}

      {key type} is the value of {property}
        about: That one value is the key.
        at most one {property}

      {key type} has {property}
        about: The key is made of this value and the other such ones.

    must hold:
      type names differ
        for each: {a: record type}, {b: record type}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      key type names differ
        for each: {a: key type}, {b: key type}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      no key type has the name of a record type
        for each: {k: key type}, {r: record type}
        then: the name of {k} is not the name of {r}

      property names differ within a record type
        for each: {a: property}, {b: property}, {r: record type}
        when: {a} is in {r}
        when: {b} is in {r}
        when: {a} is not {b}
        then: the name of {a} is not the name of {b}

      every record type has something in it
        for each: {r: record type}
        then: some {property} is in {r}

      a record type has one key type at most
        for each: {a: key type}, {b: key type}, {r: record type}
        when: {a} is of {r}
        when: {b} is of {r}
        then: {a} is {b}

      a property has one sort of content
        for each: {p: property}
        either: {p} holds some {sort}
        or: {p} holds some {key type}
        not both

      a key is one value, or is made of some
        for each: {k: key type}
        either: {k} is the value of some {property}
        or: {k} has some {property}
        not both

      a key that is one value is in its record, and never missing
        for each: {k: key type}, {p: property}, {r: record type}
        when: {k} is of {r}
        when: {k} is the value of {p}
        then: {p} is in {r}
        then: it is not so that {p} may be missing

      what a key is made of is in its record, and never missing
        for each: {k: key type}, {p: property}, {r: record type}
        when: {k} is of {r}
        when: {k} has {p}
        then: {p} is in {r}
        then: it is not so that {p} may be missing

The transformation has the choice of style of §14.4, and names for what a language will not
have by its own. Two record types whose keys go round in a circle are refused.

    transformation: types from records
    about: a type for each record type, and one for its key, by which other records lead to it
    from: data-model
    to: types

    choices:
      {r: record type} is called {text}
        about: The name of its type, where it is not the record type's own.
        at most one {text}
      {f: field} is called {text}
        about: The name of its property, where it is not the field's own.
        at most one {text}
      names are in snake_case
        about: As OCaml and Python write them. Without it they are as in TypeScript.

    defines:
      something other than {f: field} identifies its record
        about: So the field alone does not tell one record from another.
        when: {f} is in {r: record type}
        when: {o: field} is in {r}
        when: {o} is not {f}
        when: {o} identifies its record
      {a: record type} is identified through {b: record type}
        about: The key of the one has the key of the other in it.
        no circles
        when: {f: field} is in {a}
        when: {f} identifies its record
        when: {f} points to {b}

    rules:
      the type of {r: record type}: a record type
        named: {n} in PascalCase
          when: {r} is called {n: text}
        named: the name of {r} in PascalCase

      the key of {r: record type}: a key type
        named: {n} " key" in snake_case
          when: {r} is called {n: text}
          when: names are in snake_case
        named: {n} " key" in PascalCase
          when: {r} is called {n: text}
        named: the name of {r} " key" in snake_case
          when: names are in snake_case
        named: the name of {r} " key" in PascalCase
        so that:
          it is of the type of {r}
          it is the value of the property of {f}
            when: {f: field} is in {r}
            when: {f} identifies its record
            when: it is not so that something other than {f} identifies its record
          it has the property of {f}
            when: {f: field} is in {r}
            when: {f} identifies its record
            when: something other than {f} identifies its record

      the property of {f: field}: a property
        when: {f} is in {r: record type}
        named: {n} in snake_case
          when: {f} is called {n: text}
          when: names are in snake_case
        named: {n} in camelCase
          when: {f} is called {n: text}
        named: the name of {f} in snake_case
          when: names are in snake_case
        named: the name of {f} in camelCase
        so that:
          it is in the type of {r}
          it holds text
            when: {f} holds text
          it holds number
            when: {f} holds number
          it holds boolean
            when: {f} holds yes/no
          it holds date
            when: {f} holds date
          it holds the key of {target}
            when: {f} points to {target: record type}
          it may be missing
            when: {f} may be missing

### 15.5 What the language needs

**E23. A part beside a name can write the names of other things.** E21 forbade such a part
to write any name. The type of a property may be the name of a key, `member_key`, and in
OCaml it is said beside the property a second time, in the key. So the part may now write
every name but that of the thing it stands beside. It is a change of the check alone, two
lines of it. TypeScript does not need it.

### 15.6 The grammars

    grammar: typescript-types
    of: types
    about: a type for each record type, and one for its key

    words:
      name: a letter or "_", then letters, digits or "_"
      but not: "Day", "Pick"

    skip: spaces, line ends, "//" to the end of its line

    text:
      the types:
        "export type Day = string;"
        a blank line
        each {r: record type}, with a blank line between: the record type {r}
        a blank line
        each {k: key type}, with a line end between: the key type {k}

      the record type {r: record type}:
        "export type " the name of {r} " = {"
        each {p: property}, on a line of its own: the property {p}
          when: {p} is in {r}
        "}" ";"

      the property {p: property}:
        the name of {p}
        either: "?: "
          when: {p} may be missing
        or: ": "
        either: "string"
          when: {p} holds text
        or: "number"
          when: {p} holds number
        or: "boolean"
          when: {p} holds boolean
        or: "Day"
          when: {p} holds date
        or: the name of {k: key type}
          when: {p} holds {k}
        ";"

      the key type {k: key type}:
        "export type " the name of {k} " = "
        either: the name of {r: record type} "[" the name of {p: property} in double quotes "]"
          where: {p} is in {r}
          when: {k} is of {r}
          when: {k} is the value of {p}
        or: "Pick<" the name of {r: record type} ", " the parts of {k} ">"
          when: {k} is of {r}
        ";"

      the parts of {k: key type}:
        each {p: property}, with " | " between: the name of {p} in double quotes
          where: {k} is of {r: record type}
          where: {p} is in {r}
          when: {k} has {p}

and

    grammar: ocaml-types
    of: types
    about: a module for each record type, and before them a type for each key

    words:
      name: a letter or "_", then letters, digits or "_"
      but not:
        "and", "as", "assert", "asr", "begin", "class", "constraint", "do", "done"
        "downto", "else", "end", "exception", "external", "false", "for", "fun"
        "function", "functor", "if", "in", "include", "inherit", "initializer", "land"
        "lazy", "let", "lor", "lsl", "lsr", "lxor", "match", "method", "mod", "module"
        "mutable", "new", "nonrec", "object", "of", "open", "or", "private", "rec", "sig"
        "struct", "then", "to", "true", "try", "type", "val", "virtual", "when", "while"
        "with"

    skip: spaces, line ends

    text:
      the types:
        "[@@@warning {|-30|}]"
        a blank line
        "type day = string"
        a blank line
        "type"
        each {k: key type}, on a line of its own, with " and" between: the key type {k}
        a blank line
        each {r: record type}, with a blank line between: the record type {r}

      the key type {k: key type}:
        the name of {k} " = "
        either: "(* " the name of {r: record type} "." the name of {p: property} " *) " the type of {p}
          where: {p} is in {r}
          when: {k} is of {r}
          when: {k} is the value of {p}
        or: "(* " the name of {r: record type} " *) { " the parts of {k} " }"
          when: {k} is of {r}

      the parts of {k: key type}:
        each {p: property}, with "; " between: the name of {p} " : " the type of {p}
          where: {k} is of {r: record type}
          where: {p} is in {r}
          when: {k} has {p}

      the record type {r: record type}:
        "module " the name of {r} " = struct"
        on a line of its own: what is in {r}
        "end"

      what is in {r: record type}:
        "type t = {"
        each {p: property}, on a line of its own: the property {p}
          when: {p} is in {r}
        "}"

      the property {p: property}:
        the name of {p} " : " the type of {p}
        maybe: " option"
          when: {p} may be missing
        ";"

      the type of {p: property}:
        either: "string"
          when: {p} holds text
        or: "float"
          when: {p} holds number
        or: "bool"
          when: {p} holds boolean
        or: "day"
          when: {p} holds date
        or: the name of {k: key type}
          when: {p} holds {k}

The warning that is switched off is about two keys with a field of the same name. OCaml tells
them apart by the type that is wanted, and dune would make an error of it.

### 15.7 Limits to know of

- **A day is text**, like `2026-03-01`, and nothing checks that it is one. In exchange it is
  exact, can be compared and sorted, and is the same in JSON. A row of a client has a `Date`
  or a `Ptime.t`, so the two do not mix without a step between.
- A number is the language's own, `number` or `float`, and not exact. In a client it is text
  (Q34), since there a database's exact number would be spoiled.
- There are no lists, such as the loans of a member. A program finds them by the key.
- Nothing is made that reads JSON, or that checks it.
- In OCaml a field cannot have the name of one of its words, as in §14.6. A choice gives
  another.

### 15.8 Rulings

Ruled by the maintainer 2026-12-28. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q42 | Is there a metamodel `types` beside `client`, made from the data model? | Yes |
| Q43 | Does a field that points to a record have its key? | Yes. The record itself is easier to walk through, but cannot be written as JSON when records lead to each other |
| Q44 | Are keys plain values, so that a member's key can be taken for a copy's? | Yes. Distinct types would refuse that, but each key must then be wrapped, or marked with `as`, wherever one is made |
| Q45 | Is a day text, and a number the language's own? | Yes |
| Q46 | In TypeScript, is what may be missing left out, `title?:`, and not `null`? | Yes, as the JSON Schema of §10 has it. A client has `null`, as a database does |
| Q47 | Do grammars get E23? | Yes |

### 15.9 Building it

18. The metamodel `types`, `types-from-records.transform`, and `typescript-types.grammar`.
    *Done when* the library's model is one written by hand, its text is that of §15.2 and
    parses back, and both the library and a harder case compile.
    *Built 2026-12-28.*
19. E23 and `ocaml-types.grammar`. *Done when* the same holds in OCaml, and what a part
    beside a name must not write is still refused.
    *Built 2026-12-29.*

## 16. More that a client can be asked

> **Status: proposed 2026-12-29, ruled 2026-12-29 (§16.7), and built.** The language
> needed nothing new.

### 16.1 What it is for

Q35 left three things until there was a use for them: joins, pages and partial changes. As
they are, the clients of §13 and §14

- give the copy of a loan, and need another question for that copy's title,
- give all of a table at once, however long it is, and
- change a record only by writing every value of it. If two programs change different values
  of one record at a time, the second puts back what the first one changed.

### 16.2 A value brought along a foreign key

A choice says it, one value at a time:

    loan to copy brings copy.title as "title"

A loan then has a title as well, in whatever the client gives:

```ts
export type Loan = {
  copy: string;
  member: string;
  title: string | null;
};

export const Loan = (sql: ISql) => {
  const table = sql("loan");
  const column = {
    copy: sql("copy"),
    member: sql("member"),
  };
  const all = sql`this.${column.copy} as "copy", this.${column.member} as "member", (select other.${sql("title")} from ${sql("copy")} as other where other.${sql("name")} = this.${sql("copy")}) as "title"`;
  return {
    all: async (): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Loan, "copy">): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.copy}) > (${after.copy})` : sql``} order by this.${column.copy} limit ${limit}`,
    get: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`select ${all} from ${table} as this where this.${column.copy} = ${key.copy}`)[0],
    byMember: async (key: Key<Loan, "member">): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member}`,
    add: async (row: Pick<Loan, "copy" | "member">): Promise<Loan> =>
      (await sql<Loan[]>`insert into ${table} as this (${column.copy}, ${column.member}) values (${row.copy}, ${row.member}) returning ${all}`)[0]!,
    change: async (row: Key<Loan, "copy"> & Partial<Pick<Loan, "member">>): Promise<Loan | undefined> =>
      (await sql<Loan[]>`update ${table} as this set ${column.member} = ${row.member === undefined ? column.member : sql`${row.member}`} where this.${column.copy} = ${row.copy} returning ${all}`)[0],
    remove: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`delete from ${table} as this where this.${column.copy} = ${key.copy} returning ${all}`)[0],
  };
};
```

In OCaml the same is said in the module's `columns`, and `Loan.t` has `title`.

**It is a small query within the other, and not a join.** So it can stand wherever columns
can, also after `insert`, `update` and `delete`, and nothing else in the text has to know of
it. It costs little where few rows are read. On 100,000 loans:

| | Within | Join |
|---|---|---|
| All of them | 130 to 170 ms | 44 ms |
| 1,000 in order | 2.2 ms | 1.9 ms |
| Those of one member, 100 | 1.4 ms | 0.7 ms |

A brought value is only read. It cannot be given, changed, or looked up by. It may be null if
the key or the value may be.

### 16.3 Pages

`page(limit, after?)` gives so many records in the order of the key, and those after a given
one:

```ts
const first = await Copy(sql).page(50);
const next = await Copy(sql).page(50, first.at(-1));
```

It goes by the key, and not by how many to leave out. So the database finds the place by its
index, however far on it is, and no record is given twice when others come or go meanwhile.

In OCaml there are two requests, as each has its own parameters:

```ocaml
Db.collect_list Copy.first 50
Db.collect_list Copy.after ({ name = "c50" }, 50)
```

They read:

```ocaml
  let columns = {|this."copy" as "copy", this."member" as "member", (select other."title" from "copy" as other where other."name" = this."copy") as "title"|}

  let all =
    static T.(unit -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this|}

  let first =
    static T.(int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this order by this."copy" limit ?::integer|}

  let after =
    static T.(t2 key int -->* t) @@
      {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (this."copy") > (?::text /* "copy" */) order by this."copy" limit ?::integer|}
```

### 16.4 Partial changes

`change` writes only what it is given, and leaves the rest as it is in the database:

```ts
    change: async (row: Key<Copy, "name"> & Partial<Pick<Copy, "title" | "onTheShelf" | "setAsideFor">>): Promise<Copy | undefined> =>
      (await sql<Copy[]>`update ${table} as this set ${column.title} = ${row.title === undefined ? column.title : sql`${row.title}`}, ${column.onTheShelf} = ${row.onTheShelf === undefined ? column.onTheShelf : sql`${row.onTheShelf}`}, ${column.setAsideFor} = ${row.setAsideFor === undefined ? column.setAsideFor : sql`${row.setAsideFor}`} where this.${column.name} = ${row.name} returning ${all}`)[0],
```

```ts
await Copy(sql).change({ name: "c1", onTheShelf: false });
await Copy(sql).change({ name: "c1", title: null });
```

A whole record can still be given, so programs written for §13 go on as they were.

In OCaml, `changes` makes what `change` takes, with an argument for each value that can be
other:

```ocaml
Db.find_opt Copy.change (Copy.changes ~on_the_shelf:false { name = "c1" })
Db.find_opt Copy.change (Copy.changes ~title:None { name = "c1" })
```

This takes the place of the change by a whole record in §14, and a program that used that has
to be altered. It is written so, with a function that all the modules share:

```ocaml
let or_same c =
  Row.product (fun changed v -> Ok (if changed then v else None))
  @@ Row.proj Row.bool Option.is_some
  @@ Row.proj (Row.option c) Fun.id
  @@ Row.proj_end
```

```ocaml
  type changes = {
    name : string;
    title : string option option;
    on_the_shelf : bool option;
    set_aside_for : string option option;
  }

  let changes ?title ?on_the_shelf ?set_aside_for ({ name } : key) : changes =
    { title; on_the_shelf; set_aside_for; (* by *) name }

  let changed =
    Row.product (fun title on_the_shelf set_aside_for (* by *) name -> Ok ({ title; on_the_shelf; set_aside_for; (* by *) name } : changes))
      @@ Row.proj (or_same (Row.option Row.string)) (fun (r : changes) -> r.title)
      @@ Row.proj (or_same Row.bool) (fun (r : changes) -> r.on_the_shelf)
      @@ Row.proj (or_same (Row.option Row.string)) (fun (r : changes) -> r.set_aside_for)
      (* by *)
      @@ Row.proj Row.string (fun (r : changes) -> r.name)
      @@ Row.proj_end

  let change =
    static T.(changed -->? t) @@
    {|update |} ^ table ^ {| as this set "title" = case when ?::boolean then ?::text else this."title" end, "on_the_shelf" = case when ?::boolean then ?::boolean else this."on_the_shelf" end, "set_aside_for" = case when ?::boolean then ?::text else this."set_aside_for" end where this."name" = ?::text returning |} ^ columns
```

### 16.5 What was tried

- Both clients of the library and of the harder schema (§13.5), compiled, and run against
  PostgreSQL 16: pages by one column and by two, in the order of numbers and not of text;
  a change of one value, to null, of nothing, and of no such record; brought values of every
  request, two of them from one table by two keys; exact numbers, and dates in Los Angeles.
- Seven wrong uses in each language, all refused by the compiler. Among them: null for a
  value that is never null, a change without the key, a change of a brought value, and a page
  after something that is not a key.
- 150 random schemas in each language, with some 3,000 brought values between them. All
  parsed back and compiled. The TypeScript ones were also asked for everything, and for a
  page, of 500 real tables.

### 16.6 The changes

**The metamodel `client`.** A property is kept in a column, or found in another record:

      {property} is kept in the column {text}
        about: Its values are those of that column, in the record type's own table.
        at most one {text}

      {property} is found through the column {text}
        about: Its value is in another record, which that column of its own table leads to.
        at most one {text}

      {property} is read from the table {text}
        about: The table of that other record.
        at most one {text}

      {property} is read from the column {text}
        about: The column of that table with its value.
        at most one {text}

      {property} is looked for in the column {text}
        about: The column of that table with the value of the column that leads there.
        at most one {text}

    ...

      a property is kept in a column, or found in another record
        for each: {p: property}
        either: {p} is kept in the column some {text}
        or: {p} is found through the column some {text}
        not both

      what is found in another record says where
        for each: {p: property}
        when: {p} is found through the column some {text}
        then: {p} is read from the table some {text}
        then: {p} is read from the column some {text}
        then: {p} is looked for in the column some {text}

      what leads to another record is a column of the same one
        for each: {p: property}, {r: record type}
        when: {p} is found through the column {c: text}
        when: {p} is in {r}
        then: some {q: property} is in {r}
        then: {q} is kept in the column {c}

      what is found in another record is only read
        for each: {p: property}
        when: {p} is found through the column some {text}
        then: it is not so that {p} is in the key
        then: it is not so that {p} is given
        then: it is not so that {p} can be other

      no lookup goes by what is found in another record
        for each: {l: lookup}, {p: property}
        when: {l} goes by {p}
        then: {p} is kept in the column some {text}

No lookup can be named `page`, `first` or `after`.

Pages and partial changes add nothing to it: every record type has a key, so each has pages,
and what can change is said already.

**The transformation** gets the choice, a requirement, and a rule:

      {k: foreign key} brings {c: column} as {text}
        about: Its records also have that value, of the row that the key leads to.
        at most one {text}

    ...

    requires:
      a foreign key brings what is in the table it leads to
        for each: {k: foreign key}, {c: column}, {t: table}
        when: {k} brings {c} as some {text}
        when: {k} leads to {t}
        then: {c} is in {t}

    ...

      the property that {k: foreign key} brings from {c: column}: a property
        when: {k} brings {c} as {n: text}
        when: {k} is from {o: column}
        when: {o} is in {t: table}
        named: {n} in snake_case
          when: names are in snake_case
        named: {n} in camelCase
        so that:
          it is in the record type of {t}
          it is found through the column the name of {o}
          it is read from the table the name of {other}
            when: {k} leads to {other: table}
          it is read from the column the name of {c}
          it is looked for in the column the name of {i}
            when: {k} leads to {other: table}
            when: {i: column} is in {other}
            when: {i} is in the primary key
          it holds {s}
            when: {c} holds {s: sort}
          it may be null
            when: it is not so that {c} is required
          it may be null
            when: it is not so that {o} is required

**The grammars.** Each table is now called `this` in what is asked, and that of another record
`other`. A column is always one of `this`, since after `order by` its bare name could be
taken for a property of that name. The new parts in TypeScript:

      all of {r: record type}:
        each {p: property}, with ", " between: "this.${column." the name of {p} "} as " the name of {p} in double quotes
          where: {p} is in {r}
          where: {p} is kept in the column {c: text}
        each {p: property}: ", (select " what is read for {p} " = this.${sql(" {k: text} in double quotes ")}) as " the name of {p} in double quotes
          where: {p} is in {r}
          when: {p} is found through the column {k}

      what is read for {p: property}:
        "other.${sql(" {c: text} in double quotes ")} from ${sql(" {t: text} in double quotes ")} as other where other.${sql(" {k: text} in double quotes ")}"
          when: {p} is read from the column {c}
          when: {p} is read from the table {t}
          when: {p} is looked for in the column {k}

      a page of {r: record type}:
        "page: async (limit: number, after?: Key<" the name of {r} ", " the key of {r} ">): Promise<" the name of {r} "[]> =>"
        on a line of its own: "await sql<" the name of {r} "[]>`select ${all} from ${table} as this ${after ? sql`where (" the order of {r} ") > (" what comes before in {r} ")` : sql``} order by " the order of {r} " limit ${limit}`,"

      the order of {r: record type}:
        each {p: property}, with ", " between: "this.${column." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is in the key

      what comes before in {r: record type}:
        each {p: property}, with ", " between: "${after." the name of {p} "}"
          where: {p} is in {r}
          when: {p} is in the key

      what can be other in {r: record type}:
        each {p: property}, with ", " between: "${column." the name of {p} "} = ${row." the name of {p} " === undefined ? column." the name of {p} " : sql`${row." the name of {p} "}`}"
          where: {p} is in {r}
          when: {p} can be other

      what can change in {r: record type}:
        each {p: property}, with " | " between: the name of {p} in double quotes
          where: {p} is in {r}
          when: {p} can be other

and the chief ones in OCaml:

      the source of {p: property}:
        either: "this." {c: text} in double quotes
          when: {p} is kept in the column {c}
        or: "(select other." {c: text} in double quotes " from " {t: text} in double quotes " as other where other." {k: text} in double quotes " = this." {q: text} in double quotes ")"
          when: {p} is read from the column {c}
          when: {p} is read from the table {t}
          when: {p} is looked for in the column {k}
          when: {p} is found through the column {q}

      the request for those after one of {r: record type}:
        "static T.(t2 key int -->* t) @@"
        on a line of its own: "{|select |} ^ columns ^ {| from |} ^ table ^ {| as this where (" the order of {r} ") > (" the sorts of a key of {r} ") order by " the order of {r} " limit ?::integer|}"

      the sorts of a key of {r: record type}:
        each {p: property}, with ", " between: "?::" {s: sort} " /* " {c: text} in double quotes " */"
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} is in the key
          when: {p} holds {s}

      the row to change in {r: record type}:
        "type changes = {"
        each {p: property}, on a line of its own: the name of {p} " : " the plain type of {p} ";"
          where: {p} is in {r}
          when: {p} is in the key
        each {p: property}, on a line of its own: the name of {p} " : " the changed type of {p} ";"
          where: {p} is in {r}
          when: {p} can be other
        "}"
        a blank line
        "let changes " the names that may change in {r} " ({ " the fields of a key of {r} " } : key) : changes ="
        on a line of its own: "{ " the fields that change in {r} "; (* by *) " the fields of a key of {r} " }"
        a blank line
        "let changed ="
        on a line of its own: the making of a changed row of {r}

      the columns that change in {r: record type}:
        each {p: property}, with ", " between: {c: text} in double quotes " = case when ?::boolean then ?::" {s: sort} " else this." {c} in double quotes " end"
          where: {p} is in {r}
          where: {p} is kept in the column {c}
          when: {p} can be other
          when: {p} holds {s}

The comments in the text, `/* "copy" */` and `(* by *)`, say to a parser what it could not
tell otherwise.

#### Limits to know of

- **It leads one way.** A loan can bring what its copy has. A title cannot bring its copies:
  that is a lookup, asked for each title.
- It goes one step. What the title of a loan's copy has in its turn cannot be brought.
- When a row that refers to itself is added or changed, what it brings from itself is as it
  was before.
- Each brought value is a query of its own, so ten of them from one record are ten.
- Pages have the order of the key only, and lookups have no pages.
- In TypeScript a value that is `undefined` counts as not given. So after an empty page,
  `page(50, last.at(-1))` begins again at the start: a program stops at a page that is not full.
- Parsing does not notice when one of several mentions is gone, such as the second column of
  a key in `order by` or in `get`. What is left says the same model. It has been so since §13.
  (§17 has changed this.)

### 16.7 Rulings

Ruled by the maintainer 2026-12-29. Each was accepted as proposed:

| # | Question | Ruling |
|---|---|---|
| Q48 | Are joins values brought along a foreign key, flat in the record? | Yes. A whole record within the other would need text that takes each row apart, in both languages |
| Q49 | Is each read by a query within the other, and not a join? | Yes. It is slower where a whole large table is read, and simpler everywhere |
| Q50 | Is each brought value chosen and named by a choice? | Yes. None are brought unasked |
| Q51 | Do pages go by the key, for all records of a type only? | Yes. Other orders and pages of lookups can come when wanted |
| Q52 | Does `change` write only what is given, also in OCaml, where programs must be altered? | Yes |
| Q53 | Does the library's example bring the title of a loan? | Yes, so that the example and its test show it |

### 16.8 Building it

20. Brought values: the metamodel, the transformation, and both grammars. And partial
    changes, since the whole record that OCaml's `change` took cannot be made up by a program
    once a value in it is brought. *Done when* the library's loans have their title, in texts
    that parse back, compile and run, and what must not hold is refused.
    *Built 2026-12-29.* The draft's TypeScript said each column twice, in `column` and in
    `all`, so a text that had lost one of them was still taken. It now says it once, as in §13.
21. Pages in both grammars. *Done when* they are in the library's texts, and what §16.5 lists
    has been done again with the built tool.
    *Built 2026-12-29.*

## 17. A text that agrees with itself

> **Built, and ruled as proposed, 2026-12-29 (§17.5).**

### 17.1 What was wrong

A client says each column many times. If one mention was deleted by hand, the text was still
parsed, as the same model, though it no longer did the same:

| Damage to `library.ts` or `library.ml` | What the program would do |
|---|---|
| `order by member, title` loses `title` | Skip or repeat records between pages |
| `where member = … and title = …` loses the second in `get` | Give a record of another key |
| `values (${row.member}, ${row.title})` turned round | Write each value in the other's column |

The parser took what was there, stated its facts, and never asked whether more was due.

### 17.2 The rule

**What the grammar would print at a place must be there.** The printer already decides this,
from the facts. So the parser now notes what it took at each `each`, `maybe:` and `either:`.
Once the whole text is read, it asks of each what the printer would have written, and refuses
the text where the two differ:

    Does not agree with itself (1)
      - The property "Hold / title" is left out here. Elsewhere the text says that it belongs. [line 140]

This is a change to the parser alone. Every grammar gains it, and none had to be changed for
it but one.

**E24. `in any order`.** The order of a list is held to that in which its things are first
written. In SQL, `primary key (number, room)` is right whatever the order of the columns, and
§11.7 lets it pass. So a grammar can say that a list which names things again has no order:

      each {c: column}, in any order, with ", " between: the name of {c}

`sql.grammar` says it of its two kinds of key. Nothing may be there twice, also then.

### 17.3 What was tried

- About 21,900 damaged texts in all eight grammars: pieces and lines cut, doubled and turned
  round, words put for others. Each was refused, or was the exact text of another model.
  Of some 10,000 such texts, the parser before took 61 whose damage it did not notice. With
  `in any order`, the same 10,000 were run again: only SQL keys in another order are let by.
- 300 random schemas with clients in both languages were printed and parsed back as before,
  and so were all the texts by hand in the tests. None was refused wrongly.
- A schema of 400 tables with 12 columns each parses in 2.5 seconds and not 1.6. Printing its
  client, which parses it again, takes 38 seconds and not 32.

### 17.4 Limits to know of

- What is said in one place only cannot be missed. A column deleted from an SQL table is a
  table without that column.
- It is the text that is checked, and not the program that it is. A text that agrees with
  itself can still be wrong about the database.

### 17.5 Rulings

| | Question | Ruling |
|---|---|---|
| Q54 | Is a text refused where it does not agree with itself, or parsed with a warning? | Refused. A model must not come from a text that says two things |
| Q55 | Is the order of what is named again held to, unless the grammar says `in any order`? | Yes. Otherwise two values that change places are not noticed |
| Q56 | Do the keys of SQL stay in any order? | Yes, as §11.7 has it. The model does not keep that order |

## 18. Lists, two steps, and pages of lookups

> **Proposed and ruled as proposed, 2026-12-29 (§18.8), and built.** Everything below was run with a copy of
> the tool. The language needed one small thing, E25.

### 18.1 What it is for

§16.6 left three things open. A program can now have:

| | Example in the library | How it is had |
|---|---|---|
| A list from the records that lead to one | A member with the copies they have borrowed | A choice |
| A value from two records away | A loan with the title of its copy, from `title` itself | A choice |
| Pages of a lookup | The first 20 loans of a member, then the next 20 | Always there |

      loan to member gathers loan.copy as "borrowed"
      loan to copy then copy to title brings title.name as "heading"

### 18.2 A list

`member.borrowed` is then `string[]` in TypeScript and `string list` in OCaml, in the order
of its values, and empty when there are none. It is a list of one value each, and not of
whole records: those are what the lookup `byMember` gives. In TypeScript:

      const all = sql`this.${column.name} as "name", array(select other.${sql("copy")} from ${sql("loan")} as other where other.${sql("member")} = this.${sql("name")} order by 1) as "borrowed"`;

The package `postgres` reads an array as it reads the values in it. `caqti` 3 has no arrays.
So in OCaml a list comes as one text, each value written in hexadecimal digits, with commas
between. No value can then be taken for two:

    (select string_agg(encode(convert_to(to_json(other."copy") #>> '{}', 'UTF8'), 'hex'), ',' order by other."copy") from "loan" as other where other."member" = this."name")

and is read by a few lines at the top of the text, which need no other package:

    let list of_text =
      let byte s i = Char.chr (int_of_string ({|0x|} ^ String.sub s (2 * i) 2)) in
      let text s = String.init (String.length s / 2) (byte s) in
      let read s = List.map (fun s -> of_text (text s)) (String.split_on_char ',' s) in
      Row.product (fun s -> Ok (Option.fold ~none:[] ~some:read s))
      @@ Row.proj (Row.option Row.string) (fun _ -> invalid_arg {|A list is only read.|})
      @@ Row.proj_end

    let day s = Scanf.sscanf s {|%d-%d-%d|} (fun y m d -> Option.get (Ptime.of_date (y, m, d)))

What is gathered must be a column that is never null, so that no list has a null in it.

### 18.3 Two steps

One query stands within the other. The inner `other` hides the outer one, so it needs no
other name, and `this` can be seen from both:

    (select other.${sql("name")} from ${sql("title")} as other where other.${sql("name")} = (select other.${sql("title")} from ${sql("copy")} as other where other.${sql("name")} = this.${sql("copy")}))

The value may be null if either key or the column itself may be. Lists go one step only.

### 18.4 Pages of lookups

In TypeScript a lookup that finds many takes two more arguments, both optional. What was
written for it before still compiles:

        byMember: async (key: Key<Loan, "member">, limit?: number, after?: Key<Loan, "copy">): Promise<Loan[]> =>
          await sql<Loan[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} ${after ? sql`and (this.${column.copy}) > (${after.copy})` : sql``} order by this.${column.copy} limit ${limit ?? null}`,

In OCaml a request has fixed arguments, so there are two more requests beside `by_member`:

      let first_by_member =
        static T.(t2 by_member int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text order by this."copy" limit ?::integer|}

      let after_by_member =
        static T.(t3 by_member key int -->* t) @@
        {|select |} ^ columns ^ {| from |} ^ table ^ {| as this where this."member" = ?::text and (this."copy") > (?::text /* "copy" */) order by this."copy" limit ?::integer|}

A lookup that finds many now always gives its records in the order of the key. Before, it
gave them in any order.

### 18.5 The changes

**The metamodel `client`** gets these facts. Of the four of §16, three also serve here:
what table and column a value is read from, and by which column it is looked for.

      {property} is found by way of the column {text}
        about: Its value is two records away. That column of its own table leads to the first.
        at most one {text}

      {property} passes through the table {text}
        about: The table of that first record.
        at most one {text}

      {property} is met there in the column {text}
        about: The column of that table with the value of the column that leads there.
        at most one {text}

      {property} goes on from the column {text}
        about: The column of that table that leads to the second record.
        at most one {text}

      {property} is gathered by the column {text}
        about: It is a list, of a value from each record that leads to that column of its own table.
        at most one {text}

      {property} is a list
        about: It has any number of values, and not one.

A property is kept, found through a column, found by way of one, or gathered: `only one`. What
is not kept is only read, as in §16. A list is gathered, what is gathered is a list, and it is
never null.

**The transformation** gets two choices, four requirements and two rules. The rule for two
steps is that of §16.6 with one more key; that for a list is:

      {k: foreign key} then {j: foreign key} brings {c: column} as {text}
        about: The same, of the row that the second key leads to from there.
        at most one {text}
      {k: foreign key} gathers {c: column} as {text}
        about: The records that it leads to also have a list, of that value of each row it leads from.
        at most one {text}

    ...

      the list that {k: foreign key} gathers from {c: column}: a property
        when: {k} gathers {c} as {n: text}
        when: {k} leads to {t: table}
        named: {n} in snake_case
          when: names are in snake_case
        named: {n} in camelCase
        so that:
          it is in the record type of {t}
          it is a list
          it is gathered by the column the name of {i}
            when: {i: column} is in {t}
            when: {i} is in the primary key
          it is read from the table the name of {other}
            when: {c} is in {other: table}
          it is read from the column the name of {c}
          it is looked for in the column the name of {o}
            when: {k} is from {o: column}
          it holds {s}
            when: {c} holds {s: sort}

**E25. A name can go on from a text.** `"let first_" the name of {l}` prints
`let first_by_member`, and today no text with it could be parsed: a quoted word ends where a
name would. When a text that ends as a name can is followed by a name, the parser should read
the two as one word, with nothing skipped between. Until now such a grammar could print
nothing, so none changes. It is some 25 lines in the parser. Python's `get_x` or Java's `getX`
would need it as well.

### 18.6 What was tried

- Both clients of the library and of a schema with lists of every sort, compiled and run
  against PostgreSQL 16: empty lists, texts with commas, quotes, braces, line ends and none at
  all, whole numbers past 2^53, dates in Los Angeles, and values two steps off with no key.
- Pages of a lookup: the first, the next, all after one, and past the end.
- 150 random schemas in each language, with some 3,000 values brought, 2,000 lists and 2,000
  values two steps off. All parsed back and compiled. In TypeScript 500 tables were read, and
  357 lookups asked for a page.
- 10,000 damaged texts: none was taken for a model that it does not say.
- Five wrong choices were refused, each with its reason, and four wrong uses in TypeScript.
  Wrong uses in OCaml were tried once it was built, and refused too.

With 100,000 loans of 1,000 members:

| | Without an index on `loan.member` | With one on `member, copy` |
|---|---|---|
| All members with their lists, by the query of TypeScript | 4,200 ms | 73 ms |
| The same, by that of OCaml | not measured | 130 ms |
| A page of 20 loans of one member | 2.5 ms | 0.8 ms |

1,000 loans with a value two steps off took 3.5 ms, and with one a step off 2.5 ms.

### 18.7 Limits to know of

- **A list needs an index.** PostgreSQL makes none for a foreign key. Without one, each
  record with a list reads the whole other table. (The SQL that we write has them since §19.)
- A list has no limit. A member with 10,000 loans has all of them in each record.
- A list has one column, and goes one step. What has a list of whole records is a lookup.
- Two lists of one record are each in the order of their own values, so they cannot be read
  side by side.
- In OCaml a unique key looked up as "first by member" hides the page request
  `first_by_member`. No constraint can say so, since none can join texts. A program that
  asks for the hidden one does not compile.
- Two keys may lead one after the other, and no more.

### 18.8 Rulings

| | Question | Ruling |
|---|---|---|
| Q57 | Is a list one of values, and not of records? | Yes. Records in a record would need their own types and reading in both languages |
| Q58 | Must what is gathered never be null? | Yes. The alternative is to leave nulls out, and the list would not say so |
| Q59 | Does OCaml read lists by its own few lines, from hexadecimal digits? | Yes. JSON would need another package |
| Q60 | Do two steps have their own choice, and three wait? | Yes |
| Q61 | Does every lookup that finds many have pages, unasked, and the order of the key? | Yes. Without an order there are no pages, and existing programs still compile |
| Q62 | Do grammars get E25? | Yes |
| Q63 | Do the library's examples get `borrowed` and `heading`? | Yes, so that the examples and their tests show them |

### 18.9 Building it

22. E25, and pages of lookups in both grammars. *Done when* E25 is tested, and the library's
    lookups have pages in texts that parse back, compile and run.
    *Built 2026-12-29.*
23. Lists and two steps: the metamodel, the transformation, and both grammars. *Done when* the
    library has both, what must not hold is refused, and what §18.6 lists has been done again
    with the built tool, with wrong uses in OCaml as well.
    *Built 2026-12-29.*

## 19. Indexes for foreign keys

> **Proposed and ruled as proposed, 2026-12-29 (§19.6), and built.** Everything below was run, on the tool as
> it stands: the language needs nothing new.

### 19.1 What it is for

PostgreSQL makes an index for a primary key and for a unique key, and none for a foreign key.
The clients look rows up by foreign keys: each lookup such as `byMember`, and each list
(§18.2). Without an index each of these reads the whole table. So does PostgreSQL itself when
a member is removed, to see that no loan leads to them.

With 200,000 loans of 1,000 members:

| | No index | On `member` | On `member, copy` |
|---|---|---|---|
| 111 members, each with their list | 1,377 ms | 16 ms | 2.6 ms |
| All loans of one member | 9.5 ms | 0.30 ms | 0.03 ms |
| Removing 20 members | 250 ms | 1.4 ms | 1.2 ms |
| Adding 20,000 loans | 141 ms | 169 ms | 189 ms |
| Size, beside a table of 12 MB | | 2.6 MB | 11 MB |

An index on the one column has nearly all of the gain. One that has the key too is faster
still, and four times the size. It would need the order of its columns to be said, which the
model does not keep (§11.7).

### 19.2 The text to reach

After the foreign keys of §11.2:

```sql
create index on copy (title);
create index on copy (set_aside_for);
create index on loan (member);
create index on hold (title);
create index on reminder (copy);
```

PostgreSQL gives each a name, such as `loan_member_idx`. There is none for `loan.copy`, which
is the whole of its table's primary key. Nor is there one for `hold.member` or
`reminder.member`. Each comes first in a primary key of two columns, and PostgreSQL finds rows
by the first column of a key: its plan for the holds of a member uses `hold_pkey`.

### 19.3 The changes

**The metamodel `sql-schema`** gets a kind without a name, a fact and a constraint:

    nameless kinds: unique key, foreign key, index (indexes)

    ...

      {index} is of {column}
        about: The database finds rows by the column without reading them all.
        exactly one {column}

    ...

      a column has one index
        for each: {a: index}, {b: index}, {c: column}
        when: {a} is of {c}
        when: {b} is of {c}
        then: {a} is {b}

**The transformation `sql from records`** makes one for each field that points to a record,
unless the field is the whole of its record's key, or a choice says that it has none:

      {f: field} has no index
        about: The database is not to find rows by it faster than by reading them all.

    ...

      the index of {f: field}: an index
        about: What a record is pointed to by is looked for.
        when: {f} points to some {record type}
        when: it is not so that {f} is all of its key
        when: it is not so that {f} has no index
        so that:
          it is of the column of {f}

with two definitions, `{f: field} shares its key` and `{f: field} is all of its key`, as in
§13.5. No rule can see which column comes first in a key, since the model has no order for
them. So the library says it with two choices:

    choices:
      hold / member has no index
      reminder / member has no index

**The grammar `sql`** writes them after the foreign keys:

      the index {i: index}:
        "create index on " the name of {t: table} " (" the name of {c: column} ");"
          where: {c} is in {t}
          when: {i} is of {c}

The clients do not change. `client from sql` reads the tables, columns and keys, and passes
over the indexes. SQL without indexes is still read, and printed as before.

### 19.4 What was tried

- The library's SQL, printed, parsed back as the same model, and loaded in PostgreSQL 16.
  The plans of a list and of two lookups use an index each.
- The harder data model of §11.3, with records that are given a number.
- 150 random schemas with 870 indexes: printed, parsed back, and loaded.
- 1,500 damaged texts. The one that was let by has the columns of a key in another order,
  which SQL may (Q56).
- Two indexes on one column are refused, as is an index with a name or with two columns.

### 19.5 Limits to know of

- An index has one column and no name. One made by hand with more is not read by the grammar.
- Only foreign keys get one. A lookup by another unique key has that key's own index.
- A foreign key that comes first in a key of several columns gets an index that it does not
  need, unless a choice says so. It costs a little time and space, and does no harm.
- The choice is right only while the column does come first. Where the keys are written by
  hand in another order, `hold / member has no index` would leave the holds of a member slow.
- A schema that is in use gets no index from this. That needs a change of the database, which
  the tool does not write.

### 19.6 Rulings

| | Question | Ruling |
|---|---|---|
| Q64 | Does every foreign key get an index unasked, unless it is the whole key? | Yes. Lookups, lists and removals all need it |
| Q65 | Is an index on the one column only? | Yes. It has nearly all of the gain, at a quarter of the size |
| Q66 | Is there a choice for a field to have none? | Yes. The library uses it for the two that a primary key covers |
| Q67 | Are indexes without names in the text? | Yes. PostgreSQL names them |

### 19.7 Building it

24. The metamodel, the transformation and the grammar. *Done when* the library's SQL has its
    five indexes, parses back and loads, the clients made from it are as before, and what
    §19.4 lists has been done again with the built tool.
    *Built 2026-12-29.*

## 20. Changing a database that is in use

> **Proposed and ruled as proposed, 2026-12-29 (§20.8), and built.** The metamodel, the transformation and the
> grammar below were drafted in full first, and ran on the tool as it stood. The language
> needed three things for it, E26 to E28. A script stood in for those until they were built.

### 20.1 What it is for

The tool writes a whole schema. That serves an empty database. One that is in use has rows,
and needs the steps from the schema it has to the one that it should have. Even the indexes
of §19 now have to be worked out by hand.

    the schema it has  \
                        ->  a change  ->  text
    the one it needs   /
                 choices         sql-change.grammar

Both schemas are models of `sql-schema`. The first is what was printed the last time, or its
text parsed: `transform parse library.sql sql`. The tool does not look into a database.

### 20.2 The text to reach

Say that the library wants the day on which each member joined, and the pages of a title. It
keeps visits, no longer keeps reminders, and `set_aside_for` is now called `kept_for`:

```sql
begin;

alter table reminder drop constraint reminder_member_fkey;
alter table reminder drop constraint reminder_copy_fkey;

alter table copy rename column set_aside_for to kept_for;

create table visit (
  member text not null,
  day date not null,
  primary key (member, day)
);

alter table member add column joined date default '2026-01-01' not null;
alter table title add column pages bigint;

alter table member alter column joined drop default;

alter table visit add foreign key (member) references member;

drop table reminder;

commit;
```

The choices behind it:

    apply: sql change
    to:
      old: library-sql
      new: library-next

    choices:
      copy / kept_for was copy.set_aside_for
      reminder is dropped
      member / joined is filled with "2026-01-01"

It is one transaction. If a step fails, the database is as it was.

### 20.3 Nothing is lost unasked

What has the same name is the same thing. For the rest the tool cannot tell a new name from
a column that went and another that came. The first keeps the values and the second loses
them. So it does not guess. Without the choices above nothing is made:

    - "a table that is no longer there was renamed, or is dropped" fails where {o} is
      "reminder": one of these must hold: "reminder" stays; or "reminder" is dropped.
    - "a column that is no longer there was renamed, or is dropped" fails where {o} is
      "copy / set_aside_for" and {t} is "copy": ...
    - "a new column that is required is filled" fails where {n} is "member / joined" and
      {t} is "member": this must hold: "member / joined" is filled with some {text}.

A column can change its type only where each value stays what it is, or the change fails:

| From | To |
|---|---|
| Any | text |
| bigint | numeric |
| text | numeric, bigint. It fails if some text is not a number |

The others are refused. `numeric` to `bigint` would round, and what a text means as a date
depends on how the database is set.

### 20.4 What the language needs

**E26. A transformation can have two inputs.** Each has a word, which is put before its kinds:

    transformation: sql change
    from:
      old: sql-schema
      new: sql-schema
    to: sql-change

`{o: old table}` is a table of the first, and `{n: new table}` one of the second. Facts keep
their words, and the kinds in their slots say which model is meant: `{c: old column} is in
{t: old table}`. Kinds of value are shared. The two can have different metamodels as well.
Each input is a valid model by itself, before anything else is looked at. Such a pair can
serve later for holding two models against each other, which §1 puts off.

**E27. A text can be written as a name**: `{t: text} as a name`. It is held to what `words:`
says of names. A step speaks of a table that is in the database already, so its text does not
write the table anywhere, and there is no thing to take the name of.

**E28. A text can be written `in single quotes`**, as SQL has it, with each `'` in it doubled.

### 20.5 The changes

**The metamodel `sql-change`** has a kind for each of 15 sorts of step, none with a name,
such as:

      {renamed table} was {text}
        exactly one {text}
      {renamed table} becomes {text}
        exactly one {text}

A new table is written whole, as in `sql-schema`.

**The transformation `sql change`** has these choices:

    choices:
      {n: new table} was {o: old table}
        about: It has another name now. One of the same name is the same table unasked.
        at most one {o}
      {n: new column} was {o: old column}
        about: It has another name now. One of the same name is the same column unasked.
        at most one {o}
      {o: old table} is dropped
        about: Its rows are lost.
      {o: old column} is dropped
        about: Its values are lost.
      {n: new column} is filled with {text}
        about: What it holds in the rows that are there and have nothing in it.
        at most one {text}
      {k: old foreign key} is called {text}
        about: Its name in the database, if it is not the one that PostgreSQL gives.
        at most one {text}
      {u: old unique key} is called {text}
        about: Its name in the database, if it is not the one that PostgreSQL gives.
        at most one {text}
      {i: old index} is called {text}
        about: Its name in the database, if it is not the one that PostgreSQL gives.
        at most one {text}
      {t: old table} has a key called {text}
        about: Its name in the database, if it is not the one that PostgreSQL gives.
        at most one {text}

(§21.3 has since taken out the last four: the old schema says these names.)

A default cannot be a thing, so that one name means one table is said by definitions.
`goes on from` has two ways to hold, a choice or the name, and a definition has one. So it is
the denial of a denial:

      {n: new table} is renamed
        when: {n} was {o: old table}
      {o: old table} has another name
        when: {n: new table} was {o}
      {n: new table} keeps the name of {o: old table}
        when: the name of {n} is the name of {o}
        when: it is not so that {n} is renamed
        when: it is not so that {o} has another name
      {n: new table} is none of {o: old table}
        when: it is not so that {n} was {o}
        when: it is not so that {n} keeps the name of {o}
      {n: new table} goes on from {o: old table}
        when: it is not so that {n} is none of {o}

Columns are the same, within their tables. Keys and indexes have no names, and are the same
when their columns are. There are 35 definitions, 16 requirements and 23 rules, one or two for
each sort of step:

      the renaming of {t: new table}: a renamed table
        when: {t} goes on from {o: old table}
        when: the name of {t} is not the name of {o}
        so that:
          it was the name of {o}
          it becomes the name of {t}

      the adding of {c: new column}: an added column
        when: {c} is in {t: new table}
        when: {t} was there
        when: it is not so that {c} was there
        so that:
          it is in the table the name of {t}
          it is the column the name of {c}
          it holds {s}
            when: {c} holds {s: sort}
          it is required
            when: {c} is required
          it is numbered
            when: {c} is numbered
          it is filled with {x}
            when: {c} is filled with {x: text}

**The grammar `sql-change`** sets the order of the steps, which matters:

1. Foreign keys, unique keys, primary keys and indexes that go.
2. New names of tables, then of columns.
3. New tables, then new columns, then changed types.
4. Empty places filled, and what is required or no longer so.
5. New primary and unique keys, then foreign keys, then indexes.
6. Columns that go, then tables that go.

A foreign key whose column changes its type goes and comes back.

**A table that something still points to keeps its key.** This was found when it was built. The
draft let such a foreign key go and come back too. But the values that point there are those
of the old key, and where the new key has the same ones, as numbers easily do, they would
point to other rows without a word. So it is refused. Who means it can drop the foreign key in
one change, and add it in another.

### 20.6 What was tried

- **660 random changes** of random schemas in PostgreSQL 16, with rows in the tables and
  choices to match. Of the last 600, all gave exactly the schema that the new model gives in
  an empty database, and every value that was kept was still there. They had about 1,200
  columns with a new name, 1,500 with a new type, 1,100 dropped, 300 changed keys and 300 new
  names of tables. Of the first 60, 15 did not agree. In
  14 the schema had a unique key that repeated the primary key, which PostgreSQL leaves out,
  and in one a unique key was asked for a column with duplicates. The test no longer makes
  either.
- The change of §20.2, on a library with rows.
- Eight choices: seven wrong ones refused, among them a column that is both renamed and
  dropped, two columns from one, and two that swap names. The eighth was right, and made.
- A step that fails half way: the database was as before.
- 1,000 damaged texts of a change. None was taken for a model that it does not say.
- A new column is filled by a default that is dropped again. For 1,000,000 rows that took
  60 ms, and an update of each row 4.4 seconds.

**With the built tool** all of this was done again. Another 660 random changes all gave the right
schema and kept every value. The change of §20.2 gave the schema of `library-next.sql`. Of
1,400 damaged texts four were let by, each with the columns of a key in another order, which SQL
may (Q56).

### 20.7 Limits to know of

- **The old schema must be the one that the database has.** If a step does not fit, it fails
  and nothing is changed. But a table that only the database has goes unnoticed.
- **The names of keys and indexes are those that PostgreSQL gives.** One that has another name,
  as after its table was renamed, must have it said in the old schema (§21.3):
  `create index loan_by on loan (member);`. Without that the step fails.
- **It can drop the wrong index** in one case. An index on `a (b_c)` and one on `a_b (c)` both
  want the name `a_b_c_idx`, and the later one gets `a_b_c_idx1`. That costs speed, not rows.
- A new column is filled with one value for all rows. One worked out from others needs a step
  by hand.
- The model does not keep the order of a key's columns, so a key that only has them in another
  order is not seen to have changed.
- A unique key that repeats the primary key is not there in the database, since PostgreSQL
  leaves it out. To drop it fails.
- No column becomes numbered, or stops being so. Two names cannot be swapped in one change.
- The tables that are changed are locked until it is done, also while indexes are made. For
  a big table in heavy use that can be long.
- There is no way back but another change. That one does not bring back what was dropped.

### 20.8 Rulings

| | Question | Ruling |
|---|---|---|
| Q68 | Is a change made from two models, without looking into the database? | Yes. The tool stays one that reads and writes text |
| Q69 | Can a transformation have two inputs, with a word before their kinds (E26)? | Yes. Conditions stay as they are |
| Q70 | Must each table and column that goes be said to be dropped, or renamed? | Yes. No rows are lost by a guess |
| Q71 | Are only the changes of type in §20.3 made? | Yes |
| Q72 | Are PostgreSQL's own names taken for keys and indexes, unless a choice says another? | Yes. A name that does not fit fails |
| Q73 | Is the text one transaction, with `begin` and `commit` in it? | Yes |
| Q74 | Are E27 and E28 added to grammars? | Yes |

### 20.9 Building it

25. E26, E27 and E28. *Done when* a small transformation with two inputs of different
    metamodels is checked, applied and refused as it should be, and texts are printed and
    parsed as names and in single quotes.
    *Built 2026-12-29.*
26. `sql-change`: the metamodel, the transformation and the grammar. *Done when* the change of
    §20.2 comes of its choices, and what §20.6 lists has been done again with the built tool.
    *Built 2026-12-29.*

## 21. Reading the schema that a database has

> **Proposed 2026-12-29, ruled as proposed 2026-12-30 (§21.8), and built.** The metamodel, the grammar
> and the transformations were drafted in full first, and ran on the tool as it stood. The
> language needed two things for it, E29 and E30. A script stood in for those until they were built.

### 21.1 What it is for

A change (§20) is as good as the old schema that it is given, and that is a file. The file does
not say what keys and indexes are called. `sql change` works out the names that PostgreSQL gives.
That holds for a new database, and no longer once something in it was renamed.

The change of §20.2 shows it. It renames `set_aside_for` to `kept_for`, and PostgreSQL leaves
the names of the foreign key and the index as they were. Say that `kept_for` is next to be a plain
text. From the file comes this, and it fails:

```sql
alter table copy drop constraint copy_kept_for_fkey;
```

So the schema should come from the database. `pg_dump` comes with PostgreSQL and writes it as
text:

```bash
pg_dump --schema-only --no-owner --no-privileges library > library-dump.sql
```

The tool reads that text. It still does not look into a database itself.

    library-dump.sql  ->  pg-dump  ->  sql-schema  ->  library-now.sql
         pg-dump.grammar      sql from dump      sql.grammar

### 21.2 The text to reach

From the database of §20.2, after its change, in part:

```sql
create table copy (
  name text not null,
  title text,
  on_the_shelf boolean not null,
  kept_for text,
  constraint copy_pkey primary key (name)
);

alter table copy add constraint copy_set_aside_for_fkey foreign key (kept_for) references member;

create index copy_set_aside_for_idx on copy (kept_for);
```

This is the text that the tool writes already, with names. With it as the old schema, the next
change is right, with no choice made:

```sql
begin;

alter table copy drop constraint copy_set_aside_for_fkey;

drop index copy_set_aside_for_idx;

commit;
```

**It also tells whether a database is what its file says.** Ask for the change from the one to
the other. If there is nothing between `begin` and `commit`, they are the same.

### 21.3 Names in a schema

`sql-schema` gets four facts, each at most once and none required:

    {table} has a key called {text}
    {unique key} is called {text}
    {foreign key} is called {text}
    {index} is called {text}

The first is the name of the primary key. `sql.grammar` writes each where SQL has it. A schema
without names is written and read as before.

`sql change` then takes the names of the old schema from there. Its four choices `is called` and
`has a key called` go, since the old schema can say it. A name that is not said is still taken to
be PostgreSQL's own.

A name in the **new** schema is given to what is added. So `sql-change` gets such facts too. What
stays keeps its name: if the new schema says another, the change is refused.

### 21.4 The dump

A dump says a schema in other pieces than ours. A table has its columns only. Its keys, and what
numbers a column, each come later in a statement of their own:

```sql
ALTER TABLE ONLY public.copy
    ADD CONSTRAINT copy_pkey PRIMARY KEY (name);
```

So it gets a metamodel of its own, `pg-dump`, with a thing for each statement: table, column,
numbering, primary key, unique key, foreign key and index. `sql from dump` makes a `sql-schema` of
it, with five rules. It refuses three things that a dump can say and `sql-schema` cannot hold: a
table without a primary key, a foreign key to something else than a primary key of one column, and
two indexes of one column.

**What is not known is refused, not passed over.** The tool names the first such line:

    Here there is "VIEW", where the grammar has "TABLE" or "INDEX". [line 30]

Otherwise a change could be worked out from half a schema. What is passed over is listed in
the grammar: comments that begin with `--`, and the settings at the top, such as
`SET client_encoding`.

### 21.5 What the language needs

**E29. A name can stand in double quotes.** `pg_dump` puts some names in quotes that need none
in our texts, such as `"position"` and `"row"`. One line more under `words:` lets a grammar read
them:

    words:
      name: a small letter or "_", then small letters, digits or "_"
      in any case
      or in double quotes

What is in the quotes must be a name as `words:` says, and capitals are not read as small letters
there. So `"Order"` and `"order"` are refused. Printing writes no quotes.

**E30. Things of several kinds can stand mixed.** `pg_dump` sorts statements by table and
name, so primary and unique keys come mixed, and so do tables and numberings:

    in any order, with a blank line between:
      each {p: primary key}: the primary key {p}
      each {u: unique key}: the unique key {u}

Printing writes one `each` after the other. Parsing takes any of them, again and again, as long as
one fits. The model does not keep how they were mixed.

### 21.6 What was tried

On PostgreSQL 16, with a script that takes names out of quotes and sorts the statements:

- **80 random databases, each changed three times in a row**, with the old schema read from a dump
  every time. All 240 changes were made, and each gave exactly the new schema. No choice named a
  key. Of the first 40, with the old schema from the file instead, 9 came through, in 16 a step
  failed on a wrong name, and in 15 the tool asked for one.
- **Read and loaded again.** The 80 schemas read last were loaded into empty databases, and those
  dumped. 50 dumps were the same, and 24 but for the names of what numbers a column. In 6
  a key had its columns in another order (Q56).
- **60 things that our schemas do not have**, one at a time: other types, defaults, checks, views,
  triggers, partitions, `on delete cascade` and more. All were refused.
- 1,700 damaged texts, of a dump and of a schema with names. Four were let by, and none says
  another schema: two had a key's columns in another order, and two a name in capitals.
- Names in the new schema are given to a key, a foreign key and an index that are added, and
  other names for what stays are refused.
- `library.sql` comes out as before.

**With the built tool** all of this was done again, on dumps as `pg_dump` wrote them. Another 80
random databases came through three changes each. Loaded again, 58 gave the same dump, 16 the same
but for the names of what numbers a column, and 6 a key with its columns in another order. The 60
things were refused. Of 1,800 damaged dumps ten were let by: some had a key's columns in another
order, the others a name in capitals.

### 21.7 Limits to know of

- **Few databases that were not made by this tool will be read.** `integer`, `varchar`,
  `timestamptz` and defaults are in nearly every one, and `sql-schema` has none of them. This
  section gets the names right. More types and defaults would be the next, and can be added to
  `pg-dump` and `sql-schema` one at a time.
- Only the first line that is not known is named. To see the next, that one has to go.
- `pg_dump --table` leaves other things out of the dump, such as views. Then the change does not
  know of them. If a view needs a column that is dropped, PostgreSQL refuses the change.
- Only the dump of PostgreSQL 16 was tried. Another version can write a line that is not known,
  and is then refused.
- Only the schema `public` is read.
- It takes four commands to get from a dump to the model that a change starts from: parse, apply,
  print and parse. The text between is worth reading, and to keep.

### 21.8 Rulings

| | Question | Ruling |
|---|---|---|
| Q75 | Is the schema read from the text of `pg_dump`? A query of our own could write our text at once, but would leave out without a word whatever it was not told to look for | Yes |
| Q76 | Does `sql-schema` hold the names of keys and indexes, none required? | Yes |
| Q77 | Do the four choices of `sql change` that say names go? | Yes. The old schema says them |
| Q78 | Is a new schema refused that names what stays otherwise than it is? | Yes. A step that renames it can come later |
| Q79 | Does a dump get a metamodel and a transformation of its own? | Yes. The grammar stays simple, and what cannot be held gets a reason |
| Q80 | Is all of a dump refused for one line that is not known? | Yes |
| Q81 | Are E29 and E30 added to grammars? | Yes |

### 21.9 Building it

27. Names in `sql-schema`, `sql.grammar`, `sql-change` and `sql change`. *Done when* the second
    change of §21.2 comes of a schema with names, what stays with another name is refused, and
    every text without names is as before.
    *Built 2026-12-30.*
28. E29 and E30. *Done when* names in quotes and mixed statements are parsed, and refused as they
    should be, and a grammar that uses either is checked.
    *Built 2026-12-30.*
29. `pg-dump`: the metamodel, the grammar and `sql from dump`. *Done when* the dump of the library
    gives the text of §21.2, and what §21.6 lists has been done again with the built tool.
    *Built 2026-12-30.*

## 22. More types, and defaults

> **Proposed 2026-12-30, ruled as proposed 2026-12-30 (§22.10). Steps 30 to 32 are built.** The metamodels, the grammars and the transformations for
> schemas, dumps and changes are drafted in full, and ran on the tool as it stands: the language needs nothing new. For
> the clients only the forms of §22.6 were tried by hand before step 32.

### 22.1 What databases have in them

`sql-schema` has five types and no defaults. To see what is missing, the schemas of seven programs
were made in PostgreSQL 16 and counted: Django, Wagtail, Oscar, MLflow, pg-boss, graphile-worker
and a few tables of Logto. They have 260 tables with a key, and 1,865 columns.

| Type | Columns | Now |
|---|---|---|
| `character varying(n)` | 632 | |
| `integer` | 396 | |
| `bigint` | 286 | yes |
| `text` | 152 | yes |
| `timestamp with time zone` | 151 | |
| `boolean` | 82 | yes |
| `numeric(p, s)` | 38 | only without the digits |
| `double precision` | 32 | |
| `jsonb`, `json` | 38 | |
| `uuid` | 19 | |
| `smallint` | 13 | |
| `date` | 7 | yes |
| lists, `tsvector`, `bytea`, `timestamp without time zone`, types of their own | 19 | |

What we have is enough for 527 columns, 28 in 100. With the types above the last line it is 1,846, which
is 99.

149 columns have a default: a number (52), a text or JSON as written (47), `now()` (22), `false` (14),
`gen_random_uuid()` (7), and seven others. Of 163 numbered columns 160 are `generated by default`,
and we have only `generated always`.

**This does not yet make any of the seven readable.** Each also has keys, indexes or statements that
we do not have (§22.8). It is still the larger part, and the rest is of no use without it.

### 22.2 The text to reach

```sql
create table loan (
  id integer not null generated by default as identity,
  copy character varying(40) not null,
  fee numeric(8, 2) default 1.5,
  state character varying(10) default 'open' not null,
  lent_at timestamp with time zone default now() not null,
  ticket uuid default gen_random_uuid() not null,
  notes jsonb default '{}',
  primary key (id)
);
```

### 22.3 In a schema

**The types have PostgreSQL's full names**, as in a dump. The tool takes one spelling for each thing,
the one that it writes (§17), so `varchar`, `int` and `timestamptz` are refused.

What limits a type, and what a column starts as, are facts of the column:

    {column} has at most {number} characters
    {column} has at most {number} digits
    {column} has {number} digits after the point
    {column} starts as the text {text}
    {column} starts as the number {number}
    {column} starts as {start}
    {column} can be given its number

`start` is one of `true`, `false`, `now()` and `gen_random_uuid()`. The last fact is `by default` of a numbered
column. Constraints see that a limit is on a type that has it, that a column has a number
only if it is a whole number, and that what is numbered has no default. Whether a default fits its
type is left to PostgreSQL.

### 22.4 In a dump

`pg-dump` gets the same. PostgreSQL writes a default with its type, `'open'::character varying`, and the
type has to be the column's own. It also writes a negative number so: `'-1'::integer`. That is read as a
text, and `sql-schema` then has `default '-1'`, which PostgreSQL takes for a number.

### 22.5 In a change

**Which type becomes which** was tried for all pairs, with values at the edges: does PostgreSQL
keep them, refuse them, or change them without a word? Only the first two are let through.

| From | To | |
|---|---|---|
| a whole number | another, also a smaller one | refused by PostgreSQL if one does not fit |
| a whole number | `numeric`, with or without digits | the same |
| `smallint`, `integer` | `double precision` | not `bigint`: it has more digits than fit |
| `numeric(p, s)` | with as many digits after the point, or more | with fewer it would be rounded |
| `text`, `character varying` | a whole number, `numeric` without digits, `boolean`, `uuid` | refused by PostgreSQL if one is none |
| anything | `text`, `character varying` | refused by PostgreSQL if one is too long |

The others are refused by `sql change`, with the reason. Some of them look harmless. `date` to `timestamp with
time zone` depends on the time zone of whoever runs it, and `text` to `date` on a setting for the order
of day and month. `json` to `jsonb` loses a key that is there twice.

**`using` goes where it does harm.** Today a change of type is written `type text using c::text`.
With `character varying(4)` this cuts longer values short without a word. Without `using` PostgreSQL
refuses. So it is written only where text is read as something else, which needs it.

**Defaults.** One that changes is set, or dropped. When the type changes too, it is dropped
before and set after, since PostgreSQL does not turn every default into the new type. A new
column that is required needs no `is filled with` if it has a default: the rows that are there get that.
A choice can still give them something else.

`by default` and `always` stay as they are. A new schema that changes it is refused.

### 22.6 In the clients

| Type | TypeScript | OCaml |
|---|---|---|
| `integer`, `smallint` | `number` | `int` |
| `double precision` | `number` | `float` |
| `character varying` | `string` | `string` |
| `uuid` | `Uuid`, a `string` | `uuid`, a `string` |
| `timestamp with time zone` | `Timestamptz`, a `string` | `Ptime.t` |
| `jsonb` | `Jsonb`, a `string` | `jsonb`, a `string` |
| `json` | `Json`, a `string` | `json`, a `string` |

**A time is text in TypeScript.** `postgres.js` gives a `Date`, and that has no microseconds. A row is then not
found by its own time, and is changed when it is written back. And `page` never ends: it asks for what comes after the
time that it got, which is a little too early, and gets the same row again. With text it
got each of six rows once.

**JSON is text in both.** As an object a long number loses digits, JSON's `null` looks like nothing at
all, and `postgres.js` has no type for a JSON value that it is given. The program calls `JSON.parse`
itself.

**What the database starts** can be left to it. A new choice of `client from sql`:

    {c: column} is left to the database
      about: A new record does not say it. It has a default, or may be null.

`add` then does not ask for it, as with a number today, and gives it back. Without the choice it is
asked for, as all are now. To leave it out only sometimes is not possible: the OCaml client's
statements are fixed, and `default` cannot stand in for a value there.

### 22.7 What was tried

- One table with every type and default, through PostgreSQL, `pg_dump`, `pg-dump` and `sql from dump`,
  came back as it was written.
- 80 random databases, each changed three times, with the old schema from a dump every time:
  types, limits, defaults, new columns and tables. All 240 changes gave the new schema, and every value
  in a column that stayed was kept.
- With the finished documents: all 306 pairs of 18 types and limits. 119 are taken. Their steps were run in PostgreSQL
  with 567 values at the edges, and every value was kept or refused. The 80 databases came through again.
- 22 changes of type one by one: the eight that §22.5 allows were taken, the 14 others refused.
- Five of the seven databases use the schema `public`. With the statements of §22.8 taken out, 1,596 of their
  1,604 columns have a type and default that we have. Three of the five were then read and made a
  schema. In Wagtail an index was of a column that had been taken out, and Oscar has a column called `order`.
- `library-now.sql` comes out as before. In the change of §20.2 one line now has its words in
  another order: `default '2026-01-01' not null`, as PostgreSQL writes it.
- `Timestamptz` and `Json` as text: `tsc` takes them, and values came back digit for digit.

### 22.8 What is still in the way

In the five databases, after this:

| | How many | Where |
|---|---|---|
| Foreign keys that are `deferrable initially deferred` | 236 | all of Django's, Wagtail's and Oscar's |
| Indexes for `like` (`varchar_pattern_ops`) | 92 | the same |
| Indexes of several columns | 52 | all but Django |
| Foreign keys with `on delete` or `on update` | 50 | MLflow |
| Tables with a `check` | 32 | all but Logto |
| Foreign keys of several columns | 15 | MLflow |

With the first two and `check` the schema of Django can be read whole. The others also have a few things of their own:
partial indexes, functions and triggers, views, columns named with a word such as `order`. This would be the next section.

### 22.9 Limits to know of

- A number is written without zeros at its end: `1.50` becomes `1.5`. For a `numeric(8, 2)` they are the same.
- A schema written by hand with `default -1`, and one from a dump with `default '-1'`, are not the same to the
  tool. It then sets the default again, which does no harm. Starting from the text that comes from the dump avoids it.
- Spaces at the end of a text do not count as too long. PostgreSQL cuts them off without a word.
- A change of type can take long, since PostgreSQL may write the whole table anew while nobody else can use it.
- `now()` for a new column gives all rows that are there the same time, that of the change.

### 22.10 Rulings

| | Question | Ruling |
|---|---|---|
| Q82 | Are these nine types added, and the digits of `numeric`? They cover 99 of 100 columns | Yes. Lists, `bytea` and the like wait until something needs them |
| Q83 | Do types have PostgreSQL's full names in our texts, and only those? | Yes. One spelling, and the same as in a dump. `varchar` would need a new thing in the language |
| Q84 | Are defaults only texts, numbers, `true`, `false`, `now()` and `gen_random_uuid()`? | Yes. Anything else is refused, not kept as a text that nobody has read |
| Q85 | Is a change of type refused where PostgreSQL would change values without a word? | Yes |
| Q86 | Is `using` written only to read text? | Yes. Otherwise values can be cut short |
| Q87 | Is a time text in TypeScript, and not a `Date`? | Yes. With a `Date`, `page` never ends |
| Q88 | Is JSON text in both clients? | Yes. Nothing is lost, and the program parses it when it needs to |
| Q89 | Is a default left to the database by a choice, for each column? | Yes. It is the only way that both clients can do |
| Q90 | Do the keys, indexes and checks of §22.8 come next, in a section of their own? | Yes. Then the first real database can be read whole |

### 22.11 Building it

30. The types, limits and defaults in `sql-schema`, `sql.grammar`, `pg-dump` and `sql from dump`. *Done when*
    the table of §22.2 comes back from a dump as it was written, and what does not go
    together is refused.
    *Built 2026-12-30.*
31. The same in `sql-change` and `sql change`. *Done when* the table of §22.5 holds for every
    pair, and the 80 databases of §22.7 have been changed again with the built tool.
    *Built 2026-12-30.*
32. The clients. *Done when* a table with every type is added to, changed, read and paged by its time in both
    languages, against PostgreSQL.
    *Built 2026-12-30.* `jsonb` and `json` have a name each, as the text must say which it is to be read back.
    A list of JSON is refused, because `json` has no order.

## 23. Keys, indexes and checks

> **Proposed 2026-12-31, ruled as proposed 2026-12-31 (§23.9), and built.** The metamodel and the SQL grammar are drafted and ran on the tool, but for
> what §23.2 adds to the language. The dump and the steps of a change were tried by hand in PostgreSQL 16.
> This is the last section on databases for now (§23.8).

### 23.1 How far it gets

Four of the seven databases, and what of them can be read after this. Counted are the statements in the dump, by
their form. pg-boss, graphile-worker and Logto are mostly functions, partial indexes and types of their own:

| | Statements | Still refused | What they are |
|---|---|---|---|
| Django | 84 | none | |
| Oscar | 751 | 1 | a materialized view |
| Wagtail | 435 | 7 | three `gin` indexes, one partial index, columns with `collate` or `tsvector` |
| MLflow | 311 | 9 | a trigger and its function, a sequence, two partial indexes, a computed column, `bytea` |

A view can be left out of a dump with `pg_dump -T NAME`, and then Oscar is read whole too. The rest are PostgreSQL's
own, and conditions and functions are programs. They stay refused, until a use needs them.

### 23.2 What the language needs

Three additions. The first two are for any metamodel, not for databases.

**E26. A fact can keep an order.**

    {index part} is in {index}
      about: Rows are found by the first part, and among those by the next.
      exactly one {index}
      in order

An index of `(a, b)` is another one than of `(b, a)`. A model already lists its things in an order, and a
grammar prints and reads them in it. But nothing can ask for it, and `transform same` does not see it: today
it says that the two indexes are the same, and so are the JSON texts `[1, 2]` and `[2, 1]`. With `in order`:

- `same` tells two models apart if the things in one other thing are in another order.
- A condition can ask `{p} is listed before {q}`, of two things that such a fact puts in the same thing.
- What a rule makes is listed in the order of what it is made from, as now.
- `each ... in any order` is refused for such things, as the order would be lost.

The fact has two slots, both for things, and `exactly one` or `at most one` of the second. In `json` it would be
the fact `{a: value} is in {b: value}`. There the members of an object would be told apart by their order too. That is
stricter than JSON is, so `json` stays as it is until something needs it (Q92).

**E27. A second list goes by place.** In `foreign key (a, b) references par (x, y)` nothing but its place says that
`y` belongs to `b`. A list with a `where:` may do without a name if that `where:` is a fact that is `in order`:

    each {p: pair}, with ", " between: the target {p}
      where: {p} is in {k}

Parsing then takes the pairs that are there, one after the other. Too few or too many is refused.

**E28. A name is printed in double quotes where it must be.** A grammar that has `or in double quotes` reads them, and
prints none. Oscar has a column `order`, so our own text of its schema could not be printed. With `or in double quotes
where needed` a name that does not fit is printed in them, and quotes that are not needed are refused.

### 23.3 The schema

    alter table model_versions add foreign key (workspace, name) references registered_models (workspace, name)
      on update cascade on delete cascade;
    alter table page add foreign key (owner_id) references auth_user (id) deferrable initially deferred;

    create index on page (locale_id, created_at desc);
    create index on page (slug varchar_pattern_ops);
    create unique index on line (basket_id, line_reference);

    create table page (
      ...
      check (depth >= 0),
      check (state in ('draft', 'live')),
      primary key (id)
    );

In the model:

| | Facts |
|---|---|
| Foreign key | is on a table, leads to a table, *answers a deletion with* or *a new key with* `cascade`, `set null`, `set default` or `restrict`, *is looked at last* |
| Its pairs, in order | from a column, to a column |
| Index | is on a table, is unique |
| Its parts, in order | of a column, goes down, compares by `varchar_pattern_ops` or `text_pattern_ops` |
| Check | is on a table, of one column, wants at least or at most a number, or has options |
| Its options | a text each |

What must hold, among others: a foreign key leads to the whole primary key, with the same types; what is set to null
may be null; a check of numbers is of a whole number, and one of texts of a text; a check of texts has two or more.

**A foreign key always says the columns that it leads to.** `references member` alone would mean the primary key in
the order in which it was written, and that order the model does not keep. So the texts that we have change:
`references member` becomes `references member (name)`.

**A column can have several indexes.** That was refused, but Django has one to find a text and one for `like`.

### 23.4 Checks

The seven databases have 67 checks. 56 say from which number a column goes, as `quantity >= 0`, and 6 give a list
of texts. These two forms are read, and nothing else. They are kept as facts, and not as a piece of SQL
that nobody has read, for two reasons:

- PostgreSQL writes a check in its own words. `n between 1 and 5` comes back as `((n >= 1) AND (n <= 5))`. As texts
  the two would differ, and each change would drop the check and add it again.
- A list of texts is what a data model calls a kind of value. On the way back from a database to a data model (§23.8) it
  is worth having.

### 23.5 Changes

- **Foreign keys** are the same if they have the same pairs, the same answers, and are looked at at the same time.
  Otherwise the old one is dropped and the new one added, and PostgreSQL looks at all rows.
- **Indexes** are the same if they have the same parts in the same order, and both or neither are unique.
- **Checks** are the same if they want the same of the same column. A new one that a row does not meet is
  refused by PostgreSQL, and then nothing has changed.
- **If a column changes its type, its checks are dropped before and added again after.** Otherwise PostgreSQL keeps
  them in a form such as `ARRAY[('a'::character varying)::text, ...]`, which we could not read the next time.
- **If a column goes**, PostgreSQL drops its checks and each index that has it, also one of several columns. What
  should stay of those is then added.
- **`set constraints all immediate;` comes right after `begin;`.** A key that is looked at last stands in the way: a column
  that is filled and then made `not null` in one transaction gives `cannot ALTER TABLE because it has
  pending trigger events`. With this line it went through.

Found when it was built:

- **A name decides before what a thing says.** If the new schema gives the name of an old index to one that says something
  else, the old one goes, also if another new one without a name says what it said.
- **Two of a kind can say the same**, and then only their names tell them apart. If one of the two has no name in the new
  schema, it is made anew at each change. The result is right, but the work is for nothing.
- **A name that PostgreSQL gave is worked out only if there is no doubt.** For what has several columns, or shares its column
  with another of its kind without a name, the old schema must say the name. One read from a dump always does.

### 23.6 The other documents

- `sql from records` makes the pairs and the parts. Its schemas say the same as now.
- `client from sql`: a foreign key of several columns gives one lookup that asks for all of them. Values are brought and
  lists gathered along keys of one column only, and others are refused. The lookup is called after the table that the
  key leads to, as `byShop`. If two lead to one table, a choice names one: `foreign key 2 is looked up as "by next shop"`.
- Checks change nothing in the clients. That a list of texts gives a type of its own in TypeScript could come later.

### 23.7 Limits to know of

- The order of the columns in a primary or unique key is not kept, as now. It matters only for speed. 27 of the
  keys in the seven databases have them in another order than their table. Nothing is lost by a change, but a database made anew from our text has them in
  the order of the table.
- Numbers below zero in a check are refused, and those too large for an `integer`. PostgreSQL writes them in
  another form. None of the databases has one.
- A list of one text is refused: PostgreSQL makes an `=` of it.
- `deferrable` without `initially deferred` is refused.
- An index has each column once. PostgreSQL would take `(name, name text_pattern_ops)` too.
- PostgreSQL makes one key of a unique key and a primary key of the same columns. Our schema then has one that its dump
  has not.
- A text with a double quote in it is refused, also in a check, as everywhere in a model.

### 23.8 What comes after

The maintainer decided on 2026-12-31 that the work then moves on from databases, to two things:

- **From a database schema to a data model.** It is the first way back up, from what a program has to what it means. It is a
  test of how much a transformation can find out, and what must be chosen: which table is only a list of two keys, which column of texts
  is a kind of value, which number is only a key.
- **More general transformations from graph to graph.** What is known to be missing: a definition cannot use itself. So
  "is reached from", over any number of steps, cannot be said. E26 is a first part of it, as order is something that
  most graphs of programs and documents have.

Each gets a section of its own, with examples that are not a library.

### 23.9 Rulings

| | Question | Ruling |
|---|---|---|
| Q91 | Can a fact be `in order`, with `is listed before` in conditions (E26)? | Yes. The other way is a fact that says which part comes next. Then nothing can say which index a part is in without a definition that uses itself |
| Q92 | Does `json` stay without it for now? | Yes. The order of an object's members would count too |
| Q93 | Does a second list go by place (E27), and are names printed in double quotes where needed (E28)? | Yes. Without the first there are no foreign keys of several columns, without the second no Oscar |
| Q94 | Does a foreign key always say the columns that it leads to? | Yes. It changes the texts that we have, once |
| Q95 | Are checks only a smallest and largest number, and a list of texts? | Yes. Others are refused, not kept as unread SQL |
| Q96 | Do partial, covering and `gin` indexes, views, functions and triggers stay refused? | Yes, for now. They are PostgreSQL's own, and we move on. They may come back later, if a use needs them |
| Q97 | Does each change begin with `set constraints all immediate`? | Yes. It does no harm where nothing is deferred |
| Q98 | Do clients bring values only along keys of one column? | Yes. Lookups go by all of them |

### 23.10 Building it

33. E26, E27 and E28 in the language. *Done when* small models of ordered things are told apart, asked about,
    printed and read, and what goes against the rules above is refused.
    *Built 2026-12-31.* The SQL grammar of §23.3 ran on it whole. In double quotes a name can have letters, digits,
    single spaces, `_`, `-` and `$`. A name with anything else could not stand in a model.
34. `sql-schema`, `pg-dump`, both grammars, and the transformations to and from them. *Done when* Django's
    dump, and Oscar's without its view, are read whole and printed as SQL. Made from that in an empty database, they
    are read again as the same schema.
    *Built 2027-01-01.* PostgreSQL 16 made the same dump of Django again, line by line. Oscar's differs in 11 keys of
    several columns, which have the order of the table (§23.7). 90 random schemas came back the same too.
35. `sql-change` and `sql change`. *Done when* 80 random databases with keys, indexes and checks of every form are each
    changed three times, with their rows, and Django's schema is changed in a database that is in use.
    *Built 2027-01-01.* All 80 had the schema that a new database gets, and every value that was kept. In
    Django's, with 40 rows in 13 of its 14 tables, one change gave a table and a column other names, dropped one of each, made a table with a
    check, filled a column that is looked at last and made it required, and gave three foreign keys `on delete cascade`.
