# OpenRiC conformance suite

Black-box probe that tells you whether a given server implements the OpenRiC
reference API correctly. Runs from a shell; no Ruby/Node/Python build step.

## Requirements

- `curl`
- `jq`

That's it. The suite is pure bash.

## Usage

Probe the reference API (read-only, no write probes):

```bash
./probe.sh
```

Probe a different server:

```bash
BASE=https://your.server/api/ric/v1 ./probe.sh
```

Probe including write + delete (creates and cleans up throwaway entities —
**don't** point this at production data without reading the script first):

```bash
KEY=your-api-key-with-write-and-delete-scope ./probe.sh
```

Probe scope enforcement (optional): set `READ_KEY` to a *read-only-scoped*
key in addition to the regular write `KEY`. The probe asserts that `POST
/places` is rejected with HTTP 403 when called with the read-only key.

```bash
KEY=write-key READ_KEY=read-only-key ./probe.sh
```

Verbose (prints first 200 bytes of each failing response body):

```bash
VERBOSE=1 ./probe.sh
```

Scope the probe to a single **conformance profile**:

```bash
./probe.sh --profile=core-discovery
PROFILE=core-discovery,graph-traversal ./probe.sh       # multiple
```

When a profile is requested, the probe **additionally verifies** that
`GET /` declares the profile in `openric_conformance.profiles[].id`. A
server that claims a profile implicitly (by having the endpoints) but
doesn't declare it is a conformance failure — the declaration is how
clients know what surface to expect.

## What it checks

Each probe is tagged with the profile it belongs to. Full-surface runs
(no `--profile` flag) include every tag; profile-scoped runs include only
the matching tags plus the always-on service-description + health checks.

| Profile id | Endpoints |
|---|---|
| _always-on_ | `/`, `/health` |
| `core-discovery` | `/vocabulary`, `/autocomplete`, `/records` + `/records/{key}`, `/agents` + `/agents/{key}`, `/repositories` + `/repositories/{key}`; the first listed record, agent and repository `@id` each dereference, as JSON-LD, to a document with the same `@id` (opening it as a browser would is advisory) |
| `authority-context` | `/places`, `/rules`, `/activities`, `/places/flat` |
| `digital-object-linkage` | `/instantiations`, `/functions` |
| `graph-traversal` | `/graph`; `/relation-types` where the server has it (optional: the Viewing API defines it, the profile does not name it, openric/spec#75) |
| `provenance-event` | Each activity in `/activities` (up to `PE_MAX`, default 25) read back and checked for results, participants and dates |
| `sparql-access` (draft) | `/sparql`, `/sparql/info`: required when asked for by name, optional in a full run; and, advisory, whether the first five records and agents listed are in the SPARQL dataset |
| `export-only` | OAI-PMH — `Identify`, `ListMetadataFormats`, `ListSets`, `ListIdentifiers`, `ListRecords` |
| `round-trip-editing` (needs `KEY`) | Create, read, update and delete for every entity type and for relations; 422 on a missing required field; 409 on deleting a record that has children; scope enforcement via `READ_KEY` |

Each probe checks **both** the HTTP status code **and** the JSON shape
(via a `jq` expression). A 200 with the wrong shape still fails.

## Exit codes

- `0` — conformant (all required checks passed)
- `1` — at least one required check failed
- `2` — misconfigured (missing `curl`/`jq`, unreachable base)
- `3` — inconclusive: a request was still refused with HTTP 429 after retrying, so the run says nothing about conformance

## Rate limits

A server's rate limit is not a conformance failure. The probe retries any request refused with HTTP 429, honouring the server's `Retry-After`, up to `PROBE_RETRIES` times (4 by default). curl also retries 408 and 5xx answers this way, so a server error is reported only once it repeats. If a request is still refused with 429 after the retries, the run's verdict is `inconclusive` and the probe exits `3`: run again more slowly, one profile at a time, or raise `PROBE_RETRIES`. The reference service allows 60 requests a minute from one address.

## Archivist questions (SPARQL Access)

The SPARQL Access probe also asks twelve questions an archivist would ask of a catalogue: what is this record called, which record set is it in, what lies two levels below a record set, who created it, who holds it, when was it made, what is it about, is there a copy, what activity produced it and who took part, what is this agent called, which records did this agent create, which place lies within which. Each is a standard SPARQL 1.1 `ASK` that follows a relation in both directions and in its common forms, so the answer does not depend on which way a server writes it or on a reasoner. They are advisory: a question the data cannot answer is shown as a skip and never fails the run, since the answer depends on the server's data. A server whose graph holds no hierarchy shows it here at once. The idea follows the competency questions of ArCo (Carriero et al., 2019), and several questions follow the queries in T. Kuboyama, *Records in Contexts: An Introduction* (CC BY 4.0).

## The reference service's daily run

The workflow `conformance.yml` probes the reference service once a day, one profile at a time, and publishes every result to the `conformance-results` branch. It then fails if a profile the service declares in `openric_conformance.profiles` did not pass: a `fail`, an `inconclusive` run, or no result at all. `pass-with-skips` counts as a pass, since a read-only run never tries the write round trip. A profile the service does not declare, such as Provenance & Event today, is reported but never fails the run. `conformance/tests/gate.sh`, run in CI, takes that step from the workflow as it stands and shows it fail for each of those cases and pass otherwise.

## Interpreting results

- **PASS** — endpoint works and returns the expected shape.
- **SKIP (404)** — endpoint is marked `optional` in the spec and the server
  returns 404 for it. Allowed.
- **SKIP (advisory: ...)** — a check of something the specification recommends but does not require, such as an `@id` opening in a browser, or the SPARQL dataset holding what the API lists. Shown so it can be fixed; it does not fail the run.
- **SKIP (no key)** — the probe needs `X-API-Key` and you didn't set one.
  Not a conformance failure on its own.
- **FAIL (shape)** — endpoint returned 200 but the JSON doesn't match
  what the spec promises. This is a conformance bug.
- **FAIL (auth)** — you set a key and the server still rejected it. Check
  the key's scopes or the server's auth wiring.

## What this suite doesn't do

- **Data quality.** It doesn't check that your `Record` titles are accurate
  or your `Agent` history is filled in. It checks that the endpoints exist
  and speak the right protocol.
- **SHACL validation.** Use the SHACL shapes in `../shapes/` with the
  Python validator in `../validator/` for that.
- **Performance.** Not a load test.

## Embedding a conformance badge

For a live, shields.io-compatible badge showing a server's declared profiles,
see the [**conformance badge**](badge.md) documentation. Implementers embed
the generated badge URL in their README; it updates automatically whenever
the server's `openric_conformance.profiles[]` declaration changes.

## Using it in CI

Add to your Actions / GitLab CI / Woodpecker pipeline. The probe takes
under a minute against a healthy server. Example:

```yaml
# .github/workflows/openric-conformance.yml
name: OpenRiC conformance
on: [push, workflow_dispatch]
jobs:
  probe:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install jq
        run: sudo apt-get install -y jq
      - name: Probe
        env:
          BASE: https://your.server/api/ric/v1
          KEY: ${{ secrets.OPENRIC_API_KEY }}
        run: bash conformance/probe.sh
```

## License

AGPL-3.0-or-later. Same as the rest of the OpenRiC reference suite.
