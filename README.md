# Vivace transformations

A prototype metamodel and language for transformations between models. It is a
spinoff of [Vivace](https://github.com/majodali/vivace) and reuses some of its OCaml.

| | |
|---|---|
| [docs/proposal.md](docs/proposal.md) | The design, the rulings and the order of work |
| [docs/reference.md](docs/reference.md) | The notation that is built |
| [docs/status.md](docs/status.md) | Where the work stands and what comes next |
| `grammars/` | How GraphQL schemas, JSON, SQL tables, property graph schemas, and clients and types in TypeScript and OCaml are printed and parsed, carried in the tool |
| `metamodels/` | The metamodels of the worked cases, carried in the tool |
| `examples/library/` | Transformations from Vivace's library domain to a data model, and on to a GraphQL schema, a JSON Schema and SQL tables, and straight to a property graph, from the SQL tables to a client for them, and from them to other tables, step by step, also from what `pg_dump` writes of a database, with the output expected of each |

Built so far: metamodels with constraints, models checked against them, a `.domain`
document read as a model itself, transformations read, checked and applied, and GraphQL
schemas, JSON, SQL tables, property graph schemas, and clients and types in TypeScript and OCaml each printed and parsed by one grammar.

## Build

Requires OCaml 5.3 and dune. With an opam switch named 5.3.0:

```bash
eval $(opam env --switch=5.3.0 --set-switch)
dune build
dune test
dune exec transform -- apply examples/library/library-records.apply
```

## License

[CC0 1.0 Universal](LICENSE), as Vivace.
