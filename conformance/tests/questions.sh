#!/usr/bin/env bash
#
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# Email: johan@plainsailingisystems.co.za
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# The archivist questions of the SPARQL Access probe: against a local endpoint whose data holds no hierarchy, the
# hierarchy questions are reported as unanswered (advisory, not failed) and the others as answered.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d); pid=
trap '[[ -n $pid ]] && kill $pid 2>/dev/null; rm -rf "$work"' EXIT
port=$(python3 -I -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])')
python3 -I - "$port" <<'PY' &
import http.server, json, sys, urllib.parse
port = int(sys.argv[1])
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def send(self, code, body, ctype='application/json'):
        b = json.dumps(body).encode()
        self.send_response(code); self.send_header('Content-Type', ctype); self.end_headers(); self.wfile.write(b)
    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        if u.path.endswith('/sparql'):
            q = urllib.parse.parse_qs(u.query).get('query', [''])[0]
            if q.lstrip().upper().startswith('SELECT') or ' SELECT ' in q:
                return self.send(200, {'head': {'vars': ['s']}, 'results': {'bindings': []}}, 'application/sparql-results+json')
            # No hierarchy in this data: any question that walks it has no answer.
            return self.send(200, {'head': {}, 'boolean': 'isOrWasIncludedIn' not in q}, 'application/sparql-results+json')
        if u.path.endswith('/sparql/info'):
            return self.send(200, {'@type': 'void:Dataset'})
        if u.path.endswith('/v1/') or u.path.endswith('/v1'):
            return self.send(200, {'name': 'stub', 'openric_conformance': {'spec_version': '0', 'profiles': [{'id': 'sparql-access', 'version': '0.1.0', 'conformance': 'full'}]}})
        return self.send(404, {'title': 'Not Found'})
http.server.ThreadingHTTPServer(('127.0.0.1', port), H).serve_forever()
PY
pid=$!
sleep 1
rc=0
BASE="http://127.0.0.1:$port/api/ric/v1" bash "$here/../probe.sh" --profile=sparql-access --json="$work/r.json" >"$work/out.txt" 2>&1 || rc=$?
q() { jq -r --arg c "question: $1 (advisory)" '.results[] | select(.check == $c) | .status' "$work/r.json"; }
[[ $(q "which record set is this record in?") == SKIP* ]] || { echo "FAIL: the missing hierarchy was not reported"; cat "$work/out.txt"; exit 1; }
[[ $(q "what lies two levels below a record set?") == SKIP* ]] || { echo "FAIL: the two-level question was not reported"; exit 1; }
[[ $(q "who created this record?") == PASS ]] || { echo "FAIL: an answered question was not passed"; exit 1; }
[[ $(jq '[.results[] | select(.check | startswith("question:")) | select(.status | startswith("FAIL"))] | length' "$work/r.json") == 0 ]] || { echo "FAIL: an unanswered question failed the run"; exit 1; }
echo "ok: questions the data cannot answer are reported as advisory, answered ones pass, none fails the run"
