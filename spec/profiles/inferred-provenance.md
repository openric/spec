---
layout: default
title: OpenRiC - Inferred-Provenance Profile
description: AI inference must never be passed off as documented fact. Machine-asserted entities and edges are visibly marked in every export, with a PROV-O generation activity, the model, a receipt id and, where the model gives one, its confidence. Absence of the marker is never read as proof.
---

# Inferred-Provenance Profile

**Profile id:** `inferred-provenance`
**Profile version:** 0.65.0
**Last revised in spec:** v0.65.0
**Status:** Draft - open for comment
**Dependencies:** None. Composes with any read/export profile - it adds a provenance overlay to whatever entities a server emits.
**Last updated:** 2027-01-01
**Implementations:** RelaRiC (`app/Api/JsonLd.php`, relation assertions). Earlier reference implementation: Heratio ([ArchiveHeritageGroup/heratio#1319, #1321](https://github.com/ArchiveHeritageGroup/heratio)) - `RicProvenanceService`, table `ric_inferred_assertion`, `RicSerializationService::applyProvenance`, the `ahg-inference-receipts` Ed25519 receipt chain.

---

## 1. Purpose

As AI enters archival description - NER links, suggested relationships, OCR-derived fields, AI-proposed models (see the openric.org [modelling wizard](/wizard/)) - a hard line must hold: **machine inference must never be indistinguishable from documented fact.** This is a legal/evidentiary requirement under access-to-information and data-protection regimes (POPIA, PAIA, GDPR and equivalents), not a nicety.

The Inferred-Provenance Profile makes every **machine-asserted** entity or edge **visibly distinguishable** from asserted fact, in every serialisation, using PROV-O.

## 2. The distinguishability guarantee

A machine-asserted entity or edge carries a visible marker, `openricx:assertionStatus "inferred"`, and a PROV-O provenance block saying which model produced it and when. A consumer can always tell such an assertion apart from the rest.

The guarantee runs one way only. A graph is open: an entity or edge **without** the marker may be a person's assertion, an import, or data whose provenance is unknown, was never exported, or was stripped on the way. Its absence means "not marked as made by a model" in an export from a server that claims this profile, and nothing more. It is never proof that the statement is true, and a person's or an import's assertion can be disputed as much as a model's.

To say more than that, a server SHOULD state the origin of every assertion it exports with `openricx:assertionOrigin`: `"model"`, `"person"`, `"import"` or `"unknown"`. A server MAY attach PROV-O to assertions that no model made, for example `prov:wasAttributedTo` the person who made them; only `openricx:assertionStatus "inferred"` marks inference.

> Changed in 0.65.0: versions up to 0.43.0 read the absence of a provenance block as asserted fact and forbade provenance on human assertions. Both rules are withdrawn. An open-world graph cannot support the first, and the second hid who made an assertion.

## 3. Required export terms

A machine-asserted entity or edge MUST export:

| Term | Meaning |
|---|---|
| `openricx:assertionStatus` | `"inferred"`, the visible marker. Always present on a machine assertion. |
| `prov:wasGeneratedBy` | a `prov:Activity`, the run of the model that produced the assertion, which `prov:wasAssociatedWith` the model as a `prov:SoftwareAgent` (named with `rico:name`). The range of `prov:wasGeneratedBy` in PROV-O is an activity, not an agent. |
| `openricx:inferenceReceipt` | the id of a tamper-evident inference receipt (§4), on the asserted node, where the server made or recorded the call. |

And MAY export:

| Term | Meaning |
|---|---|
| `openricx:confidence` | the model's confidence (0 to 1), only where the model gave one. A server MUST NOT invent a confidence. It is not a probability that the statement is true. |
| `prov:endedAtTime` | on the activity, when the model produced the assertion. |
| `openricx:humanConfirmed` | `true` once a person has reviewed and accepted the assertion. Acceptance makes it a reviewed assertion, not a documented fact; the marker and its provenance stay. |
| `openricx:assertionOrigin` | `"model"` (§2). |

Example (JSON-LD):

```json
{
  "@id": "https://host/ric/place/912150",
  "@type": "rico:Place",
  "rico:name": "Thebes",
  "openricx:assertionStatus": "inferred",
  "openricx:assertionOrigin": "model",
  "openricx:confidence": 0.82,
  "openricx:inferenceReceipt": "rcpt_01H...",
  "prov:wasGeneratedBy": {
    "@type": "prov:Activity",
    "prov:wasAssociatedWith": {
      "@type": "prov:SoftwareAgent",
      "rico:name": "qwen3:8b via ai.theahg.co.za"
    },
    "prov:endedAtTime": { "@value": "2026-11-02T09:14:00Z", "@type": "xsd:dateTime" }
  }
}
```

On an edge the same terms sit on the RiC-O relation node (`rico:Relation` and its subclasses), since that node is the assertion's subject.

A server records inferred assertions in a register (informative shape: `entity_type, entity_id, predicate, model, confidence, receipt_id, human_confirmed`) so the serializer emits the markers deterministically.

## 4. Inference receipts (informative)

Behind each `prov:` marker sits a **signed, hash-linked inference receipt** - model, prompt/version, confidence, timestamp, and human-override state - forming a tamper-evident audit trail (reference impl: the `ahg-inference-receipts` Ed25519 receipt chain). The receipt id in the export resolves to this chain. The receipt format is informative; the *export markers* in §3 are normative.

## 5. Relationship to the OpenRiC AI surfaces

OpenRiC's own AI-assisted tools fall under this profile:

- The [modelling wizard](/wizard/) `POST /wizard/suggest` endpoint *proposes* a model (human-in-the-loop: the user reviews before any create) - proposals are not asserted into the graph, so they carry no provenance until created.
- **When an AI-proposed entity/edge is created** (e.g. via the wizard's live capture), it MUST be registered as inferred and carry the §3 markers - otherwise it would enter the graph as indistinguishable fact, which §2 forbids.

## 6. SHACL

[`shapes/profiles/inferred-provenance.shacl.ttl`](https://github.com/openric/spec/blob/main/shapes/profiles/inferred-provenance.shacl.ttl): any node carrying `openricx:assertionStatus "inferred"` MUST also carry `prov:wasGeneratedBy` a `prov:Activity` associated with an agent; a confidence, where present, MUST be a single decimal from 0 to 1; an origin, where present, MUST be one of the four values. An inferred marker without its provenance block is a violation. Shapes check the declared structure only; they cannot tell whether an assertion is true.

## 7. Conformance

A server claims Inferred-Provenance when:

- Every machine-asserted entity/edge exports `openricx:assertionStatus: "inferred"` + `prov:wasGeneratedBy` (a `prov:Activity` associated with a `prov:SoftwareAgent`), a receipt id where the server made or recorded the call, and the model's confidence only where it gave one.
- No assertion made by a person or an import carries `openricx:assertionStatus "inferred"`.
- AI-created entities (incl. from the wizard) are registered as inferred.

Declared as `{ "id": "inferred-provenance", "version": "0.65.0", "conformance": "full" }`.
