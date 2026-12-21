---
layout: default
title: RelaRiC features
description: What RelaRiC does today, area by area, as released up to version 1.8.0.
permalink: /application/features/
kind: current
---

# RelaRiC features

<p class="callout"><strong>Version 1.8.0, released 21 December 2026.</strong> This page lists what RelaRiC (formerly OpenRiC Workspace) does, up to version 1.8.0, which runs at <a href="https://demo.relaric.com/discover">demo.relaric.com</a>. It lists only what is built and released; what is still to come is in the <a href="https://github.com/openric/relaric/blob/main/ROADMAP.md">roadmap</a>, and why each part works as it does is under <a href="{{ '/application/decisions/' | relative_url }}">decisions and assumptions</a>.</p>

Much of RelaRiC copies what Heratio and AtoM-based systems already do, field for field, and rebuilds it on the RiC model. Where it departs from them, the decisions page says so.

## The data model

- Units of description, authority records (people, families and corporate bodies), repositories, places, activities, functions and rules are RiC entities, each with a persistent IRI that resolves.
- Every relation is held through assertions that record who said it, on what evidence, with what certainty, and whether it is accepted, proposed or disputed. Relation types are data, each with its RiC-O class, property and inverse.
- The attributes and relations of RiC-CM 1.0.1 by name: a letter's sender, addressee, author and reply; drafts and constituents; what a file was migrated into; notes on authenticity and integrity; carrier extent; and demographic groups, family, representation and mandate types from the institution's own vocabularies. Two relations between dates are left out, because RelaRiC keeps a date as a value and not as an entity.
- A unit has one parent, where it is arranged, and may also be in other record sets, each membership a `rico:Proxy` with its own order.
- Dates, names, identifiers and places are entities of their own, with their dates of use; a name may be an authorised, parallel, standardised, other, historical or abbreviated form, and every title is published as its own `rico:Title`.
- Vocabularies are the institution's own SKOS schemes, never fixed lists in code, and every field can show, by a switch, the RiC-O term it is kept or exported as, or that RiC-O has none.
- Single sign-on with the institution's own accounts by OpenID Connect (Microsoft Entra ID, Google Workspace, Keycloak), and two-factor sign-in with an authenticator app under the institution's policy.
- Every action on a file kept as a PREMIS event, formats identified against PRONOM, and preservation metadata exported as PREMIS 3.0.
- AI through the AHG AI gateway only, off until switched on, its every answer a proposal for review and every call a signed receipt in a chained log; printed pages read by a vision model checked against Tesseract; names found in descriptions and transcripts, summaries of pages, and condition read from pictures, each proposed for review; names resolved to authority records and places by ranked evidence, every decision kept as it was seen; descriptions translated by machine into 21 languages for review; and the interface worded by each institution in its own words; search by meaning as well as by the words, widened by the institution's vocabularies, with grounding for questions and ways into the public collection by theme, place, person, kind and decade; and repatriation claims with their dialogue, a shared record for the claimant, community knowledge and a virtual return; registers of heritage at risk, shared across the federation, and of displaced heritage; and the languages of the collection with their glossaries and transcriptions, and research leads a model finds and a curator publishes; and subjects suggested by Annif for review.
- A Dropdown manager in which an institution words, orders and defaults the lists its forms offer, and adds its own terms to the open ones, without changing them for anyone else.
- Display profiles by level of description for the public catalogue, browse settings for the institution and each account, and the browse list printed or downloaded as CSV.
- DOIs for published units of description, registered at DataCite with the institution's own account and resolving to their persistent IRIs, minted by hand, in batches or on publishing.
- A Help Center of 73 guides, searchable to the section, with help for the screen in hand, a system map and a system breakdown.
- The institution's own public site: static pages in each language, articles with their files, related articles and comments, and landing pages built of blocks from what is published, the default one the catalogue's home; and each user's own dashboards. Nine ready pages (about, contact, team, privacy, data protection, terms, cookies, copyright, data governance) start from a general text the institution makes its own, and a footer links them.
- The published RiC-O open to SPARQL queries, and explored without writing SPARQL in Sparnatural; ResourceSync lists of what is published and what changed.
- Published records exported to Europeana in EDM, and loans between member institutions with their figures.
- Federation governed by trust levels, peers discovered by their protocol, vocabularies synchronised with peers, a public network directory and requests to join.
- OAI-PMH harvest of other repositories into draft descriptions, a union catalogue of member institutions, and DSpace and Alma searched beside other peers.
- Federated search of other catalogues (other institutions here, other RelaRiC installations, Heratio), each answer signed and verified, sharing only what is published.
- OAIS information packages (SIP, AIP, DIP) as BagIt bags, SWORD deposit for Archivematica's DIP upload, and Archivematica transfers followed to their AIP.
- Masters normalised into preservation masters and access copies, migration plans with a second person's approval, the object store replicated on a schedule, and rights in PREMIS.
- Files kept in an OCFL 1.1 storage root, one object per instantiation, readable by any OCFL tool without RelaRiC.
- Fixity checked on a schedule, every check kept as a PREMIS event and every changed or missing file kept open until it is resolved; the installation's health as a page and as Prometheus metrics.
- A hash-chained, signed audit log covers every change, and its chain can be verified; descriptions and authority records keep a version history that can be compared and restored.
- Duplicate authority records and places can be merged; the merged IRI leads to the one kept, and a deleted entity answers that it is gone, with its successor.

## Description and publication

- RiC-native forms, with ISAD(G), ISAAR(CPF), ISDIAH, DACS, RAD, Dublin Core and MODS layouts kept as labelled compatibility views.
- A hierarchy tree beside every unit, inventories, finding aids and print views.
- Review and publication per value and per language, publish gates, and publish readiness.
- The institution's own fields on its entities, and form templates that show only the fields a kind of work needs, exported and imported as JSON between installations.
- Duplicate descriptions found by rules, compared and merged.
- A dashboard of the work waiting as staff home, status badges and a summary at the top of each record, and a footer and catalogue colour each institution sets on the web.
- An interface in full in English, Afrikaans, Dutch, French, German, Portuguese and Spanish, with other languages of Southern Africa in part. Dutch, French, German, Portuguese and Spanish were translated by machine, with the ICA's and AtoM's own terms where they exist, and have not been read by a native speaker; in those five, names in pick lists stay in English. The others are taken from PSIS's and Heratio's translations; an institution chooses in its settings which languages it offers, and each user keeps their own.

## Archival management

- Accessions after the CAAIS profile: intake, checklists, appraisal, valuation, containers, rights and deaccessions, each accession exported as an activity with its donor taking part.
- Donor agreements with their rights, restrictions, reminders and documents.
- Provenance and custody history, each step an activity affecting the record.
- Condition reports on a unit of description or one of its carriers: who examined it and when, its condition, the damage found and where, the treatment advised, photographs, and the date of the next check; earlier reports are kept, and a list shows what is due for a check and what is at risk. For staff only, never public or exported.
- Workflows and tasks: steps, claiming from the pool, assignment, teams by role, queues, service levels with warnings and escalation, and bulk operations.
- Rights: RightsStatements.org, Creative Commons, copyright status, PREMIS grants, and Local Contexts Traditional Knowledge and Biocultural Labels, shown in the catalogue and carried in every export.
- Embargoes on records and their files, with exceptions, warnings before they end and review dates.
- A community's consent to a record, granted, refused or withdrawn, with warnings before it ends; once it no longer stands the record is withheld by an embargo until consent is recorded again.
- Retention schedules and disposal classes, reviews, a disposal workflow with separation of duties, and destruction that keeps the description as evidence and issues a certificate that verifies.
- Records management: a file plan whose nodes may be the institution's functions and activities, each record placed in one; file plans imported from spreadsheets, folder listings and EAD; e-mail captured from .eml and Outlook .msg files and declared as records; classification rules; record declaration that keeps a declared record from deletion outside its disposal; vital records; compliance assessments against ISO 15489, ISO 16175, MoReq2010, DoD 5015.2, ISO 30300 and ISO 23081.
- POPIA governance: Information Officers, the processing register, impact assessments, consent, data subject and PAIA requests, complaints and security compromises; scanning records for personal information, redaction for the public, and screening before files are released.
- Security clearance: levels, compartments and clearances; records classified, the classification holding for what is inside them, reviewed and declassified on their dates; access above one's clearance asked for and granted for hours; checked wherever a record or its files are read.
- Jurisdiction packs, each switched on in the settings: transfers to the National Archives and Records Service of South Africa packaged with EAD3, master files and METS; export permits under the National Heritage Resources Act s.32; the National Archives of Zimbabwe's closures, protected records, research permits, records schedules and transfers; Zimbabwe's Cyber and Data Protection Act in the privacy registers, with data controller licences.

## Digital objects

- Files attached as instantiations, with checksums, derived copies, fixity checks, extracted text, embedded metadata, alternative text and watermarks.
- Viewers for images, PDF, sound, video and 3D models; sound and video get viewing copies the public can play, and their length is read at upload; WebVTT caption tracks play with them and appear in the IIIF manifest.
- 3D models kept as they came (GLB, glTF, OBJ, STL, PLY, USDZ), each given a GLB viewing copy and a picture, and viewed in the catalogue in their own colours.
- IIIF Presentation 3 manifests and collections, curated collections, Change Discovery, Content State, Content Search over transcripts, and the Authorization Flow for files available on request.

## Discovery and search

- A public catalogue that needs no sign-in, with full-text search and facets, pages for every kind of entity, and the relationship graph around each in 2D or 3D, also given as a list for screen readers and keyboards. Each kind of entity has its own shape, colour and icon, drawn as a solid in 3D. Light runs along each relation from its subject to its object, busy entities glow, and the movement can be paused; it starts still where a reader's system asks for less motion. The graph shows the records that share a creator, repository, place or date, and each entity has a menu to open, expand or centre on it.
- Contextual lenses, the first implementation of the [CDKR framework](/cdkr/): a saved question that starts from chosen entities, follows chosen relations up to three steps, and counts only the relations its maker allows. It can be limited to a period or a place. The result shows as a graph, a table, a timeline, a map or an inventory, says what each relation rests on, and holds only what its reader may see. A lens is private, shared with the institution, or public; public ones are linked from the catalogue's home page and offered above the results of a search that names them. Experimental: off until an installation names the module.
- An imported finding aid kept as evidence: it becomes a record of its own with its file and checksum, later editions stand beside earlier ones, and what each says of a unit is shown next to the current description. Staff may take its wording as a draft.
- A lens result frozen to be cited: it gets a persistent address, stays as it was found, and is cited in APA, Chicago, MLA, BibTeX, RIS, CSL-JSON or EndNote. It gives nobody a right to read: it is checked each time against what its reader may see that day. A withdrawn one says only when and why. A research project's replication pack holds those its analysis names.
- A search that finds nothing shows the closest titles, said to be close matches, and a search may be a regular expression, under a time limit; both see only what the words would.
- Staff search with saved searches and statistics.
- An assistant in the catalogue that answers from published records only and cites them, and one for staff over what they may read and the help guides (AI, off until switched on). It refuses questions that try to change it, and the public one has a daily limit the institution sets.
- A graph explorer over what is published, usable by keyboard alone, whose names link to their pages and which says when nothing answers a question.
- Search totals and facets count only what the reader may read.
- Usage statistics that keep no visitor's address.
- Access requests for restricted material, and email delivery that stops writing to addresses that bounced.

## Exchange

- Vendors and the work sent to them: conservation, digitisation, binding and other services, with each record's condition before and after, insurance and valuation checked before records leave, and the documents filed.
- Import and export of EAD 2002, EAD3 and AtoM's CSV, with dry runs and reconciliation; spreadsheets with their columns mapped and mappings kept, ZIPs with the files their rows name, grid entry, undo, and every import as a BagIt bag.
- Every imported file checked against its own standard: EAD, EAC-CPF and EAC-F against their published schemas, RiC-O against the OpenRiC rules and the terms of RiC-O 1.1, and spreadsheets for their headings and rows. Each problem is listed with its place, and none stops an import.
- Watched folders, an FTP or SFTP drop among them, that take in tables, BagIt bags and scans with their sidecars, and a scan API for capture stations.
- Labels for records and containers, with Code 128 and QR codes drawn by RelaRiC.
- EAC-CPF and EAC-F, one file or a ZIP of files, each export saying what it leaves out.
- Offline catalogues: everything published, a repository, a unit and what is inside it, or the clipboard, as a ZIP with a viewer that opens with no server.
- Export to Dublin Core, MODS and METS.
- RiC-O import and export (JSON-LD, Turtle, RDF/XML) in which every relation leaves and comes back, with its certainty, source and description, and a report of what an export does not carry.

## OpenRiC

- A public read API that declares the Core Discovery, Export-Only, Portability, Governance, Authority & Context, Graph Traversal, Digital Object Linkage and Provenance & Event profiles, each tested against the specification's pinned schemas and SHACL shapes.
- An agent's ISAAR(CPF) control area published as its authority record, a `rico:Record` of the documentary form Authority record, resulting from the activity of describing the agent, with the ICA's documentary form term, each source, its creator and its dates.
- OAI-PMH, a dataset descriptor that names the vocabularies its data uses and what the OpenRiC extension adds where RiC-O 1.1 stops, a change feed, and deprecated IRIs that say what replaced them.
- An OpenAPI 3.1 description, read-only GraphQL, and places within a box or radius as GeoJSON.
- Webhooks that tell another system what changed, signed and retried; sitemaps and an Atom feed of what was published.
- API keys with scopes, limits and expiry; proposals made through the API wait for an archivist to review them.

## Reports

- Reports on holdings, publication, completeness and data quality, downloadable as CSV.
- A report builder with sections, templates, versions, schedules and share links, exporting to CSV, Excel, PDF and Word.

## Research services

- Researcher registration and the reading room: rooms, seats, equipment, bookings, retrieval queues, call slips and walk-ins.
- Reproductions, a shop with PayFast, favourites, feedback and share links.
- Citations in six styles, bibliographies with BibTeX and RIS, and saved searches with alerts.
- The researcher's own workspace: collections, annotations, notebooks, a research diary and shared research workspaces, and submissions to the institution.
- Research projects with teams, milestones and outputs; reasoning tools (claims and evidence, hypotheses, contradictions, decisions); timelines, maps and field alerts; writing, review and publication studios.
- Funding and grant applications, data management plans exported as RDA maDMP, ethics approvals, signs of impact from OpenAlex and Crossref, replication packs as RO-Crate, DOIs registered at DataCite with the institution's own account, and ORCID sign-in.
- Lectures and training courses with assessments and certificates anyone can check, quotas, notices by e-mail or in a digest, an inbox for quick capture, and rights policies that narrow who may use a record's files.

## Security and operations

- Roles and permissions per entity, where a denial wins, and accounts that never act on another institution's records.
- A Content-Security-Policy on every page, a security.txt, outbound calls to public addresses only, and crafted archives and XML refused.
- A Theme menu on every page: automatic, light or dark.
- A test that tries every address naming an object as another institution's administrator and as an account with no role, run on every build.
- A deployment check of the configuration before every release, and a deploy that refuses a release unless every CI job passed on its exact commit and its tag is signed.
- An error log for operators: every fault met on a page, in a background job or a scheduled command, kept and counted until it is resolved, its open count shown on the Operations page and in the monitoring figures.
- Every outside program (converters, format identification, text extraction) run under limits of time, memory and file size, and on a server without outside network.
- Accessibility checked against WCAG 2.2 AA on seventeen public and staff pages, and the demonstration's main steps by keyboard alone, on every release.
- Experimental modules off until an installation names them; what is supported is listed with why.
- A register of the AI an institution uses, with each use's risk class and life cycle.
- The public catalogue's lists decided and paged in the database, tested at 100,000 units of description.
- An install on Ubuntu 24.04 from the git clone in one command, and an install in Docker beside PostgreSQL 16 with pgvector.
- A backup of the database, the OCFL store, the audit signing key, `.env` and the branding with their digests, and a restore that fails unless the audit chain, the object store and every file's digest verify and the counts match; the restore drill passed on 9 November 2026, and CI builds, starts and backs up the Docker install on every release.
- A public demonstration that shows its account on the sign-in page, keeps the account from being changed, and is put back every second Sunday to a fixed baseline.

## What it does not do yet

Still to come in the [roadmap](https://github.com/openric/relaric/blob/main/ROADMAP.md) are drag and drop in the tree, editing many descriptions in a grid, and content credentials (C2PA). It covers archives only.
