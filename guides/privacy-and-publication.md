---
layout: default
title: OpenRiC - What is published, and what a graph can give away
description: Where the OpenRiC Workspace draws the line between the private catalogue and the public graph, which disclosure paths are covered by tests and which are not, and what an institution should check before it publishes personal information as linked data.
kind: current
---

# What is published, and what a graph can give away

Closing a file has always been simple: the file stays in the strongroom and its description says it is closed. A graph makes it harder. A closed personnel file may be hidden, but if the published record of a disciplinary hearing links to the person, and the person's authority record lists their posts, a reader can assemble what the file would have told them without opening it. Linked data is built to make connections easy, and that includes the ones you did not mean to publish.

This guide says where the OpenRiC Workspace draws the line, which ways round it are covered by tests, and which are not. It was checked against the Workspace code and test suite on 7 December 2026 (v0.0.182). It is not legal advice; an institution's obligations under POPIA, PAIA, GDPR or its own archival law are its own to assess.

## Two catalogues, not one

The Workspace keeps one store but answers two audiences.

**Staff** see what their role allows, including drafts, closed records, embargoed files and the notes nobody else sees.

**The public** sees only what is published. Everything that leaves the Workspace for the public goes through one gate: the public catalogue, the RiC-O API, OAI-PMH, IIIF, the SPARQL endpoint, the dataset dump, the changelog and the search. A value reaches the public only if:

- the entity is published and not deleted;
- no embargo covers it, or an exception opens it;
- the public role may read it, its repository, and the units above it, with a denial at any level winning;
- for terms and labels with a community protocol, the protocol allows it;
- for a field redacted for the public, the redacted form is what is shown.

The SPARQL endpoint's triple store is filled from the same gate, so a draft never enters it.

Files follow the same line. The public can receive a published record's access copy, never its preservation master.

## What the gate does to links

A relation is only as public as both of its ends. When the Workspace writes a published entity, it leaves out:

- a relation to an entity the public may not read: the closed file is not named, and neither is its IRI;
- a relation nobody has accepted yet;
- a unit inside or beside it that is not published, in the hierarchy and in the order of a record set;
- evidence for a relation that the public may not read;
- in a provenance chain, the name of an owner whose authority record is not published (the step stays, with an unnamed agent), or the whole chain, if its overview is marked not public;
- the name of a rights holder whose authority record is not published.

## What is covered by tests

These are run on every change, and the build fails if one does.

| Disclosure path | Covered by |
|---|---|
| A visitor opening an unpublished or embargoed record by its address, in the catalogue, the API, OAI-PMH and IIIF | the public access matrix |
| Any list, search, autocomplete, dataset, changelog, OAI-PMH harvest or IIIF collection naming an unpublished or embargoed record, by title, ID or IRI | the public access matrix |
| An unpublished unit appearing in the hierarchy, a record set's order, or a rule's list of what it regulates | the API and graph profile tests |
| A relation to a closed entity, from both ends: a published record linked to an unpublished person, and a published person linked to an unpublished record, in the record, the agent and the graph | the relations scenario test (since v0.0.182) |
| The SPARQL store holding anything not published | the SPARQL sync test |
| Search by meaning ("ways in") naming an unpublished record | the search by meaning test |
| The SQL that decides public lists giving a different answer from the per-entity check, over every rule above | a test that compares the two |
| Embargoes by type, with exceptions for an account, a role or an IP range | the embargo tests |
| A field redacted for the public appearing unredacted anywhere the public reads it | the privacy screening tests |
| Another institution's catalogue, API keys, share links, IIIF tokens, caches or background jobs reaching this institution's data | the access matrix and adversarial tests |

: Disclosure paths with automated tests, December 2026

The staff access matrix tries every signed-in route that names an object in its address, as an administrator of another institution, and expects a refusal. It does not yet reach every route: 91 are listed as not covered because the test does not yet build the object they name. The list may only shrink.

## What is not covered

We have not shown that every indirect path is closed. In particular:

- **Counts.** A published fonds may reveal how many units it holds, or a facet how many records carry a term, in a way that betrays closed material. Some list totals are tested to exclude unpublished units; counts in general are not.
- **What the text says.** A published description can name a person whose own authority record is closed. The privacy scanner finds personal information by pattern, such as a South African identity number, and can hold files until they are scanned, but it does not understand prose, and it cannot know that a named person is someone whose details must stay closed.
- **Combination.** Several published facts, each harmless, can together identify someone: a rare post, a small place, a date. No test can rule this out; it needs a person's judgement about the collection.
- **Copies elsewhere.** Anything harvested before it was closed stays in the harvester's copy. Withdrawing it from the Workspace does not withdraw it from the world.

The adversarial tests in the table are a first set, written at the request of an outside audit on 8 November 2026; they are not a substitute for an independent security test. Until there is one, the claim is the one above: the paths in the table are tested, and the paths in this list are not.

## The demonstration

workspace.openric.org holds seeded test data, not an institution's records. Do not load real personal information into it, and do not take its behaviour as a review of your own collection.

## Before you publish personal information

- Decide, as policy, what kinds of record and person are published, and when access to a closed category opens.
- Publish authority records of living people only where you have a basis to, and check what their relations will show.
- Use embargoes with end dates rather than leaving records unpublished indefinitely, so the decision is recorded and revisited.
- Before publishing a closed series's neighbours, look at the published graph around it as a stranger would.
- Remember that publishing is close to irreversible. Harvesters keep copies.
