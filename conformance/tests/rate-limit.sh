#!/usr/bin/env bash
#
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# Email: johan@plainsailingisystems.co.za
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# The probe must not count a server's rate limit as a conformance failure.
# Two local servers: one that always answers 429 (the run must be
# "inconclusive", exit 3), and one that answers 429 once per path and then
# serves (the retry must recover, so the run is not marked rate limited, and
# the answer read must be the server's, not the 429 page glued to it).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
probe="$here/../probe.sh"
work=$(mktemp -d)
pids=()
cleanup() { for p in "${pids[@]}"; do kill "$p" 2>/dev/null || true; done; rm -rf "$work"; }
trap cleanup EXIT

serve() {  # serve <port> <mode>: always | once
  python3 -I - "$1" "$2" <<'PY' &
import http.server, json, sys
port, mode = int(sys.argv[1]), sys.argv[2]
seen = set()
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if mode == 'always' or self.path not in seen:
            seen.add(self.path)
            page = b'<html><title>Too Many Requests</title></html>'
            self.send_response(429); self.send_header('Retry-After', '1'); self.send_header('Content-Length', str(len(page))); self.end_headers(); self.wfile.write(page); return
        body = json.dumps({'name': 'stub', 'version': '0', 'openric_conformance': {'spec_version': '0', 'profiles': []}}).encode()
        self.send_response(200); self.send_header('Content-Type', 'application/json'); self.end_headers(); self.wfile.write(body)
http.server.ThreadingHTTPServer(('127.0.0.1', port), H).serve_forever()
PY
  pids+=($!)
}

port() { python3 -I -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])'; }

a=$(port); serve "$a" always
b=$(port); serve "$b" once
sleep 1

rc=0
BASE="http://127.0.0.1:$a" PROBE_RETRIES=1 bash "$probe" --profile=core-discovery --json="$work/always.json" >"$work/always.txt" 2>&1 || rc=$?
[[ $rc -eq 3 ]] || { echo "FAIL: always-429 exit $rc, want 3"; tail -5 "$work/always.txt"; exit 1; }
[[ $(jq -r .verdict "$work/always.json") == inconclusive ]] || { echo "FAIL: always-429 verdict $(jq -r .verdict "$work/always.json")"; exit 1; }
echo "ok: a server that always answers 429 gives an inconclusive run (exit 3)"

rc=0
BASE="http://127.0.0.1:$b" PROBE_RETRIES=2 bash "$probe" --profile=core-discovery --json="$work/once.json" >"$work/once.txt" 2>&1 || rc=$?
v=$(jq -r .verdict "$work/once.json")
[[ $rc -ne 3 && $v != inconclusive ]] || { echo "FAIL: one 429 per path was not retried (exit $rc, verdict $v)"; exit 1; }
jq -e '.service.name == "stub"' "$work/once.json" >/dev/null || { echo "FAIL: the retried request did not reach the server's answer"; exit 1; }
echo "ok: a 429 followed by an answer is retried, and the run is judged on the answer (verdict $v)"
