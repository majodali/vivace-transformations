# Vivace transformations

A prototype metamodel and language for transformations between models. It is a
spinoff of [Vivace](https://github.com/majodali/vivace) and reuses some of its OCaml.

| | |
|---|---|
| [docs/proposal.md](docs/proposal.md) | The design, the rulings and the order of work |
| [docs/reference.md](docs/reference.md) | The notation that is built |
| [docs/status.md](docs/status.md) | Where the work stands and what comes next |
| `metamodels/` | The two metamodels of the first case, carried in the tool |
| `examples/library/` | The first transformation, its input (Vivace's library domain) and the output expected of it |

Built so far: metamodels with constraints, models checked against them, a `.domain`
document read as a model itself, and transformations read and checked.
Applying a transformation is not built yet.

## Build

Requires OCaml 5.3 and dune. With an opam switch named 5.3.0:

```bash
eval $(opam env --switch=5.3.0 --set-switch)
dune build
dune test
dune exec transform -- check examples/library/library-records.model
```

## License

[CC0 1.0 Universal](LICENSE), as Vivace.
