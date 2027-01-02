# Status and next steps

For a new session picking this project up. Last updated 2027-01-01, with
keys, indexes and checks in SQL ([proposal.md §23](proposal.md)).

## What the project is

A prototype **metamodel and language for declarative transformations between models**,
spun off from [Vivace](https://github.com/majodali/vivace). It is parametric: the input
and output metamodels are written first (as `.domain` documents), then a
transformation between them. The aim is to prototype the metamodel and language, not
to integrate with Vivace. Reusing Vivace's OCaml is worthwhile; if copying becomes a
problem, the fallback is to look at standardising a shared library.

First cases, in order: **domain model → data model** (done), then
**data model → GraphQL schema → text** (done, and back from text), then
**data model → JSON Schema → JSON → text** (done; text is parsed back as far as the JSON model), and **data model → SQL schema → text** (done, both ways between the last two), and **domain model → property graph schema → text** (done, for JanusGraph, both ways between the last two), and **SQL schema → client → TypeScript or OCaml** (done, both ways between the last two), and **data model → types → TypeScript or OCaml** (done, both ways between the last two). Only one-way derivations for now.

Read next: [proposal.md](proposal.md) (design, worked example, rulings, order) and
[reference.md](reference.md) (the notation that is built).

## Where things stand

Work is on branch `first-case`; cloud sessions work on a `claude/...` branch
starting from it. There is no `main` branch yet.

| Step (§9, §10.10 from 8, §11.9 from 11, §12.9 from 13, §13.9 from 14, §14.8 from 16, §15.9 from 18, and §16.8 from 20) | State |
|---|---|
| 1. `.domain` with constraints (E1–E5); a `.model` checked against a metamodel | Built, tested |
| 2. The two metamodels of §5; a `.domain` read as a model of `domain-model` | Built, tested |
| 3. Transformation documents read and checked, nothing run | Built, tested |
| 4. Application, with trace; §5.4 is the acceptance test | Built, tested |
| 5. Definitions, name styles, data model → GraphQL | Built, tested |
| 6. A grammar, and models printed with it (§7.6) | Built, tested |
| 7. Text parsed with the same grammar | Built, tested |
| 8. Joined text, `no circles`, nameless kinds (E8–E10) | Built, tested |
| 9. JSON Schema and JSON metamodels, both transformations | Built, tested |
| 10. Recursive grammars, strings, `json.grammar` (E11–E13) | Built, tested |
| 11. `sql-schema`, and data model → SQL schema | Built, tested |
| 12. `where:`, reserved words, line ends, any case (E14–E17), `sql.grammar` | Built, tested |
| 13. The order of slots (E18), `graph-schema`, domain model → graph schema, `janusgraph.grammar` | Built, tested |
| 14. `client`, and SQL schema → client | Built, tested |
| 15. Names in double quotes (E19), a value beside a name written again (E20), `typescript.grammar` | Built, tested |
| 16. A part beside a name written again (E21), a thing found by a value (E22), names in snake_case | Built, tested |
| 17. `ocaml.grammar` | Built, tested; the library's text and that of the hard case compiled, and ran against PostgreSQL 16 |
| 18. `types`, data model → types, `typescript-types.grammar` | Built, tested; the library's text and that of a harder case compiled |
| 19. The names of other things in a part beside a name (E23), `ocaml-types.grammar` | Built, tested; the texts compiled |
| 20. Values brought along a foreign key, and partial changes, in clients | Built, tested; the texts of the library and the hard case compiled, and ran against PostgreSQL 16 |
| 21. Pages in clients | Built, tested; compiled, and ran in the same way |
| Stricter parsing (§17): a text must agree with itself; `in any order` (E24) | Built, tested |
| 22. A name that goes on from a text (E25), pages of lookups in clients (§18) | Built, tested; the texts of the library and the hard case compiled, and ran against PostgreSQL 16 |
| 23. Lists, and values two steps off, in clients (§18) | Built, tested; compiled, and ran in the same way, with lists of every sort |
| 24. Indexes for foreign keys, in the SQL (§19) | Built, tested; loaded in PostgreSQL 16, which uses them |
| 25. Transformations with two inputs, and texts as names and in single quotes (§20.4) | Built, tested |
| 26. Changing a database that is in use (§20) | Built, tested; 660 random changes ran in PostgreSQL 16, with rows |
| 27. Names of keys and indexes in SQL schemas (§21.3) | Built, tested; 420 random databases changed in PostgreSQL 16 |
| 28. Names in double quotes, and things of several kinds mixed (§21.5) | Built, tested |
| 29. Reading the schema that a database has, from `pg_dump` (§21) | Built, tested; 80 random databases read and changed three times each in PostgreSQL 16 |
| 30. More types, their limits and defaults in SQL schemas and dumps (§22) | Built, tested; every type taken through PostgreSQL 16 and `pg_dump`. |
| 31. The same in `sql change` (§22.5) | Built, tested; every pair of types tried in PostgreSQL 16, and 80 random databases changed three times each |
| 32. The same in the clients, and columns left to the database (§22.6) | Built, tested; a table with every type added to, changed, read and paged by its time in TypeScript and OCaml, against PostgreSQL 16 |
| 33. Facts that keep an order (E26), lists by place (E27), names in double quotes where needed (E28) (§23.2) | Built, tested |
| 34. Keys of several columns, indexes and checks in SQL schemas and dumps, and in the clients (§23.3, §23.6) | Built, tested; Django and Oscar read from `pg_dump`, made anew in PostgreSQL 16 and read again as the same |
| 35. Changes of keys, indexes and checks (§23.5) | Built, tested; 80 random databases changed three times each with their rows, and Django's in use, in PostgreSQL 16 |

The CLI (`bin/main.ml`) has six commands:

- `transform check FILE` – a `.domain` (checks the metamodel), a `.model`
  (checks it against the metamodel it names, its limits and constraints) or a
  `.transform` (checks it against both its metamodels; nothing is run).
- `transform describe FILE.domain` – writes the domain as a model of `domain-model`,
  the input the first transformation matches against.
- `transform apply FILE.apply` – applies a transformation to an input with its choices
  settled, and writes the output model or why there is none.
- `transform print FILE.model GRAMMAR` – writes a model as text, by a grammar.
- `transform parse FILE GRAMMAR` – reads a text as a model, by the same grammar.
- `transform same A B` – whether two models say the same, whatever they call their
  things. The acceptance test uses it.

Exit codes: 0 sound, made or the same, 1 problems or differences found, 2 unreadable or usage error.

## Building and testing

Requires OCaml 5.3, dune, alcotest; formatting with ocamlformat 0.30.0 (pinned in
`.ocamlformat`). The original machine used an opam switch called `5.3.0`:

```bash
opam exec --switch=5.3.0 -- dune build
opam exec --switch=5.3.0 -- dune test      # cram tests in test/*.t
opam exec --switch=5.3.0 -- dune fmt       # must leave no diff before a commit
opam exec --switch=5.3.0 -- dune promote   # accept new expected output, after reading the diff
```

A test gets its files read-only, and so are copies of them. Root can write over those and
CI cannot. So a test writes `sed ... a > b`, and does not `cp a b` to change `b` later. Root also writes
through to dune's own copy of a file that the test already has; `dune clean` mends that.

On a fresh machine with no OCaml, one way:

```bash
# install opam (package manager, or the upstream install script), then:
opam init -y --bare --disable-sandboxing
opam switch create 5.3.0 5.3.0 -y
opam install -y --switch=5.3.0 dune alcotest ocamlformat.0.30.0
```

Tests are cram tests (`run.t` in `test/check.t`, `test/describe.t`,
`test/transform.t`, `test/apply.t`, `test/graphql.t`, `test/grammar.t`,
`test/parse.t`, `test/language.t`, `test/json.t`, `test/json-text.t`,
`test/sql.t`, `test/sql-text.t`, `test/where.t`, `test/graph.t` and `test/client.t`). Each step ends
with examples whose output is pinned, broken ones included. The describe test
round-trips six domains (library, trip, website, both metamodels, and a test domain):
describe, read the output back, check it.

## Layout

| Path | What |
|---|---|
| `lib/source.ml`, `lib/phrase.ml` | Copied from Vivace at 2bd2a46 (header says so): outline reader, sentences with slots. One change: `Phrase.normalise` keeps the spaces inside double quotes |
| `lib/quote.ml` | Text in double quotes as JSON writes it and in single quotes as SQL does |
| `lib/value.ml` | Value scanners and comparisons copied from Vivace's `lib/model.ml` |
| `lib/words.ml` | Small text helpers |
| `lib/metamodel.ml` | Types: kind, slot, limit (`At_most`/`Exactly`), fact form, metamodel |
| `lib/condition.ml` | One condition line: read, solve against a model, render |
| `lib/rule.ml` | Constraints (`then:` / `either:`) and their failures |
| `lib/document.ml` | The `.domain` reader |
| `lib/model.ml` | The `.model` reader, printer, limit and constraint checks |
| `lib/pair.ml` | Two inputs made into one: a word before the kinds of each, so that nothing after it has to know |
| `lib/transformation.ml` | The `.transform` reader and its checks. Conditions are read against the input metamodel with the choices added as facts (`matching`) |
| `lib/application.ml` | The `.apply` reader, defaults, the checks before a run, the run, and explanations |
| `lib/style.ml` | Names in camelCase, PascalCase and snake_case |
| `lib/grammar.ml` | The `.grammar` reader, and its checks that a text can say the whole model |
| `lib/print.ml` | A model printed by a grammar |
| `lib/parse.ml` | A text parsed by a grammar: ordered choice, names looked up at the end, by `where:` in the order that the facts need |
| `lib/same.ml` | Compares two models but for their labels |
| `lib/describe.ml` | A metamodel as a model of `domain-model`; counts what it leaves out |
| `lib/report.ml` | `check`, `describe`; finds a model's metamodel (beside the file first, then shipped) |
| `metamodels/*.domain` | `domain-model`, `data-model`, `graphql-schema`, `json-schema`, `json`, `sql-schema`, `graph-schema`, `client` and `types`, embedded in the binary via `lib/dune` → `shipped.ml` |
| `grammars/graphql.grammar`, `grammars/json.grammar`, `grammars/sql.grammar`, `grammars/janusgraph.grammar`, `grammars/typescript.grammar`, `grammars/ocaml.grammar`, `grammars/typescript-types.grammar`, `grammars/ocaml-types.grammar` | The grammars, embedded in the same way |
| `examples/library/library.graphql` | The text of §7.5, written by hand: the acceptance test for steps 6 and 7 |
| `examples/library/library.domain` | Vivace's library domain: the input of the first case |
| `examples/library/records-from-facts.transform` | The first transformation, §5.3 |
| `examples/library/library-records.apply` | Its application to the library domain, §5.4 |
| `examples/library/library-records.model` | Hand-written expected output of §5.4: **the acceptance test for step 4** |
| `examples/library/graphql-from-records.transform`, `library-graphql.apply`, `library-graphql.model` | The second transformation, its application, and its expected output, §7.4 and §7.5 |
| `examples/library/library.schema.json` | The library's JSON Schema, written by hand: the acceptance test for step 10 |
| `examples/library/json-schema-from-records.transform`, `library-json-schema.apply`, `library-json-schema.model` | Data model → JSON Schema, §10.4, with the expected output by hand |
| `examples/library/json-from-json-schema.transform`, `library-json.apply`, `library-json.model` | JSON Schema → JSON, §10.5. The expected output is what Python's JSON reader makes of the text |
| `examples/library/library.sql` | The text of §11.2, written by hand: the acceptance test for step 12 |
| `examples/library/sql-from-records.transform`, `library-sql.apply`, `library-sql.model` | Data model → SQL schema, §11.5, with the expected output by hand from the SQL of §11.2 |
| `examples/library/sql-change.transform`, `library-change.apply`, `library-next.sql`, `library-next.model`, `library-change.sql` | Two SQL schemas → the steps from one to the other, §20, with the expected text |
| `examples/library/sql-from-dump.transform`, `library-dump.sql`, `library-dump.model`, `library-dump.apply`, `library-now.sql` | What `pg_dump` writes → an SQL schema with the names that keys and indexes have, §21, with the expected text |
| `examples/library/library.groovy` | The text of §12.2, written by hand: the acceptance test for step 13 |
| `examples/library/graph-from-facts.transform`, `library-graph.apply`, `library-graph.model` | Domain model → graph schema, §12.5, with the expected output by hand from the text of §12.2 |
| `examples/library/library.ts` | The text of §13.2, the whole of it, as §16 has altered it |
| `examples/library/client-from-sql.transform`, `library-client.apply`, `library-client.model` | SQL schema → client, §13.5, with the expected output by hand |
| `examples/library/library-ocaml.apply`, `library-ocaml.model`, `library.ml` | The same client in OCaml, §14, with the expected model and text |
| `examples/library/types-from-records.transform`, `library-types.apply`, `library-types.model`, `library-types.ts` | Data model → types, §15.4, with the expected model by hand, and the text of §15.2 |
| `examples/library/library-types-ocaml.apply`, `library-types-ocaml.model`, `library_types.ml` | The same types in OCaml |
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

- One condition per line, as in constraints.
- Four changes to the notation of a transformation, tabled at the end of proposal
  §5.3: `only`, several `default:` lines, several `named:` lines, and `when:` under a
  fact in place of `unless`.
- Choices in an application are plain facts, or grouped beneath a thing with `it`. The
  sketch's short form (`record, named "loan"`) is not built.
- The trace is the labels of the output, not a document of its own.
- `some {x: kind}` is required under `then:`.
- An ambiguous denial is refused; denied facts are refused in a model.
- `called:` is accepted and ignored.

Opinion on guarantees, which Q1 asks the project to form: stated in
[proposal §6](proposal.md#6-what-is-checked-and-when), not yet ruled.

## Known limits

- `domain-model` cannot yet carry a domain's constraints, the word lists of value
  kinds, `no circles`, which kinds are nameless, `not so:`, `called:`, a fact's `about:`, or slot order. `describe` prints a
  count of what it dropped (except slot order). The library case needs none of them.
- The model reader refuses commas in things listed one per line, so a domain whose
  fact sentence contains a comma would not read back from its described form.
- Labels of described slots and facts are unambiguous but long, e.g.
  `member of {copy} is lent to {member} is in {copy} is lent to {member}`. Left as is;
  it is evidence for the open question of sentence versus terse notation (Q5).
- A grammar has no layout that carries meaning, and one sort of name. Comments are lost in
  parsing.
- A text in a model cannot hold a double quote or a line end, so JSON with one is refused.
  More limits of JSON are in proposal §10.8.
- The first transformation cannot take a fact with `at most one` on both its slots: it
  is refused as a field and as a record. No example has one yet.
- The labels of an output are as long as its input's, and a second transformation nests
  them: `the other end of the pointer of {copy} is a copy of {title}`. Q12 allows for
  short labels given in a rule, if this hurts.
- §5.5's bad choice is caught only after the run, as designed. A requirement that field
  names differ would catch it before, but would repeat the rules that give names.

## Next steps

**The build orders of proposal §9, §10.10 (JSON Schema), §11.9 (SQL), §12.9 (property
graphs), §13.9 (TypeScript), §14.8 (OCaml), §15.9 (types), §16.8 and §18.9 (more for
clients), §19.7 (indexes), §20.9 (changing a database), §21.9
(reading a database's schema) and §22.11 (more types) are done.**

**All steps of §23.10 are built.** Next are two proposals. The work moves
on from databases (the maintainer, 2026-12-31): from a database schema to a data model, and more general
transformations from graph to graph (§23.8).

The OCaml client is for the package `caqti` 3. CI compares the texts in TypeScript and OCaml,
and does not compile them. The OCaml ones in `examples/library` are kept from `dune fmt` by
`.ocamlformat-ignore`, since they must stay as they are printed.

Left open so far:

- A vertex for a fact of three things (§12.8, Q29).
- Partial, covering and `gin` indexes, views, functions and triggers of real databases (Q96). Only if a use
  needs them.

**The direction** (the maintainer, 2026-12-23): several schema metamodels, not only SQL;
later, types and database clients in various languages; and one grammar model for both
parsing and serializing.

## Working conventions

- Commit and push each step once build, tests and formatting pass (the maintainer,
  2026-12-23). CI (`.github/workflows/ci.yml`) runs the same three on every push; a step
  is finished when it passes there. Anything else only when asked. Commit messages end with a
  `Co-Authored-By` line for Claude.
- Each step ends with pinned examples, broken ones included; read each `dune promote`
  diff before accepting it.
- Run `dune fmt` before committing.
- Vivace is only read, never changed. Copied code keeps its provenance header.
- Docs are written in plain, short sentences; proposal.md records rulings with their
  date.
