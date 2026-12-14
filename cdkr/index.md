---
layout: default
title: "CDKR - Contextual Discovery and Knowledge Representation"
description: "A proposed RiC-native framework for archival discovery: one knowledge graph, many contextual lenses, no duplicated descriptions. A research proposal open for critical review."
permalink: /cdkr/
kind: proposal
---

# CDKR - Contextual Discovery and Knowledge Representation

> One knowledge graph, multiple contextual lenses, without duplicating archival descriptions.

A finding aid tells you how an archivist arranged the records. It should not decide every way a researcher is allowed to find them. Records in Contexts already describes records, agents, activities and places as a network of relationships; what it leaves open is how a researcher's question becomes a selection over that network that can be repeated, cited, shared and checked against the evidence, without anyone copying or rewriting the archival description underneath.

CDKR is a proposal for that missing layer. Its central idea is the **Contextual Lens**: a defined, reusable discovery specification that says which entities and relationships to start from, which to follow, how far, and under which assertion and access rules. A lens is kept apart from what it produces. The framework separates five things that are easy to blur: the lens definition, an authorised execution of it, the identifiable result, the representations of that result (a graph, a table, a timeline, a map, a printed inventory), and the provenance that ties them together.

If you work with arrangement and description and would rather not start with the technical documents, read [CDKR for archivists](/cdkr/for-archivists.html).

## What CDKR is not

It is not new. Lenses over RDF go back to Fresnel in 2005; ResearchSpace, Sparnatural and the Archives nationales RiC demonstrator already do much of what a researcher needs. CDKR claims no invention of knowledge graphs, contextual discovery or graph lenses. The proposed contribution is narrower: an archival operational contract that holds selection, evidence, access policy, reproducibility and representation together. Whether that contract adds enough beyond a well-configured saved semantic query is the open research question, and the methodology below is designed so the answer can come back negative.

It is not an ICA standard, it has no ICA endorsement, and it adds no classes to RiC-O. It does not replace finding aids, which remain both useful representations and documentary evidence in their own right.

## How it relates to the rest of OpenRiC

| Layer | What it is |
| --- | --- |
| RiC (RiC-CM 1.0.1, RiC-O 1.1) | The international archival description standard, developed by ICA-EGAD |
| OpenRiC specification | The open contract on this site for publishing and exchanging RiC data |
| CDKR | A proposed research framework for contextual discovery over RiC data |
| Contextual Lens | The central concept within CDKR |
| OpenRiC Workspace | The reference implementation, not a requirement; lenses as graph and table since v0.0.187 |

CDKR is written to be implemented without OpenRiC software. A second, independent implementation is one of the tests it has to pass.

## Documents

| Document | Status |
| --- | --- |
| [CDKR for archivists](/cdkr/for-archivists.html) - a plain description | Introduction, 14 December 2026 |
| [Beyond the Finding Aid](/cdkr/paper.html) - the conceptual paper | Working manuscript, version 0.1, not peer reviewed |
| [Literature review and prior art](/cdkr/literature-review.html) (Document 00) | Research draft, version 0.2 |
| [Conceptual framework and technical specification](/cdkr/framework.html) (Documents 01 and 02) | Draft, version 0.2 |
| [Research methodology and evaluation framework](/cdkr/methodology.html) (Document 04) | Proposed protocol, version 0.1 |

The other documents are dated 11 December 2026. The implementation plan for OpenRiC Workspace (Document 03) is an internal working document and is not published.

## Status and how to respond

CDKR is at the stage of independent scholarly review. No reviewer has yet assessed it, no comparative study has been run, and nothing here is a conformance requirement. Criticism is more useful than agreement: if you know of prior work that already does what the Contextual Lens proposes, or see a place where the framework conflicts with RiC or archival theory, please open an issue on [openric/spec](https://github.com/openric/spec/issues) or write to the author.

Author: Dr Johan Pieterse (Johannes Jurie Pieterse), The Archive and Heritage Digital Commons Group (Pty) Ltd, South Africa. ORCID [0000-0002-1670-2416](https://orcid.org/0000-0002-1670-2416). OpenRiC code and openric.org belong to Plain Sailing iSystems.
