#!/usr/bin/env python3
"""The validator at /validate/ must find exactly what pyshacl finds, and read every format the page names.

Needs pyshacl, and `npm ci` run in validator/web. Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems.
SPDX-License-Identifier: AGPL-3.0-or-later
"""
import json
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

import pyshacl
from rdflib import BNode, Graph, Namespace

ROOT = Path(__file__).resolve().parent.parent
SH = Namespace("http://www.w3.org/ns/shacl#")
WRONG = """
@prefix rico: <https://www.ica.org/standards/RiC/ontology#> . @prefix e: <https://example.org/> .
e:r a rico:Record ; rico:hasCreator e:a, e:x ; rico:hasOrHadExtent "3 boxes" ; rico:includesOrIncluded e:r .
e:a a rico:Agent . e:p a rico:Person . e:c a rico:CorporateBody . e:i a rico:Instantiation . e:d a rico:DateRange .
e:s a rico:RecordSet . e:l a rico:Place . e:u a rico:Rule . e:o a rico:Position . e:t a rico:Activity ;
  rico:hasActivityType <https://openric.org/vocab/activity-type/production> .
e:g a rico:CorporateBody ; rico:conditionsOfAccess "By appointment" .
"""
shapes = Graph().parse(ROOT / "shapes/openric.shacl.ttl")
work = Path(tempfile.mkdtemp())
(work / "wrong.ttl").write_text(WRONG)
example = ROOT / "examples/choral-society/choral-society-ric-o.ttl"
same = {}
for name, form in {"a.rdf": "pretty-xml", "a.nt": "nt", "a.jsonld": "json-ld", "a.trig": "trig"}.items():
    Graph().parse(example).serialize(work / name, format=form)
    same[name] = work / name
(work / "remote.jsonld").write_text('{"@context": "https://example.org/context.json", "@id": "https://example.org/a"}')

files = [*sorted(ROOT.glob("fixtures/*/expected.jsonld")), example, work / "wrong.ttl", *same.values()]
refused = [work / "remote.jsonld", ROOT / "examples/choral-society/priya-naidoo-eac-cpf.xml"]
run = subprocess.run(["node", str(ROOT / "validator/web/report.js"), *map(str, files + refused)], capture_output=True, text=True, check=True)
web = json.loads(run.stdout)
bad = 0
for path in files:
    # The same collection in other formats is read from its Turtle: rdflib's Graph leaves out TriG's graphs.
    _, graph, _ = pyshacl.validate(Graph().parse(example if path in same.values() else path), shacl_graph=shapes, advanced=True)
    node = lambda n: "_" if isinstance(n, BNode) else str(n)
    want = Counter((str(graph.value(r, SH.resultSeverity)).split("#")[1], node(graph.value(r, SH.focusNode)), str(graph.value(r, SH.resultMessage)))
                   for r in graph.subjects(SH.resultSeverity))
    report = web[str(path)]
    # A result without a message of its own is worded by each library in its own way: its severity and entity still count.
    shown = lambda m: m if m in messages else ""
    messages = {str(m) for m in shapes.objects(None, SH.message)}
    norm = lambda c: Counter((s, n, shown(m)) for s, n, m in c.elements())
    got = Counter((r["severity"], r["node"] if "://" in r["node"] else "_", r["message"]) for r in report.get("results", []))
    if "error" in report or norm(want) != norm(got):
        bad += 1
        print(f"DIFFERS {path}: {report.get('error', '')}\n  only pyshacl: {norm(want) - norm(got)}\n  only the page: {norm(got) - norm(want)}")
found = [name for name, _ in web[str(work / "wrong.ttl")]["unknown"]]
for label, ok in {
    "the wrong file has violations": any(r["severity"] == "Violation" for r in web[str(work / "wrong.ttl")]["results"]),
    "terms RiC-O 1.1 lacks are named": found == ["DateRange", "hasOrHadExtent"],
    "a remote context and an EAC-CPF file are refused": "takes its @context from https://example.org/context.json" in web[str(refused[0])].get("error", "") and "EAC-CPF" in web[str(refused[1])].get("error", ""),
}.items():
    print("OK " if ok else "BAD", label, "" if ok else found)
    bad += not ok
print(f"{len(files)} files compared with pyshacl, {bad} problems")
sys.exit(bool(bad))
