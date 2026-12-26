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

## A lens in two minutes

<div>
<video controls preload="none" playsinline width="1280" height="720" poster="/assets/video/openric-lenses.png" style="width: 100%; max-width: 48rem; height: auto" aria-label="Contextual lenses in RelaRiC, 2 minutes, with captions on screen">
<source src="/assets/video/openric-lenses.mp4" type="video/mp4">
<a href="/assets/video/openric-lenses.mp4">Watch the video (MP4, 3 MB)</a>
</video>
</div>

Who led a choral society, under which rules, and what did it leave behind? The video asks the question of a fictional society in [RelaRiC](https://demo.relaric.com/discover/lenses), the first partial implementation. It shows that a lens can be built, not that it helps researchers: that is still to be tested.

<details markdown="0"><summary>Read what the video says</summary>
<p>CDKR, new in RelaRiC. Search by thinking outside the box. The box holds the records. The answer is in what connects them.</p>
<p>Who led this choral society, under which rules, and what did it leave behind? Every archivist gets questions like this. A search box cannot answer them, because the answer is not in one record. It lies in the relations between them.</p>
<p>So RelaRiC now has lenses. You say where to start and which relations to follow, and you keep the question as well as the answer.</p>
<p>I begin with governance, which fills in most of the form. I give the lens a title, look for the Riverside Choral Society by name, and start from the society itself. I could start from several things at once.</p>
<p>The relations are already chosen: who led it, which rules governed it, which offices it had. I add one more: the records it created.</p>
<p>Then I decide what counts as evidence. Documented means a person described it. What only a model inferred stays out, unless I ask for it.</p>
<p>And there it is, drawn from the catalogue: the society, its members and offices, its constitution, what it did, and the records that came out of it.</p>
<p>The same answer as a table. This is the part I care about most: next to every relation is what it rests on, with its dates and its source where one was recorded.</p>
<p>I can share the lens with colleagues, or with the public. Each reader sees only what they may read, whoever made the lens. And nothing in the catalogue has changed.</p>
<p>It is an early version, built on Records in Contexts, and open source. You can try it at demo.relaric.com. The thinking behind it is on openric.org, under CDKR.</p>
</details>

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
| RelaRiC | The reference implementation, not a requirement; lenses as graph and table since v0.0.187, results frozen and cited since v0.0.190, finding aids kept as evidence since v0.0.191, time and place since v0.0.192 |

CDKR is written to be implemented without OpenRiC software. A second, independent implementation is one of the tests it has to pass.

## Documents

| Document | Status |
| --- | --- |
| [CDKR for archivists](/cdkr/for-archivists.html) - a plain description | Introduction, 14 December 2026 |
| [Accountable Discovery over Records in Contexts](/cdkr/paper.html) - the conceptual paper (formerly "Beyond the Finding Aid") | Working manuscript, version 0.3, 26 December 2026, not peer reviewed |
| [Literature review and prior art](/cdkr/literature-review.html) (Document 00) | Research draft, version 0.2 |
| [Conceptual framework and technical specification](/cdkr/framework.html) (Documents 01 and 02) | Draft, version 0.2 |
| [Research methodology and evaluation framework](/cdkr/methodology.html) (Document 04) | Proposed protocol, version 0.2 |

The paper was revised again on 26 December 2026 (version 0.3): it now defines "finding aid" from ISAD(G) and is framed around the governance gap in RiC applications. The paper and the research methodology were revised on 14 December 2026 to take account of the first implementation; the other documents are dated 11 December 2026. The implementation plan for [RelaRiC](https://www.relaric.com/) (Document 03) is an internal working document and is not published.

## Status and how to respond

CDKR is at the stage of independent scholarly review. No reviewer has yet assessed it, no comparative study has been run, and nothing here is a conformance requirement. Criticism is more useful than agreement: if you know of prior work that already does what the Contextual Lens proposes, or see a place where the framework conflicts with RiC or archival theory, please open an issue on [openric/spec](https://github.com/openric/spec/issues) or write to the author.

Author: Dr Johan Pieterse (Johannes Jurie Pieterse), The Archive and Heritage Digital Commons Group (Pty) Ltd, South Africa. ORCID [0000-0002-1670-2416](https://orcid.org/0000-0002-1670-2416). OpenRiC code and openric.org belong to Plain Sailing iSystems.
