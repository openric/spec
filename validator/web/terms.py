#!/usr/bin/env python3
"""Write assets/data/ric-o-1.1-terms.json: every term RiC-O 1.1 defines. Run it when the RiC-O version the spec targets changes.

Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems. SPDX-License-Identifier: AGPL-3.0-or-later
"""
import json
from pathlib import Path

from rdflib import Graph

RICO = "https://www.ica.org/standards/RiC/ontology#"
SOURCE = "https://raw.githubusercontent.com/ICA-EGAD/RiC-O/master/ontology/current-version/RiC-O_1-1.rdf"
terms = sorted({str(s)[len(RICO):] for s in Graph().parse(SOURCE, format="xml").subjects() if str(s).startswith(RICO) and len(str(s)) > len(RICO)})
Path(__file__).parents[2].joinpath("assets/data/ric-o-1.1-terms.json").write_text(json.dumps(terms, indent=0) + "\n")
print(len(terms), "terms")
