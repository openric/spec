---
layout: default
title: OpenRiC Extension Ontology 1.10.0
description: Version 1.10.0 of the OpenRiC extension ontology (openricx:), the release identified by the version IRI https://openric.org/ns/ext/v1.10.0.
permalink: /ns/ext/v1.10.0/
kind: spec
---

# OpenRiC Extension Ontology, version 1.10.0

**Version IRI:** `https://openric.org/ns/ext/v1.10.0` · **Released:** 2026-12-22 · **Specification:** v0.64.0

The current release. Its Turtle is [`/ns/ext/v1.ttl`](/ns/ext/v1.ttl); the copy fixed at this release is in the specification repository at the `v0.64.0` tag. It adds the terms of a contextual lens ([CDKR](/cdkr/), Document 02; [openric/spec#84](https://github.com/openric/spec/issues/84)): the classes `openricx:Lens`, `openricx:LensExecution` (a `prov:Activity`) and `openricx:LensResult` (a `prov:Entity`), and the properties `openricx:lensRevision`, `openricx:definitionGrammar`, `openricx:selects`, `openricx:includesAsContext`, `openricx:assertionKind` and `openricx:reviewStatus`, with the [lens assertion kind](/vocab/lens-assertion-kind.html) and [lens review status](/vocab/lens-review-status.html) vocabularies and the [definition grammar](/schemas/lens-definition-2.schema.json). [1.9.0](/ns/ext/v1.9.0/) is the release before it.

The terms themselves do not change IRI between versions: every term is `https://openric.org/ns/ext/v1#<name>`. The [ontology page](/ns/ext/v1.html) lists them, with the version history.
