---
title: Contextual lenses (CDKR)
category: The model
order: 9
summary: What a contextual lens is, how to try one in Relaric, how to read its result, and what it does not do yet. A research proposal, not part of the OpenRiC specification.
---

A contextual lens is a saved question about how things are connected. Who led this society, under which rules, and what records did it leave? The lens keeps where to start, which relations to follow and how far, so the question can be asked again later, by you or by someone else.

The idea comes from [CDKR](/cdkr/), a research proposal. It is **not part of the OpenRiC specification**: no profile asks for it, and the reference API does not offer it. One application has built a first, partial version, [Relaric](/application/) (formerly OpenRiC Workspace).

## Try one

1. Open the [public lenses](https://workspace.openric.org/discover/lenses) in Relaric. No account is needed. You also reach them from **Contextual lenses (CDKR)** on the catalogue's home page, or by searching for a word in a lens's title, such as "choral". The demonstration is put back every night, so the list can change or be empty.
2. Choose a lens. It shows its result as a graph, as a table that a screen reader can follow, as a timeline, as a map, or as an inventory of the records it selected, to read or print.
3. In the table, read the last column. It says what each relation rests on: documented or inferred, accepted or disputed, with its source where one was recorded.

A [two-minute video](/cdkr/#a-lens-in-two-minutes) shows a lens being made. Making one needs an account; a Relaric installation that has lenses switched on carries the full guide in its own Help Center.

## Cite a result

A lens asks its question again each time, so its answer can change. To cite one answer, somebody with an account freezes the result. It then has an address of its own and stays as it was found that day. Frozen results offered to the public are listed below the public lenses, each with its citation for a reference manager.

A frozen result copies no description. If something in it is closed to you later, the page says so and shows none of it. If the institution withdraws the result, its address says when and why.

## Read the result with care

- **"Complete within what you may read"** means no limit stopped the search. It does not mean that nothing else exists: records may be closed to you, and the page does not say so.
- **Two people can get different results** from the same lens, because each sees only what they may read.
- **A lens finds only what somebody recorded.** A missing relation may be a gap in the description, not a fact about the past.
- **A lens for a period or a place says what it could not tell.** Many descriptions have no date or place. The result counts them, and says whether they were kept or left out.
- **A selection is not a record set.** Records brought together by a lens stay in the fonds they belong to.

## What is not there yet

Lenses and their results cannot yet be exchanged between systems. The terms for describing a lens are still to be agreed in [openric/spec#84](https://github.com/openric/spec/issues/84). Nobody has tested yet whether lenses help researchers more than a good saved search.

## Next

- [CDKR for archivists](/cdkr/for-archivists.html) - the idea in the terms of arrangement and description
- [The paper](/cdkr/paper.html) - the argument, the first implementation and its limits
- [SPARQL queries](/help/sparql/) - asking your own questions of RiC data
