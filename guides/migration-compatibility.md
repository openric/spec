---
layout: default
title: OpenRiC - Migrating legacy description, and what survives
description: Which EAD, EAC-CPF, EAC-F, AtoM CSV and RiC-O versions the OpenRiC Workspace reads and writes, how far each is tested, how each kind of legacy link is resolved, and what is kept, changed, left for a person or lost, with documented examples.
kind: current
---

# Migrating legacy description, and what survives

Moving a catalogue into RiC is not a file conversion. Legacy description links things in at least five different ways, and each needs its own handling: an identifier both sides share, a name typed the same way twice, a story told in a history note, the nesting of a finding aid, and a relation stated once in each of two records. A converter can do the first and the fourth on its own. The second and the fifth need care. The third needs a person.

This guide says which formats the OpenRiC Workspace reads and writes, at which versions, how far each is tested, and what happens to meaning on the way in. Everything here was checked against the Workspace code and test suite on 7 December 2026 (Workspace v0.0.180). It is about the Workspace; the reference service has no import.

## Status words

| Word | Meaning here |
|---|---|
| **Supported** | Read and written, checked by automated tests on every change, including against the format's published schema where one is bundled |
| **Partial** | Works, but one direction or one kind of source is not tested, as the row says |
| **Not tested** | No test covers it; it may work, and we do not claim it does |
| **Unsupported** | Not read or not written |

: What the status words mean

## Formats and versions

| Format | Version | Read | Write | Status | Notes |
|---|---|---|---|---|---|
| EAD | 2002, W3C schema release 20210412 | Yes | Yes | Supported | Export is valid against the schema. Import is tested with the Workspace's own exports, an Archives nationales finding aid and a US-style finding aid with no namespace. |
| EAD | EAD3 1.1.1 | Yes | Yes | Partial | Export is valid against the schema. Import is tested with the Workspace's own exports only; EAD3 from other systems is not tested. |
| EAD | any later version | No | No | Unsupported | Not read or written. A file that only renames elements may still partly read, because elements are found by local name, but nothing is promised. |
| EAC-CPF | 2010 (revised) | Yes | Yes | Partial | An authority record reads back unchanged, relations the right way round. The export is not checked against the EAC-CPF schema in the tests. EAC-CPF from other systems is not tested. |
| EAC-CPF | any later version | No | No | Unsupported | |
| EAC-F | 1.0.0, in the EAS release of July 2026 | Yes | Yes | Supported | Export is valid against the EAS schema; an activity reads back unchanged. EAC-F from other systems is not tested. |
| AtoM CSV | ISAD(G), ISAAR(CPF) and ISDIAH import templates | Yes | ISAD(G) only | Supported | Translation rows are read as translations. A ZIP can carry the digital objects a row names. |
| RiC-O | 1.1, as JSON-LD, Turtle or RDF/XML | Yes | Yes | Partial | What the Workspace exports reads back unchanged in all three serialisations. Graphs from other RiC-O tools are read by the same terms but are not tested. |
| Dublin Core, MODS 3.8 | | No | Yes | Supported | Export is valid against the schemas. |
| EDM, METS, PREMIS | | No | Yes | Not tested | Written for exchange and preservation, not for migration. Not checked against their schemas in the tests. |

: Formats the Workspace reads and writes, December 2026

We make no claim about later EAD or EAC-CPF versions. When one is published and stable, adding it will be a planned piece of work with its own tests.

## The ICA standards

ISAD(G), ISAAR(CPF), ISDIAH and ISDF are conceptual standards, not file formats, so the question is how each element maps to RiC. ICA-EGAD's draft [RiC Application Guidelines (RiC-AG) 0.1](https://ica-egad.github.io/RiC-AG/index.html) give crosswalks for all four, and OpenRiC follows them where they exist. Our [RiC-AG disposition table](/audit/ric-ag-disposition.html) goes through all 107 elements of their crosswalk one by one. As of specification v0.61.1, 71 map to RiC-O, 4 more map to a broader RiC-O property, 20 need the OpenRiC extension and 12 are unresolved. It has not yet been reviewed outside the project. The [mapping specification](/spec/mapping.html) has the property for each.

In the Workspace an ISDF function is stored as an activity marked as a function, with EAC-F as its file format. Through the API it is served as the specification's interim class `openricx:Function`, where RiC-AG maps ISDF to `rico:Activity`; the disposition table records the difference. An ISDIAH institution is a Repository, and an ISAAR(CPF) authority record is an Agent of the right kind.

## How each kind of legacy link is resolved

| Legacy link | Example | What the import does | Who decides |
|---|---|---|---|
| **A stable identifier** | an IRI, or the same `legacyId` imported before from the same source | Matched to the existing entity and updated, never duplicated | Automatic |
| **Nesting** | `<c01>` series holding `<c02>` files in EAD | Kept as the hierarchy, each level a unit under its parent | Automatic |
| **A name** | `<persname>Smith, John</persname>` with no identifier | Only if you ask for it: linked to the one entity with exactly that authorised name. Two with the name are reported as ambiguous and not linked. With none, a new entity is made where you allowed it, otherwise the link is left out and listed | A person, in the dry run report |
| **A relation stated on both sides** | two EAC-CPF records each naming the other | Made once, not twice. Tested with records the Workspace exported; EAC-CPF from other systems, which may name the relation differently on each side, is not tested | Automatic, then a person checks |
| **A narrative mention** | "succeeded the Department of Native Affairs in 1958" in a history note | Kept as text in the note. No relation is made from it | A person, after import |

: Five kinds of legacy link and how the Workspace treats each

Two rules sit over all of these. First, every relation an import makes is **proposed**, not accepted: it waits for a person to accept it, and until then it is not published. Second, a name match is never an identification. Two "J. Smith"s in two systems are two names until someone with the sources says they are one person; the [guide on provenance and inference](/guides/provenance-custody-and-inference.html) explains how that judgement is recorded.

## Seeing what was lost

Every import starts as a **dry run**. The Workspace performs the whole import inside a transaction and rolls it back, so the report shows what the real import would do. It is not an estimate. The report lists every element or column the import did not read, every value it could not take as given, and every link it could not make, with the reason.

Every export does the same the other way. It compares what it wrote with what the unit holds and lists what the format could not carry. The list can miss a short value that happens to appear elsewhere in the output, but it never lists something that was carried.

## Documented examples

These come from the Workspace's test suite, so they are rerun on every change.

**A US-style EAD 2002 finding aid with no namespace.** A collection-level finding aid with a series and a file, a family as creator, a person, a place and a genre as access points, a box, and a link to an image.

- *Kept:* the three levels and their titles, the identifier, the extent, the scope note with its paragraphs, and the date as written.
- *Changed:* the normalised date `19020101/19501231` becomes `1902/1950`; the family and the person become Agents of those kinds, because EAD's element says which kind; the box becomes a container record.
- *Left for a person:* the genre "Diaries" is a new documentary form type, and the report says so.
- *Lost:* the `<dao>` link to the image is listed as left out. Images come in through a ZIP with a CSV instead.

**An Archives nationales finding aid.** The reference code only as a typed `unitid`, a date interval written with spaces around the slash, and trades indexed as occupations.

- *Kept:* the reference code `MC/ET/XII`, once and not twice.
- *Changed:* `1570-01-01 / 1947-12-31` becomes `1570/1947`, since it runs from the first day of one year to the last of another; the trade *serrurier* becomes a subject the unit is about, because in the Workspace occupation types are for people.

**Against the Archives nationales RiC-O Converter 3.0.0.** The tests give the same unit to the Workspace and to the converter, and fail on any difference that is not a recorded choice. There are 13 such choices. Two examples: the Workspace keeps each date in a date range with its type, because a unit can have several dates, where the converter writes one beginning and end date; and the converter makes an instantiation for every unit, where the Workspace records only the carriers the institution holds.

## Before you migrate

- Import repositories first, then authority records, then descriptions, all under the same source name, so descriptions find their holders and creators by key, not by name.
- Read the dry run report in full before committing. The "left out" and "ambiguous" lines are where meaning is lost.
- Plan time for accepting the proposed relations. On a large migration that review is the work, not a formality.
- Keep the legacy system and its exports until the review is done. On a re-import an empty field never removes a value, and the units already there are matched by key, so you can fix the source and import again.
