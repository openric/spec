---
layout: default
title: OpenRiC - Guides
---

<div class="hero">
  <div class="hero-inner">
    <div class="hero-eyebrow">Guides</div>
    <h1>Use OpenRiC, don't just read about it</h1>
    <p class="hero-lede">Practical how-tos for the three public tools in the OpenRiC ecosystem - the viewer you embed, the capture client you paste a key into, and the reference API you POST to.</p>
  </div>
</div>

<div class="surfaces">
  <a class="surface-card" href="getting-started.html">
    <span class="surface-icon">🚀</span>
    <h3>Getting started</h3>
    <p>Zero-to-working in 15 minutes. Read, request a key, write, link, probe, embed, harvest. Start here if OpenRiC is new to you.</p>
  </a>
  <a class="surface-card" href="implement-a-server.html">
    <span class="surface-icon">🛠</span>
    <h3>Implement a server</h3>
    <p>From nothing to a server that passes Core Discovery, with a one-file standard-library example, the JSON Schemas and the conformance probe. No Heratio, no account.</p>
  </a>
  <a class="surface-card" href="evaluate-independently.html">
    <span class="surface-icon">🔍</span>
    <h3>Evaluate OpenRiC independently</h3>
    <p>Test the specification from a signed release alone - checksum, signature, fixtures, a minimal server and the probe - with nothing from Heratio or any AHG server.</p>
  </a>
  <a class="surface-card" href="provenance-custody-and-inference.html">
    <span class="surface-icon">🧭</span>
    <h3>Provenance, custody, and what was inferred</h3>
    <p>Who made the records against who held them, and what a person asserted against what a machine suggested: the RiC-CM relations, how RelaRiC (formerly OpenRiC Workspace) keeps them apart, and the gaps that remain.</p>
  </a>
  <a class="surface-card" href="migration-compatibility.html">
    <span class="surface-icon">📦</span>
    <h3>Migrating legacy description</h3>
    <p>Which EAD, EAC-CPF, EAC-F, AtoM CSV and RiC-O versions RelaRiC reads and writes, how far each is tested, and what is kept, changed, left for a person or lost.</p>
  </a>
  <a class="surface-card" href="names-and-historical-dates.html">
    <span class="surface-icon">📅</span>
    <h3>Names and historical dates</h3>
    <p>Keep names and dates as the source gives them, add the normalised form beside them, and avoid merging people, bodies or places that are not the same.</p>
  </a>
  <a class="surface-card" href="identifiers-and-stewardship.html">
    <span class="surface-icon">🔗</span>
    <h3>Identifiers and who looks after them</h3>
    <p>Who owns the IRIs you publish, what keeping them means through merges and migrations, and why shared RiC does not make two institutions' agents the same.</p>
  </a>
  <a class="surface-card" href="privacy-and-publication.html">
    <span class="surface-icon">🔒</span>
    <h3>What is published, and what a graph can give away</h3>
    <p>Where RelaRiC draws the line between staff and public, which disclosure paths are covered by tests and which are not, and what to check before publishing personal information.</p>
  </a>
  <a class="surface-card" href="viewer.html">
    <span class="surface-icon">🗺</span>
    <h3>Viewer guide</h3>
    <p>Embed <code>@openric/viewer</code> in your own page, in any framework or none, driving any OpenRiC-conformant server.</p>
  </a>
  <a class="surface-card" href="capture.html">
    <span class="surface-icon">✍</span>
    <h3>Capture guide</h3>
    <p>Walkthrough of <a href="https://capture.openric.org">capture.openric.org</a> - connect to a server, mint a key, create entities, link relations.</p>
  </a>
  <a class="surface-card" href="api.html">
    <span class="surface-icon">🔌</span>
    <h3>API client guide</h3>
    <p>How to call <code>/api/ric/v1/*</code> from <code>curl</code>, Python, JavaScript, or any HTTP-speaking tool. Auth, pagination, errors.</p>
  </a>
  <a class="surface-card" href="triplestore-choice.html">
    <span class="surface-icon">🗄</span>
    <h3>Choosing a triplestore</h3>
    <p>Fuseki (the reference), Oxigraph, GraphDB, Virtuoso, QLever, and friends. Scale bands, performance notes, when to migrate. OpenRiC is triplestore-agnostic.</p>
  </a>
</div>

## Before you dive in

If you haven't yet, the two-page orientation pieces are [**Home**](../) (what OpenRiC is + live status) and [**Architecture**](../architecture.html) (where the four public deployments fit and how they talk to each other). Read those first if you're new.

For evidence that the contract works - an end-to-end use case, one example of every RiC-O type, and labels saying which examples are demonstration data - see [**Proof of implementation**](../proof.html). Live figures are on [**current status**](../status/).

## Reference material, not step-by-step

These guides assume you want to *do something*. Reference material for each endpoint or primitive lives in the [Spec](../spec/):

- Full endpoint catalog: [Viewing API](../spec/viewing-api.html)
- JSON-LD shapes / property tables: [Mapping](../spec/mapping.html)
- Viewer rendering model: [Graph Primitives](../spec/graph-primitives.html)
- Conformance testing: [Conformance](../spec/conformance.html)
