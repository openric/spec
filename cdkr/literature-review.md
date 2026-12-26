---
layout: default
title: "CDKR literature review and prior art"
description: "Document 00: targeted review of the prior art CDKR builds on, and the limits it places on any originality claim."
permalink: /cdkr/literature-review.html
kind: proposal
---

# CDKR literature review and prior art

**Version:** 0.2 - research draft  
**Date:** 11 December 2026  
**Author:** Dr Johan Pieterse  
**Organisation:** The Archive and Heritage Digital Commons Group (Pty) Ltd  
**Project:** OpenRiC / CDKR  
**Status:** Non-normative; for scholarly and technical review  
**Scope:** Contextual Discovery and Knowledge Representation (CDKR), with Contextual Lens as its proposed operational concept.

> One knowledge graph, multiple contextual lenses, without duplicating archival descriptions.

## Executive summary

CDKR should be positioned as an OpenRiC synthesis of established archival theory, semantic discovery, contextual reasoning and reproducible research methods, not as the invention of these fields. The strongest prior art includes Fresnel (RDF lenses), ResearchSpace (contextual cultural heritage research), the French National Archives Sparnatural demonstrator (RiC-based discovery), Contextualized Knowledge Repositories (context-dependent truth), and the Research Data Alliance’s dynamic data citation methodology. These precedents substantially constrain originality claims. The proposed contribution is an explicitly archival operational contract connecting reusable discovery definitions, policy-aware execution, evidential traceability and independently versioned representations. Its novelty and utility remain hypotheses to test.

## 1. Research questions and method

1.  Is CDKR an established named framework? Is Contextual Lens established terminology?
2.  Which prior systems and theories overlap with the proposed architecture?
3.  Which mechanisms can be adopted, adapted or extended rather than reinvented?
4.  What gaps justify a RiC-native operational specification?

This is a targeted narrative and technical prior-art review, not a systematic review or patent/trademark clearance. Searches conducted on 11 December 2026 used combinations of: `contextual discovery and knowledge representation`, `contextual lens knowledge graph`, `archival linked data discovery RiC Sparnatural`, `Fresnel graph lenses`, `contextualized knowledge repositories`, `ResearchSpace semantic search`, `dynamic data citation`, `nanopublications` and `RO-Crate`. Primary standards, publisher abstracts, institutional documentation and research papers were prioritised. Inclusion required a direct connection to semantics, contextual discovery, representation, provenance or reproducibility. No database-wide screening counts or exhaustive coverage are claimed. Sources were assessed at the level accessible in the search results or opened documents; software was not installed or benchmarked. The EPISA DOI was inaccessible in v0.1; the publisher’s article and bibliographic metadata were recovered in this revision. Detailed software capabilities still require independent verification.

## 2. Terminology and intellectual positioning

The exact phrase CDKR was not identified as a formally established named framework in the targeted results. This is a negative search observation, not proof of uniqueness. The underlying disciplines are established. Fresnel explicitly uses lenses over RDF and separates selection from formatting \[1\]. The term Contextual Lens should therefore be defined locally and attributed to the broader tradition of graph lenses and contextual views. Use **OpenRiC CDKR** to distinguish the proposed architecture; avoid claims of ownership of generic terminology.

## 3. Archival foundations

### 3.1 Records in Contexts

ICA’s RiC-FAD describes the complementary roles of the foundations, conceptual model, ontology and application guidelines \[2\]. CDKR adopts RiC semantics, rather than defining a competing archival ontology. The target project baseline is RiC-CM 1.0.1 and RiC-O 1.1; exact version-specific mappings must be verified in Document 02 against the official releases. RiC does not require a particular physical graph database. A logical graph may be implemented using relational storage, RDF or other compatible infrastructure.

RiC-O 1.1 remains the released baseline. Prepare a versioned allowlist for the expected RiC-O 1.2 additions, including rico:AgentLanguageRelation, rico:LanguageUsageType, rico:performanceWithRole, rico:creationUsingLanguage, rico:hasOrHadMainLanguage and applicable inverses (reviewer reports ICA-EGAD PR \#185, merged to next-version on 4 December 2026), and rico:hasOrHadActivityOfType and its inverse (PR \#182). OpenRiC tracks these terms in docs/plans/2026-11-29-after-the-freeze.md in the OpenRiC service repository. PR \#185 could not be independently opened in this review; the v0.61.13 worked examples confirm \#182 and the unreleased next-version policy. Verify the exact released terms, classes, directions and mappings before enabling; do not expose unreleased terms as normative.

### 3.2 Finding aids and the Records Continuum

Popovici (2025) argues for discrete descriptions and user-directed organisation rather than retaining legacy finding-aid grouping as the primary discovery mechanism \[3\]. Battley (2013) treats finding aids themselves as records produced by archival institutions and situates them in the Records Continuum \[4\]. These positions can be reconciled: remove the operational dependency on a fixed inventory while preserving the inventory as documentary evidence when warranted. Original order and authentic Record Set membership remain meaningful relationships; a researcher-defined selection is not automatically an archival Record Set.

### 3.3 Plurality and ethics

A single institutional description cannot be assumed to exhaust all valid perspectives. CDKR should support attributed, competing interpretations without erasing source terminology or asserting equivalence between incompatible claims. Cultural protocols, community authority and privacy must constrain discovery. Further primary literature on societal provenance, the archival multiverse, Indigenous data sovereignty and the CARE principles is required before finalising this section.

## 4. Semantic and technical prior art

| **Source**                        | **Established mechanism**                                      | **CDKR implication**                                                                                               |
|-----------------------------------|----------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------|
| Fresnel (2005) \[1\]              | RDF resource/property selection and independent formatting     | Adapt separation of selection and representation; assess vocabulary reuse rather than inventing display semantics. |
| CKR (2012) \[5\]                  | Context-qualified OWL knowledge and cross-context propagation  | Adapt distinction between contextual validity and discovery scope; do not require CKR reasoning engine.            |
| CKR evaluation (2014) \[6\]       | Rule-based inference across named graphs                       | Evaluate only if contextual reasoning requirements justify it.                                                     |
| InK Browser (2025 preprint) \[7\] | Ontology-aware modular graph views                             | Adapt graph exploration and representation switching; not evidence of archival governance.                         |
| Provenance survey (2020) \[8\]    | Comparison of RDF provenance mechanisms                        | Evaluate assertion identity, granularity, interoperability and performance.                                        |
| Semantic units (2024) \[9\]       | Identifiable contextual subgraphs and statement units          | Compare with assertion and result identifiers; avoid unnecessary parallel ontology.                                |
| Nanopublications \[10\]           | Citable, immutable, provenance-bearing knowledge units         | Assess optional assertion publication; immutability does not imply factual correctness.                            |
| RDA dynamic citation \[11\]       | Versioned data, timestamped queries and persistent identifiers | Adapt reproducibility model; distinguish live lens from historical execution.                                      |

### 4.1 Context is not one thing

CKR concerns the conditions under which statements hold. A CDKR lens concerns the purpose and scope of discovery. A representation concerns how selected information is communicated. These are distinct. A temporal filter must not change the validity of a statement; an inferred edge must not become a documented historical fact merely because it appears in a visualisation.

### 4.2 Provenance and reproducibility

The provenance of the original record, the provenance of its description, the provenance of a relationship assertion, and the provenance of a lens execution must remain distinguishable. A saved query is not a frozen result. A timestamp alone is insufficient if historical graph states, vocabulary versions, inference rules or remote source versions are unavailable. A hash verifies integrity of available bytes, not truth or continued accessibility.

## 5. Software comparators

| **System**                                               | **Verified/documented overlap**                                                                                                    | **Unverified questions**                                                                                        |
|----------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------|
| ResearchSpace \[12\]                                     | Semantic search, relational facets, saved searches/results, maps, timelines, annotations, dynamic narratives                       | RiC-native contract, immutable result editions, assertion-level access enforcement, interoperable lens exchange |
| RelaRiC (formerly OpenRiC Workspace) v0.0.183 (own prior work)              | Sparnatural 14.0.0 over the published RiC-O graph in Fuseki; keyboard interaction and name-first people/place/event explorer       | Baseline for comparison, not proof of CDKR completeness; test lens identity and result lifecycle                |
| French National Archives Sparnatural demonstrator \[13\] | Visual SPARQL discovery over converted archival RiC data; institutional prototype                                                  | Persistent lens lifecycle, evidence-level permissions, frozen editions                                          |
| InK Browser \[7\]                                        | Ontology-aware graph exploration and modular views                                                                                 | Archival semantics, governance, persistence and reproducibility                                                 |
| Archives Portal Europe \[14\]                            | Cross-institution discovery, saved searches, hierarchical context views                                                            | Graph-first lens semantics and assertion-level provenance                                                       |
| EPISA \[15\]                                             | Published strategy for mapping Portuguese National Archives metadata to CIDOC-CRM and semantic discovery across regional databases | Live demonstrator capabilities, lens lifecycle and comparative testing remain unverified                        |
| WissKI and Arches \[16\]                                 | Cultural heritage semantic modelling and spatial capabilities reported in survey                                                   | Current versions, saved query semantics, archival evidence and publication controls                             |

ResearchSpace is a strong external functional comparator; the French Archives nationales Sparnatural demonstrator is a directly RiC-related comparator. [RelaRiC](https://www.relaric.com/)’s existing Sparnatural 14.0.0 integration (‘Explore the graph’), keyboard-operable interface (reviewer notes v0.0.176), and phase 27 name-first explorer are internal prior work and the primary baseline. The supplied source contains the vendor bundle, keyboard tests and discovery services. Compare the incremental value of reusable CDKR lenses against these existing capabilities. Neither should be described as deficient merely because documentation reviewed does not establish a feature. APE is a useful baseline for conventional discovery rather than evidence of a graph-native architecture. ICA’s resource list \[17\] should guide further discovery of RiC implementations. No live comparative testing or code/licence audit was performed.

## 6. Standards reuse register

| **Mechanism**               | **Decision**                       | **Rationale**                                                                                                                                                                                                                                                                                                                                                    |
|-----------------------------|------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RiC-CM / RiC-O              | Adopt                              | Archival semantics and exchange foundation.                                                                                                                                                                                                                                                                                                                      |
| RDF / OWL                   | Adopt for semantic exchange        | No mandatory physical storage technology.                                                                                                                                                                                                                                                                                                                        |
| SPARQL 1.1 \[18\]           | Adapt                              | Query interchange candidate; bounded authorised execution must be separately enforced.                                                                                                                                                                                                                                                                           |
| SHACL \[19\]                | Adopt where RDF validation applies | Structural constraints are not access controls or proof of historical truth.                                                                                                                                                                                                                                                                                     |
| PROV-O \[20\]               | Adapt                              | Exchange provenance of definitions, executions and results; align with RiC without conflating their Agent or Activity semantics. Reuse the published OpenRiC Inferred-Provenance profile v0.43.0 (openricx:assertionStatus, openricx:confidence, openricx:inferenceReceipt, openricx:humanConfirmed, prov:wasGeneratedBy); do not create a competing vocabulary. |
| Web Annotation \[21\]       | Adapt                              | Researcher commentary and source selectors; retain attribution and authority boundaries.                                                                                                                                                                                                                                                                         |
| RDA dynamic citation \[11\] | Adapt                              | Persistent identification of historical query results.                                                                                                                                                                                                                                                                                                           |
| RO-Crate \[22\]             | Evaluate                           | Package research outputs, manifests and metadata; do not include restricted content by default.                                                                                                                                                                                                                                                                  |
| Fresnel \[1\]               | Evaluate                           | Presentation vocabulary; not a mandatory dependency.                                                                                                                                                                                                                                                                                                             |
| Nanopublications \[10\]     | Evaluate                           | Optional immutable assertion exchange.                                                                                                                                                                                                                                                                                                                           |
| CIDOC-CRM                   | Evaluate                           | Cross-domain mappings, not a second mandatory ontology.                                                                                                                                                                                                                                                                                                          |
| IIIF                        | Evaluate/reuse existing support    | Digital evidence presentation, not archival semantic replacement.                                                                                                                                                                                                                                                                                                |

## 7. Proposed contribution and operational contract

A Contextual Lens is an identifiable, configurable discovery specification for selecting and exploring archival entities, relationships and assertions for a defined purpose, independently of their underlying identities and presentation formats.

Distinguish five artefacts: (1) versioned lens definition, (2) authorised execution, (3) result manifest, (4) representation, (5) provenance linking these artefacts. These are proposed application concepts, not additional core RiC entity classes. A formal published edition may itself qualify as a Record, but a transient query result does not automatically do so.

| **Category** | **Decision**                                                                                                   |
|--------------|----------------------------------------------------------------------------------------------------------------|
| Adopt        | RiC semantics; established validation and exchange mechanisms.                                                 |
| Adapt        | Graph lenses, semantic search, contextual reasoning distinctions, dynamic citation, provenance and annotation. |
| Extend       | Existing OpenRiC discovery and research capabilities with consistent execution, evidence and policy contracts. |
| Propose      | A unified RiC-native lens lifecycle and conformance criteria integrating these mechanisms.                     |

The contribution is a design hypothesis, not a demonstrated first. No claim that a competitor lacks the complete combination is warranted without comparative testing.

## 8. Requirements derived for Document 01 and 02

- R01: Preserve stable archival identities; allow caches and snapshots without creating new authoritative descriptions.
- R02: Separate authentic archival relationships from research selection and interpretation.
- R03: Separate lens definition, execution, result and rendering; switching renderer must not silently change the selected set.
- R04: Distinguish documented, disputed, inferred and unknown assertions; retain evidence and responsible agents.
- R05: Enforce current access policies on nodes, edges, assertions, counts, paths, exports and caches; sharing a lens grants no permissions.
- R06: Bound traversal, execution time and result size; identify incomplete results without leaking restricted information.
- R07: Version definitions, source data or result manifests, vocabulary and inference configuration as appropriate; record limitations on replay.
- R08: Preserve historical inventories and their source editions independently of transformed descriptions.
- R09: Prefer standard exchange mechanisms and document semantic loss; avoid arbitrary executable queries from untrusted lens definitions.
- R10: Support accessible alternative representations, including conventional inventories, without making hierarchy the mandatory discovery entry point.
- R11: Separate inferred or AI-generated narratives from authoritative archival descriptions; AI is optional.
- R12: Respect withdrawal and access changes even for frozen editions; cite tombstones or restricted identifiers only when policy permits.

## 9. Evaluation plan and research gates

Use a synthetic RiC corpus with multiple repositories, overlapping identities, uncertain dates, competing assertions, restricted relationships and historical finding aids. Compare baseline hierarchical search, existing RelaRiC graph discovery, name-first explorer, embedded Sparnatural and lens-based discovery using identical tasks. Include ResearchSpace and Sparnatural where comparable deployments are available. Measure task completion, discovery precision/recall against curated relevance judgments, provenance traceability, result stability, accessibility, latency and disclosure failures. Do not equate more graph edges with better research outcomes.

Acceptance tests: same lens rendered as map and table retains same result identity (unmappable items explicitly identified); changed graph produces new execution identity; historical replay either matches the preserved manifest or reports why it cannot; a restricted intermediary cannot be inferred through paths or counts; a research selection does not change archival membership; competing claims retain separate evidence; historical inventory source remains retrievable subject to permissions.

Before public originality claims: search Scopus/Web of Science or equivalent scholarly indexes, ACM/IEEE and relevant archival journals; search exact terminology and variants; review citations forward and backward; verify remaining EPISA demonstrator details and supplied Google references; inspect current comparator releases and licences; record screening decisions; obtain independent archival and semantic-web review. No trademark or patent clearance has been undertaken.

## 10. Recommended public wording

OpenRiC CDKR is a proposed RiC-native architecture for contextual archival discovery and knowledge representation. It draws on established archival science, semantic web research, graph lenses and reproducible data citation. Its Contextual Lens concept integrates reusable discovery perspectives with evidence-aware execution and representation-independent results. RelaRiC is intended as a reference implementation. CDKR is not an ICA standard and no endorsement or priority claim is implied.

## References and evidence register

Accessed or surfaced 11 December 2026 unless marked pending. Publisher abstracts and documentation support the limited claims above; bibliographic metadata and full texts require final editorial verification before scholarly submission.

1.  Bizer, C., Lee, R., & Pietriga, E. (eds.). (2005). *Fresnel - Display Vocabulary for RDF: User Manual*. <https://www.w3.org/2005/04/fresnel-info/manual/> (manual).

2.  ICA-EGAD. (2023). *Records in Contexts - Foundations of Archival Description*, v1.0. <https://www.ica.org/app/uploads/2023/12/RiC-FAD-1.0.pdf> (official document excerpt).

3.  Popovici, B.-F. (2025). What future for the archival finding aids? *Moderna arhivistika*, 8(1), 61-67. <https://doi.org/10.54356/MA/2025/ETUM3999> ; <https://dirros.openscience.si/IzpisGradiva.php?id=31540&lang=eng> (repository abstract).

4.  Battley, B. (2013). Finding aids in context: using Records Continuum and Diffusion of Innovations models to interpret descriptive choices. *Archives and Manuscripts*, 41(2), 129-145. <https://doi.org/10.1080/01576895.2013.793164> (publisher metadata and abstract).

5.  Serafini, L., & Homola, M. (2012). Contextualized knowledge repositories for the Semantic Web. *Journal of Web Semantics*, 12-13, 64-87. <https://doi.org/10.1016/j.websem.2011.12.003> (publisher preview).

6.  Bozzato, L., & Serafini, L. (2014). Knowledge propagation in contextualized knowledge repositories: an experimental evaluation. <https://arxiv.org/abs/1412.7964> (preprint abstract).

7.  Christou, A., & Shimizu, C. (2025). Improving knowledge graph understanding with contextual views. <https://arxiv.org/abs/2508.02413> (preprint abstract).

8.  Sikos, L. F., & Philp, D. (2020). Provenance-aware knowledge representation: a survey of data models and contextualized knowledge graphs. *Data Science and Engineering*, 5, 293-316. <https://doi.org/10.1007/s41019-020-00118-0> (publisher excerpts).

9.  Vogt, L., Kuhn, T., & Hoehndorf, R. (2024). Semantic units: organizing knowledge graphs into semantically meaningful units of representation. *Journal of Biomedical Semantics*, 15(1), article 7. <https://doi.org/10.1186/s13326-024-00310-5> (publisher metadata).

10. Nanopublications project. <https://nanopub.net/> (project documentation).

11. Research Data Alliance Data Citation WG. *Scalable Dynamic Data Citation Methodology*. <https://www.rd-alliance.org/groups/data-citation-wg/outputs/?output=94725> (working group recommendations summary).

12. Kartography. *ResearchSpace*. <https://kartography.org/researchspace> (project documentation).

13. Clavaud, F., & Charbonnier, P. (2026). *Sparnatural demonstrator, Archives nationales de France: documentation* (1 October 2026 version). <https://sparna-git.github.io/sparnatural-demonstrateur-an/presentation-en.html> (documentation authors; Sparna is the lead developer).

14. Archives Portal Europe. *For Users*. <https://www.archivesportaleurope.net/tools/for-users/> (official documentation).

15. Melo, D., Rodrigues, I. P., & Varagnolo, D. (2023). A strategy for archives metadata representation on CIDOC-CRM and knowledge discovery. *Semantic Web*, 14(3), 553-584. <https://doi.org/10.3233/SW-222798> (first online 24 January 2022; publisher metadata and article).

16. *A Survey of Geospatial Semantic Web for Cultural Heritage* (2019). <https://www.mdpi.com/2571-9408/2/2/93> (survey excerpt; author metadata pending).

17. ICA-EGAD. *Records in Contexts - Resource List*. <https://ica-egad.github.io/RiC-ResourceList/index.html> (institutional bibliography).

18. W3C. (2013). *SPARQL 1.1 Query Language*. <https://www.w3.org/TR/sparql11-query/> (Recommendation).

19. W3C. (2017). *Shapes Constraint Language (SHACL)*. <https://www.w3.org/TR/shacl/> (Recommendation).

20. W3C. (2013). *PROV-O: The PROV Ontology*. <https://www.w3.org/TR/prov-o/> (Recommendation).

21. W3C. (2017). *Web Annotation Data Model*. <https://www.w3.org/TR/annotation-model/> (Recommendation).

22. RO-Crate community. *Research Object Crate*. <https://www.researchobject.org/ro-crate/> (project documentation).

23. OpenRiC. *Inferred-Provenance profile*, v0.43.0. <https://github.com/openric/spec/blob/main/spec/profiles/inferred-provenance.md> (supplied specification snapshot).

24. RelaRiC v0.0.183 (supplied source snapshot): governance/CODE_PROVENANCE.md; app/Discovery/Explore.php; app/Discovery/Links.php; app/Federation/TripleStore.php; app/Federation/SparnaturalConfig.php; tests/browser/keyboard.spec.ts.

25. ICA-EGAD. *RiC-O releases*. <https://github.com/ICA-EGAD/RiC-O/releases> (released baseline verified; PR \#185 details from reviewer, pending direct verification).

## Decision and limitations

Proceed to Document 01 as a draft, with the research gates above remaining open. Retain CDKR and Contextual Lens as project terminology, not claims of invention. The selection of comparators, requirements and proposed evaluation design are editorial recommendations. No repository, website, ontology or API has been modified. This review is not yet submission-ready scholarship; source coverage, bibliographic completeness, version-specific standards checks and comparative software testing remain incomplete.
