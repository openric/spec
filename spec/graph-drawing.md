---
layout: default
title: Drawing a RiC graph - shapes, colours, lines and icons
---

# Drawing a RiC graph

**Status:** Informative. Added on 18 December 2026.

**The aim: one universal set of graph shapes and icons for RiC.** OpenRiC proposes these shapes, colours, line styles and icons as a common visual language for every graph of Records in Contexts, whoever builds the software: archives, vendors and researchers alike. A person should be a hexagon and a repository an octagon in every RiC graph, as a road sign means the same thing in every town. We invite every RiC implementer to adopt it and to [tell us](/review/) where it does not fit their records.

This page is a drawing convention, not a conformance requirement. A server is conformant however its graphs look. The convention exists so that someone who has learnt one OpenRiC graph can read the next one, whichever software drew it. [RelaRiC](https://www.relaric.com) (formerly OpenRiC Workspace) follows it, and so does Heratio apart from the holder's octagon, and [@openric/viewer](https://github.com/openric/viewer) carries it as code (`SHAPES`, `getShape`, `COLORS`). [Graph Primitives](graph-primitives.html) defines what a subgraph contains; this page is about how to draw it.

## 1. Rules

1. **Shape and colour by RiC-O class.** Every node has a shape as well as a colour, taken from the table below by its `type`. A reader who cannot tell the colours apart can still tell the kinds apart ([WCAG 2.2](https://www.w3.org/TR/WCAG22/) success criterion 1.4.1, Use of Color).
2. **Colour is never the only signal.** The shape, the label and the key carry the kind too.
3. **A key is always shown**, naming each shape and colour that appears in the drawing.
4. **Lines are named.** A relation stated in the description is a solid line with an arrow, labelled with the relation's name.
5. **Derived links are dashed.** A link the software draws because two records share something (a creator, a holder, a place or a date), rather than because a description states it, is a dashed, faint line with no arrow. A reader should never mistake it for a stated relation.
6. **The entity in focus is larger** than the others.
7. **A picture for everyone.** Where the drawing needs JavaScript, the same graph is also available as a static picture or a list, with the same shapes and line styles.

## 2. Shapes and colours

Colours are given for a dark ground (RelaRiC draws on `#0f2328`, Heratio on `#1a1a2e`) with white labels.

| Drawing | RiC-O class | Shape | Colour | Icon (Phosphor, Fill weight) |
|---|---|---|---|---|
| <a href="../assets/graph-icons/record-set.svg"><img src="../assets/graph-icons/record-set.svg" alt="Record set" width="48" height="48" style="max-width:none"></a> | `rico:RecordSet` | round rectangle | `#4ecdc4` | `archive` |
| <a href="../assets/graph-icons/record.svg"><img src="../assets/graph-icons/record.svg" alt="Record" width="48" height="48" style="max-width:none"></a> | `rico:Record` | round rectangle | `#45b7d1` | `file-text` |
| <a href="../assets/graph-icons/record-part.svg"><img src="../assets/graph-icons/record-part.svg" alt="Record part" width="48" height="48" style="max-width:none"></a> | `rico:RecordPart` | round rectangle | `#96ceb4` | `file` |
| <a href="../assets/graph-icons/instantiation.svg"><img src="../assets/graph-icons/instantiation.svg" alt="Instantiation" width="48" height="48" style="max-width:none"></a> | `rico:Instantiation` | round rectangle | `#17a2b8` | `image` |
| <a href="../assets/graph-icons/person.svg"><img src="../assets/graph-icons/person.svg" alt="Person" width="48" height="48" style="max-width:none"></a> | `rico:Person` | hexagon | `#dc3545` | `user-circle` |
| <a href="../assets/graph-icons/family.svg"><img src="../assets/graph-icons/family.svg" alt="Family" width="48" height="48" style="max-width:none"></a> | `rico:Family` | hexagon | `#e83e8c` | `users-three` |
| <a href="../assets/graph-icons/corporate-body.svg"><img src="../assets/graph-icons/corporate-body.svg" alt="Corporate body" width="48" height="48" style="max-width:none"></a> | `rico:CorporateBody` | ellipse | `#ffc107` | `buildings` |
| <a href="../assets/graph-icons/repository.svg"><img src="../assets/graph-icons/repository.svg" alt="Repository, the holder" width="48" height="48" style="max-width:none"></a> | a corporate body in the holder role (`openric:role = "repository"`) | octagon | `#ffc107` | `bank` |
| <a href="../assets/graph-icons/place.svg"><img src="../assets/graph-icons/place.svg" alt="Place" width="48" height="48" style="max-width:none"></a> | `rico:Place` | pentagon | `#fd7e14` | `map-pin` |
| <a href="../assets/graph-icons/date.svg"><img src="../assets/graph-icons/date.svg" alt="Date" width="48" height="48" style="max-width:none"></a> | `rico:Date`, `rico:DateRange`, `rico:SingleDate` | diamond | `#74b816` | `calendar-blank` |
| <a href="../assets/graph-icons/activity.svg"><img src="../assets/graph-icons/activity.svg" alt="Activity" width="48" height="48" style="max-width:none"></a> | `rico:Activity` and its kinds: production, accumulation, custody, transfer, publication, reproduction | triangle | `#6f42c1`; accumulation `#5f27cd`; custody, transfer, publication and reproduction `#7d5fff` | `pen-nib` |
| <a href="../assets/graph-icons/rule.svg"><img src="../assets/graph-icons/rule.svg" alt="Rule" width="48" height="48" style="max-width:none"></a> | `rico:Rule` | barrel | `#8e44ad` | `scales` |
| <a href="../assets/graph-icons/mechanism.svg"><img src="../assets/graph-icons/mechanism.svg" alt="Mechanism" width="48" height="48" style="max-width:none"></a> | `rico:Mechanism` | barrel | `#e74c3c` | `wrench` |
| <a href="../assets/graph-icons/function.svg"><img src="../assets/graph-icons/function.svg" alt="Function" width="48" height="48" style="max-width:none"></a> | `openricx:Function` | barrel | `#6c757d` | `briefcase` |
| <a href="../assets/graph-icons/concept.svg"><img src="../assets/graph-icons/concept.svg" alt="Concept or other thing" width="48" height="48" style="max-width:none"></a> | `rico:Thing`, `rico:Concept`, `rico:DocumentaryFormType`, `rico:CarrierType`, `rico:ContentType` | tag | `#20c997` | `tag` |
| <a href="../assets/graph-icons/other.svg"><img src="../assets/graph-icons/other.svg" alt="Anything else" width="48" height="48" style="max-width:none"></a> | anything else | ellipse | `#6c757d` | none |

**The holder.** A repository is not a class of its own in RiC-O: it is a corporate body that holds records. Where a server marks that role ([Graph Primitives §5](graph-primitives.html)), a viewer draws it as an octagon, so the keeper of a record stands out from the bodies that made it.

**Contrast.** Against the dark ground, most colours reach the 3:1 that WCAG 2.2 asks of graphical objects (success criterion 1.4.11). The activity purples (`#6f42c1`, `#5f27cd`) and the rule purple (`#8e44ad`) do not, at 2.1 to 2.8:1. For those kinds the shape and the label carry the meaning, which is one reason the shapes are part of the convention. A viewer on a light ground should check every colour again.

## 3. Lines

| Line | Style | Arrow | Label |
|---|---|---|---|
| A relation stated in a description | solid | yes, towards the target | the relation's name, e.g. *is or was held by* |
| A derived "shares its context" link | dashed, `#9ca3af`, about 75% opacity | no | optional, what is shared |

Light may run along a stated relation, in 2D or 3D; [section 6](#6-movement) says how.

## 4. Three dimensions

A 3D viewer keeps the same colours and turns each shape into a solid: round rectangle into a box, hexagon into a hexagonal prism, octagon into an octagonal prism, pentagon into a pentagonal prism, diamond into an octahedron, triangle into a three-sided cone, barrel into a barrel, tag into a dodecahedron, and ellipse and anything else into a sphere. The entity in focus is larger, with white edges; derived links stay dashed. @openric/viewer draws these from 0.6.0, after Heratio's RiC explorer.

## 5. Icons

The icon set is [Phosphor](https://phosphoricons.com), in its Fill weight (MIT licence, so no credit is needed on screen). Dr Johan Pieterse chose it on 18 December 2026 from six open sets compared side by side, because one even set covers every RiC kind: a profile for a person, three figures for a family, an archive box for a record set, a bank for the repository, a pen nib for an activity, scales for a rule. The [table above](#2-shapes-and-colours) shows the icon for each kind in its shape. Each drawing there is an SVG file of its own: select it to open or save it. The icons in them are Phosphor's; keep its [licence](../assets/graph-icons/phosphor-LICENSE.txt) with any copies.

An icon sits inside the shape, never in place of it: the shape and colour still carry the kind for anyone who cannot see the icon. On the light fills (the yellows, the record teals, the date green and the place orange) the icon is drawn dark, `#0f2328`; on the others, white, so that it keeps 3:1 contrast. Icons are optional for a viewer, but a viewer that shows them uses these.

Icons help most where one class covers things a reader wants told apart, for instance a museum object and an archival file, which are both records in RiC-O; a viewer may then pick a more specific Phosphor icon for the record's form, as long as its shape stays the record's.

## 6. Movement

*Optional. Added on 21 December 2026.* A still graph follows this convention in full. A viewer may bring a graph to life with movement, which helps a reader see which way a relation runs. One that does keeps to these points:

1. **Light runs from subject to object.** A small light travels along a stated relation, from its subject to its object, the way the arrow points.
2. **No light on a dashed line.** A derived link states no relation, so nothing runs along it.
3. **The reader can stop it.** A visible button pauses and restarts all movement, the slow turning of a 3D view included ([WCAG 2.2](https://www.w3.org/TR/WCAG22/) success criterion 2.2.2, Pause, Stop, Hide).
4. **It starts still for those who ask for less motion**, that is, where the reader's system sets `prefers-reduced-motion`. The button can still start it.
5. **Movement adds no meaning of its own.** The arrow, the relation's name and the list say the same without it.

An entity may also glow in its own colour, more strongly the more relations it has, and pointing at an entity may light its own relations and dim the rest. In 3D the view may turn slowly until the reader takes hold of it.

## 7. Where it is implemented

- [@openric/viewer](https://github.com/openric/viewer) 0.6.0: `SHAPES`, `getShape(node)` and `COLORS` in `src/colours.js`, with the dashed derived links, and the 3D solids (`shapeGeometry`). A plain-script build (`dist/openric-viewer.umd.js`) serves software without a bundler.
- [RelaRiC](https://www.relaric.com) 1.2.0: the relationship graph on every published description, in 2D, 3D and as a picture, with the key and the records that share its context. Movement since 1.8.0.
- Heratio: the RiC explorer and the record page's graph panel, apart from the holder's octagon.

Changes to this convention are proposed like any other change to the specification, through [Review OpenRiC](/review/).
