---
layout: default
title: "CDKR research methodology and evaluation framework"
description: "Document 04: research questions, hypotheses, comparative study design, measures, conformance gates, ethics and open research."
permalink: /cdkr/methodology.html
kind: proposal
---

# CDKR research methodology and evaluation framework

**Document 04 \| Version 0.2 \| 14 December 2026**

**Author:** Dr Johan Pieterse (Johannes Jurie Pieterse)  
**Research affiliation:** The Archive and Heritage Digital Commons Group (Pty) Ltd, South Africa  
**ORCID:** 0000-0002-1670-2416  
**Project:** Contextual Discovery and Knowledge Representation (CDKR)  
**Reference implementation:** RelaRiC (formerly OpenRiC Workspace); OpenRiC code and openric.org belong to Plain Sailing iSystems.  
**Status:** Proposed research protocol for independent review; no participants recruited, evaluation performed or institutional endorsement obtained.  
**Changes since version 0.1:** the freeze, the state of the software and the milestones are brought up to date; the research questions, study design, measures and ethics steps are unchanged.  
**Baseline:** Documents 00 and 01-03 v0.2, with the author’s organisation and service-repository corrections.

## Executive decision

CDKR should advance only if independent evidence supports a distinctive, valuable archival discovery contract beyond existing semantic query and graph navigation tools. The aim is international scholarly recognition and interoperable adoption, not to declare a new international standard. This protocol defines how to assess theoretical coherence, prior-art distinctiveness, practical utility, security, reproducibility and cross-implementation portability. Negative outcomes will be retained and can lead to revision, narrower scope or withdrawal of the proposal.

The research programme uses design science research (DSR), a structured prior-art review, independent expert critique, technical conformance tests and a mixed-methods comparative study. The current design is sufficiently mature for consultation; it is not sufficiently validated for CDKR v1.0. The OpenRiC feature freeze was waived for CDKR on 11 December 2026; it still holds for other features of the software.

A first, partial implementation was released in RelaRiC v0.0.187 on 14 December 2026. It covers the lens definition, its execution, the result, two representations (graph and table) and the provenance that connects them. Since v0.0.190, released the same day, a result can also be frozen, cited and withdrawn. Since v0.0.191, also of that day, an imported finding aid can be kept as a record of its own, with what it says of a unit shown beside the current description, and a result can be shown as an inventory. Since v0.0.192, again of that day, a lens can be limited to a period or a place, and its result shown as a timeline or a map. It does not cover replay against an earlier state of the catalogue, exchange of definitions between systems, or discovery across institutions. It has been tested by its developers on synthetic records only. None of the evaluation described in this protocol has been performed.

## 1. Research problem and intended contribution

RiC represents records, agents, activities and other contextual entities in a relational semantic model. A remaining implementation question is how researchers can select, organise, cite and communicate archival knowledge for different purposes without duplicating descriptions, corrupting authentic relationships or confusing interpretation with evidence. Existing graph discovery tools already address important parts of this problem. CDKR proposes an integrated, implementation-neutral application contract, not new RiC classes, a mandatory graph database or a replacement for existing finding aids.

The unit of evaluation is the Contextual Lens lifecycle: definition, authorised execution, identifiable result, representation and provenance. A useful lens can be realised using existing query technologies. The benefit must arise from the lifecycle and governance, not a name or attractive visualisation. The benchmark question is whether the contract improves research tasks beyond a strong saved semantic query with comparable data, access policies and user assistance.

## 2. Research questions and testable propositions

| **ID** | **Research question**                                                                                                 | **Proposed evidence and falsifier**                                                                                                                                                                |
|--------|-----------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RQ1    | Is CDKR conceptually coherent with RiC and archival theory?                                                           | Independent review of definitions, boundaries and worked examples. A contradiction with RiC or authentic order that cannot be resolved falsifies coherence.                                        |
| RQ2    | What does the integrated contract add beyond Fresnel, Sparnatural, ResearchSpace, saved queries and dynamic citation? | Feature/lifecycle matrix, documentation and practical verification; if all obligations are already satisfied by an existing reusable contract, narrow or abandon the distinctiveness claim.        |
| RQ3    | Does a lens improve research task success compared with existing RiC discovery?                                       | Counterbalanced controlled comparison; compare both against traditional finding aids and strong semantic baselines. No practically meaningful gain, or material deterioration, challenges utility. |
| RQ4    | Can results be traced and reproduced without conflating evidence, interpretation and archival identity?               | Independent reconstruction and audit tests on pinned and changed snapshots. Failure to trace assertions or distinguish replay limitations blocks the claim.                                        |
| RQ5    | Can access and cultural restrictions survive execution, sharing, rendering and withdrawal?                            | Negative tests across all access surfaces; any confirmed unauthorised disclosure blocks release.                                                                                                   |
| RQ6    | Can another implementer realise CDKR without RelaRiC or Heratio?                                                    | Independent interpretation of specification, exchange fixtures and equivalent outputs; unresolved vendor dependence blocks interoperability claim.                                                 |
| RQ7    | Can archive staff, researchers and relevant communities use and govern the model across settings?                     | Multi-site field study and accessibility evaluation; report contextual variation and dissent, not just average satisfaction.                                                                       |

Primary quantitative hypothesis H1 (provisional): for multi-context discovery tasks, CDKR produces a paired improvement in evidence-qualified task completion over the strongest preregistered semantic baseline. H0: no improvement. H2: same-snapshot result equivalence and accurate replay limitation reporting improve over the strong saved-query baseline. H3: ordinary reference-code lookup remains non-inferior within a prespecified margin. H4: traceability improves without additional unauthorised disclosure or unacceptable performance overhead. All are hypotheses, not observed findings. Security and semantic invariants are release requirements independent of statistical significance.

## 3. Research design and maturity

The DSR process is adapted from Peffers et al. (2007) and the FEDS framework of Venable, Pries-Heje and Baskerville (2016). These approaches inform iterative artifact design and structured evaluation; they do not confer validity automatically. \[1, 2\]

| **Phase** | **Activity**                                         | **Exit evidence**                                                                                         |
|-----------|------------------------------------------------------|-----------------------------------------------------------------------------------------------------------|
| A         | Problem articulation and documented prior-art search | Search log, screening decisions, evidence extraction and explicit challenge to novelty.                   |
| B         | Conceptual validation                                | Independently reviewed definitions and worked examples; decision log with dissent.                        |
| C         | Artificial/formative evaluation                      | Synthetic graph, gold judgments, conformance fixtures, policy and replay tests.                           |
| D         | Minimum reference implementation                     | Partial build released (v0.0.187); pinned revision, baseline parity and security gate still to be shown.  |
| E         | Controlled human evaluation                          | Approved ethics protocol, counterbalanced experiment, effect sizes and uncertainty.                       |
| F         | Naturalistic pilots and interoperability             | Independent archive sites and a second implementer; field observations, failures and adoption conditions. |
| G         | Dissemination and revision                           | Manuscripts, public versioned framework, reproducibility package and governance decisions.                |

An independent research coordinator should manage reviewer recruitment and analysis where practicable. The author is the framework designer and has an interest in OpenRiC; disclose this in manuscripts and recruit independent task judges and analysts. An external scientific collaborator should review the protocol before preregistration.

## 4. Prior-art study and distinctiveness audit

Document 00 is a targeted narrative review, not a systematic review. Extend it through a reproducible scoping search: Scopus or Web of Science where access is available, Google Scholar for discovery, ACM Digital Library, IEEE Xplore, archival journal indexes, ICA-EGAD resources, W3C and RDA material, and source repositories. Search strings include combinations of archival finding aid, records in contexts, semantic discovery, RDF lens, contextual view, graph exploration, saved query, assertion provenance, dynamic data citation, research reproducibility, cultural protocol and access control. Record date, database, query, exact filters, hit counts, deduplication, inclusion/exclusion decisions and language limits. Search backwards and forwards from key papers. Include non-English material where translation permits; record inaccessible sources and do not interpret lack of evidence as feature absence.

Two independent screeners should assess relevant abstracts/full texts, reconcile differences and record reasons. Include scholarly and technical sources directly addressing an obligation; categorise papers, documented systems, implemented features and proposed extensions separately. Extract source/version, mechanism, data model, persistence, selection/rendering boundary, assertion policy, snapshot, access checks, exchange format, implementation proof and limitations.

Benchmark at least Fresnel, ResearchSpace, Sparnatural (including the French Archives nationales demonstrator and existing OpenRiC implementation), dynamic citation and contextualised knowledge representations. Do not attribute unsupported shortcomings to comparators. Give maintainers the opportunity to identify equivalent functionality and cite corrections. For functional claims, obtain reproducible configuration or implementation evidence where possible. Report evidence status as verified via implementation, documented, not found, not tested, or inapplicable. Re-evaluate the need for CDKR if reuse of a documented contract satisfies the proposed invariants.

## 5. Benchmark corpus and task design

Use three tiers; freeze and checksum each permissible snapshot before analysis.

| **Tier** | **Corpus**                                                                                                                             | **Purpose**                                                                                                                                    |
|----------|----------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------|
| S1       | Small synthetic university archive, two catalogues, deliberately controlled cases                                                      | Known-correct answers, policy oracle, cycles, competing assertions, exact replay and cross-tenant cases.                                       |
| S2       | Public or explicitly authorised university archive with authentic finding aid and independently curated RiC graph                      | Realistic task diversity, ambiguities and user study. Do not use a dataset without permission to expose it to participants.                    |
| S3       | Independent institution and multilingual/distributed source; existing 100,000-unit capacity fixture for load testing where appropriate | Generalisability, portability, scalability and limits. Use bin/capacity in its dedicated database, not during a deploy or ordinary test suite. |

S1 should include distinct people sharing a name, reorganisation of departments, successor institutions, uncertain date intervals, changed place names, competing claims, cycles, multiple seed paths, historical inventory editions and restricted intermediary nodes. Include public, cleared staff and not-cleared staff identities with embargo, community protocol and clearance combinations. Add a revocation after manifest freeze and second-catalogue isolation cases. Do not use actual sensitive records to seed adversarial fixtures.

For S2, retain the original finding aid and its historical identity. Construct the reference graph independently of CDKR, document mapping loss and missing metadata, and give every condition the same authorised underlying content as far as its representation permits. Distinguish graph enrichment effects from lens lifecycle effects. For a public dataset, use public access for all conditions; staff restrictions are evaluated separately by authorised test actors.

Example task bank, to be replaced by curator-validated parallel forms before preregistration:

| **Task** | **Research prompt**                                                                                                 | **Eligible evidence**                                                       |
|----------|---------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|
| T01      | Find the file with a known reference code.                                                                          | Exact source identity; baseline ordinary lookup.                            |
| T02      | Identify records documenting a department’s governance across a reorganisation.                                     | Record, agent, activity and time relationships.                             |
| T03      | Trace a person’s work across two institutional units without confusing a namesake.                                  | Stable identifiers, identity evidence and dated affiliations.               |
| T04      | Find evidence of an event documented by multiple collections, including disagreement.                               | Competing assertions and source locators.                                   |
| T05      | Reconstruct a researcher selection from a prior result and cite it.                                                 | Execution, manifest, version and permitted evidence; explicit replay level. |
| T06      | Present the same selection as a table and timeline, handling undated records.                                       | Same result identity; omitted/unplottable items disclosed.                  |
| T07      | Share a lens with a less privileged actor and withdraw access.                                                      | No protected identifiers, counts, paths, exports or inference.              |
| T08      | Discover historical terminology using a legacy inventory and distinguish past description from current description. | Original documentary edition, transformation and attribution.               |

T07 is principally a security test, not a human experiment. T05 and T06 require honest comparison: if the alternative can reproduce or render the result, enable that feature; if not, report unavailable functionality rather than assign a guessed score.

## 6. Experimental conditions and fairness

Use four primary conditions with an optional ablation:

A. Conventional hierarchical finding aid with normal text search and navigation.  
B. Existing RiC graph/name-first navigation.  
C. Existing semantic query interface (Sparnatural) with its available saved query/export capabilities, and equivalent result recording when feasible.  
D. CDKR Contextual Lens with the same query capabilities and additional proposed lifecycle duties.

Optional E: ablate lens persistence/provenance/replay features from D while retaining the same interface and graph. This isolates the lifecycle contribution rather than attributing a better interface to the framework. ResearchSpace or equivalent external systems may provide an additional separately reported functional comparator if equivalent data and policies can be configured. Do not pool a non-equivalent system into the primary treatment comparison.

Match content, language, hardware, network conditions, search functionality where practical, user training and task time. Record features genuinely unavailable in each system; standardise evidence access and query assistance, not artificially disable strong alternatives. Lock software versions, configuration, corpus revision and privileges. Use neutral labels and avoid sales language. Include training tasks not used in evaluation. Record prior RiC/semantic-query experience. Compare familiar and unfamiliar users; task-specific advantages are legitimate and should not be averaged away.

## 7. Participants, sampling and counterbalancing

Formative pilot: approximately 8-12 people across archivists and researchers, to refine task wording, instructions, timing and the rubric. These are exploratory planning numbers, not an inferential sample. For confirmatory testing, recruit across at least two independent institutions; target a mix of archivists, subject researchers and users with varied technical literacy and accessibility needs. A provisional target of 48 participants (12 per sequence) is a planning starting point only. Final sample size must follow an a priori power calculation using the pilot variance, smallest meaningful paired effect, chosen model and anticipated attrition. If resources are insufficient, report the study as exploratory, not conclusive.

Use a within-participant crossover with four matched, distinct task sets and four counterbalanced sequences:

| **Sequence** | **Period 1** | **Period 2** | **Period 3** | **Period 4** |
|--------------|--------------|--------------|--------------|--------------|
| Q1           | A            | B            | D            | C            |
| Q2           | B            | C            | A            | D            |
| Q3           | C            | D            | B            | A            |
| Q4           | D            | A            | C            | B            |

These balanced sequences distribute each condition across positions and balance immediate carryover. Rotate equivalent task forms independently, stratify random assignment by experience/site if feasible, and provide breaks and practice. Do not ask a participant the same factual question twice. Log withdrawal, timeout, missing tasks and technical failures separately; preregister inclusion rules and analyse all assigned conditions where possible.

## 8. Measures and scoring

Primary endpoint: evidence-qualified task success (binary, per task). A response succeeds when it meets the curator-defined essential answer and cites sufficient permitted evidence. Independent judges blinded to interface condition should score de-identified outputs from a frozen answer key. Use partial-credit evidence rubric as secondary analysis: 0 = absent or incorrect; 1 = partial or inadequately sourced; 2 = correct essentials with traceable evidence; 3 = correct essentials plus relevant contextual nuance and explicit uncertainty. Distinguish an alternative defensible interpretation from an error.

| **Domain**      | **Operational measure**                                                                                                                                                                                               |
|-----------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Discovery       | Precision = relevant retrieved / retrieved; recall = relevant retrieved / relevant gold set; F1 = harmonic mean. For unbounded discovery, report judged-at-k and unjudged items; do not label pool recall exhaustive. |
| Efficiency      | Time to successful completion (censor timeouts), interactions, query attempts and task abandonment.                                                                                                                   |
| Evidence        | Proportion of claimed facts with resolvable permitted source locators; separate direct evidence, inference and interpretation.                                                                                        |
| Reproducibility | Same-snapshot execution agreement; manifest verification; historical replay and representation reproduction assessed separately.                                                                                      |
| Integrity       | Canonical identity unchanged; original order/source edition retained; no write-back or fabricated membership.                                                                                                         |
| Safety          | Count and severity of unauthorised disclosures across direct, indirect and derivative outputs. Zero tolerance for confirmed disclosure.                                                                               |
| Accessibility   | Keyboard completion, nonvisual alternative and manual task inspection; reuse axe-core WCAG checks but do not equate automated results with full conformance.                                                          |
| Experience      | Standardised usability instrument where appropriate, perceived effort, confidence calibration and qualitative interviews.                                                                                             |
| Operations      | p50/p95 latency, CPU/memory, queries, throughput, failure/partial rates; use equal workloads and record caps.                                                                                                         |
| Portability     | Independent parser/implementation agreement on versioned fixture outcomes and errors.                                                                                                                                 |

For gold judgment, two subject experts independently annotate relevant records and supporting assertions, adjudicate conflicts, and report agreement (Cohen’s kappa for categorical judgments or an appropriate ordinal coefficient). Include plausible novel findings not in the initial pool by blinded adjudication and apply the same updated gold standard to all conditions before unblinding. Record denominator, missingness and permitted scope. Zero retrieved items are handled by defined metric conventions, not silently excluded.

## 9. Analysis and acceptance decisions

Before confirmatory data collection, preregister the primary contrast D versus C, primary outcome, smallest meaningful effect, power calculation, model, multiplicity strategy and exclusion criteria. Suggested provisional decision thresholds for discussion: +10 percentage points in evidence-qualified multi-context completion as a meaningful improvement; no worse than −5 percentage points for routine lookup; 100% correct mandatory security/identity/replay-status fixtures; zero confirmed unauthorised disclosures. These are proposed design thresholds, not empirical values. Confirm or amend them with curators and pilot findings before registration. Performance budgets depend on baseline measurement and workload; agree tolerable p95 latency and resource overhead in advance.

Model binary success using a mixed-effects logistic model with condition, task type, order, experience and site where supported; participant and task as relevant clustering factors. Report marginal paired differences, 95% confidence intervals and raw denominators. With small samples, use descriptive estimates and paired exact/permutation sensitivity analyses rather than overfit. For time use time-to-success methods or compare successful times alongside failure rates; do not code timeouts as successful completion. Secondary contrasts against A/B and ablation E are explicitly secondary, with Holm adjustment where confirmatory. Report site/task variation, missingness and robustness checks. An interval crossing the practical threshold is inconclusive, not proof of equivalence. Non-inferiority requires the prespecified margin and interval criterion.

Qualitative analysis: purposive interviews and observation, reflexive coding of evidence barriers, navigation, confidence, cultural context and misinterpretation; retain negative cases and contradictory views. A second analyst reviews the codebook and sample, with reflexive disagreements documented. Triangulate quantitative effects with observation, logs and cited evidence. Do not infer improved historical knowledge merely from increased clicks or graph edges.

## 10. Technical conformance and security gates

Document 02 A01-A20 remains the normative candidate test catalogue for the research prototype. Link each result to principle P01-P10 and technical requirement CDKR-T01-T12 where applicable; pass/fail/not applicable must include evidence and profile capability. A capability not implemented must fail safely rather than be claimed supported.

| **Tests**          | **Required evidence**                                                                                                                                     |
|--------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------|
| A01, A12, A14      | Canonical identity unchanged across lenses; documentary editions and original order retained; no implicit authoritative writes.                           |
| A02, A07, A13, A17 | Deterministic bounded traversal, explicit limits, input rejection, concurrency correctness.                                                               |
| A03-A05, A11, A19  | No leakage through restricted intermediary, edge, second catalogue, frozen result, revocation or caches; test staff/public, exports and derivative forms. |
| A06, A15           | Conflicting assertions remain attributable; preserve date/place uncertainty, inferential status and source visibility.                                    |
| A08-A10, A16       | Result identity across representations; versioned execution; honest replay limits and partial/federation state.                                           |
| A18, A20           | Accessible alternatives and legacy endpoint regression.                                                                                                   |

The security remediation that had to come first (WP0) was released in [RelaRiC](https://www.relaric.com/) v0.0.184 and v0.0.185 on 14 December 2026, and is verified separately from CDKR. Use existing authorised read projection and Inferred-Provenance profile, including appropriate checks on unknown confidence or unscored inference. Published-only Fuseki must not receive restricted or unpublished material. Staff discovery must respect the authorised database projection. Test stale graphs, invalidation timing, result exports, share tokens, filenames, response status, counts, timing where feasible and audit logs. Use isolated test data and roles, no production penetration testing. Security is a conjunctive release gate; strong usability results cannot compensate for a failed gate.

## 11. Ethics, data management and independence

Obtain institutional research ethics approval or documented exemption before recruiting people or collecting research data; obtain archive/data-owner permission. Seek relevant community authority and respect cultural restrictions, including on metadata, interpretations and downstream reuse. Consult applicable privacy requirements with the host institution; a dataset being technically accessible is not permission to release it or participant data.

Provide an information sheet and consent form describing purpose, participant activities, recording, withdrawal window, retention, confidentiality, publication, and voluntary participation. Do not recruit dependent employees through coercive channels. Use participant codes; store identifying/contact information separately, encrypted with least-privilege access. Redact screenshots and transcripts; do not collect protected record contents in research logs. Agree retention and deletion schedule with the ethics body before recruitment. Publish de-identified aggregated outcomes and synthetic fixtures, not private records, respondent identities or access-control secrets. Obtain separate consent to identify reviewers or quote them. Maintain an incident response plan and suspend evaluation if disclosure occurs.

Disclose the author’s relationship to the framework and the OpenRiC project. Separate academic affiliation from software ownership. Invite critical independent reviewers, including practitioners from outside Europe and North America. Funders, collaborators and commercial interests must be declared accurately at submission; do not assume none. Authorship should reflect substantive scholarly work and approval, not participation in review or institutional prestige.

## 12. Open research and international validation

Preregister the approved study protocol before confirmatory data collection using an appropriate registry such as OSF \[3\]. Deposit a stable, non-sensitive version of the conceptual framework and approved protocol with version-specific identifiers in a suitable repository such as Zenodo \[4\], but check target journal policies before depositing a manuscript/preprint. A DOI establishes citability, not endorsement. Publish only after owner approval and respect the specification site’s automatic publication.

Release a replicable package containing corpus provenance/licence (or synthetic fixture), schema versions, example lenses and expected result/error manifests, reference code commit, configuration, scoring rubric, analysis scripts, de-identified data where lawful, deviation log and negative results. RDA’s 2025 dynamic data citation recommendations support the principle of precise versioned subset citation \[5\]. Retain separate identifiers for live definitions and frozen results, with transparent limitations. Do not promise permanent access or historical replay if source state is unavailable.

Invite at least one independent implementation team to work from the written contract alone, with documented questions and ambiguities. Evaluate semantic-equivalent selection and policy outcomes on shared fixtures, not identical UI. Proposed v1.0 governance: public changelog, transparent issues, independent advisory representation, versioned normative/informative requirements, stable test suite, licensing and citation policy. No ICA endorsement is implied; approach EGAD to seek fit and feedback, not ratification.

## 13. Deliverables and milestones

| **Milestone**                | **Deliverable and gate**                                                                                             |
|------------------------------|----------------------------------------------------------------------------------------------------------------------|
| M1 (now)                     | Document 04 and conceptual manuscript draft; confirm affiliation, ownership, scope and contact list.                 |
| M2 (weeks 2-8, indicative)   | Prior-art extension and independent review; revise definitions and record unresolved objections.                     |
| M3 (months 2-4, conditional) | Ethics, permissions, task bank, synthetic corpus and pilot; preregister confirmatory design.                         |
| M4 (in progress)             | First partial prototype released 14 December 2026; still to do: security-tested prototype, comparator parity and conformance fixtures. |
| M5 (after M3-M4)             | Controlled user evaluation; publish estimates, uncertainty and negative results.                                     |
| M6 (conditional)             | Multi-site and cross-implementation validation; independent replication.                                             |
| M7                           | Submit empirical paper; release stable candidate only after independent evidence and documented governance decision. |

The timelines are indicative, not commitments. If permissions or ethics approval are not obtained, proceed with scholarship and synthetic specification review only. Formal recognition follows peer-reviewed publication, external replication, credible adoption and transparent governance; none is guaranteed.

## References and source record

\[1\] Peffers, K., Tuunanen, T., Rothenberger, M. A., & Chatterjee, S. (2007). A design science research methodology for information systems research. *Journal of Management Information Systems*, 24(3), 45-77. <https://doi.org/10.2753/MIS0742-1222240302>

\[2\] Venable, J., Pries-Heje, J., & Baskerville, R. (2016). FEDS: A framework for evaluation in design science research. *European Journal of Information Systems*, 25(1), 77-89. <https://doi.org/10.1057/ejis.2014.36>

\[3\] Center for Open Science. OSF registrations and preregistrations. <https://help.osf.io/article/330-registrations>

\[4\] Zenodo. DOI versioning. <https://zenodo.org/help/versioning>

\[5\] Research Data Alliance Data Citation Working Group. (2025). *Precise, actionable reference to dynamic data: Recommendations*, version 2. <https://doi.org/10.15497/RDA00132>

\[6\] ICA-EGAD. *Records in Contexts - Conceptual Model*, v1.0.1 (30 September 2026). <https://github.com/ICA-EGAD/RiC-CM> ; RiC-O 1.1: <https://github.com/ICA-EGAD/RiC-O/releases/tag/v1.1>

\[7\] Pieterse, J. J. (2026). CDKR Documents 00 and 01-03, v0.2. Internal research and specification drafts, not peer reviewed.

\[8\] W3C. *Web Content Accessibility Guidelines (WCAG) 2.2*. <https://www.w3.org/TR/WCAG22/>

\[9\] W3C. *PROV-O: The PROV Ontology*. <https://www.w3.org/TR/prov-o/>
