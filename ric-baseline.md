---
layout: default
title: RiC baseline and conformance
permalink: /ric-baseline.html
description: The exact Records in Contexts standards OpenRiC targets - RiC-FAD 1.0, RiC-CM 1.0.1, RiC-O 1.1 and RiC-AG 0.1 - and how OpenRiC relates to each.
---

# RiC baseline and conformance

Records in Contexts is four documents, not one, and OpenRiC targets a specific version of each. This page names them. If you need to know in one minute what OpenRiC conforms to, this is the page.

For how to apply RiC in practice, read ICA-EGAD's draft [RiC Application Guidelines (RiC-AG) 0.1](https://ica-egad.github.io/RiC-AG/index.html). OpenRiC uses them as interpretive guidance, not as a test suite, and does not claim full RiC-AG conformance.

## RiC and OpenRiC

They are easy to confuse, and they are different things made by different people.

| ICA Records in Contexts | OpenRiC |
|---|---|
| RiC-CM, the conceptual model | Mapping conventions from ISAD(G), ISAAR(CPF), ISDIAH and ISDF, following RiC-AG's crosswalks where they exist |
| RiC-O, the OWL ontology | An HTTP API and named profiles that serve RiC-O data |
| The semantic foundations of archival description | Contracts an implementation can be tested against |
| Developed by the International Council on Archives (EGAD) | An independent project maintained by The AHG, still changing |

: ICA RiC and OpenRiC compared

**OpenRiC does not claim to be an ICA-approved extension of RiC.** It uses RiC-O 1.1 terms as RiC publishes them, never adds terms to the RiC namespace, and keeps its own additions in a separate one. Where OpenRiC and RiC appear to disagree, RiC is right.

## The stack OpenRiC targets

| Standard | Version | What it is | How OpenRiC uses it |
|---|---|---|---|
| **RiC-FAD** | 1.0 | Foundational principles for archival description | Assumed. OpenRiC does not restate it. |
| **RiC-CM** | 1.0.1 | The conceptual model - entities, attributes, relations | The normative conceptual model, and the vocabulary OpenRiC's user-facing labels map back to. The [RiC-CM navigator](https://ric.openric.org/reference/ric-cm/1.0.1) presents 1.0.1 from reference service v0.18.12 (27 November 2026); see [what 1.0.1 changed](#ric-cm-101-what-changed) below. |
| **RiC-O** | 1.1 | The OWL ontology - the normative RDF implementation target | **The normative target.** Every IRI OpenRiC emits is a RiC-O 1.1 term, or an [`openricx:`](/ns/ext/v1.html) term where RiC-O 1.1 has no equivalent. |
| **RiC-AG** | 0.1 | Application guidelines, including crosswalks from the four legacy ICA standards | The upstream authority for the ISAD(G) / ISAAR(CPF) / ISDF / ISDIAH crosswalk. [`spec/mapping.md` §1.2](/spec/mapping.html) defers to it where the two agree. |

OpenRiC itself is at **v{{ site.data.version.version }}** ({{ site.data.version.release_date }}). That version line describes the OpenRiC contract - the HTTP API, the profiles, the schemas and shapes - and moves independently of the RiC versions above.

## RiC-CM, RiC-O and other implementations

RiC-CM says what an archive describes: the entities, their attributes and how they relate. It does not say how a system must store them. RiC-O is the ICA's RDF/OWL ontology for RiC-CM, and it adds classes and properties of its own. It is one technical implementation of RiC-CM, not a rule that every archival system must keep its data in RDF or run a triplestore. Kuboyama's textbook says the same: other implementations are possible (*Records in Contexts: An Introduction*, section 1.2.3), and RiC-CM itself does not prescribe a management system, a public access system or an exchange standard (section 1.2.2).

RelaRiC (formerly OpenRiC Workspace) shows the difference. It keeps its records in PostgreSQL tables designed around RiC-CM's entities and relations, and it publishes them as RiC-O 1.1. Neither half proves the other. Whether a relational design is faithful to RiC-CM depends on what its data means and on the modelling decisions behind it, not on the names of its tables. Valid RDF syntax does not prove that the archival meaning is right either.

So OpenRiC keeps three claims apart, and each needs its own evidence:

| Question | RiC-CM alignment | RiC-O compatibility | OpenRiC profile conformance |
|---|---|---|---|
| What is it about? | Whether the model is faithful to RiC-CM's entities, attributes and relations | Whether data is expressed correctly in the published ontology | Whether a server meets OpenRiC's own, testable exchange rules |
| Must the store be a triplestore? | No | No; RDF can be produced on export | No, unless a profile says so |
| Can a system use PostgreSQL inside? | Yes, if the meaning stays faithful | Yes, with a correct mapping | Yes, if its exchange passes the tests |
| Does valid RDF prove it? | No | No | No |
| Does one mapping settle every modelling choice? | No | No | No; a profile sets conventions only within its scope |
| Who sets it? | ICA-EGAD | ICA-EGAD | OpenRiC, an independent project |

: RiC-CM alignment, RiC-O compatibility and OpenRiC profile conformance

OpenRiC's profiles are conventions for exchange over HTTP. They are not the only valid way to apply RiC-CM, and passing them is not an ICA certification. Institutions can make different, defensible modelling decisions (Kuboyama, section 3.6); an application profile helps keep those decisions consistent, but it is not a single canonical form of RiC.

For the model itself, entity by entity, see the [RiC-CM entity reference](/learn/entities/).

## RiC-CM 1.0.1: what changed

ICA-EGAD first put [RiC-CM 1.0.1](https://github.com/ICA-EGAD/RiC-CM/releases/tag/1.0.1) on GitHub on 30 September 2026, and announced the [final text](https://github.com/ICA-EGAD/RiC-CM/releases/tag/1.0.1_final) on 21 December 2026. It is a minor version. OpenRiC has taken it as its baseline since 8 November 2026. We compared the two texts word for word: the final one corrects a few words in the introduction (sections 1.1 to 1.9), and no entity, attribute or relation differs, so nothing in OpenRiC changes. Its section 1.9 lists the changes. For OpenRiC they come to this:

| Change in 1.0.1 | Effect on OpenRiC |
|---|---|
| RiC-R079 *has author* takes a Record or a Record Part, where 1.0 allowed only a Record; the inverse's range follows | RiC-O 1.1 still gives `rico:hasAuthor` the domain `rico:Record`, so a Record Part's author cannot yet be expressed in RiC-O 1.1 as released. Recorded as [known issue K-15](/spec/known-issues.html), closed when ICA-EGAD merged the change into the RiC-O development version on 19 November 2026; it takes effect for OpenRiC with the next RiC-O release. |
| Relations RiC-R080 to RiC-R086 and their inverses added to the list of relations (section 5.6) | None. They were already in RiC-CM 1.0's chart and relation specifications. |
| Typographical errors and the links in the notes corrected; sections 1.7, 1.11 and appendix 7.1 updated | None. |

The navigator presents 1.0.1 from reference service v0.18.12 (27 November 2026). It is read from RiC-O 1.1, so on RiC-R079 has author and its inverse it notes the wider domain and range that RiC-O 1.1 does not yet declare. Its 1.0 addresses still work, for anything that cites them.

### In Spanish

The final release comes with a [Spanish reference version](https://github.com/ICA-EGAD/RiC-CM/blob/1.0.1_final/current-version/RiC-CM-1.0.1_ES.pdf), which ICA-EGAD says may be used in place of the English. Use its names for RiC's entities and attributes in Spanish: a Record is a *Documento*, a Record Set an *Agrupación Documental*, a Record Part a *Componente Documental*, and a Corporate Body an *Organismo Corporativo*. The identifiers, such as RiC-E04, are the same in both.

## OpenRiC and the ICA

OpenRiC is an independent project. It is not issued, reviewed or endorsed by the International Council on Archives or its Expert Group on Archival Description (EGAD), and it does not replace or amend any part of Records in Contexts. It is one way of implementing RiC over HTTP. Where this site and an ICA text disagree, the ICA text is authoritative and the disagreement is a defect in OpenRiC, to be reported on the [specification repository](https://github.com/openric/spec/issues).

## The rule about namespaces

**OpenRiC never mints a term in the RiC-O namespace.** Where an implementation needs a concept RiC-O 1.1 does not define, the term goes in the OpenRiC extension namespace `https://openric.org/ns/ext/v1#`, prefix `openricx`, published as [an ontology page and Turtle file](/ns/ext/v1.html).

That namespace holds the terms listed on its [vocabulary page](/ns/ext/v1.html), in three groups: response-envelope classes that are protocol concerns rather than archival semantics; pragmatic API shortcuts that have a clean canonical expansion in RiC-O 1.1; and a small set of genuine archival concepts that RiC-O 1.1 does not yet model. Only the third group is a candidate for going upstream, and those are [drafted as proposals](https://github.com/openric/spec/tree/main/docs/upstream-proposals) to ICA-EGAD.

The per-term disposition, with confidence flags, is in the [RiC-O 1.1 conformance audit](/audit/ric-o-1.1-audit.html).

## What conformance means here

Conformance is claimed **per profile**, not as a single overall level. OpenRiC defines {{ site.data.profiles | size }} profiles - {{ site.data.profiles | where: "status", "normative" | size }} normative, {{ site.data.profiles | where: "status", "draft" | size }} draft - and an implementation declares each one it supports, with its own version and conformance degree. See the [profile index](/spec/profiles/) and the [conformance specification](/spec/conformance.html).

The older `L1`-`L4` level vocabulary is legacy. It survives as a `level` field in responses for compatibility, but it no longer frames conformance and should not be used in new material.

## Tracking upstream

RiC is still moving, and OpenRiC does not guess ahead of it. Changes to the normative core wait for an official ICA-EGAD release; open proposals in the RiC-O repository are watched, not adopted. What OpenRiC is tracking, and where the reference implementation currently lags the specification, is recorded in the [drift log](/drift-log.html).

Where OpenRiC has contributed upstream - on agent roles in relations, language on relations, SHACL, and a PROF profile - those threads are linked from [related implementations](/related-implementations.html).

## What OpenRiC does not replace

OpenRiC is an access contract over RiC data. It is not a replacement for IIIF (presentation and delivery of digital representations), Linked Art or CIDOC CRM (museum and cultural-object semantics), Wikidata (shared external identity), or the operational source standards an institution already runs. Where those overlap with RiC, the right answer is a documented mapping, not forcing foreign semantics into RiC-O.
