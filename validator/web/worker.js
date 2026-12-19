// OpenRiC - runs the check off the page's own thread, so a large file does not freeze it. Built into assets/js/validate-worker.js.
// Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
// SPDX-License-Identifier: AGPL-3.0-or-later
import { check, formatOf, parse } from './engine.js'

const get = async url => {
  const answer = await fetch(url)
  if (!answer.ok) throw new Error(`Could not load ${url} (${answer.status}). Try again.`)
  return answer
}

self.onmessage = async ({ data: { name, text } }) => {
  try {
    const [shapes, terms] = await Promise.all([get('/shapes/openric.shacl.ttl').then(a => a.text()), get('/assets/data/ric-o-1.1-terms.json').then(a => a.json())])
    self.postMessage({ report: await check(await parse(text, formatOf(name, text)), await parse(shapes, 'turtle'), terms) })
  } catch (error) {
    self.postMessage({ error: error.message })
  }
}
