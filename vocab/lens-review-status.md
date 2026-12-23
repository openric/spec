---
layout: default
title: OpenRiC Lens Review Status Vocabulary
permalink: /vocab/lens-review-status.html
---

# OpenRiC Lens Review Status Vocabulary

**Scheme IRI:** `https://openric.org/vocab/lens-review-status/`
**Status:** Active (spec v{{ site.data.version.version }}) · **Issued:** 2026-12-22 · **Licence:** [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/)
**Machine-readable:** [lens-review-status.ttl](lens-review-status.ttl) (Turtle)

A SKOS ConceptScheme referenced from `openricx:reviewStatus`. Where people stand on a statement a contextual lens follows. A lens admits one or more statuses; its result says the status of each statement it followed. The concepts are those the OpenRiC Workspace, now RelaRiC, defined for its contextual lenses ([CDKR](/cdkr/), Document 02); they are the specification's from v0.64.0 ([openric/spec#84](https://github.com/openric/spec/issues/84)), so that two implementations exchanging a lens mean the same by them.

## Concepts

| IRI | prefLabel | Definition |
|---|---|---|
| [`accepted`](https://openric.org/vocab/lens-review-status/accepted) | Accepted | Asserted or accepted by a person, and disputed by none. |
| [`disputed`](https://openric.org/vocab/lens-review-status/disputed) | Disputed | Some accept it and some reject it. |
| [`unreviewed`](https://openric.org/vocab/lens-review-status/unreviewed) | Not yet reviewed | Proposed, and waiting for a person. |
| [`rejected`](https://openric.org/vocab/lens-review-status/rejected) | Rejected | Rejected, and accepted by none. |
