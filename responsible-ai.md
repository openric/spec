---
layout: default
title: OpenRiC and the AI4LAM principles for responsible AI
description: How OpenRiC, the specification and RelaRiC built on it, stands against the AI4LAM Statement of Principles and Best Practices for Responsible AI Use in Libraries, Archives, and Museums (version 1.0, December 2026). What is done today and what is direction.
permalink: /responsible-ai/
kind: current
---

# OpenRiC and the AI4LAM principles for responsible AI

On 16 December 2026 AI4LAM published its *Statement of Principles and Best Practices for Responsible AI Use in Libraries, Archives, and Museums*, version 1.0. It was written by Brandon Patterson (University of Utah), Jessica Chapel (Boston Public Library), Jonathan Manton and Summer Shetenhelm (Yale Library), with input from the AI4LAM community, and is published under CC BY 4.0 ([doi:10.5281/zenodo.25305635](https://doi.org/10.5281/zenodo.25305635)). Its twelve principles sit under three headings: Trust, Agency and Sustainability.

The statement starts from a point worth repeating: it "does not presume that AI should be adopted", and the first question is whether AI is the right tool at all. OpenRiC agrees. The specification needs no AI, and the [Workspace](/application/) ships with every AI feature off until an institution switches it on.

This page says where OpenRiC stands against the principles that touch it most closely. It separates what is built today from what is direction, and it is not an endorsement by AI4LAM or its authors.

## Labelling what a machine said (principle 3, transparency)

Principle 3 asks institutions to "clearly document and label all AI-generated or AI-enhanced content", with the extent of human review, and to keep reproducible documentation of AI-enhanced processes.

In the specification this is the draft [Inferred-Provenance profile](/spec/profiles/inferred-provenance.html) (0.65.0, open for comment). Its rule is that machine inference must never be indistinguishable from documented fact: a machine-made entity or relation carries `openricx:assertionStatus "inferred"` and a PROV-O generation activity associated with the model, with a receipt id and, where the model gave one, its confidence. An entity or relation without the marker is not thereby proved true; a server should state every assertion's origin (model, person, import or unknown). Because the marker travels inside the RiC-O data, it survives export and reaches whoever reuses the description.

RelaRiC (formerly OpenRiC Workspace) does this today. What a model says is never written straight into a description; it becomes a proposal in a review queue, where a person accepts, corrects or rejects it. Every call to a model is kept as a receipt in a chained, signed log of inferences. When a machine-proposed relation is exported as RiC-O, it carries `prov:wasGeneratedBy` with the model named as a `prov:SoftwareAgent`, the time, `openricx:inferenceReceipt` and, once a person has accepted it, `openricx:humanConfirmed`.

## Human review and correction (principle 2, accountability)

Principle 2 says human review must stay central and that users and staff should be able to flag errors. In RelaRiC, human review is not optional: there is no path by which a model's output becomes description without a person accepting it. Answers from its assistant carry a "Report this answer as wrong" link, and flagged answers go to staff for review. RelaRiC also keeps a register of the AI an institution uses, with each use's risk class and life cycle.

## Shared standards and reuse (principles 8 and 11)

Principle 8 asks that AI-integrated tools be "modular and built on shared standards", with outputs "structured for sharing". Principle 11 asks that AI outputs be "structured for long-term preservation and reuse", and prefers open-source models, standards-based infrastructure and collectively governed tools.

An AI-derived assertion in OpenRiC is not a separate file or a vendor's format. It is an ordinary RiC-O statement with PROV-O provenance beside it, so it moves through the same JSON-LD, Turtle and RDF/XML exports as the rest of the description and can be checked against the published SHACL shapes. The specification, the reference service and RelaRiC are all open source (AGPL-3.0 for the code, CC BY 4.0 for the specification).

## What is direction, not fact

- The Inferred-Provenance profile is a draft. The reference service at ric.openric.org does not yet emit its markers; RelaRiC does.
- OpenRiC is maintained by one organisation today. Principle 11's "collectively governed tools" is a direction for it, not a description of it; the [governance](/governance.html) page sets out the roadmap from a single maintainer to more stewards.
- The statement's other principles (community, equity of access, environmental impact, labour, fiscal responsibility) are mostly about institutional choices that a data specification cannot make. An installation of RelaRiC reaches models only through one configured AI gateway, which is where an institution decides which models it uses and where they run.
