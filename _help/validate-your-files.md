---
title: Validate your RiC files
category: The clients
order: 3
summary: Check an RDF file against the OpenRiC shapes and the terms of RiC-O 1.1, in your own browser, and read the result.
---

The page **[Validate your RiC files](/validate/)** checks an RDF file against the OpenRiC specification. The check runs in your browser: the file isn't uploaded.

## Check a file

1. Open [the page](/validate/) and choose a file, or paste the RDF. It reads Turtle, JSON-LD, RDF/XML, N-Triples, N-Quads and TriG, up to 20 MB.
2. Press **Validate**.
3. Read the result. Open a message's list of places to see which entities it is about.

To see what a result looks like first, press **Try our example**.

## What the result means

| Result | What it means |
|---|---|
| Violation | The file breaks a rule of the specification |
| Warning | Something the specification recommends is missing |
| Information | More could be said, if you know it |
| Not in RiC-O 1.1 | A class or property in RiC-O's namespace that RiC-O 1.1 doesn't define |

## If the file can't be checked

- **"The file takes its @context from ..."**: the JSON-LD names a context on another site, and the page fetches nothing for a file. Put the context in the file itself, or save it as Turtle.
- **"This is an EAD or EAC-CPF file"**: those are XML with schemas of their own. Export RiC-O instead.
- **"No RiC entities found"**: the classes are not in RiC-O's namespace, `https://www.ica.org/standards/RiC/ontology#`. Check its spelling, `https` included.

To check a server rather than a file, see [Build a conformant server](/help/build-a-conformant-server/).
