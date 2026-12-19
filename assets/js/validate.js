// OpenRiC - the page /validate/: hands the file to the worker and shows its report.
// The worker is built from validator/web (npm ci && npm run build).
// Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
// SPDX-License-Identifier: AGPL-3.0-or-later
(() => {
  const $ = id => document.getElementById(id)
  const LIMIT = 20 * 1024 * 1024
  const RICO = 'https://www.ica.org/standards/RiC/ontology#'
  const GROUPS = [['Violation', 'Violations'], ['Warning', 'Warnings'], ['Info', 'Information']]
  let worker

  // Text from the file goes in as text only, never as HTML.
  const el = (tag, text, parent) => {
    const node = document.createElement(tag)
    if (text) node.textContent = text
    if (parent) parent.append(node)
    return node
  }
  const short = iri => iri.startsWith(RICO) ? 'rico:' + iri.slice(RICO.length) : iri
  const count = (n, one, many) => `${n.toLocaleString('en')} ${n === 1 ? one : many}`

  function finish (message) {
    $('go').disabled = $('example').disabled = false
    $('status').textContent = message
  }

  function show (report) {
    const out = $('result')
    const of = severity => report.results.filter(r => r.severity === severity)
    const broken = of('Violation').length
    if (!report.entities) {
      el('h2', 'No RiC entities found', out)
      el('p', `The file was read (${count(report.triples, 'statement', 'statements')}), but nothing in it has a RiC-O class, so there was nothing to check. The namespace must be exactly ${RICO}`, out)
    } else {
      const bad = broken || report.unknown.length
      el('h2', !bad ? 'No violations found' : broken ? `${count(broken, 'violation', 'violations')} found` : 'No violations, but some terms are not in RiC-O 1.1', out)
      el('p', `Checked ${count(report.entities, 'entity', 'entities')} in ${count(report.triples, 'statement', 'statements')}: ${count(broken, 'violation', 'violations')}, ${count(of('Warning').length, 'warning', 'warnings')}, ${count(of('Info').length, 'note', 'notes')}, ${count(report.unknown.length, 'term', 'terms')} not in RiC-O 1.1.`, out)
    }
    if (report.unknown.length) {
      el('h3', `Not in RiC-O 1.1 (${report.unknown.length})`, out)
      const list = el('ul', '', out)
      for (const [name, times] of report.unknown) el('li', `rico:${name}, used ${count(times, 'time', 'times')}`, list)
    }
    for (const [severity, title] of GROUPS) {
      const found = of(severity)
      if (!found.length) continue
      el('h3', `${title} (${found.length.toLocaleString('en')})`, out)
      const kinds = new Map()
      for (const r of found) {
        const key = r.message + (r.path ? ` (${short(r.path)})` : '')
        kinds.set(key, [...(kinds.get(key) || []), r])
      }
      const list = el('ul', '', out)
      for (const [message, results] of kinds) {
        const item = el('li', message, list)
        const details = el('details', '', item)
        el('summary', count(results.length, 'place', 'places'), details)
        const nodes = el('ul', '', details)
        results.slice(0, 100).forEach(r => el('li', (r.node.includes('://') ? r.node : 'An entity without an identifier') + (r.value && r.value !== r.node ? `, value: ${short(r.value).slice(0, 200)}` : ''), nodes))
        if (results.length > 100) el('li', `and ${(results.length - 100).toLocaleString('en')} more`, nodes)
      }
    }
    out.focus()
  }

  function begin () {
    $('result').replaceChildren()
    $('go').disabled = $('example').disabled = true
    $('status').textContent = 'Checking. A large file can take a minute.'
  }

  function run (name, text) {
    if (!text.trim()) return finish('Choose a file or paste some RDF first.')
    worker?.terminate()
    worker = new Worker('/assets/js/validate-worker.js')
    worker.onmessage = ({ data }) => {
      finish(data.error ? `The file could not be checked: ${data.error}` : `Checked ${name || 'the pasted text'}.`)
      if (data.report) show(data.report)
    }
    worker.onerror = () => finish('The check stopped unexpectedly. Reload the page and try again, or use a smaller file.')
    worker.postMessage({ name, text })
  }

  $('form').addEventListener('submit', async event => {
    event.preventDefault()
    begin()
    const file = $('file').files[0]
    if (!file) return run('', $('text').value)
    if (file.size > LIMIT) return finish('This file is larger than 20 MB. Check it with pySHACL instead, or check a part of it.')
    run(file.name, await file.text())
  })
  // The last one used counts: typing clears the file, and choosing a file clears the text.
  $('text').addEventListener('input', () => { $('file').value = '' })
  $('file').addEventListener('change', () => { $('text').value = '' })
  $('example').addEventListener('click', async () => {
    begin()
    const answer = await fetch('/examples/choral-society/choral-society-ric-o.ttl').catch(() => null)
    if (!answer?.ok) return finish('The example could not be loaded. Try again.')
    $('file').value = ''
    $('text').value = await answer.text()
    run('the example, an invented choral society', $('text').value)
  })
})()
