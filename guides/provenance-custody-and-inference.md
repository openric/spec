---
layout: default
title: OpenRiC - Provenance, custody, and what was inferred
description: How OpenRiC and the Workspace keep apart who made records, who held them, what a person asserted and what a machine suggested, with the RiC-CM relations and RiC-O properties for each, and the gaps that remain.
kind: current
---

# Provenance, custody, and what was inferred

Two pairs of ideas get mixed up in almost every migration we have seen. The first is **provenance against custody**: who created or brought together a body of records, as against who held, owned or managed it afterwards. The second is **assertion against inference**: a link a person stated, with a basis they can point to, as against one a machine suggested. Both pairs matter for the same reason. A researcher, a court or an access-to-information officer has to be able to tell, from the data alone, which is which.

This guide sets out how RiC-CM separates them, how the OpenRiC Workspace records them, what reaches the public export, and where the current implementation falls short. Everything here was checked against the Workspace code on 7 December 2026.

## Provenance is not custody

Take the letterbooks of a town clerk's office. The Town Clerk's office created them between 1903 and 1961. The municipality kept them in its strongroom. In 1978 they went to the provincial archives repository, and in 1995 they were moved to a new building under the same repository. Four agents have touched those volumes, and only one of them is their provenance.

RiC-CM keeps these as separate relations:

| What you want to say | RiC-CM relation | RiC-O 1.1 property |
|---|---|---|
| The office made the records | has creator (RiC-R027) | `rico:hasCreator` |
| An agent brought the records together as a body | has accumulator (RiC-R028) | `rico:hasAccumulator` |
| The agent whose activity the records come from | has provenance (RiC-R026) | `rico:hasOrganicProvenance` |
| An agent held the records, then or now | is or was holder of (RiC-R039) | `rico:hasOrHadHolder` |
| An agent owned them | is or was owner of (RiC-R037) | `rico:hasOrHadOwner` |
| An agent managed them without holding them | is or was manager of (RiC-R038) | `rico:hasOrHadManager` |
| An agent holds the copyright | is or was holder of intellectual property rights of (RiC-R040) | `rico:hasOrHadIntellectualPropertyRightsHolder` |

: Provenance and custody relations in RiC-CM 1.0.1 and RiC-O 1.1

The provincial archives is a holder, not a creator, however long it has had the letterbooks. A donor who handed over a family's papers is an owner who transferred them; the family is still their provenance. Mixing the two is the commonest error in ISAD(G) data, because ISAD(G) put the creator's name in 3.2.1 and the custodial story in free text under 3.2.3 and 3.2.4, and many systems flattened both into one "creator" field on import.

The "or was" in the custody relations is doing real work. Provenance is fixed by how the records came into being; custody changes. Holders come and go, and each holding has dates. Record the dates on the relation, not in a note.

The entity reference has the full text of each relation: [has provenance and the rest of the Agent relations](/learn/entities/#ric-e07).

### How the Workspace records it

Creation, accumulation, holding, ownership and management are five separate relation types in the Workspace. Each is exported with its own RiC-O class and property: a creation as `rico:CreationRelation` and `rico:hasCreator`, a holding as `rico:RecordResourceHoldingRelation` and `rico:isOrWasHolderOf` from the agent's side, and so on. A creation is never written as a holding.

Custody history has a second home as well. Each unit of description can carry a **provenance chain** (the same feature Heratio calls provenance): an ordered list of steps, each a transfer of a given type (gift, sale, bequest, deposit, loan, confiscation, restitution and some forty others, from a vocabulary), with the owner and the start and end dates. When a description is made from an accession, its chain starts from the accession's donor and repository. In the export each step is a `rico:Activity`, linked from the unit by `rico:isOrWasAffectedBy`, with the owner as `rico:hasOrHadParticipant` and each end a `rico:Date` with its qualifier.

Two rules decide how much of that chain the public sees:

- the chain's overview can be marked not public, and then no step is exported;
- an owner whose authority record is not published is written as an unnamed `rico:Agent`. A private seller can be part of the chain without being named to the world.

The current repository is exported as `rico:hasOrHadHolder` on every unit.

Despite the chain's name, it describes custody, not provenance in the RiC-CM sense. The Workspace does not write `rico:hasOrganicProvenance`. It writes the creation and accumulation relations, which RiC-O treats as narrower forms of provenance.

### The reference service

The reference service at ric.theahg.co.za keeps relations under short codes. Its `has_provenance` code sends `rico:hasOrganicOrFunctionalProvenance`, RiC-O's broader property, which also allows an activity as the source of the records. If you mean only an agent, `rico:hasOrganicProvenance` is the exact match for RiC-CM's *has provenance*. The [relation code table](/learn/entities/#relation-codes-in-the-reference-service) lists every code.

## Assertion is not inference

A relation in the Workspace is not a bare fact. It has one or more **assertions**, and each assertion records:

| Field | Values | What it means |
|---|---|---|
| Origin | Account, Import, Model | A signed-in person, an import from another system, or a machine model such as a suggestion service |
| Status | Proposed, Accepted, Rejected | Proposed waits for a person to review it |
| Basis | free text, with its language | Why the person or system says so |
| Asserted at, reviewed by, reviewed at | date-time, user | Who decided, and when |
| Supersedes | another assertion | A change of mind is a new assertion, not an edit |

: What each relation assertion records in the Workspace

From its current assertions a relation gets a **standing**:

- **accepted** when some accept it and none reject it;
- **disputed** when some accept and some reject;
- **proposed** when only proposals wait for review;
- **rejected** otherwise.

Only accepted and disputed relations reach the public export. A model's suggestion that nobody has reviewed is never published, so it cannot leak into a harvester or the SPARQL endpoint. A disputed relation is exported with `rico:relationCertainty "disputed"`, so a disagreement between two archivists stays visible rather than being flattened into a fact.

A relation that a model asserted carries `prov:wasGeneratedBy`: a `prov:Activity`, associated with the model as a `prov:SoftwareAgent`, with the time it ended. A relation with no such statement was asserted by a person or an import. This is the asymmetry at the heart of the [Inferred-Provenance profile](/spec/profiles/inferred-provenance.html): the presence of a provenance block marks inference, and its absence marks asserted fact. A server must never put the block on human-asserted data, because that would turn the signal upside down.

### Certainty is a separate thing

Each relation can also carry a **certainty**: Certain, Probable or Possible. This is the archivist's own judgement of the evidence, exported as `rico:relationCertainty`. It says nothing about who made the link. A person can record a link as Possible because the only evidence is a pencilled note on a file cover; a model's suggestion, once a person accepts it, can be Certain.

The evidence itself goes in two places. **Source of information** is free text, exported as `rico:relationSource`. **Evidence** links the relation to other units of description that support it, exported as `rico:isEvidencedBy`, but only those the public may read.

### Reading the export

If you harvest from a Workspace or another OpenRiC server:

- a relation without `prov:wasGeneratedBy` was asserted by a person or imported;
- a relation with it came from a model, and a person has accepted it, or it would not have been published;
- `rico:relationCertainty "disputed"` means people disagree, and you should read both sides before relying on it;
- `"possible"` or `"probable"` is the describer's own caution, not a sign of machine involvement, and "uncertain" is not the same as "unchecked": a Possible link has been looked at by a person, who judged the evidence weak;
- all of this sits on the relation node, not on the direct property beside it (see item 5 below).

## What is not yet right

We would rather list these than have you find them.

1. **The Workspace's inferred relations do not carry every term the profile requires.** The Workspace does not declare the profile, but its help describes its export as following it. The [Inferred-Provenance profile](/spec/profiles/inferred-provenance.html#3-required-export-terms) says a machine-asserted edge must export `openricx:assertionStatus "inferred"`, `openricx:confidence` and `openricx:inferenceReceipt`, as well as `prov:wasGeneratedBy`. The Workspace writes only `prov:wasGeneratedBy`, and it stores no confidence score with an assertion. The guarantee in section 2 still holds, because the provenance block is there or absent as it should be, but the marker, the score and the receipt are missing.
2. **A person's acceptance is not exported.** Once someone accepts a model's suggestion, the Workspace knows who and when, but the export does not say so. The profile's optional `openricx:humanConfirmed` would carry it.
3. **The Workspace does not write `rico:hasOrganicProvenance`.** Creation and accumulation cover most cases. A consumer that queries only for organic provenance will find nothing.
4. **The reference service's `has_provenance` code sends the broader property**, as described above.

5. **An uncertain link still gives a plain one.** For every accepted or disputed relation the Workspace writes the direct property, such as `rico:hasCreator`, on the record, and the certainty, the dispute and the model's provenance only on the separate relation node. A consumer that reads only the direct properties, as most SPARQL queries and reasoners do, sees a disputed or Possible creator as a plain creator. Until this changes, read the relation node (`rico:thingIsSourceOfRelation`) before relying on a link.

Items 1, 2 and 5 are defects in the Workspace's export, to be fixed as conformance work. Item 4 waits on a decision, because changing what an existing code sends changes data that clients already hold.

## Further reading

- [The RiC-CM entities, one by one](/learn/entities/): the definitions of Agent, Record Set and the relations above.
- [Inferred-Provenance profile](/spec/profiles/inferred-provenance.html) and [Provenance & Event profile](/spec/profiles/provenance-event.html).
- [Worked examples](/worked-examples.html), including the Smuts funeral scrapbook.
