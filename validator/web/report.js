// OpenRiC - the browser validator's reports on the files named, as JSON, for bin/check-web-validator.py.
// Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
// SPDX-License-Identifier: AGPL-3.0-or-later
import { readFileSync } from 'node:fs'
import { check, formatOf, parse } from './engine.js'

const root = new URL('../../', import.meta.url)
const shapes = await parse(readFileSync(new URL('shapes/openric.shacl.ttl', root), 'utf8'), 'turtle')
const terms = JSON.parse(readFileSync(new URL('assets/data/ric-o-1.1-terms.json', root)))
const reports = {}
for (const file of process.argv.slice(2)) {
  const text = readFileSync(file, 'utf8')
  try {
    reports[file] = await check(await parse(text, formatOf(file, text)), shapes, terms)
  } catch (error) {
    reports[file] = { error: error.message }
  }
}
console.log(JSON.stringify(reports))
