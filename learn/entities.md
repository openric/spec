---
layout: default
title: The RiC-CM entities, one by one
description: All 19 entities of RiC-CM 1.0.1 in one place - the official definition, a plain explanation, where each sits in the model, the attributes it declares and inherits, its relations and the RiC-O 1.1 properties for them, with a CSV download.
permalink: /learn/entities/
---

{%- assign cm = site.data.ric_cm -%}
{%- assign notes = site.data.ric_cm_notes -%}

# The RiC-CM entities, one by one

This page covers every entity in [RiC-CM {{ cm.version }}]({{ cm.source }}), the conceptual model of Records in Contexts, with a plain explanation of each. All {{ cm.entity_count }} are here, in the model's own order. For each you will find:

- what it is,
- when to use it,
- where it sits in the model,
- the attributes it declares and inherits,
- the relations it takes part in, and the RiC-O 1.1 properties that express them.

Two kinds of text sit side by side here, and they are kept apart on purpose. **Definitions, codes, attributes and relations are RiC-CM's**, quoted from the standard and generated from it, never retyped. RiC-CM is published by the ICA Expert Group on Archival Description under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). **The "In plain words" notes are OpenRiC's**, written to help, and have not yet been reviewed by archivists outside the project. Where the two seem to disagree, RiC-CM is right; please [tell us](https://github.com/openric/spec/issues).

**Download:** [all 19 entities as CSV]({{ '/learn/ric-cm-1.0.1-entities.csv' | relative_url }}) (one row per entity, made from the same data as this page).

## Three structures that are easy to confuse

| Structure | What it shows | Example |
|---|---|---|
| **The entity tree** (this page) | Which entity is a kind of which, and so what it inherits | Record is a kind of Record Resource, which is a kind of Thing |
| **Archival arrangement** | How a holding is organised: fonds, series, file, item | A series sits inside a fonds. Both are Record Sets, joined by a relation, not by inheritance |
| **The context graph** | How records connect to agents, activities, places, rules and dates | A letter has a creator (an Agent) and results from an Activity |

: The entity tree, arrangement and the context graph

Fonds, series, file and item are not RiC-CM entities. They are kinds of Record Set or Record, said with Record Set Type, and arranged with relations such as *has or had part*.

## The entity tree

<nav aria-label="RiC-CM entity tree" markdown="0">
{%- assign root = cm.entities | where: "code", "RiC-E01" | first %}
<ul>
  <li><a href="#ric-e01">{{ root.name }}</a> <small>{{ root.code }}</small>{% include ric-cm-tree.html parent="RiC-E01" %}</li>
</ul>
</nav>

**A to Z:** {% assign az = cm.entities | sort: "name" %}{% for e in az %}[{{ e.name }}](#{{ e.code | downcase }}){% unless forloop.last %} · {% endunless %}{% endfor %}

## The entities

{% for e in cm.entities %}
{%- assign n = notes[e.code] -%}
<section id="{{ e.code | downcase }}" markdown="1">

### {{ e.name }} <small>{{ e.code }}</small>

{% if e.parent %}{% assign p = cm.entities | where: "code", e.parent | first %}A kind of **[{{ p.name }}](#{{ p.code | downcase }})**.{% else %}The root of the model.{% endif %}{% if e.children.size > 0 %} Its kinds: {% for c in e.children %}{% assign k = cm.entities | where: "code", c | first %}[{{ k.name }}](#{{ c | downcase }}){% unless forloop.last %}, {% endunless %}{% endfor %}.{% endif %}

> {{ e.definition }}
> <small>RiC-CM {{ cm.version }}, definition of {{ e.code }}</small>

{% if n %}**In plain words.** {{ n.plain }}

**When to use it.** {{ n.use }}

**Not to be confused with.** {{ n.avoid }}
{% endif %}
**Its own attributes:** {% if e.attributes_declared.size > 0 %}{% for a in e.attributes_declared %}{{ a.name }} <small>{{ a.code }}</small>{% unless forloop.last %}, {% endunless %}{% endfor %}{% else %}none; everything it has is inherited.{% endif %}
{% for g in e.attributes_inherited %}
**From {{ g.from_name }}:** {% for a in g.attributes %}{{ a.name }}{% unless forloop.last %}, {% endunless %}{% endfor %}
{%- endfor %}
{% if e.code == "RiC-E03" %}
<small>* RiC-CM marks attributes that describe all or some members of the set rather than the set itself with an asterisk, and those that describe both with a plus sign.</small>
{% endif %}
{% if e.relations_declared.size > 0 %}
<details markdown="1">
<summary>Relations RiC-CM names for {{ e.name }} ({{ e.relations_declared.size }})</summary>

| Relation | From | To | RiC-O 1.1 |
|---|---|---|---|
{% for rc in e.relations_declared %}{% assign r = cm.relations | where: "code", rc | first %}| [{{ r.name }}]({{ r.url }}) <small>{{ r.code }}</small> | {{ r.domain_text }} | {{ r.range_text }} | {% for x in r.rico %}{% if x.direction == "as named" %}`{{ x.property }}`{% endif %}{% endfor %} |
{% endfor %}
</details>
{% else %}
**Relations:** none named for {{ e.name }} itself; it takes part in the relations of the entities above it.
{% endif %}
{%- assign inh = 0 -%}{%- for g in e.relations_inherited -%}{%- assign inh = inh | plus: g.relations.size -%}{%- endfor -%}
{% if inh > 0 %}It also takes part in {% for g in e.relations_inherited %}the {{ g.relations.size }} relations of [{{ g.from_name }}](#{{ g.from | downcase }}){% unless forloop.last %} and {% endunless %}{% endfor %}.{% endif %}

[{{ e.name }} in the model navigator]({{ e.url }}){% if n.workspace %} · Seen in practice: [{{ n.workspace.label }}]({{ n.workspace.url }}){% endif %}

</section>
{% endfor %}

## Relation codes in the reference service

The reference service keeps each relation under a short code, such as `has_creator`. A code is OpenRiC's shorthand, not an ICA name. The table shows, for each code, the RiC-O 1.1 property the service sends and the RiC-CM relation that RiC-O says the property expresses.

| Service code | RiC-O 1.1 property sent | RiC-CM relation |
|---|---|---|
{% for a in cm.aliases %}| `{{ a.alias }}` | `{{ a.predicate }}` | {% if a.ric_cm %}{{ a.ric_cm_name }} <small>{{ a.ric_cm }}</small>{% else %}{{ a.status }}{% endif %} |
{% endfor %}

: Reference service relation codes, RiC-O and RiC-CM

Two codes have no RiC-CM relation of their own:

- `has_provenance` sends `rico:hasOrganicOrFunctionalProvenance`. That is RiC-O's broader property, which also covers an activity as a source. RiC-CM's *has provenance* (RiC-R026) is `rico:hasOrganicProvenance` in RiC-O, and a server that means only an agent can send that instead.
- `is_equivalent_to` sends `rico:isEquivalentTo`, a RiC-O property with no RiC-CM counterpart.

The [carrier and content type values](/spec/known-issues.html) on instantiations are a separate, open question (known issue K-13).

## How this page is made, and what it does not claim

The data comes from the RiC-CM {{ cm.version }} PDF by [`bin/extract-ric-cm.py`](https://github.com/openric/spec/blob/main/bin/extract-ric-cm.py). The script reads:

- the definitions;
- each entity's "is a kind of" note;
- the attribute tables in section 4. An entity's *own* attributes are those its parent's table lacks;
- the relation templates in section 5.

The RiC-O properties come from RiC-O 1.1's own record of which RiC-CM relation each property expresses. The script stops if the counts do not reconcile.

What the checks found:

{% for x in cm.notes %}- {{ x }}
{% endfor %}- The [model navigator]({{ cm.navigator }}) is drawn from RiC-O 1.1, not from RiC-CM's attribute tables, so it shows fewer attributes. For Record it lists none of its own and 7 inherited, where RiC-CM gives 1 and 16. When they differ, this page follows RiC-CM.

This page explains the model. It is not a test of conformance. It does not say that any system, OpenRiC's included, uses every entity or attribute; for that, see the [baseline and conformance page](/ric-baseline.html) and the [current status](/status/).
