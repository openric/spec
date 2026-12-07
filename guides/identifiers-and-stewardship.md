---
layout: default
title: OpenRiC - Identifiers and who looks after them
description: Who owns the IRIs an OpenRiC system publishes, what keeping them means, what happens on a merge, a withdrawal or a move to a new system, how local records connect to ISNI, ORCID and other registers, and why a shared vocabulary does not make two institutions' agents the same.
kind: current
---

# Identifiers and who looks after them

Linked data rests on one promise: an address, once published, keeps meaning the same thing. Every citation in a thesis, every link from another archive and every harvested copy depends on it. RiC does not keep that promise for you. The institution that publishes the address does, and it has to go on keeping it after the software, the server and possibly the staff have changed.

This guide sets out what the OpenRiC Workspace does to help, as of 7 December 2026 (v0.0.182), and what stays the institution's job.

## Who owns an identifier

**The institution owns its identifiers, not OpenRiC and not the software.** In the Workspace each institution has its own base IRI, set when the institution is created, and every entity it describes gets an IRI under that base:

`{base IRI}/{kind}/{UUID}`, for example `https://archives.example.org/records/01a1f4da-cba3-739d-b65c-eced7038ee1a`

The UUID is minted once and has no meaning, so nothing needs to change when a title, a reference code or an arrangement changes. Reference codes are kept as well, but as identifiers in the description, not as the address.

Choose the base IRI as carefully as a domain name, because it is one. A host name tied to a product, a vendor or a project will outlive its welcome. A name the institution controls for the long term, or a redirect service such as [w3id.org](https://w3id.org/), is safer. OpenRiC is moving its own data identifiers to `https://w3id.org/openric/` for the same reason; everything already published under `ric.theahg.co.za` will keep resolving.

## What the Workspace guarantees

- **An IRI cannot be changed.** The database refuses any update to an entity's IRI.
- **An IRI resolves.** For a unit of description, an authority record or a repository, a browser is sent to its public page and a client asking for JSON-LD gets its RiC-O, both by a 303 redirect. Other kinds of entity resolve to their page for signed-in staff.
- **A merge does not break links.** When two authority records are found to describe one agent and are merged, the one not kept is deprecated, and its IRI says it was merged and points to the one kept.
- **A withdrawal is said, not hidden.** A unit taken out of the catalogue still answers at its address, with when and why it was withdrawn, and where it was merged or replaced if it was, so a harvester knows it existed.

## What the institution must do

**Write a short identifier policy.** It need not be long. It should name who is responsible for the base IRI and its domain, how long the institution commits to keeping addresses resolving, and what happens to the addresses if the institution closes or merges with another. A national archive, a university or a municipality can each answer that; a project grant cannot.

**Plan a move before you need one.** If you leave the Workspace for another system, or move it to a new host, the addresses must still resolve. That means either keeping the base IRI's host name and pointing it at the new system, or putting permanent redirects in place from every old address to the new one. Keep a list of every IRI you have published, so you can check afterwards that each one still answers.

**Keep the domain registered.** Most broken archival links are expired domains, not deleted records.

## Local records and outside registers

An institution's authority record for a person is its own description. Other registers describe the same person: ISNI and ORCID for people, ROR for research organisations, ISIL for repositories, gazetteers for places, and, increasingly, Wikidata. The Workspace lets you record these on an entity as typed identifiers: local, ISIL, previous identifier, barcode, gazetteer identifier, DOI, ORCID iD, ISNI, ROR ID and other.

Where they go on export today:

| Export | Carries the outside identifiers? |
|---|---|
| EAC-CPF | Yes, each with its type |
| EAD 2002 and EAD3, MODS, AtoM CSV | Yes, for units of description |
| RiC-O (JSON-LD, Turtle, RDF/XML) | Yes, since v0.0.182: each as a `rico:Identifier` with its `rico:textualValue` and `rico:hasIdentifierType`, read back on import |

: Where outside identifiers are exported, December 2026

RiC-O matters most here, because it is how other institutions' systems would find that your Jan Smuts and theirs carry the same ISNI. Until v0.0.182 (7 December 2026) the RiC-O export left the outside identifiers out.

## Why shared RiC does not mean shared identity

Two archives can both describe Jan Smuts in impeccable RiC-O and still hold two unconnected descriptions of him. RiC gives them the same vocabulary: both say `rico:Person`, both use `rico:hasCreator`. It gives them nothing that says the two persons are one. Their IRIs differ, because each institution owns its own, and they should.

What connects them is a statement that someone made and can stand behind: a shared ISNI, a link to the same Wikidata item, or an explicit `owl:sameAs` between the two IRIs. Each of those is a judgement about identity, with the same risks as any name match. The [names and dates guide](/guides/names-and-historical-dates.html) explains why a matching name is not enough.

There is no international registry of archival agents that every institution shares. OpenRiC does not provide one and does not plan to. Until one exists, the practical route is to record the outside identifiers you can verify, publish them, and let other systems match on them.

## A short checklist

- Choose a base IRI you can keep for decades, and write down who owns it.
- Never reuse an address for something else.
- Merge and withdraw through the system, so the old addresses say what happened.
- Record the outside identifiers you have checked, with their type.
- Before any migration, plan the redirects.
