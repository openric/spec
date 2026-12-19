// OpenRiC - checks an RDF file against the OpenRiC SHACL shapes and RiC-O 1.1's own term names.
// Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
// SPDX-License-Identifier: AGPL-3.0-or-later
import { Parser, Store, DataFactory } from 'n3'
import { RdfXmlParser } from 'rdfxml-streaming-parser'
import jsonld from 'jsonld'
import SHACLValidator from 'rdf-validate-shacl'

const { namedNode } = DataFactory
const RICO = 'https://www.ica.org/standards/RiC/ontology#'
const SH = 'http://www.w3.org/ns/shacl#'
const TYPE = namedNode('http://www.w3.org/1999/02/22-rdf-syntax-ns#type')
const AGENT_KINDS = ['Person', 'CorporateBody', 'Family', 'Group', 'Position', 'Mechanism']

export function formatOf (name, text) {
  const ext = (name.match(/\.([a-z0-9]+)$/i) || [, ''])[1].toLowerCase()
  if (['jsonld', 'json'].includes(ext)) return 'jsonld'
  if (['rdf', 'owl', 'xml'].includes(ext)) return 'rdfxml'
  if (['ttl', 'nt', 'nq', 'trig', 'n3'].includes(ext)) return 'turtle'
  const start = text.trimStart()
  return /^[[{]/.test(start) && !/^\[\s*(\]|a\s|<|\w*:)/.test(start) ? 'jsonld' : /^<(\?xml|!--|!DOCTYPE|rdf:RDF)/.test(start) ? 'rdfxml' : 'turtle'
}

export async function parse (text, format) {
  // Statements in named graphs are checked as one graph, as the Python validator's default graph is.
  const store = new Store()
  const add = q => store.addQuad(q.subject, q.predicate, q.object)
  if (format === 'jsonld') {
    let remote
    const nquads = await jsonld.toRDF(JSON.parse(text), {
      format: 'application/n-quads',
      documentLoader: async url => { remote = url; throw new Error(url) }
    }).catch(error => {
      // The library words every refusal of its loader as a network fault.
      throw remote ? new Error(`The file takes its @context from ${remote}. This page fetches nothing for a file, so put the context itself in the file, or save it as Turtle.`) : error
    })
    new Parser({ format: 'N-Quads' }).parse(nquads).forEach(add)
  } else if (format === 'rdfxml') {
    if (/<(\w+:)?(ead|eac-cpf|eac)[\s>]/.test(text.slice(0, 5000))) throw new Error('This is an EAD or EAC-CPF file. This page checks RDF: validate EAD and EAC-CPF against their own XML schemas.')
    await new Promise((resolve, reject) => {
      const parser = new RdfXmlParser({ baseIRI: 'https://example.org/file' })
      parser.on('data', add).on('error', reject).on('end', resolve)
      parser.write(text); parser.end()
    })
  } else {
    new Parser({ baseIRI: 'https://example.org/file' }).parse(text).forEach(add)
  }
  return store
}

// The entities a SPARQL target selects. It reads one form only, "?this a class ; property value .", which is all the
// shapes use, and refuses any other rather than leave a rule out unseen.
function selected (data, select) {
  const body = select.match(/WHERE\s*\{([^{}]*)\}\s*$/)
  const prefixes = [...select.matchAll(/PREFIX\s+\S+\s+<[^>]*>/g)].map(m => m[0]).join('\n')
  const patterns = body ? new Parser({ format: 'N3' }).parse(`${prefixes}\n${body[1]}`) : []
  if (!patterns.length || patterns.some(p => p.subject.value !== 'this' || p.predicate.termType !== 'NamedNode' || p.object.termType === 'Variable')) {
    throw new Error('The shapes have a rule this page cannot read. Use the Python validator, and please tell us.')
  }
  const [first, ...rest] = patterns
  return data.getSubjects(first.predicate, first.object, null).filter(s => rest.every(p => data.countQuads(s, p.predicate, p.object, null)))
}

export async function check (data, shapes, terms) {
  const known = new Set(terms)
  const unknown = new Map()
  for (const q of data) {
    for (const node of [q.predicate, q.predicate.equals(TYPE) ? q.object : null]) {
      if (node?.termType !== 'NamedNode' || !node.value.startsWith(RICO)) continue
      const name = node.value.slice(RICO.length)
      if (!known.has(name)) unknown.set(name, (unknown.get(name) || 0) + 1)
    }
  }

  const results = []
  // The SHACL library has no SPARQL, so what the shapes ask of it is done here: targets now, the one constraint below.
  const plain = new Store([...shapes].filter(q => q.predicate.value !== SH + 'sparql' && q.predicate.value !== SH + 'target'))
  for (const { subject, object } of shapes.getQuads(null, namedNode(SH + 'target'), null, null)) {
    const select = shapes.getObjects(object, namedNode(SH + 'select'), null)[0].value
    for (const node of selected(data, select)) plain.addQuad(subject, namedNode(SH + 'targetNode'), node)
  }
  const report = await new SHACLValidator(plain).validate(data)
  for (const r of report.results) {
    results.push({
      severity: r.severity.value.slice(SH.length),
      message: r.message.map(m => m.value).join(' ') || `Does not meet ${r.sourceConstraintComponent.value.slice(SH.length)}`,
      node: r.focusNode.value,
      path: r.path?.termType === 'NamedNode' ? r.path.value : '',
      value: r.value?.value || ''
    })
  }
  // ponytail: the shapes' one SPARQL constraint (CreatorKindShape), written out.
  // bin/check-web-validator.py fails when openric.shacl.ttl gains another, and then this needs a SPARQL engine or a second case.
  for (const creator of new Set(data.getObjects(null, namedNode(RICO + 'hasCreator'), null).map(o => o.id))) {
    const types = data.getObjects(creator, TYPE, null).map(o => o.value)
    if (types.includes(RICO + 'Agent') && !AGENT_KINDS.some(k => types.includes(RICO + k))) {
      results.push({ severity: 'Info', message: 'Creator is typed only rico:Agent; give its kind (Person, CorporateBody, Family, Group or Position) where it is known', node: creator, path: '', value: '' })
    }
  }
  const rico = data.getQuads(null, TYPE, null, null).filter(q => q.object.value.startsWith(RICO)).length
  return { triples: data.size, entities: rico, results, unknown: [...unknown].sort() }
}
