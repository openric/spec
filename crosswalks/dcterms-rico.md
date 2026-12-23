---
layout: default
title: dcterms to RiC-O, a draft crosswalk
description: A draft mapping of the 55 DCMI Metadata Terms properties to RiC-O 1.1, written as SKOS mapping statements. Not part of the specification.
kind: record
---

# dcterms to RiC-O 1.1: a draft crosswalk

**Status: draft for discussion, December 2026. Not part of the OpenRiC specification and not covered by its conformance rules.**

Many systems describe records with DCMI Metadata Terms (`dcterms:`). This draft says, term by term, where each of the 55 dcterms properties lands in RiC-O 1.1. It also says how close the landing is.

The machine-readable form is [dcterms-rico.ttl](dcterms-rico.ttl): one SKOS mapping statement per row below. Every RiC-O term in it was checked against the RiC-O 1.1 lists of object and datatype properties.

## How to read it

- **closeMatch:** the two can be used in place of each other in most descriptions. Few pairs are exact, because RiC-O usually points to an entity (a `rico:Date`, a `rico:Extent`) where dcterms gives a literal. That is why there is no `exactMatch`.
- **narrowMatch / broadMatch:** the RiC-O term is narrower or broader than the dcterms one.
- **relatedMatch:** linked in meaning, but not to be swapped without thought. The note says how.

SKOS mapping properties are meant for concepts. They are used here between properties because that is the form people asked for, and it reads well. A reasoner that applies the SKOS domains will also infer that each term is a `skos:Concept`. If that matters, the same rows can be written as SSSOM.

Two patterns run through the table:

- **dcterms describes a resource; RiC-O tells the record from its instantiations.** Format, medium and extent of a carrier belong to the `rico:Instantiation` in RiC-O, not the `rico:Record`.
- **The ISAD(G) to Dublin Core crosswalk used by AtoM and Heratio for OAI-PMH** puts the repository in `dc:publisher`, extent in `dc:format`, places in `dc:coverage` and the level in `dc:type`. This draft follows DCMI's meaning of each term. Where the archival crosswalk differs, the note says so.

## The mappings

| dcterms | SKOS | RiC-O 1.1 | Note |
| --- | --- | --- | --- |
| `dcterms:title` | closeMatch | `rico:title` | RiC-O gives a title to a Record Resource, Instantiation or Rule. A title with its own type and language is a `rico:Title` reached by `rico:hasOrHadTitle`. |
| `dcterms:alternative` | relatedMatch | `rico:hasOrHadTitle` | RiC-O has no alternative-title property. Another title is another `rico:Title`, told apart by its type. |
| `dcterms:creator` | closeMatch | `rico:hasCreator` | Both point to an agent. RiC-O also has the qualified `rico:CreationRelation` for the role, certainty and source. |
| `dcterms:publisher` | closeMatch | `rico:hasPublisher` | The DCMI meaning: who made it available. The ISAD(G) to Dublin Core crosswalk of AtoM and Heratio puts the repository in `dc:publisher`; in RiC-O that is `rico:hasOrHadHolder`, not this. |
| `dcterms:subject` | closeMatch | `rico:hasOrHadSubject` | `rico:hasOrHadMainSubject` is the narrower form. |
| `dcterms:description` | closeMatch | `rico:generalDescription` | `rico:generalDescription` is RiC-O's general-purpose description. |
| `dcterms:description` | narrowMatch | `rico:scopeAndContent` | ISAD(G) crosswalks put scope and content in `dc:description`; it is one kind of description. |
| `dcterms:abstract` | closeMatch | `rico:scopeAndContent` | A summary of the content, which is what scope and content is. |
| `dcterms:tableOfContents` | relatedMatch | `rico:structure` | `rico:structure` is the arrangement, which a list of contents shows only in part. |
| `dcterms:date` | closeMatch | `rico:date` | Both are a plain statement of date. RiC-O also models dates as `rico:Date` entities through `rico:isAssociatedWithDate`. |
| `dcterms:created` | closeMatch | `rico:hasCreationDate` | dcterms gives a literal; RiC-O points to a `rico:Date`. |
| `dcterms:modified` | closeMatch | `rico:hasModificationDate` | dcterms gives a literal; RiC-O points to a `rico:Date`. |
| `dcterms:issued` | closeMatch | `rico:hasPublicationDate` | dcterms gives a literal; RiC-O points to a `rico:Date`. |
| `dcterms:valid` | broadMatch | `rico:isAssociatedWithDate` | No dedicated RiC-O property: a `rico:Date` with a date type. |
| `dcterms:available` | broadMatch | `rico:isAssociatedWithDate` | No dedicated RiC-O property: a `rico:Date` with a date type. |
| `dcterms:dateAccepted` | broadMatch | `rico:isAssociatedWithDate` | No dedicated RiC-O property: a `rico:Date` with a date type. |
| `dcterms:dateCopyrighted` | broadMatch | `rico:isAssociatedWithDate` | No dedicated RiC-O property: a `rico:Date` with a date type. |
| `dcterms:dateSubmitted` | broadMatch | `rico:isAssociatedWithDate` | No dedicated RiC-O property: a `rico:Date` with a date type. |
| `dcterms:type` | closeMatch | `rico:hasContentOfType` | The DCMI Type Vocabulary (text, image, sound) categorises content, as a RiC-O Content Type does. |
| `dcterms:type` | relatedMatch | `rico:hasDocumentaryFormType` | Genre in the archival sense: a letter, a minute book. |
| `dcterms:type` | relatedMatch | `rico:hasRecordSetType` | The ISAD(G) crosswalks put the level of description in `dc:type`; RiC-O types a record set (fonds, series, file) this way. |
| `dcterms:format` | relatedMatch | `rico:hasRepresentationType` | In RiC-O, format belongs to the Instantiation, not the Record. A file format is a representation type. |
| `dcterms:format` | relatedMatch | `rico:hasCarrierType` | A physical medium is a carrier type, on the Instantiation. |
| `dcterms:extent` | closeMatch | `rico:hasExtent` | RiC-O points to a `rico:Extent`, of a Record Resource or an Instantiation. The ISAD(G) crosswalks put extent in `dc:format`. |
| `dcterms:medium` | closeMatch | `rico:hasCarrierType` | "The material or physical carrier": a carrier type, on the Instantiation. |
| `dcterms:identifier` | closeMatch | `rico:identifier` | RiC-O also has `rico:Identifier` entities, reached by `rico:hasOrHadIdentifier`, for typed identifiers. |
| `dcterms:language` | closeMatch | `rico:hasOrHadLanguage` | RiC-O points to a `rico:Language`. |
| `dcterms:relation` | closeMatch | `rico:isRelatedTo` | Both are the most general relation. |
| `dcterms:relation` | narrowMatch | `rico:isRecordResourceAssociatedWithRecordResource` | Between two record resources, as ISAD(G) related units of description. |
| `dcterms:isPartOf` | closeMatch | `rico:isOrWasIncludedIn` | For a unit of description inside another. `rico:isOrWasPartOf` is the RiC-O part-whole relation, but OpenRiC deprecated it for a record's parent in v0.62.0. |
| `dcterms:hasPart` | closeMatch | `rico:includesOrIncluded` | The inverse of the row above. |
| `dcterms:isVersionOf` | relatedMatch | `rico:isCopyOf` | RiC-O tells a copy, a draft (`rico:isDraftOf`) and an original apart; dcterms does not. |
| `dcterms:hasVersion` | relatedMatch | `rico:hasCopy` | As above. |
| `dcterms:isFormatOf` | relatedMatch | `rico:isOrWasInstantiationOf` | "The same resource in another format" is, in RiC-O, another Instantiation of one Record. |
| `dcterms:hasFormat` | relatedMatch | `rico:hasOrHadInstantiation` | As above. |
| `dcterms:replaces` | relatedMatch | `rico:followsOrFollowed` | A sequence only: RiC-O does not say that one replaced the other. |
| `dcterms:isReplacedBy` | relatedMatch | `rico:precedesOrPreceded` | As above. |
| `dcterms:conformsTo` | relatedMatch | `rico:isOrWasRegulatedBy` | OpenRiC already allows `dcterms:conformsTo` beside `rico:isOrWasRegulatedBy` for rules or conventions (ISAD(G) 3.7.2). |
| `dcterms:coverage` | relatedMatch | `rico:hasOrHadSubject` | The ISAD(G) crosswalks put places in `dc:coverage`. RiC-O states places and times as subjects or associations. |
| `dcterms:spatial` | relatedMatch | `rico:hasOrHadSubject` | A place the records are about. |
| `dcterms:spatial` | relatedMatch | `rico:isAssociatedWithPlace` | A place the records are associated with otherwise. |
| `dcterms:temporal` | relatedMatch | `rico:hasOrHadSubject` | A period the records are about, not the date they were made. |
| `dcterms:rights` | relatedMatch | `rico:conditionsOfUse` | RiC-O also models rights as `rico:Rule` through `rico:isOrWasRegulatedBy`. |
| `dcterms:accessRights` | closeMatch | `rico:conditionsOfAccess` | ISAD(G) 3.4.1. |
| `dcterms:license` | relatedMatch | `rico:isOrWasRegulatedBy` | A licence is a rule the resource is regulated by. |
| `dcterms:provenance` | closeMatch | `rico:history` | "Changes in ownership and custody": ISAD(G) 3.2.3 archival history, which RiC-O carries as `rico:history`. |
| `dcterms:accrualMethod` | relatedMatch | `rico:accruals` | ISAD(G) 3.3.3. |
| `dcterms:accrualPeriodicity` | relatedMatch | `rico:accruals` | ISAD(G) 3.3.3. |
| `dcterms:accrualPolicy` | relatedMatch | `rico:accruals` | ISAD(G) 3.3.3. |

## No match in RiC-O 1.1

| dcterms | Why |
| --- | --- |
| `dcterms:source` | No general derivation property in RiC-O 1.1. A copy is `rico:isCopyOf`, a draft `rico:isDraftOf`. |
| `dcterms:contributor` | RiC-O records taking part in something through events and activities (`rico:hasOrHadParticipant` connects an Event to a Thing), not as a property of the record. |
| `dcterms:rightsHolder` | No RiC-O 1.1 property. `rico:hasOrHadHolder` is custody, not rights. |
| `dcterms:bibliographicCitation` | No RiC-O property. |
| `dcterms:references` | No RiC-O property. |
| `dcterms:isReferencedBy` | No RiC-O property. |
| `dcterms:requires` | No RiC-O property. |
| `dcterms:isRequiredBy` | No RiC-O property. |
| `dcterms:audience` | No RiC-O property. |
| `dcterms:educationLevel` | No RiC-O property. |
| `dcterms:mediator` | No RiC-O property. |
| `dcterms:instructionalMethod` | No RiC-O property. |

## Taking part

This draft lives in the public repository [openric/spec](https://github.com/openric/spec). Each mapping that needs a decision is best raised as an issue or a pull request against `crosswalks/dcterms-rico.ttl`, so the reasons stay in the history.
