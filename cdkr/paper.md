---
layout: default
title: "Accountable Discovery over Records in Contexts: The Contextual Lens and a Governance Gap in RiC Applications"
description: "Working manuscript, version 0.3: the governance gap in RiC applications and the Contextual Lens. Not peer reviewed."
permalink: /cdkr/paper.html
kind: proposal
---

# Accountable Discovery over Records in Contexts: The Contextual Lens and a Governance Gap in RiC Applications

**Johannes Jurie Pieterse (Dr Johan Pieterse)**  
The Archive and Heritage Digital Commons Group (Pty) Ltd, South Africa  
ORCID: <https://orcid.org/0000-0002-1670-2416>  
**Working manuscript, version 0.3, 26 December 2026 - for independent scholarly review; not peer reviewed.** Version 0.2 (14 December 2026) was titled "Beyond the Finding Aid: A Contextual Discovery and Knowledge Representation Framework for Archives".

## Abstract

Records in Contexts (RiC) gives archives a relational model of records, agents, activities, places and their relationships, and a growing number of systems now publish archival description as a RiC graph. RiC says what can be described. It does not say how a research selection made over that graph should be defined, executed under access constraints, cited, reproduced or communicated, and none of those obligations is met merely because a graph exists. This paper names that as a governance gap in RiC applications. It is not a claim that archives lack finding aids or search: catalogues, databases and dynamic search tools already serve as finding aids in the ISAD(G) sense of any description or means of reference over archival material. This conceptual paper proposes Contextual Discovery and Knowledge Representation (CDKR), an implementation-neutral application architecture in which the Contextual Lens is an identifiable, reusable discovery specification. Drawing upon archival description and Records Continuum scholarship, RDF lenses, contextualised knowledge representation, semantic query systems and dynamic data citation, the framework distinguishes lens definition, authorised execution, identifiable result, representation and provenance. It proposes ten principles governing identity, contextual plurality, evidence, researcher agency, representation independence, reproducibility, semantic integrity, non-duplication, interpretive transparency and responsible discovery. A hypothetical university archive illustrates the distinction between authentic archival relationships and a researcher’s selection, and a first partial implementation, demonstrated on synthetic records, shows that the core of the proposal can be built and where building it forced a choice. The paper develops falsifiable propositions and a comparative evaluation agenda, including existing RiC graph navigation and Sparnatural, and acknowledges substantial prior art. CDKR is presented as a research proposition, not a validated standard, a new archival ontology or a claim of technological priority. Its distinctiveness and value depend on external assessment and empirical evidence.

**Keywords:** Records in Contexts; archival discovery; access governance; contextual lenses; reproducibility; provenance; finding aids; archival information systems

## 1. Introduction

Archives already offer researchers many ways in. A catalogue held in a database, a full-text search, faceted browsing and an online inventory are all finding aids in the sense ISAD(G) gives the term: "the broadest term to cover any description or means of reference made or received by an archives service in the course of establishing administrative or intellectual control over archival material" (ICA, 2000, p. 10). This paper uses the term in that broad sense. Where it means the narrower, traditional instrument, a structured document presenting the arrangement and description of a body of records, it says so.

The problem this paper addresses is therefore not a shortage of finding aids. It arises one step later, when archival description is published as a RiC graph and a researcher uses it to assemble a selection of their own: records, agents and activities gathered across several provenances for one question. A search interface can return that selection. What it does not usually do is give the selection an identity that can be cited, record the access rules under which it was made, keep a researcher's grouping apart from the archive's own aggregations, or say what can and cannot be reproduced later. These are obligations of governance rather than of retrieval, and they fall in the space between the RiC model and the application that implements it. Any claim of distinctiveness therefore has to be tested at the level of an operational contract, not of vocabulary: the same lens can yield different authorised results for different readers, the reason for admitting each relation must be attributable, and a cited result must stay identifiable without carrying a permanent right of access.

![Figure 1. Where the gap sits: the RiC model, the catalogue and its search, and the governance obligations a researcher’s own selection still lacks.](/cdkr/assets/paper/fig1-where-the-gap-sits.png)

*Figure 1. Where the gap sits: the RiC model, the catalogue and its search, and the governance obligations a researcher’s own selection still lacks.*

The archival finding aid is both an instrument of access and an expression of archival work. It communicates an archivist’s understanding of relationships, arrangement, scope and the circumstances in which records were created, preserved and described. The same qualities that make a finding aid valuable can constrain discoveries when an information system treats its structure as the only available pathway to records. A researcher interested in the functions of a university, for example, may need to follow records across administrative origins, organisational changes, people, places and activities. A different researcher may approach the same documents through a history of student activism or campus development. These purposes need not coincide with the ordering of a particular inventory.

This is not an argument for abandoning hierarchy. Hierarchical relationships can themselves constitute significant archival knowledge. Rather, it asks whether the organisation of a discovery instrument must determine the organisation of all discoverable knowledge. Popovici’s discussion of the future of finding aids questions the preservation of legacy grouping as the governing structure of digital discovery (Popovici, 2025). Battley’s application of the Records Continuum to finding aids offers a complementary insight: the instruments produced by archivists can themselves be understood as records created in particular circumstances (Battley, 2013). The challenge is to maintain evidence of those circumstances while enabling additional legitimate ways of exploring the records they describe.

Records in Contexts (RiC) offers a semantic foundation for this separation. Its conceptual model identifies records and contextual entities and describes their relationships (ICA-EGAD, 2023, 2026). The availability of multidimensional relationships makes it possible to assemble different perspectives over a shared body of archival descriptions. It does not, on its own, resolve all the application-level choices involved in reusable discovery, evidential qualification, access control and reproducible communication.

The contribution proposed here is Contextual Discovery and Knowledge Representation (CDKR), centred on the Contextual Lens. The proposition is that archival knowledge should be represented independently of the instruments through which it is discovered, interpreted and communicated, while each instrument remains accountable to the evidence and permissions governing its creation. The term ‘independently’ denotes logical separation of responsibilities and identities, not the independence of records from context. In fact, relationships and contexts are the material from which the discovery perspectives are formed.

The paper asks three connected questions. First, which governance obligations - identity, access, evidence, citation and reproducibility - attach to a research selection made over archival description expressed in RiC, and which of them does the RiC model leave to the application? Second, how can a reusable discovery specification give a defensible and citable account of a particular selection while preserving the boundaries between archival description and research-oriented discovery? Third, what distinguishes this application contract from the search and saved-query features of existing archival systems and from semantic queries, graph lenses and digital research tools? The third question is especially important: the proposal is useful only insofar as its integrated obligations fill a demonstrated gap or make existing mechanisms easier to apply consistently.

## 2. Method and status of the argument

This is a conceptual design paper, not an evaluation. Section 7 describes a first partial implementation, completed on 14 December 2026, as evidence of feasibility only: it was built by the author’s own project, runs on synthetic demonstration records, and has not been used by researchers or assessed by anyone independent of it. The argument develops design principles and an application-level model through a targeted reading of archival, semantic-web and reproducibility literature, supported by a hypothetical archival scenario. Its internal foundation is the author’s CDKR literature review and v0.2 master document (Pieterse, 2026a, 2026c). The literature search has been narrative and purposive; it is not an exhaustive systematic review, and comparative software capabilities have not yet been verified in equivalent deployments. No human participant data, experimental outcomes or independent reviewer endorsements are reported.

The broader research programme adopts design science research as an iterative approach to developing and evaluating artifacts (Peffers et al., 2007; Venable et al., 2016). The companion research methodology and evaluation framework (Pieterse, 2026b) specifies the subsequent independent review, technical tests and comparative study. This distinguishes the present work’s contribution - a definitional and operational proposal - from future claims about usefulness, novelty, conformance or adoption.

## 3. Archival foundations: preserving evidence while enabling discovery

### 3.1 Finding aids as representations and records, and what this paper does not claim about them

Nothing in this paper depends on the claim that finding aids, in the broad sense, fail researchers. The narrower point is that when a system treats one finding aid’s arrangement as the only pathway, it constrains discovery, and when it offers other pathways, it takes on obligations it did not have before.

Digitisation frequently preserves the appearance and grouping of paper instruments. Such preservation can be valuable: the original inventory may reveal naming practices, prior arrangement, historical absences and the administrative context of description. Treating that inventory as a historical record is not equivalent to requiring its presentation structure to govern every later search.

Three objects should therefore be distinguished. A historical finding aid is a documentary resource that can itself be described, with its instantiations and relationships where appropriate. The knowledge conveyed by its descriptions can be represented as archival entities and assertions, linked to the source instrument and transformation process. A newly generated finding aid is a representation of a selected body of knowledge; where deliberately issued and retained as documentary evidence of an activity, it may itself be described as a record. A transient query result does not automatically have that status.

![Figure 2. Three objects, three statuses: a historical finding aid, the knowledge drawn from it, and a generated representation.](/cdkr/assets/paper/fig2-three-objects-three-statuses.png)

*Figure 2. Three objects, three statuses: a historical finding aid, the knowledge drawn from it, and a generated representation.*

This distinction reconciles rather than dismisses the perspectives of Popovici and Battley. It also prevents a second problem: treating every research-generated grouping as an authentic archival aggregation. A selection concerning a person or event may be intellectually valuable even if its constituent records belong to several distinct provenances. The selection should not assert that they were created or accumulated together.

### 3.2 RiC as semantic foundation, not a competing standard

RiC-FAD articulates the foundations of archival description; RiC-CM provides a conceptual model; RiC-O is an ontology suitable for linked-data implementations; and RiC-AG assists practical application (ICA-EGAD, 2023, 2025, 2026). At the time of drafting, the project baseline is RiC-CM 1.0.1 and released RiC-O 1.1. Their precise version-specific mappings are a technical validation task; forthcoming ontology terms must not be used as ratified terms.

CDKR uses RiC’s semantics rather than proposing another ontology. It is concerned with a different level of responsibility: how a research purpose is expressed as a selection, how an execution is governed, and how its outcome is represented. No new core RiC class for a lens is proposed. These are application-level concepts that may be implemented using existing database and query technologies. A single logical graph does not require one physical database, one institutional authority or unrestricted sharing. “One logical graph” is a conceptual reading of typed relationships, not a storage design. Alignment with RiC-CM is a separate matter from serialisation in RiC-O and from any product’s own profile, and nothing here implies a new core entity in the ICA standard.

### 3.3 Archival plurality and the authority of interpretation

Multiple perspectives do not imply that all interpretations are equally warranted. The possibility of divergent contexts requires explicit attribution, evidence and responsibility. A community’s terminology or a researcher’s interpretation may differ from an institutional description; a model-generated suggestion may differ from a documented archival assertion. Flattening these into a single undifferentiated network would make plurality misleading rather than meaningful.

CDKR separates the provenance of records, provenance of descriptions, provenance of assertions and provenance of discovery executions. It recognises the need for community authority and cultural restrictions over descriptions and discovery. However, the present literature review does not adequately establish a complete account of societal provenance, participatory archives, Indigenous data sovereignty or the archival multiverse. Those are substantive limitations to address with relevant scholarship and community-led review; a technically governed lens cannot substitute for such authority.

### 3.4 What the records continuum contributes

The Records Continuum model treats recordkeeping as a set of dimensions - create, capture, organise and pluralise - through which records move from the individual act towards collective memory, rather than as a sequence of custodial stages that ends in the archive (Upward, 1996; McKemmish, 2001). This paper does not offer a continuum account of discovery, and it should not be read as one. Three of its design choices do follow from reading the framework in continuum terms, and they are stated here so that they can be examined.

First, description is never finished at arrangement. Battley (2013) reads finding aids as records created in particular circumstances; the same reading applies to the new instruments CDKR describes. A lens result that a researcher keeps and cites is a trace of a research activity, and once it is relied upon it enters recordkeeping in its own right. That is why the framework gives a kept result an identity, a date and the conditions of its making, and why it refuses to treat a passing query as having that status.

Second, the pluralise dimension is where context is most easily lost. A selection that travels beyond the institution - into an article, a dataset or another system - can arrive as a list of fragments stripped of the access scope, the date and the rules that produced it. The obligations in Section 5 are, in continuum terms, an attempt to let a selection carry its context when it is pluralised.

Third, recordkeeping is mediated. Lens design, ontology choices and access policy are all mediations between the records and the reader. The framework does not remove them; it asks that they be recorded and visible (Section 9). How far this answers the continuum literature on mediated recordkeeping, and on plurality, is a question this paper leaves open and on which continuum scholars are better placed to judge.

![Figure 3. A lens result across the dimensions of the Records Continuum model. An interpretive illustration, not a reformulation of the model.](/cdkr/assets/paper/fig3-lens-result-across-the-continuum.png)

*Figure 3. A lens result across the dimensions of the Records Continuum model. An interpretive illustration, not a reformulation of the model.*

## 4. Semantic discovery and prior art

The Contextual Lens must not be presented as the invention of lenses over knowledge graphs. Fresnel already distinguished selection and formatting of RDF resources and used declarative lenses to specify the properties to display (Bizer, Lee & Pietriga, 2005). That separation is a direct predecessor of CDKR’s representation-independence principle. It limits originality claims and suggests that existing presentation mechanisms may be reused. The proposed lens differs in emphasis: it specifies an archival discovery purpose, governed traversal and evidence-qualified result lifecycle, rather than merely a display format. Whether an existing system already combines these responsibilities is a question for comparative assessment.

Contextualized Knowledge Repositories address knowledge whose interpretation depends on context (Serafini & Homola, 2012). This work makes an important distinction visible: a lens’s discovery scope is not the same as the context in which an assertion is valid. Selecting records for a given time period does not confer historical validity on every selected relationship. A temporal or thematic view must not be confused with a logical context of truth.

The comparison that matters most to practising archivists is with the catalogue systems they actually run, and with the means those systems already give a researcher to keep a selection. Systems such as AtoM and ArchivesSpace publish hierarchical description with search and browse, and in the broad sense used here they are finding aids. They also offer more than one way to hold on to what a search found, and CDKR has to be measured against all of them, not against search alone.

Four mechanisms are common. A *clipboard* gathers items for the moment: AtoM's lets a user collect archival descriptions, authority records and repository records, save the set under a generated identifier so that it can be loaded again later, and export it (Artefactual Systems, n.d.). *Favourites* or folders keep a researcher's own list across sessions, and may be exported to reference managers. A *saved search* keeps the rule rather than the items: the query and its filters, which can be run again, sometimes with an alert when new results appear. A *citation* gives a single record a stable form for a bibliography. Two further systems were examined because their code was available to the author: Heratio (Heratio, 2026) and RelaRiC (RelaRiC, 2026), both developed by the author's own organisation, which must be borne in mind when weighing what follows. In both, a saved search keeps the query, its filters and a snapshot of the identifiers it returned, with a count; Heratio's also carries a citation identifier. Both offer favourites in folders exported to formats such as CSV, RIS and BibTeX, research collections of selected items with notes, and per-record citation. RelaRiC also packages a research project, with its sources, as an RO-Crate.

Taken together, these already meet several of the obligations this paper sets out. A saved search with a result snapshot keeps both a rule and the result it produced; a citation identifier gives that result a name. What none of the mechanisms examined keeps is the access scope under which the result was produced, so that a second reader cannot tell whether they would see the same thing; the reason each relationship was included, as distinct from each item; or a result that stays fixed once cited - in RelaRiC, running a saved search again replaces its snapshot. And all of them select by text query or by hand, not by following typed relationships between records, agents and activities, which is the kind of selection a RiC graph makes possible. Those are the differences on which CDKR's claim now rests, and they are narrower than the v0.2 text implied. Whether they matter enough to researchers to justify a lens is an empirical question. For ArchivesSpace, the technical documentation available to the author describes the public interface only at the level of configuration, so its researcher-facing features are left to the comparative evaluation rather than characterised here. The comparison is provisional throughout. Each judgement about another system should be checked against a dated version, an equivalent configuration and evidence that someone else can reproduce; a feature not found in the code examined is not thereby an established deficiency.

![Figure 4. What each mechanism keeps, as read from the source code of AtoM, Heratio and RelaRiC in December 2026. A provisional comparison.](/cdkr/assets/paper/fig4-what-each-mechanism-keeps.png)

*Figure 4. What each mechanism keeps, as read from the source code of AtoM, Heratio and RelaRiC in December 2026. A provisional comparison.*

Existing systems also narrow the proposed contribution. ResearchSpace provides cultural-heritage-oriented semantic research and knowledge representation (ResearchSpace, n.d.). The French Archives nationales Sparnatural demonstrator uses a visual semantic query interface to explore archival data expressed in RiC-O (Clavaud & Charbonnier, 2026). Semantic migration and cross-repository discovery have also been explored in Portuguese archival work using CIDOC-CRM (Melo, Rodrigues & Varagnolo, 2023). These systems deserve evaluation as capable alternatives, not as examples of obsolete discovery.

Dynamic data citation is particularly relevant to the distinction between a reusable definition and a historical execution. The Research Data Alliance’s 2025 revised recommendations establish an approach to precisely identifying subsets of changing data (RDA Data Citation Working Group, 2025). Likewise, PROV-O provides a general provenance vocabulary (W3C, 2013). CDKR should adopt or map to such mechanisms rather than invent a competing citation or provenance infrastructure.

| **Prior work**                        | **Inherited or related mechanism**                  | **Research question for CDKR**                                                                      |
|---------------------------------------|-----------------------------------------------------|-----------------------------------------------------------------------------------------------------|
| Catalogue and research systems (AtoM, ArchivesSpace, Heratio, RelaRiC) | Search and browse; clipboards, favourites, saved searches with result snapshots, citation identifiers, research collections | Which lens obligations do these already meet, and is the remainder worth its cost? |
| RiC                                   | Contextual archival entities and relationships      | How can a research selection preserve identities and authentic relationships?                       |
| Fresnel                               | Selection independent of formatting                 | Can an archival lens contract govern execution, result and representations consistently?            |
| Sparnatural                           | Visual semantic querying of linked data             | Is a lifecycle contract more useful than an existing saved query with equivalent support?           |
| ResearchSpace                         | Contextual cultural heritage discovery and research | Which proposed lifecycle obligations are already available and reusable?                            |
| Contextualized Knowledge Repositories | Context-dependent knowledge                         | How can discovery scope remain distinct from asserted historical validity?                          |
| RDA / PROV-O                          | Precise citation, provenance and derivation         | Can these mechanisms be applied to authorised archival result editions and disclosed replay limits? |

The table expresses research questions rather than adjudicated deficiencies in the preceding systems. The potential contribution is an explicit integration of already established mechanisms into an archival operational contract with stated boundaries and validation criteria. Should an equivalent contract be identified, the defensible response would be to adapt it, narrow the proposal or abandon an originality claim.

## 5. The proposed CDKR framework

### 5.1 Definition of a Contextual Lens

A Contextual Lens is an identifiable, configurable discovery specification defining how archival entities, relationships and assertions are selected, traversed, evaluated and organised for a purpose, independently of their underlying identities and presentation formats.

A lens can express starting entities or search criteria, relevant relationship types and directions, scope, limits, assertion inclusion rules and preferences for organising the result. Advanced temporal, geographical or federated criteria may be offered where formally supported. A lens is not necessarily persisted during exploration; if saved or shared, its identity and revision should be identifiable. Users may create different lenses over the same graph without duplicating the authoritative descriptions. The proposition is often expressed as one knowledge graph, multiple contextual lenses, without duplicating archival descriptions; it is not an instruction to suppress legitimate copies, indexes, snapshots or distinct documentary editions.

### 5.2 Principles

| **Principle**               | **Application implication**                                                         |
|-----------------------------|-------------------------------------------------------------------------------------|
| Entity independence         | Stable archival identity is not contingent on lens membership.                      |
| Contextual plurality        | Multiple purposes can coexist without implying equal evidential weight.             |
| Representation independence | Rendering a selection is distinct from selecting it.                                |
| Evidential integrity        | Trace sources, descriptive history and responsibility.                              |
| Researcher agency           | Enable exploration without granting authority to alter descriptions.                |
| Reproducibility             | Identify execution conditions and disclose what can or cannot be reconstructed.     |
| Semantic integrity          | Preserve authentic relationships and archival order.                                |
| Non-duplication             | Reference canonical identities rather than creating competing authoritative copies. |
| Interpretive transparency   | Keep documented, inferred, disputed and unknown assertions distinguishable.         |
| Responsible discovery       | Apply access, privacy, cultural authority and ethical obligations throughout.       |

The principles are interconnected. For example, contextual plurality without evidential integrity may amplify unreliable assertions; reproducibility without responsible discovery may expose records after an access policy changes. None is satisfied merely by the presence of a graph.

### 5.3 Lifecycle and responsibilities

CDKR distinguishes five artefacts. A definition expresses the purpose and rules. An execution applies that definition in a particular knowledge environment, using a particular set of approved semantics and policy decisions. A result identifies the entities and assertions selected, together with authorised contextual support and completeness information. A representation communicates that result using a chosen medium. Provenance relates the artefacts to the people, software, evidence and activities responsible for them.

| **Artefact**   | **What changes its identity or version?**                                                     |
|----------------|-----------------------------------------------------------------------------------------------|
| Definition     | A change in selection rules or purpose creates a distinguishable revision.                    |
| Execution      | Each application, including after source or policy change, is distinguishable.                |
| Result         | A particular selection manifest; reselection constitutes a new or derived result.             |
| Representation | A particular rendering and options; multiple renderings may communicate one result.           |
| Provenance     | Attributed events and derivations connect the artefacts without implying identical histories. |

Conceptually the flow is: documentary evidence supports archival knowledge; a contextual lens specifies a purpose over that knowledge; authorised execution produces an identifiable result; representations communicate the result. Governance and provenance operate across the entire flow. A graph view, table, map and finding aid may communicate one authorised result. A renderer that silently excludes undated or unplottable records would misrepresent the selection; it should disclose omissions and provide an accessible alternative. Provenance plays two roles here. It is a responsibility that runs through the lifecycle, and it is also a record of events, attribution and derivation that can be examined on its own. The technical specification should keep the two apart and define a minimal form in which provenance can be exchanged between systems.

![Figure 5. The lens lifecycle: evidence, archival knowledge, definition, authorised execution, result and representations, with provenance and governance across every step.](/cdkr/assets/paper/fig5-the-lens-lifecycle.png)

*Figure 5. The lens lifecycle: evidence, archival knowledge, definition, authorised execution, result and representations, with provenance and governance across every step.*

The separation of artefacts is not an insistence on a particular technology. An implementation might use a saved SPARQL query and versioned parameter definition, a result manifest and template renderer, provided that it can meet the obligations. A lens cannot be distinguished from a saved query by terminology alone. The question is whether the definition, authorised execution context, result identity, evidence and representation can be maintained consistently and exchanged independently.

### 5.4 Governance, access and reproducibility

Two assumptions need stating plainly. The first is that CDKR does not assume archives run knowledge graphs; most describe in catalogue databases, and many will continue to. The framework applies wherever description can be read as entities joined by typed relationships, whether those live in a triple store or, as in the implementation described in Section 7, in the tables of a relational database. The second concerns access. The framework assumes only that some readers may be entitled to see more than others; the simplest case is the difference between staff and the public. How many tiers an institution has, and on what grounds, are matters of law, policy and community authority that vary between jurisdictions and institutions, and the framework takes them as given rather than prescribing them. The same is true of what a reader is told about material withheld from them. Where the existence of a closed record is not itself sensitive, a system may say that a result is partial for reasons of access; where its existence is protected, saying so would disclose it. Either can be right. The framework requires that the choice be made deliberately and applied consistently, not that one answer be universal.

![Figure 6. One lens, two readers and two possible disclosure policies. Schematic; Figure 8 shows the implementation.](/cdkr/assets/paper/fig6-one-lens-two-readers-two-policies.png)

*Figure 6. One lens, two readers and two possible disclosure policies. Schematic; Figure 8 shows the implementation.*

A lens definition is not an access grant. Sharing a research question must not reveal protected information selected by its original creator. Recipients execute under their own authorised scope. Restrictions must apply to entities, assertions, relationships, source evidence, traversal paths, results, representations and derivatives. The absence of a relationship in an authorised result does not establish its historical absence; it may reflect incomplete description or the limits of an access scope.

A live lens may yield different results after cataloguing changes. A frozen manifest can preserve the identity of the earlier selection and permit verification subject to access and retention conditions, but a manifest alone is not a historical graph snapshot. Exact replay requires preserved source state, semantics, relevant policy conditions, inference configuration and software versions. Historical representation reproduction also requires renderer information. When some of this state is unavailable, the system should report the limitation instead of promising reproducibility. Where policy changes require withdrawal or redaction, an earlier identifier does not grant indefinite access. Claims of protection have to be tested, not asserted. Validation should look for leakage through graph paths, counts, response times, differences in error messages, old exports, cached results and repeated queries. Withholding a saved result whose contents may no longer be read, as the implementation in Section 7 does, is a deliberate containment policy; it is not proof that nothing was disclosed.

Machine-generated or inferred relationships must remain distinguishable from documented assertions even after human review. A researcher’s hypothesis should not silently become an authoritative archival relationship. Existing provenance vocabularies or compatible implementation profiles can express responsibility and derivation; no new machine-assertion terminology is required simply because it is encountered through a lens. Empirical work with records practitioners points the same way: automated discovery and classification were valued only where their output was verified and appraisal decisions stayed with records professionals (Pieterse, 2026d).

## 6. An illustrative university archive

Consider a hypothetical university that reorganised its faculties in 1985, with records documenting the governance decision, staff correspondence and campus development distributed across several archival aggregations. A historical inventory records a former faculty name; a more recent description uses a successor name. Two people share the same surname and initials, and several records have uncertain dates. One collection contains sensitive personnel information.

A governance researcher begins with the faculty as an agent, follows permitted relationships to relevant activities and records, and explores predecessors and successors. A researcher interested in campus history begins with the same university but follows place, building and activity relationships. A third examines changes in relationships among people. These perspectives traverse differently selected portions of the same logical archival knowledge; none changes the authentic aggregation membership of any record.

![Figure 7. Three researchers, one university graph. Three lenses over the same synthetic university records, each drawn by RelaRiC 1.10.8 from its own result: governance from the faculty, campus history from the university, and the people around one of the two J. Mokoenas. Synthetic data on a development copy of RelaRiC, 26 December 2026.](/cdkr/assets/paper/fig7-three-researchers-one-university-graph.png)

*Figure 7. Three researchers, one university graph. Three lenses over the same synthetic university records, each drawn by RelaRiC 1.10.8 from its own result: governance from the faculty, campus history from the university, and the people around one of the two J. Mokoenas. Synthetic data on a development copy of RelaRiC, 26 December 2026.*

In the governance lens, an attributed relationship may indicate that a committee made a decision, while a later researcher interpretation suggests a different source of influence. Both should remain distinct assertions with their evidence and review status, if permitted. Uncertain dates remain uncertain. A place-oriented map should identify items whose locations cannot be mapped rather than invent coordinates. A public researcher and a staff member may receive different selections because their authority differs. Neither may use a shared lens to bypass clearance, and, where the institution treats the existence of a restricted intermediary as protected, it must not be disclosed through a path, edge or count.

If the governance researcher saves a lens, the saved definition supports further discovery. If an article cites an earlier selection, the identifiable result manifest can establish what was used and what provenance or replay limitations apply. A later graph update creates a new execution, not a silent change to that earlier research artifact. The researcher can issue a finding aid organised around the governance question without implying that the selected records form a new authentic Record Set.

This scenario is illustrative, not a report of a real university dataset or a completed study. The next section describes what has been built, on a smaller and also synthetic case.

## 7. A first implementation

### 7.1 What was built

[RelaRiC](https://www.relaric.com/) (formerly OpenRiC Workspace), an open-source archival description system that records its data in RiC terms, added contextual lenses in version 0.0.187, the freezing, citing and withdrawing of a result in version 0.0.190, the keeping of imported finding aids as documentary evidence in version 0.0.191, and criteria of time and place in version 0.0.192 (RelaRiC, 2026). The implementation is partial. It covers the definition, its execution, the result, five representations of it (a graph, a table, a timeline, a map and a generated inventory) and the provenance that connects them. It does not yet cover replay against an earlier state of the catalogue, the exchange of definitions between systems, or discovery across institutions.

| **Artefact**   | **How it was realised**                                                                                                                                                  |
|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Definition     | A document checked against a published JSON Schema: starting entities, RiC-O properties to follow, direction, up to three steps, admitted assertion kinds and review statuses. Revisions are numbered and never altered. |
| Execution      | One run of one revision for one reader, with its limits, its status and the position of the catalogue’s audit log at that moment.                                        |
| Result         | A manifest of identifiers and relations, with a statement of completeness and a checksum. It copies no title or description.                                             |
| Representation | A graph (in two and three dimensions, and as a static picture), a table, a timeline, a map and a generated inventory, all drawn from the same manifest; changing between them does not repeat the selection. All five are in the released software and on the demonstration (checked 26 December 2026). |
| Provenance     | For each relation: whether it was documented or inferred, its review status, dates, source and evidence, and for a machine assertion the confidence and the human decision. |

A lens, an execution and a result are application objects. None is written into an archival description, none is asserted to be a Record Set, and none is exported as RiC-O.

### 7.2 One question asked of synthetic records

The demonstration concerns a fictional choral society, and the lens can be run by anyone on the public demonstration at [demo.relaric.com](https://demo.relaric.com/discover/lenses/01a273ff-a5f2-7356-926c-c175463566ec). Its constitution, its conductor’s position, a member, the function of presenting concerts and its records are separate descriptions joined by relations. A lens begins at the society as a corporate body, follows the properties that express governance together with rico:hasCreator, in either direction and for two steps, and admits only documented relations that are accepted or disputed.

When the lens was first run, on 14 December 2026, a signed-in member of staff obtained seven entities and seven relations and a member of the public six and six. The demonstration’s records have grown since. Run again on 26 December 2026, on RelaRiC 1.10.8, the lens gave twelve entities and twelve relations to the demonstration’s signed-in staff account and eleven and eleven to the public (Figure 8). The difference is still the same single record: a deed of gift, which the public may not read.

![Figure 8. The choral society lens in RelaRiC 1.10.8 on 26 December 2026: signed in (12 entities, 12 relations) and public (11 and 11). Only the deed of gift differs. Screenshots of demo.relaric.com.](/cdkr/assets/paper/fig8-choral-society-lens-signed-in-and-public.png)

*Figure 8. The choral society lens in RelaRiC 1.10.8 on 26 December 2026: signed in (12 entities, 12 relations) and public (11 and 11). Only the deed of gift differs. Screenshots of demo.relaric.com.* The public page does not say that anything was left out, because in this demonstration a notice of omission would itself disclose the existence of the deed. That is the demonstration’s policy, not a rule of the framework: an institution for which the existence of a closed record is not sensitive could choose to tell the reader that something was withheld (Section 5.4). The table shows why each relation was admitted (Figure 9): the conductor’s occupation of the position, for example, is documented and accepted, marked probable, dated 1975 to 1994, explained (the Elijah of 1975 is the first concert she is known to have conducted) and attributed to the society’s minute books.

![Figure 9. Why each relation was admitted: three rows of the same result as a table, with status, certainty, dates, explanation and source. Screenshot of demo.relaric.com, 26 December 2026.](/cdkr/assets/paper/fig9-why-each-relation-was-admitted.png)

*Figure 9. Why each relation was admitted: three rows of the same result as a table, with status, certainty, dates, explanation and source. Screenshot of demo.relaric.com, 26 December 2026.*

### 7.3 What building it showed

Three decisions had not been settled by the conceptual account.

The first concerns results that outlive permissions. Section 5.4 requires that an earlier identifier should not grant continuing access. The implementation therefore checks every entity and relation of a kept result each time it is opened. If any one of them may no longer be read, the whole result is withheld and the reader is asked to run the lens again. Showing the remainder would have been more convenient, but a gap in something a reader has seen before reveals exactly what was withdrawn. The price is that one withdrawal makes an otherwise harmless result unavailable.

The second concerns the word ‘complete’. No system can tell a reader that a selection is complete without qualification when part of the catalogue may be closed to that reader. The interface says ‘complete within what you may read’, and calls a result partial only when a declared limit stopped the traversal. Whether readers understand that phrase is an empirical question, and the evaluation should ask it.

The third is a limit on reproducibility. Each execution records the position of the audit log, but not the state of the catalogue. The result can be shown again and its integrity checked; the selection cannot be replayed against the catalogue as it stood. The interface states this, as Section 5.4 requires. A preserved identifier and checksum can verify a manifest; they cannot recreate the state of the catalogue from which it came. The evaluation should therefore report preservation, verification, re-execution and exact replay as four separate outcomes.

### 7.4 What it does not show

The implementation shows that the definition, execution, result and representation can be kept apart in a working system, and that one definition can serve readers with different rights. The developers’ automated tests address the corresponding acceptance criteria of the technical specification. They are not an independent assessment. Nothing here shows that a lens helps a researcher more than a catalogue's search and browse, a saved selection or a well-configured saved query, that archivists would choose to maintain lenses, or that a second team could build a compatible system from the specification alone. Those are the questions of the next section.

## 8. A falsifiable validation agenda

A conceptual architecture should be judged not by the sophistication of its terminology but by how well it solves a demonstrable problem. The central propositions are:

1.  Separating archival identity from research selection permits multiple discovery perspectives without erasing structural evidence or creating competing authoritative descriptions.
2.  Identifying the definition, execution and result separately improves the ability to verify past discoveries and communicate the limitations of replay.
3.  An explicit evidence and access policy contract can prevent the false equivalence of discovery membership and archival relationship, while supporting protected information boundaries.
4.  Reusable lenses add practical value beyond an adequately configured semantic query system on at least some research tasks.
5.  The framework can be implemented independently of a particular product.

These propositions are not empirical conclusions. A counterexample demonstrating that an already available contract fulfils the same duties would challenge claims of distinctiveness. Results that show slower or less accurate tasks than existing discovery mechanisms would undermine claims of utility. Any unauthorised disclosure or corruption of authentic archival identity would block an implementation’s claim to conformance. A second implementation that cannot interpret the specification consistently would reveal a failure of portability.

The companion research methodology and evaluation framework (Pieterse, 2026b) proposes comparative studies on a shared authorised corpus: a catalogue system's search and browse with its saved selections (clipboard, favourites and saved searches with result snapshots), existing RiC graph navigation, an existing semantic query interface such as Sparnatural, and the CDKR implementation. Strong baselines should be permitted to retain their available saved query, export and citation features. That includes saved searches that keep result snapshots, and citation identifiers where a system offers them. Security should be tested with adversarial cases, not only functional ones, and portability by a separate implementer working only from the published specification. An additional ablation isolating the lens lifecycle from the interface can help determine whether improvement is due to the conceptual contract or merely the interface. Metrics include evidence-qualified task completion, relevance, source traceability, reproducibility, accessibility, performance and security. Independent data curation, blinded scoring, counterbalanced tasks and multiple institutions are important safeguards against developer bias.

RelaRiC is a reference implementation, not a normative dependency. The software also includes graph navigation, Sparnatural and other research capabilities, so these are internal comparators and reuse candidates rather than inventions of CDKR. A truly implementation-neutral architecture should be demonstrable through an independent implementation based on a published contract and shared fixtures.

## 9. Discussion and limitations

The proposed approach shifts emphasis from a description organised primarily for one presentation to knowledge that can support many accountable discovery purposes. It allows archivists to maintain the identity and context of records while giving researchers greater freedom to assemble perspectives. Its promise is not the elimination of archival mediation; lens design, ontology choices, source availability, access policies and interface design all influence discovery. Those influences must be visible and open to critique.

There are substantial unresolved problems. Archival metadata is incomplete, inconsistent and historically situated. A graph may overrepresent entities that are well described and systematically obscure communities or activities that remain undocumented. More edges do not necessarily mean more meaningful knowledge. Providing reusable lenses does not by itself resolve bias, cultural authority, unequal digitisation or language barriers. Nor can secure traversal be assumed from graph technology alone. Performance, accessibility, federation, identity reconciliation and the retention of historical source states may impose difficult trade-offs. Before any proposal for wider recognition, the framework needs independent review from several disciplines - archival theory, human-computer interaction, the semantic web, information security and data citation - and disagreements among those reviewers should be recorded as research findings, not treated as defects of an implementation.

The first implementation carries its own limits. The author proposed the framework, led the development of the software and chose the demonstration, which is small and synthetic. It cannot show how lenses behave over large, uneven or inconsistently described holdings, and it invites the confirmation bias that independent evaluation is meant to correct.

The literature review is targeted, not comprehensive, and includes documentation-level evidence of tools. The proposed contribution may overlap more extensively with implementations or research not yet reviewed. The framework does not establish a new formal archival standard and has not been endorsed by the ICA or EGAD. Its scope is deliberately a design proposition, awaiting scholarly consultation, comparative evaluation and independent implementation. These qualifications should remain visible in international dissemination.

## 10. Conclusion

Records in Contexts makes it possible to represent archival knowledge through relationships beyond the structure of a single finding aid. CDKR proposes an application architecture that builds on this possibility by separating discovery definitions, their authorised executions, results, representations and provenance. The proposed Contextual Lens enables researchers to articulate purposes over shared archival knowledge while preserving canonical identity, authentic relationships and evidential responsibility.

The core proposition is that archival discovery instruments should not define the only possible organisation of archival knowledge. Traditional finding aids remain important, both as documentary evidence of archival activity and as contemporary representations, but their structure need not bound every discovery. A first partial implementation suggests that the separation is workable. Whether CDKR contributes a sufficiently distinctive and effective solution remains an open research question. International credibility will depend upon independent criticism, evidence and the ability of others to implement, test and improve the framework.

## Declarations for author confirmation before submission

The author developed the CDKR proposal as part of the OpenRiC initiative. The research affiliation is The Archive and Heritage Digital Commons Group (Pty) Ltd; OpenRiC code and openric.org belong to Plain Sailing iSystems. Disclose the author’s relevant ownership, commercial, development and governance roles explicitly to the selected journal. Funding, author contributions, correspondence address and competing interests must be confirmed before submission; no assertion of absence is made here. The author also led the development of the implementation described in Section 7. Any use of generative artificial intelligence in preparing the manuscript or developing the software must be declared in the form the journal requires. No human participants were involved, and the records in Section 7 are synthetic. Human studies will require appropriate ethics review and permissions. The manuscript and related drafts have not been independently peer reviewed. No ICA or third-party endorsement is claimed.

## References

Artefactual Systems. (n.d.). *AtoM (Access to Memory)*, clipboard: save, load and export of selected descriptions. Source code, <https://github.com/artefactual/atom>

Battley, B. (2013). Finding aids in context: using Records Continuum and Diffusion of Innovations models to interpret descriptive choices. *Archives and Manuscripts*, 41(2), 129-145. <https://doi.org/10.1080/01576895.2013.793164>

Bizer, C., Lee, R., & Pietriga, E. (2005). *Fresnel: Display vocabulary for RDF. User manual*. <https://www.w3.org/2005/04/fresnel-info/manual/>

Clavaud, F., & Charbonnier, P. (2026). *Sparnatural demonstrator, Archives nationales de France: Documentation*. 1 October 2026 edition. <https://sparna-git.github.io/sparnatural-demonstrateur-an/presentation-en.html>

Heratio. (2026). *Heratio* [Computer software], research and search packages (saved searches, favourites, clipboard). The Archive and Heritage Digital Commons Group. <https://github.com/ArchiveHeritageGroup/heratio>

International Council on Archives. (2000). *ISAD(G): General International Standard Archival Description* (2nd ed.). ICA. <https://www.ica.org/resource/isadg-general-international-standard-archival-description-second-edition/>

ICA-EGAD. (2023). *Records in Contexts: Foundations of Archival Description*, v1.0. <https://github.com/ICA-EGAD/RiC-FAD>

ICA-EGAD. (2025). *Records in Contexts Ontology*, v1.1; *Records in Contexts Application Guidelines*, v0.1. <https://github.com/ICA-EGAD/RiC-O/releases/tag/v1.1> ; <https://ica-egad.github.io/RiC-AG/>

ICA-EGAD. (2026). *Records in Contexts Conceptual Model*, v1.0.1. <https://github.com/ICA-EGAD/RiC-CM>

McKemmish, S. (2001). Placing records continuum theory and practice. *Archival Science*, 1(4), 333-359.

Melo, D., Rodrigues, I. P., & Varagnolo, D. (2023). A strategy for archives metadata representation on CIDOC-CRM and knowledge discovery. *Semantic Web*, 14(3), 553-584. <https://doi.org/10.3233/SW-222798>

Peffers, K., Tuunanen, T., Rothenberger, M. A., & Chatterjee, S. (2007). A design science research methodology for information systems research. *Journal of Management Information Systems*, 24(3), 45-77. <https://doi.org/10.2753/MIS0742-1222240302>

RelaRiC. (2026). *RelaRiC*, version 0.0.192 [Computer software]; the decision records are ADR 0026 to ADR 0029; figures 7 to 9 were drawn by version 1.10.8. Plain Sailing iSystems. <https://www.relaric.com/>; source code <https://github.com/openric/relaric/tree/v0.0.192>

Pieterse, J. J. (2026a). *CDKR Literature Review and Prior Art*, v0.2. Project research draft, not peer reviewed. <https://openric.org/cdkr/literature-review.html>

Pieterse, J. J. (2026b). CDKR research methodology and evaluation framework (Document 04), v0.2. Project research draft, not peer reviewed. <https://openric.org/cdkr/methodology.html>

Pieterse, J. J. (2026c). *OpenRiC CDKR Master Document*, v0.2, Parts I and II. Project research draft, not peer reviewed. <https://openric.org/cdkr/framework.html>

Pieterse, J. J. (2026d). Using artificial intelligence to improve access to records of enduring value in South African state-owned companies. *Journal of the South African Society of Archivists*, 59. In press.

Popovici, B.-F. (2025). What future for the archival finding aids? *Moderna arhivistika*, 8(1), 61-67. <https://doi.org/10.54356/MA/2025/ETUM3999>

RDA Data Citation Working Group. (2025). *Precise, actionable reference to dynamic data: Recommendations*, version 2. <https://doi.org/10.15497/RDA00132>

ResearchSpace. (n.d.). *About us*. <https://researchspace.org/about-us/>

Serafini, L., & Homola, M. (2012). Contextualized knowledge repositories for the Semantic Web. *Journal of Web Semantics*, 12-13, 64-87. <https://doi.org/10.1016/j.websem.2011.12.003>

Upward, F. (1996). Structuring the records continuum, part one: postcustodial principles and properties. *Archives and Manuscripts*, 24(2), 268-285.

Venable, J., Pries-Heje, J., & Baskerville, R. (2016). FEDS: A framework for evaluation in design science research. *European Journal of Information Systems*, 25(1), 77-89. <https://doi.org/10.1057/ejis.2014.36>


W3C. (2013). *PROV-O: The PROV Ontology*. <https://www.w3.org/TR/prov-o/>
