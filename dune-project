(lang dune 3.16)

(cram enable)

(name vivace-transformations)

(generate_opam_files true)

(license CC0-1.0)

(source
 (github majodali/vivace-transformations))

(package
 (name vivace-transformations)
 (synopsis "A prototype metamodel and language for transformations between models")
 (depends
  (ocaml
   (>= 5.3))))
