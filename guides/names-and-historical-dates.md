---
layout: default
title: OpenRiC - Names and historical dates
description: How to keep a name or a date as the source gives it while making it searchable, how the OpenRiC Workspace records name forms, languages, scripts and uncertain dates, and how to avoid merging people, bodies or places that are not the same.
kind: current
---

# Names and historical dates

A catalogue is only as good as its names and dates, and they are where legacy data suffers most. Variant spellings get "corrected" into one form. A place renamed in 1982 is filed under its new name in records from 1960. "c. 1902" becomes "1902". Two people with the same name become one. Each of these destroys evidence a later reader needed, and none can be undone from the data alone.

The rule underneath this guide is simple: **keep what the source says, and add what you know beside it, never over it.** RiC makes that possible because names and dates are entities of their own, not just text in a field. This guide shows how, using the OpenRiC Workspace as it worked on 7 December 2026 (v0.0.180).

## Dates: as written, as normalised, and how sure

A date in the Workspace has three parts, and you can fill in any of them:

| Part | Example | Exported as |
|---|---|---|
| **As written**, in its language | "omstreeks 1902", "Michaelmas term 1911", "1570-1947" | `rico:expressedDate` |
| **Normalised**, in EDTF | `1902~`, `1911`, `1570/1947` | `rico:normalizedDateValue` |
| **Qualifier** | Circa, Probably, Before, After | `rico:dateQualifier` |

: The three parts of a date

The written form is never replaced. A search uses the normalised value, worked out to its earliest and latest possible day, but a reader always sees what the source said.

The normalised value is the [Extended Date/Time Format](https://www.loc.gov/standards/datetime/) (EDTF, part of ISO 8601-2). The Workspace accepts:

- a year, month or day: `1902`, `1902-03`, `1902-03-15`;
- an interval: `1902/1950`;
- uncertain `?`, approximate `~`, or both `%`: `1902?`, `1902~`;
- unknown digits: `19XX` for some year from 1900 to 1999, `1902-XX` for an unknown month;
- open or unknown ends: `1902/..` (still going), `/1950` (start unknown).

It does not accept EDTF seasons, years beyond four digits, or the more advanced level 2 forms. Those are rarely needed; ask if a description needs one.

**Do not invent precision.** If the source says "early 1900s", write that as the expressed date and normalise it as `190X` or a qualified interval, not as `1902`. If you cannot tell, leave the normalised value empty: an honest gap is better than a confident wrong date.

**Other calendars.** EDTF uses the Gregorian calendar. The Workspace has no calendar conversion. A date given in the Julian calendar, the Islamic calendar or a regnal year is kept as written, and the archivist works out the Gregorian equivalent for the normalised value. Say in the archivist's note how it was worked out, so the next person can check it.

**What a date is of.** Each date says which property it gives: date of creation, of accumulation, of birth, of death, dates of existence, the beginning or end of something, the date of a relation, when a name was used. A unit can have several dates of different kinds. Do not fold a creation date and an accumulation date into one range.

## Names: every form, in its language, with its dates

An entity in the Workspace (a unit, an authority record, a place, a repository) can have any number of names. Each has:

- a **type**: authorised form, parallel form (the same name in another language, as ISAAR(CPF) uses it), standardised form under other rules, other form, historical form, or abbreviated form;
- a **language**, as a BCP 47 tag, which can carry the script: `af`, `en`, `zu`, `ar-Latn`, `ru-Cyrl`;
- whether it is the **original** or a translation;
- optionally, the **dates it was used**, from and to.

In the RiC-O export each name is its own appellation node with its text, its language and the dates it was used (`rico:usedFromDate`, `rico:usedToDate`), so the history of a name survives the move to another system.

### Places that change their names

The capital of Zimbabwe was Salisbury until 18 April 1982, then Harare. In the Workspace it is **one place** with two names: Harare as the authorised form, Salisbury as a historical form used to 1982. A description of records from 1965 can say, in its own text, "Salisbury", and the place it links to is still the one place. Searching for either name finds it.

Do not make a second place for the old name. Do not change "Salisbury" to "Harare" in the transcribed title of a 1965 file either: the title is evidence of what the creator called it.

A boundary change is different. When a municipality absorbs its neighbours, the new area may be a different place, related to the old ones, not just a new name. That is a judgement about the place, not about the name.

### People and bodies in more than one language

South African bodies have often had official names in two languages at once. The University of Pretoria is also the Universiteit van Pretoria. Record one as the authorised form and the other as a **parallel form**, each with its language tag, both marked original. Neither is a translation of the other.

When a body changes its name because it has changed, as when a department is reconstituted with new functions, that is usually a new body succeeding the old one, linked by a succession relation, not a new name on the same record.

### An authority record is not the person

An authority record is your institution's description of a person, family or body. The person existed before the record and does not change when you edit it. The Workspace's RiC-O export keeps the two apart: the agent is a `rico:Person`, `rico:Family` or `rico:CorporateBody`, and the authority record is a separate `rico:Record` that describes it (`rico:describesOrDescribed`), with its own identifier, rules and dates. That matters in three places:

- **Two records may describe one person.** The Workspace's duplicates screen for authority records offers pairs whose names look alike, and a person decides. A merge moves every name and relation to the record kept; the other's address stays and says where it went, so links from outside still work.
- **One record must not describe two people.** Two Maria Bothas in the same parish fifty years apart are two people, however alike the names. When a record turns out to cover two, **Split** makes a second record and moves the names and relations you choose to it.
- **A name in the text is not yet a link.** When the Workspace resolves names in descriptions ("a letter from Maria Botha, daughter of Jan Botha"), it shows the candidates and the evidence around the name, and a person decides. A candidate is found only when its names hold every word of the name, which finds "Botha, Maria" for "Maria Botha", but a match of words is never treated as proof.

Matching by name across institutions is harder still, and RiC by itself does not solve it: two archives that both use RiC can still hold two descriptions of one person without knowing it. The guide on [identifiers](/guides/identifiers-and-stewardship.html) covers what can be done.

## A short checklist

- Transcribe names and dates as the source gives them, in their language and script.
- Add the normalised date beside the written one, and qualify it honestly.
- Give every name a type and a language; mark which is original.
- Keep old names of places and bodies as historical forms with their dates, on the same entity.
- Treat a matching name as a lead, not as identification.
