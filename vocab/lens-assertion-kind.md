---
layout: default
title: OpenRiC Lens Assertion Kind Vocabulary
permalink: /vocab/lens-assertion-kind.html
---

# OpenRiC Lens Assertion Kind Vocabulary

**Scheme IRI:** `https://openric.org/vocab/lens-assertion-kind/`
**Status:** Active (spec v{{ site.data.version.version }}) · **Issued:** 2026-12-22 · **Licence:** [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/)
**Machine-readable:** [lens-assertion-kind.ttl](lens-assertion-kind.ttl) (Turtle)

A SKOS ConceptScheme referenced from `openricx:assertionKind`. Where a statement a contextual lens follows comes from. A lens admits one or more kinds; its result says the kind of each statement it followed. The concepts are those the OpenRiC Workspace, now RelaRiC, defined for its contextual lenses ([CDKR](/cdkr/), Document 02); they are the specification's from v0.64.0 ([openric/spec#84](https://github.com/openric/spec/issues/84)), so that two implementations exchanging a lens mean the same by them.

## Concepts

| IRI | prefLabel | Definition |
|---|---|---|
| [`documented`](https://openric.org/vocab/lens-assertion-kind/documented) | Documented | A person described it, or an import brought a description of it. |
| [`inferred`](https://openric.org/vocab/lens-assertion-kind/inferred) | Inferred | Only a model asserted it, as openricx:assertionStatus marks it; a person may have accepted it. |
| [`unknown`](https://openric.org/vocab/lens-assertion-kind/unknown) | Unknown | No assertion says where it came from. |
