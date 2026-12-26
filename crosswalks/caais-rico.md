---
layout: default
title: CAAIS to RiC-O, a draft crosswalk
description: A draft mapping of the elements of the Canadian Archival Accession Information Standard (CAAIS) 1.0 to RiC-O 1.1, with the accession modelled as a RiC activity. Not part of the specification.
kind: record
---

# CAAIS 1.0 to RiC-O 1.1: a draft crosswalk

**Status: draft for discussion, December 2026. Not part of the OpenRiC specification and not covered by its conformance rules.**

The Canadian Archival Accession Information Standard (CAAIS) 1.0, published by the Canadian Council of Archives, sets out what an archive records when it takes material in: who it came from, how, what it is, and what was done to it. Accession is where an archive first writes down where its holdings came from. That record should not have to be retyped when the material is described.

This draft says, element by element, where each CAAIS element lands in RiC-O 1.1. Every RiC-O term below was checked against the RiC-O 1.1 ontology file, with its domain and range. The CAAIS element numbers follow CAAIS 1.0, as RelaRiC and Heratio export it.

## The model behind it

One accession becomes four kinds of RiC entity:

- **The accession is a `rico:Activity`**, typed by `rico:hasActivityType` as an accession (and, more narrowly, by its acquisition method). An activity has participants, a performer, dates, sub-events and results, which is what CAAIS records about an accession.
- **The material is a `rico:RecordSet`** (or a `rico:Record`) that the accession `rico:resultsOrResultedIn`. Dates, extent, scope and language of the material belong to it, not to the accession.
- **The source, the repository and the agents of events are `rico:Agent`s**, joined to the activity by `rico:hasOrHadParticipant` and `rico:isOrWasPerformedBy`.
- **The accession record itself is a `rico:Record`** that describes the activity (`rico:isOrWasDescribedBy`). CAAIS section 7, the control of the accession record, belongs to it. A deed of gift or transfer agreement is another `rico:Record` that `rico:documents` the activity.

RelaRiC has kept accessions this way since its phase 9: the accession is its own kind of entity, exported as a `rico:Activity`; the donor is an authority record; the agreement is a record.

## How to read it

- **close:** the RiC-O term carries the element in most descriptions.
- **partial:** the RiC-O term carries part of the element. The note says which part is left over.
- **path:** the element lands on a chain of RiC-O terms, given in the note.
- **gap:** RiC-O 1.1 has no term for it. The note says what implementations do instead.

## The mappings

### 1. Identity

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 1.1 Repository | `rico:isOrWasPerformedBy` | close | The repository is the agent that performs the accession (Activity to Agent). After the accession it is also `rico:hasOrHadHolder` of the material (Record Resource to Agent). |
| 1.2 Identifiers | `rico:hasOrHadIdentifier` | close | Each identifier is a `rico:Identifier`, its type (accession number or another) on the identifier. |
| 1.3 Accession title | `rico:name` | close | `rico:title` has a Record Resource, Instantiation or Rule as its domain, not an Activity, so the accession's title is its name. |
| 1.4 Archival unit | `rico:resultsOrResultedIn` | close | The record set the accession added to or made (Event to Thing). |
| 1.5 Acquisition method | `rico:hasActivityType` | close | Gift, purchase, transfer or loan as a narrower activity type of accession, from a SKOS vocabulary. |
| 1.6 Disposition authority | `rico:isOrWasRegulatedBy` | close | The authority under which the material was transferred, such as a records schedule or legislation, is a `rico:Rule` (a `rico:Mandate` where it gives an agent the authority to act). |
| 1.7 Status | - | gap | RiC-O 1.1 has no processing status for an activity. RelaRiC keeps it as a vocabulary term with the accession; `rico:type` can carry it as text. |

### 2. Source information

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 2.1 Source of material | `rico:hasOrHadParticipant` | partial | The source is an agent taking part in the accession (Event to Thing). Its role (2.1.4, such as donor or vendor) has no place on the plain property; RiC-O 1.1 has no qualified participation relation. Where the source owned the material, `rico:hasOrHadOwner` states that on the record set, but its range is a Group, Person or Position, not any Agent. |
| 2.1.3 Source contact information | - | gap | Contact details are not archival description. RelaRiC keeps them as contact points of the source's authority record. |
| 2.1.6 Source confidentiality | - | gap | An instruction to the archive about the source, not a statement about the material. It decides what an export may show; RelaRiC leaves a confidential source out of external exports. |
| 2.2 Preliminary custodial history | `rico:history` | close | On the record set (Record Resource), where it becomes the description's archival history, ISAD(G) 3.2.3. It is a literal; a custody chain with dates and gaps needs relations that RiC-O 1.1 does not offer for custody. |

### 3. Materials information

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 3.1 Date of material | `rico:isAssociatedWithDate` | close | A `rico:Date` on the record set. `rico:hasCreationDate` where the date is known to be the date of creation. The date of the accession is not the date of the material: it is the date of the activity. |
| 3.2 Extent statement | `rico:hasExtent` | close | A `rico:Extent` with its quantity and unit. Carrier type (3.2.4) belongs to an instantiation: `rico:hasCarrierType` (Instantiation to Carrier Type). Content type (3.2.3): `rico:hasContentOfType`, whose domain is a Record or Record Part, not a Record Set. |
| 3.3 Preliminary scope and content | `rico:scopeAndContent` | close | On the record set. |
| 3.4 Language of material | `rico:hasOrHadLanguage` | partial | Its domain is an Agent, Record or Record Part, so on a record set the language goes on its records, or in a note. |

### 4. Management information

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 4.1 Storage location | `rico:hasOrHadLocation` | path | Thing to `rico:Place`, then `rico:hasOrHadPhysicalLocation` to a `rico:PhysicalLocation` whose `rico:location` holds the shelf address. Usually stated of the instantiation. |
| 4.2 Rights statement | `rico:conditionsOfAccess`, `rico:conditionsOfUse` | partial | Literals on the record set. A right with its holder, basis and dates is outside RiC-O 1.1; implementations use ODRL or their own rights model. |
| 4.3 Preservation requirements | `rico:physicalCharacteristicsNote` | partial | A literal on an instantiation. A requirement with its type and value has no structured place. |
| 4.4 Appraisal | - | gap | RiC-O 1.1 has no appraisal property. An appraisal can be modelled as its own `rico:Activity`, a sub-event of the accession. OpenRiC has proposed a term upstream: [hasAppraisalInformation](https://github.com/openric/spec/blob/main/docs/upstream-proposals/hasAppraisalInformation.md). |
| 4.5 Associated documentation | `rico:documentedBy` | close | Activity to Instantiation or Record Resource: the deed of gift, transfer agreement or correspondence that documents the accession. |

### 5. Event information

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 5.1 Event | `rico:hasOrHadSubevent` | close | Each event (physical transfer, legal transfer, reboxing, disk imaging) is a `rico:Event`, a sub-event of the accession. Its type, date and note go on that event. |
| 5.1.3 Event agent | `rico:isOrWasPerformedBy` | close | Where the event is an activity; otherwise `rico:hasOrHadParticipant`. |

### 6. General information

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 6.1 General note | `rico:generalDescription` | close | On the accession activity. |

### 7. Control information

These describe the accession record, so they go on the `rico:Record` that describes the activity (`rico:isOrWasDescribedBy`).

| CAAIS 1.0 | RiC-O 1.1 | Fit | Note |
| --- | --- | --- | --- |
| 7.1 Rules or conventions | `rico:ruleFollowed` | close | A literal on the accession record. Where the rules are a described entity, `rico:isOrWasRegulatedBy` a `rico:Rule`. |
| 7.2 Date of creation or revision | `rico:hasCreationDate`, `rico:wasLastUpdatedAtDate` | partial | Creation and the latest update fit. Earlier revisions, each with its agent (7.2.3), have no place: RelaRiC keeps them in its audit log. |
| 7.3 Language of accession record | `rico:hasOrHadLanguage` | close | On the accession record, a `rico:Record`. |

## From accession to description

The mapping shows why the accession should feed the description rather than be retyped. Three CAAIS elements become ISAD(G) elements of the unit made from the accession:

| CAAIS 1.0 | ISAD(G) | RiC-O 1.1 |
| --- | --- | --- |
| 2.2 Preliminary custodial history | 3.2.3 Archival history | `rico:history` on the record set |
| 2.1 Source of material, 1.5 Acquisition method | 3.2.4 Immediate source of acquisition or transfer | the accession activity, its participant and its type, which the record set results from |
| 3.3 Preliminary scope and content | 3.3.1 Scope and content | `rico:scopeAndContent` |

On RelaRiC's 2.0 line, in development, the first two are offered to the description as proposals for the archivist to accept, edit or decline, never written in silently, and offered again when the accession changes. Scope and content is copied when the description is made.

## What is left over

Five things in CAAIS have no RiC-O 1.1 home: the role of a source in the accession, appraisal, processing status, a custody chain with dates and gaps, and the history of revisions to the accession record. The first two are candidates for RiC-O itself; the others are matters for an application. None stops an accession being published in RiC-O: each is either a literal on the nearest entity or kept by the application.

## Machine-readable form

There is none yet. CAAIS 1.0 publishes no IRIs for its elements, so a SKOS or SSSOM file would have to coin them. If a CAAIS namespace is published, this table can be written as SSSOM.

## Taking part

This draft lives in the public repository [openric/spec](https://github.com/openric/spec). A mapping that needs a decision is best raised as an issue or a pull request against `crosswalks/caais-rico.md`, so the reasons stay in the history. The [dcterms crosswalk](dcterms-rico.html) is its companion for descriptions.
