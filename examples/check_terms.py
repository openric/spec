#!/usr/bin/env python3
"""List the RiC-O terms a program or a Turtle file uses that RiC-O 1.1 does not define.

    pip install rdflib
    python check_terms.py my_exporter.py       # Python using an rdflib namespace called RICO: RICO.hasCreator
    python check_terms.py my_export.ttl        # any RDF file rdflib reads

It checks names only: not whether a property joins the right kinds of entity, which the SHACL shapes do.
Exit code 0 when every term exists, 1 when one does not. Part of OpenRiC, https://openric.org, GNU AGPL 3.0 or later.
"""
import re
import sys

from rdflib import Graph

RICO = "https://www.ica.org/standards/RiC/ontology#"
ONTOLOGY = "https://raw.githubusercontent.com/ICA-EGAD/RiC-O/master/ontology/current-version/RiC-O_1-1.rdf"


def used(path):
    if not path.endswith(".py"):
        return {str(n)[len(RICO):] for t in Graph().parse(path) for n in t if str(n).startswith(RICO)}
    with open(path, encoding="utf-8") as file:
        code = re.sub(r'""".*?"""|#[^\n]*', "", file.read(), flags=re.S)
    return set(re.findall(r"\bRICO\.(\w+)", code)) | set(re.findall(r"\bRICO\[[\"'](\w+)[\"']\]", code))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    ontology = Graph().parse(ONTOLOGY, format="xml")
    known = {str(s)[len(RICO):] for s in ontology.subjects() if str(s).startswith(RICO)}
    terms = used(sys.argv[1])
    unknown = sorted(terms - known)
    print(f"{len(terms)} RiC-O terms used, {len(unknown)} not in RiC-O 1.1" + (": " + ", ".join(unknown) if unknown else ""))
    sys.exit(bool(unknown))
