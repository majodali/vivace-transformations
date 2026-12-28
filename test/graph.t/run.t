A property graph for the library, from its domain: the schema set down by hand from the
Groovy of docs/proposal.md, 12.2.

  $ E=../../examples/library
  $ cp $E/graph-from-facts.transform $E/library.domain .
  $ transform check ../../metamodels/graph-schema.domain
  graph-schema (a metamodel): 4 kinds of thing, 9 facts, 8 constraints
  
  Sound.
  $ transform check graph-from-facts.transform
  graph from facts (a transformation from domain-model to graph-schema): 2 choices, 3 definitions, 5 requirements, 6 rules
  
  Sound.
  $ transform apply $E/library-graph.apply > library.model
  $ transform check library.model
  library (a model of graph-schema): 15 things, 29 facts
  
  Valid: every limit and all 8 constraints of graph-schema hold.
  $ transform same library.model $E/library-graph.model
  The same, but for what things are called here.

Its text, for JanusGraph.

  $ transform check ../../grammars/janusgraph.grammar
  janusgraph (a grammar of graph-schema): 5 parts
  
  Sound.
  $ transform print library.model janusgraph | diff - $E/library.groovy
  $ transform print $E/library-graph.model janusgraph | diff - $E/library.groovy
  $ transform parse $E/library.groovy janusgraph > back.model
  $ transform same back.model $E/library-graph.model
  The same, but for what things are called here.

Values, sets, edges with a value, and each limit.

  $ transform apply club.apply > club.model
  $ transform check club.model
  club (a model of graph-schema): 19 things, 38 facts
  
  Valid: every limit and all 8 constraints of graph-schema hold.
  $ transform print club.model janusgraph | tee club.groovy
  mgmt = graph.openManagement()
  
  mgmt.makePropertyKey('name').dataType(String.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('broken').dataType(Boolean.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('level').dataType(String.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('bornOn').dataType(Date.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('speaks').dataType(String.class).cardinality(Cardinality.SET).make()
  mgmt.makePropertyKey('weight').dataType(Double.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('since').dataType(Date.class).cardinality(Cardinality.SINGLE).make()
  mgmt.makePropertyKey('date').dataType(Date.class).cardinality(Cardinality.SINGLE).make()
  
  mgmt.makeVertexLabel('person').make()
    mgmt.addProperties(mgmt.getVertexLabel('person'), mgmt.getPropertyKey('name'))
    mgmt.addProperties(mgmt.getVertexLabel('person'), mgmt.getPropertyKey('level'))
    mgmt.addProperties(mgmt.getVertexLabel('person'), mgmt.getPropertyKey('bornOn'))
    mgmt.addProperties(mgmt.getVertexLabel('person'), mgmt.getPropertyKey('speaks'))
    mgmt.addProperties(mgmt.getVertexLabel('person'), mgmt.getPropertyKey('weight'))
    mgmt.buildIndex('person by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('person')).unique().buildCompositeIndex()
  mgmt.makeVertexLabel('sportsHall').make()
    mgmt.addProperties(mgmt.getVertexLabel('sportsHall'), mgmt.getPropertyKey('name'))
    mgmt.buildIndex('sportsHall by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('sportsHall')).unique().buildCompositeIndex()
  mgmt.makeVertexLabel('locker').make()
    mgmt.addProperties(mgmt.getVertexLabel('locker'), mgmt.getPropertyKey('name'))
    mgmt.addProperties(mgmt.getVertexLabel('locker'), mgmt.getPropertyKey('broken'))
    mgmt.buildIndex('locker by name', Vertex.class).addKey(mgmt.getPropertyKey('name')).indexOnly(mgmt.getVertexLabel('locker')).unique().buildCompositeIndex()
  
  mgmt.makeEdgeLabel('keptBy').multiplicity(Multiplicity.ONE2ONE).make()
    mgmt.addConnection(mgmt.getEdgeLabel('keptBy'), mgmt.getVertexLabel('locker'), mgmt.getVertexLabel('person'))
  mgmt.makeEdgeLabel('teaches').multiplicity(Multiplicity.ONE2MANY).make()
    mgmt.addConnection(mgmt.getEdgeLabel('teaches'), mgmt.getVertexLabel('person'), mgmt.getVertexLabel('person'))
  mgmt.makeEdgeLabel('trainsIn').multiplicity(Multiplicity.SIMPLE).make()
    mgmt.addProperties(mgmt.getEdgeLabel('trainsIn'), mgmt.getPropertyKey('since'))
    mgmt.addConnection(mgmt.getEdgeLabel('trainsIn'), mgmt.getVertexLabel('person'), mgmt.getVertexLabel('sportsHall'))
  mgmt.makeEdgeLabel('playedIn').multiplicity(Multiplicity.MULTI).make()
    mgmt.addProperties(mgmt.getEdgeLabel('playedIn'), mgmt.getPropertyKey('date'))
    mgmt.addConnection(mgmt.getEdgeLabel('playedIn'), mgmt.getVertexLabel('person'), mgmt.getVertexLabel('sportsHall'))
  
  mgmt.commit()
  $ transform parse club.groovy janusgraph > club-back.model
  $ transform same club.model club-back.model
  The same, but for what things are called here.

By hand, in another layout.

  $ transform parse by-hand.groovy janusgraph > by-hand.model
  $ transform print by-hand.model janusgraph
  mgmt = graph.openManagement()
  
  mgmt.makePropertyKey('no').dataType(Double.class).cardinality(Cardinality.SINGLE).make()
  
  mgmt.makeVertexLabel('page').make()
  mgmt.makeVertexLabel('author').make()
    mgmt.addProperties(mgmt.getVertexLabel('author'), mgmt.getPropertyKey('no'))
  
  mgmt.makeEdgeLabel('cites').multiplicity(Multiplicity.SIMPLE).make()
    mgmt.addConnection(mgmt.getEdgeLabel('cites'), mgmt.getVertexLabel('page'), mgmt.getVertexLabel('author'))
    mgmt.addConnection(mgmt.getEdgeLabel('cites'), mgmt.getVertexLabel('page'), mgmt.getVertexLabel('page'))
  
  mgmt.commit()
  $ transform parse crossed.groovy janusgraph
  crossed.groovy cannot be read.
    Here there is "page", where the grammar has "author". [line 7]
  [2]

What a graph cannot keep.

  $ for f in three limited nothing values two-dates; do echo "-- $f"; transform apply $f.apply; done
  -- three
  graph from facts applied to three
  
  Requirements not met (1)
    - "a fact speaks of no more than two things" fails where {f} is "{a: person} meets {b: person} in {hall}", {a} is "a of {a: person} meets {b: person} in {hall}", {b} is "b of {a: person} meets {b: person} in {hall}" and {c} is "hall of {a: person} meets {b: person} in {hall}": this must hold: "a of {a: person} meets {b: person} in {hall}" is "hall of {a: person} meets {b: person} in {hall}".
  
  Not applied.
  -- limited
  graph from facts applied to limited
  
  Requirements not met (1)
    - "beside a value, a thing is not limited" fails where {f} is "{person} is in {hall} on {date}", {s} is "hall of {person} is in {hall} on {date}" and {v} is "date of {person} is in {hall} on {date}": this must hold: it is not so that "hall of {person} is in {hall} on {date}" is single.
  
  Not applied.
  -- nothing
  graph from facts applied to nothing
  
  Requirements not met (1)
    - "a fact speaks of a thing" fails where {f} is "the hall is open": this must hold: some {s: slot} is in "the hall is open"; and {s} takes some {kind}.
  
  Not applied.
  -- values
  graph from facts applied to values
  
  Requirements not met (1)
    - "a fact has no more than one value" fails where {f} is "{person} scored {a: number} of {b: number}", {a} is "a of {person} scored {a: number} of {b: number}" and {b} is "b of {person} scored {a: number} of {b: number}" (and the other way round): this must hold: "a of {person} scored {a: number} of {b: number}" is "b of {person} scored {a: number} of {b: number}".
  
  Not applied.
  -- two-dates
  graph from facts applied to club
  
  What it makes is not a valid model of graph-schema (1)
    - "property keys differ" fails where {a} is "the value of date of {person} played in {sports hall} on {date}" and {b} is "the value of date of {person} trains in {sports hall} since {date}" (and the other way round): this must hold: the name of "the value of date of {person} played in {sports hall} on {date}" is not the name of "the value of date of {person} trains in {sports hall} since {date}".
  
  The choices behind it (2)
    - "the value of date of {person} trains in {sports hall} since {date}": It rests on `{person} trains in {sports hall} since {date} is given the name "trains in"`. Nothing is chosen for `date of {person} trains in {sports hall} since {date} is called {text}`.
    - "the value of date of {person} played in {sports hall} on {date}": It rests on `{person} played in {sports hall} on {date} is given the name "played in"`. Nothing is chosen for `date of {person} played in {sports hall} on {date} is called {text}`.
  
  Nothing is made. The input and the choices met every requirement of graph from facts, so it lacks one that would have caught this.
  [1]
  $ transform apply kept.apply > kept.model
  $ transform print kept.model janusgraph
  kept as janusgraph
  
  Cannot be printed (1)
    - The edge label "edge" has a name that janusgraph keeps for itself. Give it another.
  [1]

Every constraint on graphs, broken.

  $ transform check bad.model
  bad (a model of graph-schema): 10 things, 17 facts
  
  Does not hold (11)
    - "vertex labels differ" fails where {a} is "a" and {b} is "b" (and the other way round): this must hold: the name of "a" is not the name of "b".
    - "edge labels differ" fails where {a} is "e" and {b} is "f" (and the other way round): this must hold: the name of "e" is not the name of "f".
    - "property keys differ" fails where {a} is "k" and {b} is "l" (and the other way round): this must hold: the name of "k" is not the name of "l".
    - "no edge label has the name of a property key" fails where {e} is "g" and {k} is "k": this must hold: the name of "g" is not the name of "k".
    - "no edge label has the name of a property key" fails where {e} is "g" and {k} is "l": this must hold: the name of "g" is not the name of "l".
    - "what tells vertices apart is a property of theirs, with one value" fails where {v} is "a" and {k} is "k": this must hold: "a" has "k"; and it is not so that "k" is a set.
    - "what tells vertices apart is a property of theirs, with one value" fails where {v} is "b" and {k} is "l": this must hold: "b" has "l"; and it is not so that "l" is a set.
    - "only vertices have sets" fails where {e} is "e" and {k} is "k": this must hold: it is not so that "k" is a set.
    - "every edge label joins something" fails where {e} is "f": this must hold: some {connection} is of "f".
    - "every property key is used" fails where {k} is "l": one of these must hold: some {vertex label} has "l"; or some {edge label} has "l".
    - "every property key is used" fails where {k} is "unused": one of these must hold: some {vertex label} has "unused"; or some {edge label} has "unused".
  
  Not a valid model of graph-schema.
  [1]
