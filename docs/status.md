# Status and next steps

For a new session picking this project up. Last updated 2026-12-20, at the end of
step 2 of the build order in [proposal.md §9](proposal.md#9-building-it).

## What the project is

A prototype **metamodel and language for declarative transformations between models**,
spun off from [Vivace](https://github.com/majodali/vivace). It is parametric: the input
and output metamodels are written first (as `.domain` documents), then a
transformation between them. The aim is to prototype the metamodel and language, not
to integrate with Vivace. Reusing Vivace's OCaml is worthwhile; if copying becomes a
problem, the fallback is to look at standardising a shared library.

First cases, in order: **domain model → data model** (in progress), then
**data model → schema**. Only one-way derivations for now.

Read next: [proposal.md](proposal.md) (design, worked example, rulings, order) and
[reference.md](reference.md) (the notation that is built).

## Where things stand

Branch `first-case`. `main` has no commits of its own yet.

| Step (§9) | State |
|---|---|
| 1. `.domain` with constraints (E1–E5); a `.model` checked against a metamodel | Built, tested |
| 2. The two metamodels of §5; a `.domain` read as a model of `domain-model` | Built, tested |
| 3. Transformation documents read and checked, nothing run | **Next** |
| 4. Application, with trace; §5.4 is the acceptance test | Not started |
| 5. Data model → schema (needs limited recursion, §7) | Not started |

The CLI (`bin/main.ml`) has two commands:

- `transform check FILE` – a `.domain` (checks the metamodel) or a `.model`
  (checks it against the metamodel it names, its limits and constraints).
- `transform describe FILE.domain` – writes the domain as a model of `domain-model`,
  the input the first transformation will match against.

Exit codes: 0 sound, 1 problems found, 2 unreadable or usage error.

## Building and testing

Requires OCaml 5.3, dune, alcotest; formatting with ocamlformat 0.30.0 (pinned in
`.ocamlformat`). The original machine used an opam switch called `5.3.0`:

```bash
opam exec --switch=5.3.0 -- dune build
opam exec --switch=5.3.0 -- dune test      # cram tests in test/*.t
opam exec --switch=5.3.0 -- dune fmt       # must leave no diff before a commit
opam exec --switch=5.3.0 -- dune promote   # accept new expected output, after reading the diff
```

On a fresh machine with no OCaml, one way:

```bash
# install opam (package manager, or the upstream install script), then:
opam init -y --bare --disable-sandboxing
opam switch create 5.3.0 5.3.0 -y
opam install -y --switch=5.3.0 dune alcotest ocamlformat.0.30.0
```

Tests are cram tests (`test/check.t/run.t`, `test/describe.t/run.t`). Each step ends
with examples whose output is pinned, broken ones included. The describe test
round-trips six domains (library, trip, website, both metamodels, and a test domain):
describe, read the output back, check it.

## Layout

| Path | What |
|---|---|
| `lib/source.ml`, `lib/phrase.ml` | Copied unchanged from Vivace at 2bd2a46 (header says so): outline reader, sentences with slots |
| `lib/value.ml` | Value scanners and comparisons copied from Vivace's `lib/model.ml` |
| `lib/words.ml` | Small text helpers |
| `lib/metamodel.ml` | Types: kind, slot, limit (`At_most`/`Exactly`), fact form, metamodel |
| `lib/condition.ml` | One condition line: read, solve against a model, render |
| `lib/rule.ml` | Constraints (`then:` / `either:`) and their failures |
| `lib/document.ml` | The `.domain` reader |
| `lib/model.ml` | The `.model` reader, printer, limit and constraint checks |
| `lib/describe.ml` | A metamodel as a model of `domain-model`; counts what it leaves out |
| `lib/report.ml` | `check`, `describe`; finds a model's metamodel (beside the file first, then shipped) |
| `metamodels/*.domain` | `domain-model` and `data-model`, embedded in the binary via `lib/dune` → `shipped.ml` |
| `examples/library/library.domain` | Vivace's library domain: the input of the first case |
| `examples/library/library-records.model` | Hand-written expected output of §5.4: **the acceptance test for step 4** |
| `examples/vivace/` | Two more Vivace domains, used by the round-trip test |

## Decisions already made

Rulings by the maintainer are in [proposal.md §8](proposal.md#8-rulings). In short:
rules never match the output; output is checked against its metamodel after the run,
as a test; the input is a complete value (unstated facts are false); choices are
written as facts; an output constraint failure gives no output, only an explanation;
sentence notation first. Also: input constraints must hold before running;
incomplete transformations are caught on the input beforehand where possible, else
during evaluation (`requires:`).

Choices made while building, told to the maintainer as open to change:

- One condition per line, as in constraints. **proposal §5.3 still joins conditions
  with commas** (in `the pointer of` and in `requires:`); step 3 should write them
  one per line and update §5.3 to match.
- `some {x: kind}` is required under `then:`.
- An ambiguous denial is refused; denied facts are refused in a model.
- `called:` is accepted and ignored.

Opinion on guarantees, which Q1 asks the project to form (§8 points to §6, but §6
does not state it yet; worth adding there): the kinds of everything a rule makes, and
many `exactly one` / `at most one` limits, can be checked from the rules alone
before any input is seen. Other output constraints can only be checked on a result,
so they are reported as "tested, not proved".

## Known limits

- `domain-model` cannot yet carry a domain's constraints, the word lists of value
  kinds, `not so:`, `called:`, a fact's `about:`, or slot order. `describe` prints a
  count of what it dropped (except slot order). The library case needs none of them.
- The model reader refuses commas in things listed one per line, so a domain whose
  fact sentence contains a comma would not read back from its described form.
- Labels of described slots and facts are unambiguous but long, e.g.
  `member of {copy} is lent to {member} is in {copy} is lent to {member}`. Left as is;
  it is evidence for the open question of sentence versus terse notation (Q5).
- No CI.

## Next steps

**Step 3 – transformation documents, read and checked, nothing run.**
Use the notation in proposal §4–5.3: sections `transformation:`, `from:`, `to:`,
`values:`, `choices:` (with `default:`), `requires:`, `rules:`. A rule is a named
value whose heading phrase (`the record of {k: kind}: a record type`) gives its
identity, lets other rules refer to it, and is its trace. Rule bodies: `when:`,
`named:`, `so that:` with "it". Checks at read time are §6 row 1: every fact and
kind belongs to the right metamodel, every slot is bound, every mention of another
rule's thing has a rule that makes it. Write the §5.3 transformation as
`examples/library/records-from-facts.transform` (name to taste) plus broken
variants in a new cram test, and a `transform check` for it. Reference.md gets a
section on the notation.

**Step 4 – application.** An `apply:` / `to:` / `choices:` document (§5.4).
Before running: input constraints, choices settled, `requires:` (§6 row 2). Rules
match only input and choices, so order does not matter and evaluation ends; a
conflict is refused. Output a `.model` of `data-model` with a trace of which rule
and input made each thing. Done when applying §5.4 to `library.domain` gives
`library-records.model` (compare as models, not text), and §5.5's bad choice
(two fields named `member` on `copy`) gives no output and an explanation that
names the two facts and the choice that fixes it.

**Step 5 – data model → schema.** Needs recursion along a relation the input
metamodel declares free of circles (§7); also tests composition with step 4's output.

## Working conventions

- Commit only when asked; push only when asked. Commit messages end with a
  `Co-Authored-By` line for Claude.
- Each step ends with pinned examples, broken ones included; read each `dune promote`
  diff before accepting it.
- Run `dune fmt` before committing.
- Vivace is only read, never changed. Copied code keeps its provenance header.
- Docs are written in plain, short sentences; proposal.md records rulings with their
  date.
