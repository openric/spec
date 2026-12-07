---
layout: default
title: OpenRiC - What it is ready for, and what it is not
description: A plain statement of what the OpenRiC specification, the reference service and the OpenRiC Workspace have been tested to do, what has not been tested, which Workspace features are switched off or parked, and how an institution can decide whether to evaluate, pilot or deploy.
permalink: /status/limitations/
---

# What OpenRiC is ready for, and what it is not

Four claims get run together when people talk about any RiC implementation, ours included. That a system **follows the standard**. That it **passes conformance checks**. That the **software is mature**. That it is **fit to hold an archive's records**. They are different claims, they need different evidence, and a system can make the first two honestly while the last two are still open. This page takes them one at a time.

It was written on 7 December 2026 against specification v0.61.13 (released 4 December 2026) and OpenRiC Workspace v0.0.182. Live figures for the reference service are on [current status](/status/).

## Three things called OpenRiC

**The specification** is the contract: how RiC-O 1.1 is served over HTTP, in profiles that a server declares and a probe tests. It is free to implement and published under CC BY 4.0.

**The reference service** at ric.theahg.co.za shows the specification working. It reads from a database it shares with Heratio, AHG's GLAM platform, and that database holds demonstration data and is reset every night ([known issue K-9](/spec/known-issues.html)). It is not a product and does not keep anyone's records.

**The OpenRiC Workspace** is a separate application for archives starting fresh: description, accessions, rights, preservation and the rest, stored natively as RiC. It has its own database and shares nothing with Heratio at run time. The demonstration at workspace.openric.org holds seeded test data, not an institution's records.

A result for one of the three says nothing about the other two.

## The specification

Version 0.61.13 is a pre-1.0 draft. It defines 12 profiles: seven normative, five still drafts (SPARQL Access, Governance, Portability, Inferred-Provenance and Graph Grounding). A draft profile can change shape between releases.

Three things that a 1.0 needs are not yet in place:

- **No outside technical review.** Everything has been written and checked inside one organisation ([K-1](/spec/known-issues.html)).
- **No independent implementation.** The reference service and the Workspace both come from us, so neither counts ([K-6](/spec/known-issues.html)).
- **No institutional data in the fixtures.** All of them are synthetic ([K-7](/spec/known-issues.html)).

New features are frozen across the specification, the service and the Workspace while we harden what exists. Releases until the freeze lifts are corrections, security and conformance work only.

## What a pass means

The conformance probe calls the endpoints a profile requires and checks the shape of every answer: status codes, types, required fields, links, the JSON Schemas and the SHACL shapes. A pass means the server answered in the shape the profile defines. It does not mean the archival description is correct, that the mapping choices are sound, that writes work (the probe is read-only unless given a key), or that two systems can exchange data with each other. [Current status](/status/#what-a-pass-proves-and-what-it-does-not) says the same in more detail.

OpenRiC does not certify anyone, and nothing here is a claim of "100% RiC compliance". RiC-CM and RiC-O leave many choices to the institution, and no test can check those.

## The reference service

The daily probe snapshot of 4 December 2026 (service v0.18.20, probe revision 08fe4dd) passed six profiles in full. Round-Trip Editing passed with one check skipped, because the daily run cannot write. Provenance & Event failed four checks: its demonstration activities have no dates. The service does not declare that profile, and the dates will not be made up to pass it ([K-10](/spec/known-issues.html)).

## The Workspace

### Conformance

The Workspace declares eight profiles at full conformance against specification 0.61.13: Core Discovery, Export-Only, Portability, Governance, Authority & Context, Graph Traversal, Digital Object Linkage and Provenance & Event.

We ran the probe from the specification's own repository (revision 5fa8817) against workspace.openric.org on 7 December 2026, read-only and with the JSON Schema and SHACL checks switched on. No check failed in any of the eight. Five checks were skipped, and none of the skips is hidden in a pass:

| Profile | Result | Skipped, and why |
|---|---|---|
| Core Discovery | 28 pass | none |
| Export-Only | 18 pass | none |
| Portability | 3 pass | none |
| Governance | 3 pass | none |
| Authority & Context | 9 pass, 1 skipped | `/places/flat`, an optional convenience endpoint, is not provided |
| Graph Traversal | 7 pass, 1 skipped | `/relation-types` is not provided |
| Digital Object Linkage | 7 pass | none |
| Provenance & Event | 8 pass, 3 skipped | the sample read had no production or accumulation activity, and one check needs a graph walk the probe does not do |

: Probe of the Workspace demonstration, 7 December 2026

That run is a single manual one. The daily probe runs against the reference service only, not the Workspace. What guards the Workspace every day is its own test suite: on every change, CI checks every kind of RiC-O it publishes against the specification's SHACL shapes (pinned at 0.61.0) and fails the build if the validator is missing.

The Workspace does not declare Inferred-Provenance or Round-Trip Editing. Its export of machine-suggested relations carries the profile's terms only when the model gave a confidence score; see [provenance, custody and inference](/guides/provenance-custody-and-inference.html#what-is-not-yet-right).

### Switched off, or waiting on someone else

Some features are built but off until an institution switches them on and supplies what they need:

- **AI help** (suggested subjects, names and relations, the chatbot) is off until the institution switches it on. Suggested subjects, names and relations are proposals for a person to review, and a relation nobody has accepted is never published.
- **DOIs** need the institution's own DataCite account, and the help says to start on DataCite's test service.
- **WhatsApp notices to staff** are off until the institution switches them on, and depend on message templates that Meta approves in advance.

**Parked:** the GLAM domain modules, for museum, library and gallery description, are out of scope for now. Only 3D models were built.

### Scale

A capacity test on 9 November 2026 loaded 100,000 units of description, 10,000 authority records and 26,149 relations. Public pages failed at that size until v0.0.146 moved the check of what the public may read into the database; after that they held. The staff side still makes the same check one record at a time, and a staff record page took 18 seconds at 100,000 units. That is the largest known limit for a big collection today. The full report is in the Workspace repository at `docs/capacity/2026-11-capacity.md`.

### What has not happened yet

No institution keeps its records in the Workspace in production. There has been no pilot with real records, so backup and restore have been drilled only on demonstration data. Its accessibility is checked on every release with axe-core at WCAG 2.2 AA, keyboard tests and a reflow test at 320 pixels, and it has a public accessibility statement. It has not had a full audit with people who use assistive technology.

## Evaluate, pilot or deploy

| If you want to | Our view today |
|---|---|
| Learn RiC, or see it working | Go ahead. The [free courses](/learn.html), the [entity reference](/learn/entities/) and both demonstrations exist for this. |
| Evaluate the specification or build your own server | Go ahead, and please tell us what breaks. The [independent evaluation guide](/guides/evaluate-independently.html) needs nothing from AHG. |
| Pilot the Workspace with real records | Talk to us first. Run it beside your existing system, not in place of it, and keep your current system as the record of truth until the pilot ends. |
| Make the Workspace your only system of record | Not yet. That needs a pilot, an outside review and the staff-side performance work above. |

: Readiness by purpose, December 2026

If any statement here is out of date or wrong, please [open an issue](https://github.com/openric/spec/issues).
