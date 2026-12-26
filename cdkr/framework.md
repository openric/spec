---
layout: default
title: "CDKR conceptual framework and technical specification"
description: "Documents 01 and 02: the Contextual Lens model, principles, lens definition, execution contract, result manifest and acceptance tests."
permalink: /cdkr/framework.html
kind: proposal
---

# CDKR conceptual framework and technical specification

Parts I and II of the consolidated CDKR master document, v0.2: the conceptual framework (Document 01) and the implementation-neutral technical specification (Document 02). Part III, the implementation plan for [RelaRiC](https://www.relaric.com/) (formerly OpenRiC Workspace), is an internal working document and is not published here.

## Part I - Conceptual Framework

**Version:** 0.2 - conceptual draft  
**Date:** 11 December 2026  
**Author:** Dr Johan Pieterse  
**Organisation:** The Archive and Heritage Digital Commons Group (Pty) Ltd  
**Project:** OpenRiC / CDKR  
**Status:** Proposed OpenRiC architectural guidance; non-normative  
**Predecessor:** Document 00 - Literature Review and Prior Art, v0.2  
**Successor:** Document 02 - Technical Specification

> One knowledge graph, multiple contextual lenses, without duplicating archival descriptions.

#### Executive summary

Contextual Discovery and Knowledge Representation (CDKR) is a proposed implementation-neutral archival discovery architecture grounded in ICA Records in Contexts (RiC). It separates archival knowledge from the instruments through which it is discovered and communicated. Its central operational concept, the Contextual Lens, defines a reusable perspective over archival entities, relationships and assertions. A lens may produce a network, timeline, map, inventory, research guide or other representation without creating new authoritative descriptions of the selected entities.

CDKR builds on existing archival theory, graph lenses, semantic discovery, contextual reasoning and dynamic data citation. It does not claim to invent these disciplines or replace RiC. Its proposed contribution is their integration into an archival operational framework with explicit boundaries between evidence, description, interpretation, discovery, representation and publication. The value and originality of that integration remain subject to comparative evaluation.

#### 1. Purpose and scope

CDKR addresses the organisation and discovery of archival knowledge after the adoption of a contextual semantic model. It applies to born-digital and analogue records, legacy description migration, institutional and cross-institutional discovery, archival research and publication. It is intended for archivists, researchers, communities, system architects and interoperability partners.

It does not prescribe a physical database, query language, graphical interface, AI model or mandatory reasoning engine. It does not replace archival appraisal, arrangement, preservation, access policy or professional judgement. RelaRiC is the intended reference implementation, not a dependency of the framework. Heratio is not a dependency.

The semantic baseline for subsequent technical work is RiC-CM 1.0.1 and RiC-O 1.1, subject to verification against official releases. CDKR is not an ICA standard and does not imply ICA or author endorsement. RiC-O 1.1 remains the released baseline. Prepare a versioned allowlist for the expected RiC-O 1.2 additions, including rico:AgentLanguageRelation, rico:LanguageUsageType, rico:performanceWithRole, rico:creationUsingLanguage, rico:hasOrHadMainLanguage and applicable inverses (reviewer reports ICA-EGAD PR \#185, merged to next-version on 4 December 2026), and rico:hasOrHadActivityOfType and its inverse (PR \#182). OpenRiC tracks these terms in docs/plans/2026-11-29-after-the-freeze.md in the OpenRiC service repository. PR \#185 could not be independently opened in this review; the v0.61.13 worked examples confirm \#182 and the unreleased next-version policy. Verify the exact released terms, classes, directions and mappings before enabling; do not expose unreleased terms as normative.

#### 2. Intellectual foundations and positioning

Document 00 establishes the following research basis. References below retain its limitations: the prior-art review is targeted rather than systematic, software comparisons are documentation-based, and bibliographic and version checks remain open.

**Table 01. Intellectual foundations and positioning**

| **Foundation**                              | **CDKR decision**                                                                                                                                                    |
|---------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| ICA RiC \[1\]                               | Adopt archival entity and relationship semantics.                                                                                                                    |
| Popovici \[2\]                              | Adapt the critique of fixed finding-aid grouping as a discovery dependency.                                                                                          |
| Battley \[3\]                               | Retain finding aids as potential documentary evidence of archival activity.                                                                                          |
| Fresnel \[4\]                               | Adapt separation of resource selection and presentation; acknowledge prior use of lenses.                                                                            |
| Contextualized Knowledge Repositories \[5\] | Distinguish contextual validity of assertions from discovery scope.                                                                                                  |
| ResearchSpace \[6\]                         | Treat contextual search, saved selections and dynamic representations as substantial functional prior art.                                                           |
| Sparnatural \[7\]                           | Study existing RiC-based visual semantic query mechanisms, including RelaRiC’s embedded Sparnatural 14.0.0 over its published RiC-O graph and name-first explorer. |
| RDA dynamic citation \[8\]                  | Adapt persistent identification and version-aware citation of dynamic results.                                                                                       |
| PROV-O \[9\]                                | Evaluate interoperable expression of responsibility and derivation.                                                                                                  |
| InK Browser \[10\]                          | Study modular contextual graph views.                                                                                                                                |

The integration of these mechanisms is a proposed contribution, not proof of priority. No claim of uniqueness of CDKR or Contextual Lens terminology is made. Further work on societal provenance, archival plurality, Indigenous data sovereignty and community governance is required.

#### 3. From finding aid to contextual discovery

Traditional finding aids remain useful for communicating arrangement, scope and institutional knowledge. Their limitations arise when the grouping of descriptions in an inventory becomes the exclusive discovery structure. RiC permits descriptions to participate in multiple contextual relationships. CDKR operationalises this possibility without requiring the abandonment of authentic archival hierarchies.

Three distinct objects must not be conflated:

- Historical finding aid: a documentary resource that may itself be described as a Record, with Instantiations and relevant relationships.
- Archival knowledge: entities, attributes and relationships maintained independently of that resource.
- Generated finding aid: a representation of a selection of archival knowledge, which may become a documentary Record if formally issued and retained as such.

A legacy inventory can contain evidence of former arrangement, institutional terminology, omissions and descriptive decisions. Transforming its contents into a graph must not erase the inventory or its historical identity. A researcher’s new selection is not automatically an authentic archival aggregation or Record Set.

#### 4. Conceptual vocabulary

**Table 02. Conceptual vocabulary**

| **Term**                 | **Definition**                                                                                                                                                                                                                              |
|--------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Archival knowledge graph | Logical network of archival entities, relationships and assertions; may be distributed and need not use a graph database.                                                                                                                   |
| Documentary evidence     | Source materials supporting descriptions or assertions, including records and historical descriptive instruments.                                                                                                                           |
| Assertion                | Attributed statement about an entity, attribute or relationship, with evidence and status where available.                                                                                                                                  |
| Context                  | Circumstances or relationships relevant to the creation, existence, custody, meaning or use of records and other entities.                                                                                                                  |
| Discovery scope          | Constraints determining which knowledge is sought or selected; distinct from the conditions under which a statement is valid.                                                                                                               |
| Contextual Lens          | Identifiable, configurable discovery specification defining how archival entities, relationships and assertions are selected, traversed, evaluated and organised for a purpose, independently of their identities and presentation formats. |
| Lens execution           | A particular authorised application of a lens definition to a knowledge environment.                                                                                                                                                        |
| Lens result              | Identifiable selection of entities, relationships and assertions produced by an execution, with relevant completeness and provenance information.                                                                                           |
| Representation           | A human- or machine-oriented presentation of a result.                                                                                                                                                                                      |
| Frozen result            | Preserved result manifest and sufficient supporting state or references to verify what was selected at a particular execution.                                                                                                              |
| Published edition        | Deliberately issued representation with identified responsibility and version; may qualify as a documentary Record.                                                                                                                         |
| Interpretation           | Attributed analytical or narrative contribution, distinguishable from source evidence and authoritative description.                                                                                                                        |

These are application-level concepts, not proposed additions to the core RiC ontology.

#### 5. Foundational principles

**Table 03. Foundational principles**

| **ID** | **Principle**               | **Conceptual obligation**                                                               |
|--------|-----------------------------|-----------------------------------------------------------------------------------------|
| P01    | Entity independence         | Archival identities do not depend on a lens or representation.                          |
| P02    | Contextual plurality        | Multiple legitimate perspectives can coexist without implying equal evidential weight.  |
| P03    | Representation independence | Selection and rendering are separate responsibilities.                                  |
| P04    | Evidential integrity        | Source evidence and descriptive provenance remain traceable.                            |
| P05    | Researcher agency           | Users can construct perspectives without acquiring authority over archival description. |
| P06    | Reproducibility             | Results can be verified or limitations on reconstruction explicitly identified.         |
| P07    | Semantic integrity          | Interpretive selection does not rewrite authentic relationships or original order.      |
| P08    | Non-duplication             | Reference stable identities rather than cloning authoritative descriptions.             |
| P09    | Interpretive transparency   | Documented, disputed, inferred and unknown information remain distinguishable.          |
| P10    | Responsible discovery       | Access, privacy, cultural protocols and ethical obligations govern every stage.         |

Non-duplication does not prohibit caches, indexes, snapshots, exports or legitimately distinct documentary editions. It prohibits treating such copies as independently authoritative descriptions of the same entity without an explicit identity and governance decision. A single logical graph does not imply universal access, a single institutional authority or automatic identity merging.

#### 6. Conceptual architecture

![CDKR logical responsibilities](/cdkr/assets/responsibilities-1.png)

CDKR logical responsibilities

Provenance is cross-cutting: evidence, descriptions, lens definitions, executions, results and editions each have distinct histories. The diagram represents responsibilities, not required services or a one-way historical process. New evidence or interpretation may enter archival knowledge only through an explicitly authorised descriptive workflow, never through an implicit side effect of discovery.

#### 7. Contextual Lens: conceptual model

A lens expresses a research question or discovery purpose in a form that can be applied consistently. It may contain starting entities or search criteria, permitted relationship types and directions, temporal and spatial scope, institutional boundaries, assertion policies, traversal limits, inclusion and exclusion rules, and organisation preferences. A lens may be exploratory, curated or reusable. Persistence is optional for exploratory work.

The lens is not a visualisation preset. It is also not a new assertion that every selected entity is historically related in the same way. Selection membership is an application-level relation to a result, not automatically a RiC archival relationship.

Five artefacts are distinguished:

**Table 04. Lens artefacts and responsibilities**

| **Artefact**   | **Responsibility**                                      | **Identity/version implication**                       |
|----------------|---------------------------------------------------------|--------------------------------------------------------|
| Definition     | Research purpose and selection rules                    | Saved definitions have stable identity and revisions.  |
| Execution      | Application of rules under policy and source conditions | Each execution is distinguishable.                     |
| Result         | Selected entities, edges and assertions                 | Result manifest identifies selection and completeness. |
| Representation | Communication of a result                               | Rendering can vary without redefining selection.       |
| Provenance     | Responsibility, evidence and derivation                 | Links the artefacts and records relevant changes.      |

A lens can be shared without sharing its results or granting permissions. A recipient executes it under their own authorised scope. A lens can combine temporal, spatial, institutional and thematic criteria; these are not mutually exclusive lens classes. Technical composition semantics and validation belong in Document 02.

##### 7.1 Lens lifecycle

Exploration may lead to saving a definition, revising it, sharing it, executing it again, freezing a result or publishing a representation. These are optional transitions, not a mandatory workflow. A saved definition remains live; it may produce a different result after graph changes. A frozen result preserves what was selected, not a guarantee of permanent access. Withdrawal, correction and policy changes must be respected. A publication can be superseded without silently rewriting its historical identity.

##### 7.2 Context versus validity

A temporal lens selects information relevant to a period. It does not make all selected statements valid throughout that period. A geographic lens does not imply every selected record was created at the displayed location. A path through a graph does not by itself establish causation, identity or a new historical relationship. Inference must retain its basis and status.

#### 8. Representation independence

**Table 05. Representation purposes**

| **Representation**            | **Primary communicative purpose**                   |
|-------------------------------|-----------------------------------------------------|
| Network                       | Relationships and contextual pathways               |
| Timeline                      | Temporal sequence and uncertainty                   |
| Map                           | Spatial context and geographic uncertainty          |
| Arrangement                   | Documented archival membership and order            |
| Agent / Activity / Event view | Context centred on selected entities                |
| Provenance view               | Creation, custody, description and evidence         |
| Comparative view              | Competing assertions or historical editions         |
| Inventory                     | Conventional finding aid                            |
| Research guide / narrative    | Attributed interpretation and curated communication |
| Dataset / accessible table    | Computational reuse and non-visual discovery        |

Changing representation should preserve result identity. A map may omit entities lacking usable coordinates from its plotted layer, but must disclose that limitation and retain access to the underlying result. A renderer that applies new substantive selection criteria creates a distinct derived result. No representation is privileged as the sole discovery architecture.

#### 9. Evidence, authority and plurality

The provenance of a record, its description, an assertion and a lens execution are different. A source citation does not necessarily establish truth; competing claims may each have evidence. Preserve attribution, uncertainty, relevant dates, source edition and locator where available. Missing evidence should be disclosed, not fabricated.

**Table 06. Evidence and responsibility**

| **Contribution**          | **Responsibility**                                      |
|---------------------------|---------------------------------------------------------|
| Source evidence           | Originating or custodial context                        |
| Authoritative description | Responsible descriptive institution or authorised agent |
| Contextual assertion      | Identified asserting agent and evidence                 |
| Research selection        | Lens creator or curator                                 |
| Computational inference   | Identified method, inputs and configuration             |
| Published interpretation  | Responsible author or publisher                         |

Researcher annotations may be valuable without becoming authoritative description. Promotion into institutional description requires a separate review and authorisation process. AI is optional; generated narratives must identify their derivation and uncertainty and must not silently modify archival knowledge. Community-specific restrictions and contested terminology require contextual handling, not flattening into a single institutional voice.

#### 10. Governance and reproducibility

Discovery is governed throughout execution, not merely at the final display. Restricted entities, relationships, assertions, paths, counts, suggestions, caches and exports may all disclose information. Access checks must apply to derived representations and sharing. Incomplete results should be identified without revealing protected omissions. Technical policy composition, resource limits and threat modelling are deferred to Document 02.

Reproducibility has distinct levels: rerunning a current definition; verifying a preserved result manifest; reconstructing a historical execution; and reproducing a published representation. These are not equivalent. Historical reconstruction may require source versions, vocabulary versions, inference configuration, execution semantics and renderer versions. A timestamp or checksum alone is insufficient. Where historical state is unavailable, report the limitation. A persistent citation does not grant access to restricted content.

#### 11. Illustrative scenarios

##### 11.1 University archives

A researcher starts with a university Corporate Body and explores governance activities, associated agents, records and events. An institutional lens supports a network; a temporal lens supports a timeline; an arrangement view exposes documented Record Set membership. The same record identity is retained wherever it appears. A research selection of senate minutes and student correspondence does not become a new archival Record Set merely because it is saved.

##### 11.2 Forced removals research

A researcher selects a historical period, affected places, administrative activities and relevant agents across repositories. The result may contain correspondence, maps, photographs and oral histories. A map distinguishes documented locations from uncertain ones; a narrative distinguishes source statements from researcher interpretations. Restricted community information is not exposed through indirect graph paths. Cross-repository identity matches require evidence and must not be silently merged.

##### 11.3 Historical finding aid transformation

An institution digitises an inventory from 1985. The inventory retains its documentary identity and source edition; extracted descriptions and assertions reference it where appropriate. A later corrected description does not erase the original terminology or historical descriptive decision. A new inventory generated from a lens is a separate representation and, if formally issued, may become a distinct documentary edition.

##### 11.4 Reproducible research

A researcher saves a lens, executes it and cites a frozen result. A later correction to a relationship changes the live execution. The original manifest remains identifiable subject to access policy, and the system distinguishes historical selection from current knowledge. If source versions are unavailable, it reports that exact replay is not possible.

#### 12. Interoperability and boundaries

Adopt RiC semantics and established exchange and validation mechanisms where applicable. Evaluate SPARQL for selection exchange, SHACL for validation, PROV-O for provenance, Web Annotation for attributed commentary, Fresnel for presentation, RDA guidance for citation and RO-Crate for research packaging. None is mandated as a physical implementation dependency by this conceptual draft. CIDOC-CRM mappings may support cross-domain exchange without becoming a competing mandatory archival ontology. Semantic loss and unsupported features must be disclosed.

#### 13. Traceability to Document 00 and technical handoff

**Table 07. Requirements traceability to the literature review**

| **Document 00 requirement** | **Conceptual basis** | **Document 02 obligation**                              |
|-----------------------------|----------------------|---------------------------------------------------------|
| R01                         | P01, P08             | Identity and snapshot semantics                         |
| R02                         | P05, P07             | Separate research membership and archival relationships |
| R03                         | P03                  | Definition/execution/result/rendering contracts         |
| R04                         | P04, P09             | Assertion identity, status and evidence                 |
| R05                         | P10                  | Policy-aware execution and disclosure controls          |
| R06                         | P10                  | Bounded traversal and safe completeness reporting       |
| R07                         | P06                  | Versioning, manifests and replay limitations            |
| R08                         | P04, P07             | Historical source edition preservation                  |
| R09                         | P03, P10             | Validated exchange and safe query handling              |
| R10                         | P02, P03             | Accessible alternative representations                  |
| R11                         | P09                  | Inference and AI attribution boundaries                 |
| R12                         | P06, P10             | Withdrawal, access changes and citation policy          |

Document 02 must specify testable contracts, versioned schemas, error semantics, access rules, result identity, interoperability and conformance boundaries. Document 03 must audit existing RelaRiC capabilities and avoid parallel subsystems where reuse is feasible. Neither document should assume a new formal OpenRiC conformance profile until a concrete interoperable contract is justified.

#### 14. Evaluation and falsifiability

CDKR should be evaluated against hierarchical discovery, existing graph discovery and comparable semantic discovery systems using equivalent tasks and datasets. ResearchSpace and the French Archives nationales Sparnatural demonstrator are external comparators where deployments are available. Existing RelaRiC Sparnatural 14.0.0, graph discovery and name-first exploration are the internal baselines; compare against them before attributing new value to lenses. Evaluate task completion, relevance, evidential traceability, accessibility, reproducibility, latency and disclosure failures. More graph edges or more visualisations do not demonstrate better discovery.

The framework fails its own objectives if lens execution creates duplicate authoritative descriptions, changes authentic arrangement, exposes restricted relationships, obscures conflicting evidence, or claims historical reproducibility without sufficient preserved state. It also fails as a useful contribution if comparable established mechanisms already satisfy its proposed contract and no measurable archival benefit is demonstrated. In that case, adopt those mechanisms rather than maintain redundant specifications.

#### 15. Publication positioning and open decisions

Suggested public wording: OpenRiC CDKR is a proposed RiC-native architecture for contextual archival discovery and knowledge representation, informed by established archival science and semantic web research. Its Contextual Lens concept integrates reusable discovery perspectives with evidence-aware execution and representation-independent results.

Open decisions include exact lens exchange vocabulary, identity and versioning strategy, inference policy, federated trust, community governance, publication retention and citation mechanisms. These require technical and scholarly review. Proposed website placement is `/spec/cdkr.html`; no publication or repository changes are authorised by this document.

#### References

References are inherited from Document 00; they have not been independently reverified for this draft. Consult that document for evidence levels and outstanding bibliographic checks.

1.  ICA-EGAD (2023). *Records in Contexts - Foundations of Archival Description*, v1.0. <https://www.ica.org/app/uploads/2023/12/RiC-FAD-1.0.pdf>
2.  Popovici, B.-F. (2025). What future for the archival finding aids? *Moderna arhivistika*, 8(1), 61-67. <https://doi.org/10.54356/MA/2025/ETUM3999>
3.  Battley, B. (2013). Finding aids in context: using Records Continuum and Diffusion of Innovations models to interpret descriptive choices. *Archives and Manuscripts*, 41(2), 129-145. <https://doi.org/10.1080/01576895.2013.793164>
4.  Bizer, C., Lee, R., & Pietriga, E. (eds.) (2005). *Fresnel - Display Vocabulary for RDF: User Manual*. <https://www.w3.org/2005/04/fresnel-info/manual/>
5.  Serafini, L., & Homola, M. (2012). Contextualized knowledge repositories for the Semantic Web. <https://doi.org/10.1016/j.websem.2011.12.003>
6.  Kartography. *ResearchSpace*. <https://kartography.org/researchspace>
7.  Clavaud, F., & Charbonnier, P. (2026). *Sparnatural demonstrator, Archives nationales de France: documentation* (1 October 2026 version). <https://sparna-git.github.io/sparnatural-demonstrateur-an/presentation-en.html> (documentation authors; Sparna is the lead developer).
8.  Research Data Alliance Data Citation WG. *Scalable Dynamic Data Citation Methodology*. <https://www.rd-alliance.org/groups/data-citation-wg/outputs/?output=94725>
9.  W3C (2013). *PROV-O: The PROV Ontology*. <https://www.w3.org/TR/prov-o/>
10. Christou, A., & Shimizu, C. (2025). Improving knowledge graph understanding with contextual views. <https://arxiv.org/abs/2508.02413>

#### Draft status and limitations

This framework is a conceptual proposal, not a ratified standard or a demonstration of implemented functionality. The terminology, five-artefact model, principle identifiers, illustrative scenarios and evaluation gates are editorial design decisions derived from the agreed direction. Document 00’s unresolved literature, ethics, comparator testing and standards-version verification remain outstanding. No new external research or runtime testing was performed for this document. No repository, website, ontology or application was modified.

## Part II - Technical Specification

**Version:** 0.2 - technical draft \| **Date:** 11 December 2026  
**Author:** Dr Johan Pieterse  
**Organisation:** The Archive and Heritage Digital Commons Group (Pty) Ltd  
**Project:** OpenRiC / CDKR  
**Status:** Proposed requirements; not a ratified OpenRiC conformance profile  
**Predecessors:** Document 00 v0.2; Document 01 v0.2  
**Successor:** Document 03 - RelaRiC Implementation Plan

> One knowledge graph, multiple contextual lenses, without duplicating archival descriptions.

#### 1. Scope and normative language

CDKR defines an application-level contract for evidence-aware contextual discovery over RiC knowledge. It separates definition, execution, result, representation and provenance. MUST, SHOULD and MAY express proposed obligations within this draft, not existing ICA or OpenRiC requirements. No database, programming language, graph store, AI engine or Heratio dependency is mandated. The semantic baseline is RiC-CM 1.0.1 and RiC-O 1.1 as identified in Document 01; upstream version verification remains a release gate. RiC-O 1.1 remains the released baseline. Prepare a versioned allowlist for the expected RiC-O 1.2 additions, including rico:AgentLanguageRelation, rico:LanguageUsageType, rico:performanceWithRole, rico:creationUsingLanguage, rico:hasOrHadMainLanguage and applicable inverses (reviewer reports ICA-EGAD PR \#185, merged to next-version on 4 December 2026), and rico:hasOrHadActivityOfType and its inverse (PR \#182). OpenRiC tracks these terms in docs/plans/2026-11-29-after-the-freeze.md in the OpenRiC service repository. PR \#185 could not be independently opened in this review; the v0.61.13 worked examples confirm \#182 and the unreleased next-version policy. Verify the exact released terms, classes, directions and mappings before enabling; do not expose unreleased terms as normative. The supplied OpenRiC contract v0.61.13 and Graph Traversal profile v0.7.1 were inspected for compatibility.

The minimum viable exchange subset (MVE) covers explicit seeds, typed bounded traversal, assertion policies and result manifests. Search-derived seeds, date and place filtering, federation, frozen publication and reasoning are specified as capability extensions, not silently assumed supported. A system MUST declare supported capabilities and reject unsupported requested semantics. No formal profile claim is authorised by this draft.

#### 2. Architecture and identity

![CDKR logical responsibilities](/cdkr/assets/responsibilities-2.png)

CDKR logical responsibilities

**Table 08. Technical artefacts and identity**

| **Artefact**   | **Identity and mutability**                                                                                              |
|----------------|--------------------------------------------------------------------------------------------------------------------------|
| Definition     | Stable opaque IRI; immutable numbered revisions; mutable pointer to current revision                                     |
| Execution      | New opaque identifier per attempt, including failures; records definition revision and execution conditions              |
| Result         | Immutable logical manifest per successful or partial execution; no authoritative entity cloning                          |
| Representation | Identifiable rendering of a result, with renderer version and options; substantive reselection produces a derived result |
| Provenance     | Attributed activities and derivations linking all artefacts; separately access-controlled                                |

CDKR-T01: preserve canonical entity IRIs. Never mint a new archival entity merely because it appears in a lens. Local cache keys must resolve to the canonical identity. Distinct source identifiers are not merged by matching names; equivalence requires attributed evidence and review. Research membership is application metadata, not RiC Record Set membership. CDKR-T02: execution and rendering MUST be read-only with respect to authoritative descriptions; publication or assertion promotion requires a separate authorised workflow. Legitimate snapshots, indexes and documentary editions are permitted.

#### 3. Lens definition and exchange

The companion `lens-definition.schema.json` is a proposed JSON Schema 2020-12 for the MVE, not JSON-LD and not an existing API schema. `lens-definition.example.json` illustrates a synthetic university lens. Full IRIs avoid ambiguous prefix resolution. Schema validation is necessary but insufficient: server checks vocabulary, catalogue authority, permissions and budgets. The creator field is server-attributed on save; imported attribution is not authentication. Visibility and sharing are server-side ACL metadata, not trusted exchange fields.

**Table 09. Lens definition fields**

| **Field**               | **Semantics**                                                                                                                                               |
|-------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------|
| schemaVersion           | Exchange grammar version; unknown versions rejected                                                                                                         |
| id, revision            | Definition identity and immutable revision                                                                                                                  |
| title, purpose, creator | Human intent and attributed responsibility                                                                                                                  |
| seeds                   | Explicit nonempty set of entity IRIs                                                                                                                        |
| predicates              | Nonempty, versioned allowlist of canonical relationship IRIs; validate against the pinned released ontology, with capability negotiation for later releases |
| direction               | out follows subject to object; in reverses traversal; both permits either                                                                                   |
| depth                   | Maximum hops from any seed, zero means seeds only; MVE 0-3                                                                                                  |
| entityTypes             | Optional output type filter; absent or empty means unrestricted types                                                                                       |
| assertionKinds          | documented, inferred, unknown; no implication of truth                                                                                                      |
| reviewStatuses          | accepted, disputed, unreviewed, rejected; independent of assertion kind                                                                                     |
| catalogues              | Explicit allowed source scope; not an access grant                                                                                                          |
| limits                  | Requested node, edge and wall-time ceilings, subject to tighter server limits                                                                               |

Within an allowlist values are OR; across independent dimensions constraints are AND. Predicate, direction, catalogue, assertion and access constraints apply to every traversed edge; entityTypes applies to output selection, not traversal. To avoid misleading disconnected results, paths through authorised non-selected intermediaries may be retained as explicitly marked context nodes, not selected entities. All such nodes count toward limits. No hidden intermediary may be traversed. A depth-zero lens returns authorised seeds subject to output filters. No implicit inverse or transitive closure: a reverse traversal does not create an inverse assertion. Unknown predicates or unsupported filters are rejected, never ignored. CDKR-T07: revision changes use optimistic concurrency; stale updates conflict, and old revisions remain identifiable subject to retention policy.

##### 3.1 Extension semantics

Search-derived seeds MUST preserve the resolved seed set and query version in execution provenance. Temporal constraints MUST identify the target date role (creation, existence, assertion validity, etc.), overlap/containment mode, precision and unknown-date policy. Represent uncertain intervals without inventing exact dates; distinguish historical calendar and normalisation where relevant. Spatial constraints MUST identify relationship role and geometry source; a place association is not necessarily a creation location. Unknown coordinates are not zero coordinates. Boolean composition MUST use an explicit typed expression tree with bounded nesting; NOT is evaluated only within the authorised candidate universe, never as proof of historical absence. These extensions require versioned schemas before interoperable exchange; MVE implementations reject them rather than approximate them.

#### 4. Execution contract

CDKR-T03/T04: authenticate the caller, resolve authorised catalogues and validate definition and limits before reading graph data. Evaluate policy at every graph expansion, including assertions and evidence references. Use a consistent source snapshot where supported; otherwise record non-atomic read status. Use breadth-first traversal with deterministic ordering by canonical seed, predicate, endpoint and assertion identifier under a documented collation. Deduplicate nodes by IRI and edges by assertion identity plus endpoints/predicate; do not collapse competing assertions into one fact. Track minimum visited depth and expand each node at most once at its minimum depth for the MVE; more complex path-dependent extensions require state-aware visitation. Cycles terminate. Do not enumerate all possible paths. Keep a bounded witness path or explicit statement that paths are not retained.

    validate(definition, capabilities, policy)
    resolve authorised seeds; initialise bounded queue
    while queue not empty and budgets remain:
        pop next node in stable breadth-first order
        if depth limit reached: do not expand
        for each authorised eligible assertion in stable order:
            check node, edge, assertion and source policy
            enforce budgets before admitting edge and endpoint
            retain assertion identity and permitted evidence
            enqueue newly reached endpoint if not already expanded
    apply output filters; retain authorised context nodes as needed
    finalise manifest and completeness; recheck policy before release

Implementations MUST bound scanned candidates, query count, memory, CPU, wall time, concurrency and output bytes in addition to requested limits. Proposed MVE hard ceilings: 100 seeds, 100 predicates, 1,000 nodes, 5,000 edges, 30 seconds; deployments may lower these. These are draft safety defaults, not performance claims. A timeout or budget exhaustion yields a labelled partial result only if a coherent safe manifest can be produced; otherwise fail. No silent truncation. Completeness means complete within authorised scope and requested semantics, not exhaustive historical knowledge. Do not expose counts of denied items or whether a restricted path exists. Cancellation and policy changes must prevent subsequent release of stale protected output.

#### 5. Result manifest and reproducibility

A result MUST identify its execution, definition revision, selected entity IRIs, context-only IRIs, assertion/edge identifiers and permitted source references; record source revision identifiers or explicit unavailability, vocabulary and engine versions, effective limits, execution time, completeness and consistency status. No dangling edge endpoints. The manifest MUST distinguish selected membership from contextual support. Stable ordering is required for verification. A manifest is not a complete historical graph snapshot.

Proposed logical example (not a validated exchange schema):

    {
      "id": "https://example.org/result/1",
      "execution": "https://example.org/execution/1",
      "definition": {"id": "https://example.org/lens/1", "revision": 1},
      "selected": ["https://example.org/agent/university"],
      "contextOnly": [],
      "assertions": [],
      "completeness": "complete-within-authorised-scope",
      "consistency": "snapshot",
      "sourceVersions": [{"catalogue": "https://example.org/catalogue/1", "revision": "42"}],
      "replayLevel": "manifest-only"
    }

CDKR-T08: distinguish live rerun, manifest verification, historical execution replay and representation reproduction. Historical replay requires preserved source state, definition, execution semantics, inference rules, vocabulary and policy constraints; reproduction additionally requires renderer version and options. A checksum alone is insufficient. For interoperable manifest integrity evaluate RFC 8785 JSON Canonicalization Scheme and SHA-256; do not claim canonical RDF hashing from JSON serialization. Record algorithm and canonicalisation version. Hashes of sensitive low-entropy content are themselves protected. Frozen manifests are immutable logical editions, not irrevocable access grants; current policy may require redaction, restricted retention or deletion. Redacted derivatives receive distinct identity and provenance; never silently overwrite an edition. Cite persistent identifiers and version, with safe tombstones only where permitted. A live definition citation must be labelled as such.

#### 6. Assertion and evidence model

CDKR-T05: distinguish assertion kind (documented/inferred/unknown), review status, certainty, validity interval and attribution. Accepted does not mean objectively true; disputed does not mean false. An assertion record should identify subject, predicate, object or typed literal, asserting agent, source edition and locator, relevant dates, method, revision and evidence links. Missing values are explicit unknowns, not fabricated. Multiple independent sources may support the same statement; preserve each evidential contribution and conflicting claims. Do not overwrite source attribution when importing a second inventory. Inferred assertions identify rule/method version and permitted supporting assertions; if support is restricted, suppress inference unless separately authorised for disclosure. No inference from mere co-selection. AI output is an attributed interpretation, not a RiC assertion unless reviewed through a separate workflow. CDKR-T12: no automatic authoritative write-back.

Use existing RiC relationship semantics and the OpenRiC Inferred-Provenance profile v0.43.0 rather than a parallel vocabulary. For machine assertions, preserve openricx:assertionStatus (inferred), openricx:confidence, openricx:inferenceReceipt, openricx:humanConfirmed and prov:wasGeneratedBy. RelaRiC relation_assertions already store confidence and inference_id, and app/Api/JsonLd.php serialises the markers. Preserve independent review status, attribution and evidence; human confirmation does not erase machine provenance. Do not treat absent confidence or an absent marker in incomplete data as proof of historical truth. Check the profile’s required markers against actual outputs, including unscored inferences; never invent confidence or receipts. PROV-O mapping is a candidate for activities, agents and derivation, not a mandatory storage model. Evidence references require their own access checks; a permitted statement need not expose a protected source locator. Separate record provenance, descriptive provenance, assertion provenance and execution provenance.

#### 7. Security, privacy and governance

CDKR-T10: sharing a definition never grants source access. Each execution uses recipient permissions, catalogue scope, embargoes, clearance, community protocols and assertion restrictions. Deny by default when required policy is unavailable. Tenant/catalogue isolation applies to seeds, intermediate nodes, edges, labels, evidence, search suggestions, counts, exports and caches. No unrestricted graph fetch followed by UI-only filtering. A public representation must be generated from an explicitly authorised publication scope, not the publisher’s private session. Recheck policy at delivery, including downloads and background jobs.

**Table 10. Security threats and mitigations**

| **Threat**                         | **Required mitigation**                                                              |
|------------------------------------|--------------------------------------------------------------------------------------|
| Restricted intermediary or edge    | Authorise before traversal; no path/count disclosure                                 |
| Cross-tenant object reference      | Scope every lookup; reject untrusted catalogue IDs                                   |
| Cache or frozen-result leakage     | Policy-aware cache partitioning and invalidation; reauthorise retrieval              |
| Query injection or remote fetch    | Typed validated parameters; no arbitrary SPARQL or URL dereferencing from lens input |
| Resource exhaustion                | Bounded execution, quotas, rate limits, cancellation                                 |
| Sensitive logs and citations       | Minimise and protect identifiers, query text and evidence; safe errors               |
| Stored XSS in labels or narratives | Contextual escaping, sanitisation, safe export handling                              |
| Timing and count side channels     | Avoid protected counts; test observable differences; rate-limit probing              |
| Policy change during execution     | Check current policy before release; abort or recompute when necessary               |

Policy precedence and community-specific rules remain deployment governance decisions; no generic consent override is permitted. Federated execution is optional and requires explicit trust, authenticated source access, policy propagation and source-specific completeness. Never interpret remote denial as absence. Remote requests must use configured endpoints, not user-supplied arbitrary URLs. Audit access and publication actions with protected retention and appropriate minimisation.

#### 8. Representations and publication

CDKR-T06/T09: renderers consume a result, not an independently rerun query. Graph, accessible table, timeline, map, arrangement, provenance, inventory and narrative adapters preserve result identity. Rendering limitations (unplottable dates/coordinates, pagination, hidden visual labels) are disclosed for authorised data. A new substantive selection produces a derived result with provenance. Accessible table or equivalent nonvisual alternative is required for visual representations; keyboard operation and meaningful labels should follow WCAG 2.2 AA (extend RelaRiC’s existing axe-core and keyboard tests where applicable). Authentic arrangement uses documented membership and order; a researcher-defined sort is labelled interpretive. No artificial hierarchy created to make an inventory look complete.

CDKR-T11: historical finding aids retain documentary identity and source edition, with Instantiations and relevant RiC relations where appropriate. Imported assertions retain source locator and edition where available; repeated imports are idempotent without erasing competing evidence. Generated inventories are representations; a deliberately issued and retained edition may become a separate documentary Record through authorised registration. Publication records responsible agent, edition, result identity, renderer version, access policy and supersession. Withdrawal applies to all derivatives and caches. EAD export is a potentially lossy hierarchical projection; disclose omitted relationship types and selection/arrangement distinctions. Never claim lossless round-trip without tests.

#### 9. Interoperability and existing OpenRiC contracts

The supplied Graph Traversal profile v0.7.1 defines `/api/ric/v1/graph?uri=…&depth=N`, `/relations`, `/relations-for/{id}` and `/hierarchy/{id}`. The existing `/graph` contract is single-root, depth default 1 and maximum 3, returning `openric:Subgraph`; it does not by itself specify multi-seed lens execution or historical replay. CDKR MUST NOT silently change that contract or reinterpret its node/edge fields. Use an adapter where appropriate; repeated calls do not guarantee snapshot consistency or equivalent traversal semantics. Existing OpenAPI v0.61.13 is not modified. No new public HTTP routes are required at this stage.

**Table 11. Interoperability and reuse decisions**

| **Mechanism**                   | **Decision**                                                                                                                       |
|---------------------------------|------------------------------------------------------------------------------------------------------------------------------------|
| RiC-CM / RiC-O                  | Adopt semantic baseline; verify pinned ontology and mappings                                                                       |
| Existing OpenRiC profiles       | Reuse compatible discovery, traversal, provenance and export contracts                                                             |
| JSON Schema 2020-12             | Adopt for proposed MVE structural validation                                                                                       |
| RDF / JSON-LD / SHACL           | Use for semantic exchange and graph validation where applicable; no invented RiC classes                                           |
| SPARQL                          | Evaluate controlled internal compilation; no arbitrary user query execution                                                        |
| Fresnel                         | Adapt selection/presentation separation; evaluate renderer mapping                                                                 |
| PROV-O / Web Annotation         | Reuse OpenRiC Inferred-Provenance profile for machine assertions; evaluate remaining provenance and attributed commentary mappings |
| RDA dynamic citation / RO-Crate | Adapt citation principles; evaluate research packaging                                                                             |
| CIDOC-CRM / IIIF                | Optional cross-domain mapping and digital evidence presentation                                                                    |

A future exchange profile needs versioned schemas for execution, result, provenance and publication, fixtures, capability negotiation, security review and independent interoperability tests. Unsupported semantics must fail explicitly. No new namespace or registered media type is minted here.

#### 10. Service operations and error semantics

Logical operations: validate definition; create/revise/share definition; execute; inspect execution; retrieve authorised result; render; freeze; publish; withdraw. These are not prescribed HTTP routes. Execution states: queued, running, succeeded, partial, failed, cancelled. Publication and withdrawal are separate lifecycle states. Idempotency keys for retried submissions must be scoped to principal and operation; distinct deliberate reruns receive new execution IDs. Use optimistic concurrency for definition edits. Errors include stable code, safe message and correlation identifier; never return protected identifiers or internal query text.

**Table 12. Service error semantics**

| **Code**               | **Meaning**                                                      | **Suggested HTTP mapping if exposed** |
|------------------------|------------------------------------------------------------------|---------------------------------------|
| INVALID_DEFINITION     | Structural or semantic validation failure                        | 400                                   |
| UNSUPPORTED_CAPABILITY | Requested semantics unavailable                                  | 422                                   |
| NOT_AVAILABLE          | Missing or inaccessible object, indistinguishable where required | 404                                   |
| REVISION_CONFLICT      | Stale edit                                                       | 409                                   |
| LIMIT_EXCEEDED         | Cannot safely complete within budget                             | 422 or partial result                 |
| RATE_LIMITED           | Quota exceeded                                                   | 429                                   |
| SOURCE_UNAVAILABLE     | Required source unavailable                                      | 503 or labelled partial               |
| POLICY_CHANGED         | Release no longer authorised                                     | 409 or safe denial                    |

HTTP mappings are illustrative, not modifications to existing OpenRiC contracts. Partial results carry explicit completeness state; never use an HTTP success status alone to imply completeness.

#### 11. Conformance and acceptance tests

The following are proposed test gates, not executed product tests. MVE core requires definition validation, bounded execution, identity, evidence status, access enforcement, result manifest and representation independence. Optional capabilities (temporal/spatial, freezing, publication, federation, inference, exchange) require their additional tests before claims. No existing OpenRiC conformance badge is implied.

**Table 13. Acceptance tests**

| **Test**                                  | **Expected result**                                           |
|-------------------------------------------|---------------------------------------------------------------|
| A01 same entity in two lenses             | Same IRI; no new authoritative entity or membership           |
| A02 cyclic graph, multiple seeds          | Terminates; deterministic bounded result on same snapshot     |
| A03 forbidden intermediary                | No traversal, labels, counts or path evidence leak            |
| A04 restricted edge between visible nodes | Edge and derived inference suppressed                         |
| A05 second tenant and shared lens         | No access escalation, including caches and exports            |
| A06 conflicting assertions                | Both retain separate evidence and review status               |
| A07 node/edge/time limits                 | Explicit safe partial or failure; no dangling edges           |
| A08 map versus table                      | Same result identity; unmappable items disclosed              |
| A09 graph revision changes                | New execution; old manifest remains distinct                  |
| A10 replay without source state           | Explicit replay limitation, not success claim                 |
| A11 policy revoked after freeze           | Retrieval denied or authorised redacted derivative            |
| A12 repeated historical EAD import        | No duplicate identity; source editions and evidence preserved |
| A13 untrusted query/unknown field         | Reject; no arbitrary execution or network fetch               |
| A14 research selection and AI narrative   | No authoritative write-back or fabricated archival membership |
| A15 uncertain dates and places            | Preserve uncertainty; no invented exact coordinates/dates     |
| A16 federated source unavailable          | Label partial safely; no inference of absence                 |
| A17 concurrent revision edit              | Conflict; no lost update                                      |
| A18 accessible representation             | Keyboard and nonvisual access to authorised selection         |
| A19 publication withdrawal                | No stale public cache or derivative access                    |
| A20 legacy graph endpoint regression      | Existing contract remains unchanged                           |

Use synthetic multi-catalogue fixtures with cycles, competing claims, restricted nodes and edges, historical source editions, uncertain dates and policy changes. Measure precision/recall against curated research tasks, evidence traceability, latency, resource use and accessibility; compare existing discovery and external comparators as described in Document 00. Set workload-specific performance targets only after baseline measurement. Any confirmed unauthorised disclosure blocks release.

#### 12. Traceability

**Table 14. Conceptual and technical traceability**

| **Document 00** | **Document 01** | **Technical obligation / tests** |
|-----------------|-----------------|----------------------------------|
| R01             | P01/P08         | T01, A01                         |
| R02             | P05/P07         | T02, A14                         |
| R03             | P03             | T06, A08                         |
| R04             | P04/P09         | T05, A06                         |
| R05             | P10             | T03/T10, A03-A05                 |
| R06             | P10             | T04/T06, A02/A07                 |
| R07             | P06             | T07/T08, A09/A10/A17             |
| R08             | P04/P07         | T11, A12                         |
| R09             | P03/P10         | T09, A13/A20                     |
| R10             | P02/P03         | T06, A08/A18                     |
| R11             | P09             | T12, A14                         |
| R12             | P06/P10         | T08/T10, A11/A19                 |

#### 13. Handoff to Document 03

Audit RelaRiC’s existing graph traversal, search, research collections, assertions, access policies, citation and export services before creating new components. Resolve any access-control defect found in existing finding aid rendering first, verified with regression tests. Consolidate policy-aware selection before adding lens persistence or new renderers. Preserve existing EAD and conventional inventory compatibility. Define migration, rollback, feature flags, tenant isolation and operational monitoring. No dependency on Heratio and no parallel authoritative entity store. Document 03 must map every acceptance test to code, fixture and owner, with evidence of completion.

#### 14. References, validation and open decisions

Research basis: Documents 00 and 01 (v0.2 revisions of the supplied v0.1 drafts). Technical baseline: supplied `spec-main(1).zip`, `contract/openapi.json` v0.61.13 and `spec/profiles/graph-traversal.md` v0.7.1. References inherited from Document 00 include Fresnel, ResearchSpace, Sparnatural, RDA dynamic citation and PROV-O. Additional technical references: JSON Schema 2020-12 <https://json-schema.org/draft/2020-12> ; RFC 8785 <https://www.rfc-editor.org/rfc/rfc8785> ; WCAG 2.2 <https://www.w3.org/TR/WCAG22/> ; SPARQL <https://www.w3.org/TR/sparql11-query/> ; SHACL <https://www.w3.org/TR/shacl/> ; PROV-O <https://www.w3.org/TR/prov-o/> . External references and ontology versions were not independently reverified in this pass.

The companion definition schema was checked with a Draft 2020-12 validator and format checking; one positive fixture and four negative mutations (depth, empty predicates, invalid seed IRI, arbitrary query field) were tested. This does not validate ontology semantics, authorisation, execution or result contracts. The result example is illustrative only. Remaining decisions: full exchange schemas, canonicalisation adoption, date/place extension grammar, policy composition, source revision retention, federated trust and independent interoperability. The proposed ceilings, lifecycle, field names and error codes are design decisions for review. No repository, live API, website or RelaRiC code was modified. No originality or formal conformance claim is made.
