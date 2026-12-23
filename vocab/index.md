---
layout: default
title: OpenRiC Vocabularies
permalink: /vocab/index.html
---

# OpenRiC Vocabularies

Controlled vocabularies published by the OpenRiC project as SKOS ConceptSchemes. These are referenced from properties in the OpenRiC mapping spec and serialized by conformant servers as IRI values (not free-text strings).

## Active vocabularies

| Vocabulary | Namespace | Concepts | Used by |
|---|---|---:|---|
| [Activity Type](activity-type.html) | `https://openric.org/vocab/activity-type/` | 6 | `rico:hasActivityType` (per [mapping.md §6.5](/spec/mapping.html)) |
| [Rule Type](rule-type.html) | `https://openric.org/vocab/rule-type/` | 8 | `rico:hasOrHadRuleType` (per [mapping.md §9](/spec/mapping.html)) |
| [Date Type](date-type.html) | `https://openric.org/vocab/date-type/` | 5 | `rico:hasDateType` (per [mapping.md §7.2](/spec/mapping.html#72-date-ranges)) |
| [Role Type](role-type.html) | `https://openric.org/vocab/role-type/` | 11 | `openricx:relationHasAgentRole` and `rico:creationWithRole` |
| [Name Type](name-type.html) | `https://openric.org/vocab/name-type/` | 4 | `openricx:hasNameType` on `rico:Name` (added in v0.58.0) |
| [Language Use Type](language-use-type.html) | `https://openric.org/vocab/language-use-type/` | 7 | `openricx:languageWithUsage` on a `rico:Relation` (added in v0.59.0; provisional, RiC-O #146) |
| [Lens Assertion Kind](lens-assertion-kind.html) | `https://openric.org/vocab/lens-assertion-kind/` | 3 | `openricx:assertionKind` on a lens and its result (added in v0.64.0, openric/spec#84) |
| [Lens Review Status](lens-review-status.html) | `https://openric.org/vocab/lens-review-status/` | 4 | `openricx:reviewStatus` on a lens and its result (added in v0.64.0, openric/spec#84) |

Each vocabulary is dereferenceable as Turtle (e.g. [`activity-type.ttl`](activity-type.ttl)) and described inline as a SKOS ConceptScheme. Concept IRIs follow the pattern `{scheme-IRI}{slug}` (e.g. `https://openric.org/vocab/activity-type/production`).

## Versioning policy

OpenRiC vocabularies follow a **strict-additive** policy at this scheme path:

- Adding a new Concept is non-breaking and lands without a version bump.
- Renaming or removing a Concept requires a new versioned scheme (`/v2/activity-type/`).
- Concept slugs are stable IRIs - they never change once minted.

Implementations MAY pin a specific version where exact stability matters; the unversioned scheme path is the recommended default.

## Reference projects

- [Garance](https://rdf.archives-nationales.culture.gouv.fr/garance/pages/en/) - Archives nationales de France public RDF/SKOS reference-data publication, an architectural benchmark for OpenRiC vocabulary publication patterns.
- [How to use RiC with vocabularies](https://ica-egad.github.io/RiC-AG/faq--how_to_use_ric_with_vocabularies.html) - ICA-EGAD's guidance, in the RiC Application Guidelines, on typing RiC entities (record set types, agent name types and so on) with controlled vocabularies. OpenRiC vocabularies sit alongside ICA's, not in place of them.

## Licence

[CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) - fork, extend, propose new concepts via the [openric/spec discussions](https://github.com/openric/spec/discussions).
