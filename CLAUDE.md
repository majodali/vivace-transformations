# Vivace transformations

Start with [docs/status.md](docs/status.md): where the work stands, how to build and
test, decisions made, and next steps. Design is in docs/proposal.md, built notation
in docs/reference.md.

Build: `dune build`, test: `dune test`, format: `dune fmt` (OCaml 5.3; see status.md
for setup). Commit and push each step of the build order once build, tests
and formatting pass, and see that CI passes; anything else only when asked.
