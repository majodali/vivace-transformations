# Reference: metamodels and models

A metamodel says what its models are made of and what must hold of them. It is
written as `NAME.domain`. A model is written as `NAME.model` and names its
metamodel, which is the file `NAME.domain` beside it.

    transform check FILE

The exit code is 0 when the document is sound, 1 when it has problems and 2 when it
cannot be read.

## A metamodel

The notation is Vivace's, with the additions marked **new**. Indentation shows what
belongs to what, and `#` starts a comment.

| Line | Meaning |
|---|---|
| `domain: NAME` | Its name. Required |
| `about: ...` | What it covers |
| `kinds: bed, person (people)` | The kinds of thing, each with its plural if that is not the name with an s |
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

A condition is one of:

| Condition | Example |
|---|---|
| A fact | `{f} is in {r}`, `{f} holds text` |
| A fact of something unnamed | `{f} holds some {simple}`, `no {crop} is sown in {bed}` |
| A denial | `{crop} is not sown in {bed}`, `it is not so that {f} may be missing` |
| A comparison | `{a} is not {b}`, `{n} is at most 3`, `the name of {a} is the name of {b}` |

A line can name what it finds. Under `when:`, `{n: number}` stands for every match.
Under `then:`, `some {f: field}` stands for one that must exist, and later `then:`
lines can speak of `{f}`. A name is given before it is used.

A line with two readings is refused. So are `some` inside a denial, and `some`
together with `no`.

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
