#!/usr/bin/env python3
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Regression cases for the hierarchy and agent-link shapes (openric/spec#76, #79): data that follows the mapping
# is not reported, and real faults still are; and the #80 cases: no property shape is a message alone, every "should"
# shape can fire, a rule with only a title passes, and RepositoryShape checks holders. Needs rdflib and pyshacl.
# Run: python3 bin/check-shapes.py
import sys
from pathlib import Path

import pyshacl
from rdflib import Graph, URIRef
from rdflib.namespace import RDF, SH

ROOT = Path(__file__).resolve().parent.parent
DATA = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:fonds a rico:RecordSet ; rico:title "Fonds" ; rico:hasOrHadHolder ex:repo ; rico:hasOrHadSubject ex:subject .
ex:included a rico:Record ; rico:title "Included by isOrWasIncludedIn" ; rico:isOrWasIncludedIn ex:fonds .
ex:listed a rico:Record ; rico:title "Listed by its parent" .
ex:fonds rico:includesOrIncluded ex:listed .
ex:oldstyle a rico:Record ; rico:title "Linked by isOrWasPartOf" ; rico:isOrWasPartOf ex:fonds .
ex:orphan a rico:Record ; rico:title "No parent" .
ex:named a rico:Record ; rico:name "Titled with rico:name, as RiC-O allows" ; rico:isOrWasIncludedIn ex:fonds .
ex:untitled a rico:Record ; rico:isOrWasIncludedIn ex:fonds .
ex:city a rico:Place ; rico:name "City" ; rico:isOrWasPartOf ex:country .
ex:country a rico:Place ; rico:name "Country" .
ex:repo a rico:CorporateBody ; rico:name "Holder only" .
ex:subject a rico:Person ; rico:name "Subject only" .
ex:work a rico:Activity ; rico:isOrWasPerformedBy ex:performer ; rico:resultsOrResultedIn ex:fonds .
ex:performer a rico:Person ; rico:name "Performer by isOrWasPerformedBy" .
ex:lonely a rico:Person ; rico:name "No link at all" .
"""

# shape file -> (source shape local name, focus node local name) pairs expected, and no others from these shapes
EXPECT = {
    "shapes/openric.shacl.ttl": {("RecordShape", "orphan"), ("RecordShape", "untitled")},
    "shapes/profiles/core-discovery.shacl.ttl": {("RecordShape", "orphan"), ("RecordShape", "untitled")},
    "shapes/full-graph.shacl.ttl": {("OrphanedRecordShape", "orphan"), ("UnlinkedAgentShape", "lonely")},
    "shapes/profiles/graph-traversal.shacl.ttl": {("OrphanedRecordShape", "orphan"), ("UnlinkedAgentShape", "lonely")},
}
WATCHED = {"RecordShape", "OrphanedRecordShape", "UnlinkedAgentShape", "RelationConsistencyShape"}


def local(term):
    return str(term).rsplit("#", 1)[-1].rsplit("/", 1)[-1]


def shape_of(report, result):
    """The named node shape a result comes from (a property shape is a blank node under it)."""
    source = report.value(result, SH.sourceShape)
    if isinstance(source, URIRef):
        return local(source)
    parent = shapes.value(None, SH.property, source)
    return local(parent) if parent is not None else None


# The data graph declares no prefixes, as a merged or N-Triples graph does not: every SPARQL constraint must declare
# its own (29 Nov 2026; the full-graph and Graph Traversal queries used rico: undeclared and worked only when the data
# happened to bind it).
data = Graph(bind_namespaces="none")
for triple in Graph().parse(data=DATA, format="turtle"):
    data.add(triple)
failed = False
for path, expected in EXPECT.items():
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    got = set()
    for result in report.subjects(None, SH.ValidationResult):
        name = shape_of(report, result)
        if name in WATCHED:
            got.add((name, local(report.value(result, SH.focusNode))))
    if got != expected:
        failed = True
        print(f"FAIL {path}")
        for x in sorted(got - expected):
            print(f"  reported, should not be: {x}")
        for x in sorted(expected - got):
            print(f"  not reported, should be: {x}")
    else:
        print(f"ok   {path}")

# openric/spec#80 (4 Dec 2026, found with the sample data of Kuboyama's Records in Contexts: An Introduction).
RICO = "https://www.ica.org/standards/RiC/ontology#"
ACTIVITY_TYPE = "https://openric.org/vocab/activity-type/"
# Constraint-free keys: a property shape made only of these can never report anything.
INERT = {SH.path, SH.severity, SH.message, SH.name, SH.description, SH.order, SH.group, SH.deactivated}


def check(label, ok, detail=""):
    global failed
    print(f"{'ok  ' if ok else 'FAIL'} {label}{'' if ok else ': ' + detail}")
    failed = failed or not ok


def bare_nodes(shapes):
    """One node with nothing but what puts it in reach of each node shape's targets, so every minCount can fire."""
    g = Graph()
    for i, shape in enumerate(set(shapes.subjects(SH.property, None))):
        node, other = URIRef(f"https://example.org/bare{i}"), URIRef(f"https://example.org/other{i}")
        for cls in shapes.objects(shape, SH.targetClass):
            g.add((node, RDF.type, cls))
        for p in shapes.objects(shape, SH.targetSubjectsOf):
            g.add((node, p, other))
        for p in shapes.objects(shape, SH.targetObjectsOf):
            g.add((other, p, node))
    for kind in ("production", "accumulation"):  # the SPARQL targets select activities by type
        node = URIRef(f"https://example.org/{kind}")
        g.add((node, RDF.type, URIRef(RICO + "Activity")))
        g.add((node, URIRef(RICO + "hasActivityType"), URIRef(ACTIVITY_TYPE + kind)))
    return g


for path in sorted(ROOT.glob("shapes/**/*.shacl.ttl")):
    rel = path.relative_to(ROOT)
    shapes = Graph().parse(path, format="turtle")
    # 1. No property shape is a message alone: one with no constraint never reports anything.
    inert = [str(shapes.value(ps, SH.message)) for ps in shapes.objects(None, SH.property)
             if not set(shapes.predicates(ps)) - INERT]
    check(f"{rel}: every property shape has a constraint", not inert, "; ".join(inert))
    # 2. Every "should" shape with a minCount fires on a bare node it targets.
    should = {ps for ps in shapes.objects(None, SH.property)
              if shapes.value(ps, SH.minCount) is not None and shapes.value(ps, SH.severity) in (SH.Warning, SH.Info)}
    if should:
        _, report, _ = pyshacl.validate(bare_nodes(shapes), shacl_graph=shapes, inference="none", advanced=True)  # SPARQL targets
        fired = set(report.objects(None, SH.sourceShape))
        silent = [str(shapes.value(ps, SH.message)) for ps in should if ps not in fired]
        check(f"{rel}: each of its {len(should)} should shapes fires", not silent, "; ".join(silent))

RULES = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:rule a rico:Rule ; rico:title "A rule with only a title" .
ex:record a rico:Record ; rico:title "Held" ; rico:hasOrHadHolder ex:holder .
ex:holder a rico:CorporateBody ; rico:name "The holder" .
ex:keeper a rico:CorporateBody ; rico:name "Holds by the inverse" ; rico:isOrWasHolderOf ex:record .
"""
data = Graph().parse(data=RULES, format="turtle")
for path in ("shapes/openric.shacl.ttl", "shapes/profiles/authority-context.shacl.ttl", "shapes/profiles/core-discovery.shacl.ttl"):
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    results = list(report.subjects(None, SH.ValidationResult))
    violations = [local(report.value(r, SH.focusNode)) for r in results if report.value(r, SH.resultSeverity) == SH.Violation]
    check(f"{path}: a rule with only a title, and the holders, raise no Violation", not violations, ", ".join(violations))
    if (ROOT / path).read_text().count(":RuleShape a"):
        typed = [r for r in results if local(report.value(r, SH.focusNode)) == "rule" and report.value(r, SH.resultPath) == URIRef(RICO + "hasOrHadRuleType")]
        check(f"{path}: the rule without a type has a Warning", any(report.value(r, SH.resultSeverity) == SH.Warning for r in typed))
    if (ROOT / path).read_text().count(":RepositoryShape a"):
        repo = {local(report.value(r, SH.focusNode)) for r in results if shape_of(report, r) == "RepositoryShape"}
        check(f"{path}: RepositoryShape checks the holders, not the record", repo == {"holder", "keeper"}, str(sorted(repo)))
# openric/spec#79 part 2: a creator of any agent class passes, one typed only rico:Agent gets an Info asking for its kind,
# and a creator that is no agent is still a Violation.
CREATORS = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:a a rico:Record ; rico:title "By a person" ; rico:hasCreator ex:person .
ex:b a rico:Record ; rico:title "By an agent of unknown kind" ; rico:hasCreator ex:unknown .
ex:c a rico:Record ; rico:title "By a place" ; rico:hasCreator ex:place .
ex:person a rico:Person ; rico:name "A person" .
ex:unknown a rico:Agent ; rico:name "Kind not known" .
ex:place a rico:Place ; rico:name "Not an agent" .
"""
data = Graph().parse(data=CREATORS, format="turtle")
for path in ("shapes/openric.shacl.ttl", "shapes/profiles/graph-traversal.shacl.ttl"):
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    results = [r for r in report.subjects(None, SH.ValidationResult) if shape_of(report, r) in ("CreatorLinkShape", "CreatorKindShape")]
    found = {(local(report.value(r, SH.focusNode)), local(report.value(r, SH.resultSeverity))) for r in results}
    check(f"{path}: a creator of unknown kind gets an Info, a record whose creator is a place a Violation, a person nothing",
          found == {("unknown", "Info"), ("c", "Violation")}, str(sorted(found)))
# openric/spec#78: a documentary form type on a Record Set gets a Warning; on a Record or Record Part nothing.
FORMS = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:series a rico:RecordSet ; rico:title "Woodblock prints" ; rico:hasDocumentaryFormType ex:prints .
ex:print a rico:Record ; rico:title "A print" ; rico:hasDocumentaryFormType ex:prints .
ex:sheet a rico:RecordPart ; rico:title "A sheet" ; rico:hasDocumentaryFormType ex:prints .
ex:prints a rico:DocumentaryFormType ; rico:name "Woodblock prints" .
"""
data = Graph().parse(data=FORMS, format="turtle")
for path in ("shapes/openric.shacl.ttl", "shapes/profiles/always-on.shacl.ttl"):
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    found = {(local(report.value(r, SH.focusNode)), local(report.value(r, SH.resultSeverity))) for r in report.subjects(None, SH.ValidationResult)
             if shape_of(report, r) == "DocumentaryFormTypeDomainShape"}
    check(f"{path}: a documentary form type on a record set is a Warning, on a record or record part nothing", found == {("series", "Warning")}, str(sorted(found)))
# The forms deprecated in v0.61.0 and removed in v0.63.0 are Violations (docs/plans 2026-11-24); their right forms get none.
OLD = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:archive a rico:CorporateBody ; rico:name "An archive" ; rico:conditionsOfAccess "By appointment" .
ex:fn a rico:Activity ; rico:name "Licensing" ; rico:classification "F-12" .
ex:office a rico:CorporateBody ; rico:name "An office" ; rico:authorizingMandate ex:act .
ex:act a rico:Mandate ; rico:name "Act 3 of 1902" .
ex:file a rico:Record ; rico:title "A file" ; rico:conditionsOfAccess "Open" ; rico:classification "12/3" .
ex:board a rico:CorporateBody ; rico:name "A board" ; rico:authorizingMandate "Act 3 of 1902" .
"""
data = Graph().parse(data=OLD, format="turtle")
for path in ("shapes/openric.shacl.ttl", "shapes/profiles/always-on.shacl.ttl"):
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    found = {(local(report.value(r, SH.focusNode)), local(report.value(r, SH.resultSeverity))) for r in report.subjects(None, SH.ValidationResult)
             if "removed in v0.63.0" in str(report.value(r, SH.resultMessage)).lower()}
    check(f"{path}: the three removed forms are Violations, the right forms nothing", found == {("archive", "Violation"), ("fn", "Violation"), ("office", "Violation")}, str(sorted(found)))
# 'Should have' shapes report absence (after-the-freeze item 18): a record set with no identifier or scope and content.
BARE = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> .
@prefix ex: <https://example.org/> .
ex:bare a rico:RecordSet ; rico:title "Bare" .
ex:full a rico:RecordSet ; rico:title "Full" ; rico:identifier "F1" ; rico:scopeAndContent "Minutes" .
"""
data = Graph().parse(data=BARE, format="turtle")
for path in ("shapes/openric.shacl.ttl", "shapes/profiles/core-discovery.shacl.ttl"):
    shapes = Graph().parse(ROOT / path, format="turtle")
    _, report, _ = pyshacl.validate(data, shacl_graph=shapes, inference="none")
    found = {(local(report.value(r, SH.focusNode)), str(report.value(r, SH.resultMessage))) for r in report.subjects(None, SH.ValidationResult)
             if "should have an identifier" in str(report.value(r, SH.resultMessage)) or "should have scope" in str(report.value(r, SH.resultMessage))}
    check(f"{path}: a record set missing its identifier and scope and content is told so, a full one is not",
          {f for f, _ in found} == {"bare"} and len(found) == 2, str(sorted(found)))
sys.exit(1 if failed else 0)
