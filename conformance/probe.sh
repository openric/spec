#!/usr/bin/env bash
#
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# Email: johan@plainsailingisystems.co.za
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# OpenRiC conformance probe.
# Hits every documented /api/ric/v1/* endpoint and reports which pass,
# which fail, and which are missing entirely.
#
# Usage:
#   ./probe.sh                                              # full surface
#   BASE=https://your.server/api/ric/v1 ./probe.sh
#   KEY=xxxx BASE=... ./probe.sh                            # + write/delete
#   ./probe.sh --profile=core-discovery                     # just that profile
#   PROFILE=core-discovery,graph-traversal ./probe.sh       # multiple
#   ./probe.sh --profile=core-discovery --json=result.json  # + machine-readable result
#   PE_MAX=50 ./probe.sh --profile=provenance-event         # activities to read (25)
#
# --json writes the run as JSON (schema openric-probe-result/1): when, against
# which server, which probe revision, the service's own declarations, counts,
# a verdict, and every check. Without KEY the probe is read-only, and checks
# that need a key are reported as skipped - never as passed.
#
# When --profile=PROFILE is set the probe:
#   * runs only probes tagged for the named profile(s) (plus the always-on
#     service-description + health checks);
#   * verifies that `GET /` declares the named profile in
#     `openric_conformance.profiles[].id`;
#   * still counts unlabelled, always-on checks.
#
# Known profile ids:  core-discovery  graph-traversal  authority-context
#                     provenance-event  digital-object-linkage
#                     round-trip-editing  export-only
#
# Exit codes:
#   0 — all required endpoints conformant
#   1 — one or more required endpoints failed
#   2 — misconfigured (missing dependencies, unreachable base, bad args)
#   3 — inconclusive: a request was still refused with HTTP 429 (rate limited)
#       after waiting and retrying, so no verdict can be trusted; run again
#       more slowly, one profile at a time
#
# A server's rate limit is not a conformance failure. Every request is retried
# on HTTP 429 (and on 408 and 5xx, which curl treats as transient), up to
# PROBE_RETRIES times (4), honouring Retry-After; a request that still gets 429
# makes the run inconclusive (verdict "inconclusive") instead of failing it.

set -u

BASE="${BASE:-https://ric.theahg.co.za/api/ric/v1}"
KEY="${KEY:-}"
VERBOSE="${VERBOSE:-0}"
PROFILE="${PROFILE:-}"
JSON_OUT="${JSON_OUT:-}"

# --- argv parsing -----------------------------------------------
while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile=*) PROFILE="${1#*=}" ;;
    --profile)   shift; PROFILE="${1:-}" ;;
    --json=*)    JSON_OUT="${1#*=}" ;;
    --json)      shift; JSON_OUT="${1:-}" ;;
    -v|--verbose) VERBOSE=1 ;;
    -h|--help)
      sed -n '7,47p' "$0"
      exit 0
      ;;
    *)
      echo "probe.sh: unknown argument: $1" >&2
      echo "Try --help" >&2
      exit 2
      ;;
  esac
  shift
done

PASS=0 FAIL=0 SKIP=0
RESULTS=()

command -v curl >/dev/null 2>&1 || { echo "FATAL: curl required"; exit 2; }
command -v jq   >/dev/null 2>&1 || { echo "FATAL: jq required"; exit 2; }

# Every curl below goes through this: retry on 429, and note a request that
# was still rate limited at the end. Subshells cannot raise a counter, so the
# note is a line in a file. A caller's own -D comes later and wins. A retried
# body written to stdout would follow the 429 page instead of replacing it, so
# a caller without -o gets the body through a file, then any -w output.
RL_LOG=$(mktemp)
trap 'rm -f "$RL_LOG"' EXIT
curl() {
  local hdr body a rc=0 own_out=0 wout
  for a in "$@"; do [[ $a == -o || $a == --output ]] && own_out=1; done
  hdr=$(mktemp)
  if (( own_out )); then
    command curl --retry "${PROBE_RETRIES:-4}" --retry-max-time 300 -D "$hdr" "$@" || rc=$?
  else
    body=$(mktemp)
    wout=$(command curl --retry "${PROBE_RETRIES:-4}" --retry-max-time 300 -D "$hdr" -o "$body" "$@") || rc=$?
    cat "$body"; printf '%s' "$wout"; rm -f "$body"
  fi
  if grep -a '^HTTP/' "$hdr" 2>/dev/null | tail -1 | grep -q ' 429'; then echo 429 >>"$RL_LOG"; fi
  rm -f "$hdr"
  return $rc
}

# Colour output if attached to a terminal
if [[ -t 1 ]]; then
  G=$'\033[0;32m'; R=$'\033[0;31m'; Y=$'\033[0;33m'; B=$'\033[0;36m'; Z=$'\033[0m'
else
  G=''; R=''; Y=''; B=''; Z=''
fi

# ---- helpers ----------------------------------------------------

# in_profile <name>
# True if:
#   - no --profile filter is set (run everything), OR
#   - the filter includes <name>.
# Probe blocks gate themselves on this so a single script can serve both
# full-surface and profile-scoped runs without duplicating logic.
in_profile() {
  local p="$1"
  [[ -z "$PROFILE" ]] && return 0
  local IFS=','
  for entry in $PROFILE; do
    [[ "$entry" == "$p" ]] && return 0
  done
  return 1
}

# record <status> <label> <http-code>: one custom check into the counters.
record() {
  local status="$1" label="$2" code="$3" colour="$R"
  case "$status" in
    PASS) colour="$G"; PASS=$((PASS+1)) ;;
    SKIP*) colour="$Y"; SKIP=$((SKIP+1)) ;;
    *) FAIL=$((FAIL+1)) ;;
  esac
  printf '%s%-5s%s  %-59s  [%s]\n' "$colour" "${status%% *}" "$Z" "$label" "$code"
  RESULTS+=("$status|$label|$code")
}

# Graph Primitives section 6, invariant 5: every node type is a RiC-O 1.1
# class or an OpenRiC extension class. Class local names, taken from
# RiC-O_1-1.rdf (107 owl:Class) and https://openric.org/ns/ext/v1.ttl (16).
RICO_CLASSES="
  AccumulationRelation Activity ActivityDocumentationRelation ActivityType
  Agent AgentControlRelation AgentHierarchicalRelation AgentName
  AgentTemporalRelation AgentToAgentRelation Appellation AppellationRelation
  AuthorityRelation AuthorshipRelation CarrierExtent CarrierType
  ChildRelation Concept ContentType Coordinates CorporateBody
  CorporateBodyType CorrespondenceRelation CreationRelation Date DateType
  DemographicGroup DerivationRelation DescendanceRelation
  DocumentaryFormType Event EventRelation EventType Extent ExtentType Family
  FamilyRelation FamilyType FunctionalEquivalenceRelation Group
  GroupSubdivisionRelation Identifier IdentifierType Instantiation
  InstantiationExtent InstantiationToInstantiationRelation
  IntellectualPropertyRightsRelation KnowingOfRelation KnowingRelation
  Language LeadershipRelation LegalStatus ManagementRelation Mandate
  MandateRelation MandateType Mechanism MembershipRelation MigrationRelation
  Name OccupationType OrganicOrFunctionalProvenanceRelation
  OrganicProvenanceRelation OwnershipRelation PerformanceRelation Person
  PhysicalLocation Place PlaceName PlaceRelation PlaceType Position
  PositionHoldingRelation PositionToGroupRelation ProductionTechniqueType
  Proxy Record RecordPart RecordResource RecordResourceExtent
  RecordResourceGeneticRelation RecordResourceHoldingRelation
  RecordResourceToInstantiationRelation
  RecordResourceToRecordResourceRelation RecordSet RecordSetType RecordState
  Relation RepresentationType RoleType Rule RuleRelation RuleType
  SequentialRelation SiblingRelation SpouseRelation StudyAtRelation
  TeachingRelation TemporalRelation Thing Title TitleType Type TypeRelation
  UnitOfMeasurement WholePartRelation WorkRelation
"
OPENRICX_CLASSES="
  ActivityList AgentList Carrier Checksum ContactPoint DateRange DateRangeSet
  Function FunctionList InstantiationList Occupation PlaceList RecordList
  RecordSetList RepositoryList RuleList
"
# One space-separated line with a space at each end, so " Name " matches.
RICO_CLASSES=" $(printf '%s ' $RICO_CLASSES)"
OPENRICX_CLASSES=" $(printf '%s ' $OPENRICX_CLASSES)"

# node_types <subgraph-json>: one node type per line.
node_types() {
  printf '%s' "$1" | jq -r '(."openric:nodes" // .nodes // [])[].type // "(none)"' 2>/dev/null || true
}

# http <method> <path> [key] [body]: prints "<code> <body>".
http() {
  local method="$1" path="$2" key="${3:-}" body="${4:-}" out
  local args=(-s -w '\n%{http_code}' --max-time 15 -X "$method" -H 'Accept: application/json')
  [[ -n "$key" ]] && args+=(-H "X-API-Key: ${key}")
  [[ -n "$body" ]] && args+=(-H 'Content-Type: application/json' -d "$body")
  out=$(curl "${args[@]}" "${BASE}${path}" 2>/dev/null)
  printf '%s %s' "${out##*$'\n'}" "${out%$'\n'*}"
}

# probe_profile_declared <profile-id>
# Pulls GET / and asserts the named profile appears in
# `openric_conformance.profiles[].id`. Used only when --profile is set.
probe_profile_declared() {
  local expected="$1"
  local tmp; tmp=$(mktemp)
  local code
  code=$(curl -s -o "$tmp" -w '%{http_code}' --max-time 15 \
    -H 'Accept: application/json' "${BASE}/" 2>/dev/null)

  local status="FAIL" colour="$R" label="/ declares profile '${expected}'"
  if [[ "$code" == "200" ]] \
     && jq -e --arg p "$expected" '.openric_conformance.profiles[]?.id | select(. == $p)' \
            <"$tmp" >/dev/null 2>&1; then
    status="PASS"; colour="$G"; PASS=$((PASS+1))
  else
    FAIL=$((FAIL+1))
    [[ "$VERBOSE" == 1 ]] && { echo "  ↳ $(head -c 300 "$tmp")"; echo; }
  fi
  printf '%s%-5s%s  GET  %-50s  [%s]\n' "$colour" "$status" "$Z" "$label" "$code"
  RESULTS+=("$status|GET / declares $expected|$code")
  rm -f "$tmp"
}

# probe_show_first <label> <list-path> <detail-path-prefix>
# Fetches the first item from a list endpoint and probes its detail URL.
# Used for `GET /records/{key}`, `/agents/{key}`, `/repositories/{key}` where
# we don't know a key ahead of time.
probe_show_first() {
  local label="$1" list_path="$2" prefix="$3"
  local first_id
  first_id=$(curl -s --max-time 10 "${BASE}${list_path}?limit=1" \
    | jq -r '(."openric:items" // ."ric:items" // .items // [])[0]["@id"] // empty' 2>/dev/null \
    | sed 's|.*/||')
  if [[ -n "$first_id" ]]; then
    probe "$label" required GET "${prefix}/${first_id}" '.["@id"] != null'
  else
    printf '%s%-5s%s  GET  %-50s  [--]\n' "$Y" "SKIP" "$Z" "${prefix}/{key} (list empty; no key to probe)"
    SKIP=$((SKIP+1))
    RESULTS+=("SKIP|GET ${prefix}/{key}|empty-list")
  fi
}

# probe <label> <required|optional> <method> <path> [jq-check] [body]
probe() {
  local label="$1" reqd="$2" method="$3" path="$4" check="${5:-}" body="${6:-}"
  local url="${BASE}${path}"
  local hdrs=(-H "Accept: application/json")
  [[ -n "$KEY" ]] && hdrs+=(-H "X-API-Key: ${KEY}")

  local tmp; tmp=$(mktemp)
  local code
  if [[ -n "$body" ]]; then
    code=$(curl -s -o "$tmp" -w '%{http_code}' --max-time 15 \
      -X "$method" "${hdrs[@]}" -H 'Content-Type: application/json' -d "$body" "$url" 2>/dev/null)
  else
    code=$(curl -s -o "$tmp" -w '%{http_code}' --max-time 15 \
      -X "$method" "${hdrs[@]}" "$url" 2>/dev/null)
  fi

  local status="FAIL" colour="$R"
  if [[ "$code" =~ ^(200|201|204)$ ]]; then
    if [[ -z "$check" ]] || jq -e "$check" <"$tmp" >/dev/null 2>&1; then
      status="PASS"; colour="$G"; PASS=$((PASS+1))
    else
      status="FAIL (shape)"; FAIL=$((FAIL+1))
    fi
  elif [[ "$code" == "404" && "$reqd" == "optional" ]]; then
    status="SKIP (404)"; colour="$Y"; SKIP=$((SKIP+1))
  elif [[ "$code" == "401" || "$code" == "403" ]]; then
    if [[ -z "$KEY" ]]; then
      status="SKIP (no key)"; colour="$Y"; SKIP=$((SKIP+1))
    else
      status="FAIL (auth)"; FAIL=$((FAIL+1))
    fi
  else
    FAIL=$((FAIL+1))
  fi

  printf '%s%-5s%s  %s %-50s  [%s]\n' "$colour" "$status" "$Z" "$method" "$path" "$code"
  [[ "$VERBOSE" == 1 && "$status" != "PASS" ]] && { echo "  ↳ $(head -c 200 "$tmp")"; echo; }
  RESULTS+=("$status|$method $path|$code")
  rm -f "$tmp"
}

# probe_oai <verb> [extra-args]
probe_oai() {
  local verb="$1" extra="${2:-}"
  local path="/oai?verb=${verb}${extra}"
  local url="${BASE}${path}"
  local tmp; tmp=$(mktemp)
  local code
  code=$(curl -s -o "$tmp" -w '%{http_code}' --max-time 15 "$url" 2>/dev/null)
  local ok="FAIL" colour="$R"
  if [[ "$code" == "200" ]] && grep -q "<OAI-PMH" "$tmp" && ! grep -q "<error code=" "$tmp"; then
    ok="PASS"; colour="$G"; PASS=$((PASS+1))
  elif [[ "$code" == "200" ]] && grep -q '<error code="noRecordsMatch"' "$tmp" && [[ "$verb" == List* ]]; then
    # OAI-PMH 3.6: an empty repository answers noRecordsMatch (Export-Only 3.1).
    ok="SKIP"; colour="$Y"; SKIP=$((SKIP+1))
  else
    FAIL=$((FAIL+1))
  fi
  printf '%s%-5s%s  OAI %-48s  [%s]\n' "$colour" "$ok" "$Z" "$verb${extra:+ ${extra#&}}" "$code"
  RESULTS+=("$ok$([[ "$ok" == SKIP ]] && echo ' (noRecordsMatch: nothing published)')|OAI $verb${extra:+ ${extra#&}}|$code")
  rm -f "$tmp"
}

# Where the specification's schemas and shapes are: beside the probe, when it
# runs from the repository. Run from elsewhere, those checks are skipped.
SPEC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# check_validate <label> <validate.py arguments...>: a schema, shape, parity or
# rico_ld check by conformance/validate.py; skipped, never passed, without it.
check_validate() {
  local label="$1"; shift
  if [[ ! -f "${SPEC_DIR}/conformance/validate.py" ]] || ! command -v python3 >/dev/null 2>&1; then
    record "SKIP (no validator)" "$label" "--"; return
  fi
  local out code
  out=$(python3 "${SPEC_DIR}/conformance/validate.py" "$@" 2>&1); code=$?
  case $code in
    0) record PASS "$label" "ok" ;;
    3) record "SKIP ($out)" "$label" "--" ;;
    *) [[ "$VERBOSE" == 1 ]] && echo "  ↳ ${out:0:300}"; record "FAIL (invalid)" "$label" "${out:0:60}" ;;
  esac
}

# fetch <path> <file> [accept]: GET into a file; prints "<code> <content-type>".
fetch() {
  curl -s -o "$2" -w '%{http_code} %{content_type}' --max-time 15 -H "Accept: ${3:-application/json}" "${BASE}$1" 2>/dev/null
}

# ---- header ----------------------------------------------------

echo "${B}OpenRiC conformance probe${Z}"
echo "base:    $BASE"
echo "key:     $([[ -n "$KEY" ]] && echo 'yes (write+delete probes enabled)' || echo 'no  (read-only probes only)')"
echo "profile: $([[ -n "$PROFILE" ]] && echo "$PROFILE" || echo '(all — full-surface probe)')"
echo
echo "----------------------------------------------------------------"

# ---- §0 always-on: service description + health ----------------
#      These run regardless of profile — they're the bare minimum
#      for any conformance claim.

probe "api-info" required GET "/"               '.name'
probe "health"   required GET "/health"         '.status == "ok"'

# If a profile was requested, verify the server declares it.
if [[ -n "$PROFILE" ]]; then
  IFS=',' read -ra REQUESTED_PROFILES <<< "$PROFILE"
  for rp in "${REQUESTED_PROFILES[@]}"; do
    probe_profile_declared "$rp"
  done
fi

# ---- §1 Core Discovery — records, agents, repositories, vocab, autocomplete ----
# Maps to core-discovery.md §2.1 (ten endpoints).

# Core Discovery 0.4.0 §3.3: openric:items plus integer total, page and limit.
LIST_SHAPE='(."@type" | test("List$")) and (."openric:items" | type == "array") and ([."openric:total", ."openric:page", ."openric:limit"] | all(type == "number"))'

if in_profile "core-discovery"; then
  probe "vocabulary"   required GET "/vocabulary"              '.classes | type == "array"'
  probe "autocomplete" required GET "/autocomplete?q=a&limit=1" '(type == "array") or (.results | type == "array")'

  probe "list-records"      required GET "/records"      "$LIST_SHAPE"
  probe_show_first "show-record" "/records" "/records"

  probe "list-agents"       required GET "/agents"       "$LIST_SHAPE"
  probe_show_first "show-agent" "/agents" "/agents"

  probe "list-repositories" required GET "/repositories" "$LIST_SHAPE"
  probe_show_first "show-repository" "/repositories" "/repositories"

  # Section 6, steps 3 and 4: the JSON Schemas and the Core Discovery SHACL shapes.
  CD_DIR=$(mktemp -d)
  for spec in "/|service-description" "/vocabulary|vocabulary" "/records|list" "/agents|list" "/repositories|list" "/autocomplete?q=ab|autocomplete" "/records/no-such-key-0|error"; do
    path="${spec%%|*}"; schema="${spec##*|}"; file="$CD_DIR/$(printf '%s' "$path" | tr -c 'a-z0-9' '_').json"
    fetch "$path" "$file" >/dev/null
    check_validate "schema ${schema}: GET ${path}" schema "${SPEC_DIR}/schemas/${schema}.schema.json" "$file"
  done
  CD_DOCS=()
  for pair in records:record agents:agent repositories:repository; do
    list="${pair%%:*}"; schema="${pair##*:}"
    key=$(jq -r '(."openric:items" // ."ric:items" // [])[0]["@id"] // empty' "$CD_DIR/_${list}.json" 2>/dev/null | sed 's|.*/||')
    if [[ -n "$key" ]]; then
      fetch "/${list}/${key}" "$CD_DIR/one-${list}.json" 'application/ld+json' >/dev/null
      check_validate "schema ${schema}: GET /${list}/{key}" schema "${SPEC_DIR}/schemas/${schema}.schema.json" "$CD_DIR/one-${list}.json"
      CD_DOCS+=("$CD_DIR/one-${list}.json")
    fi
  done
  # Mapping "Every emitted RiC entity MUST have a stable, dereferenceable @id" (core-discovery.md: @id
  # dereferenceable, SHOULD answer by content negotiation). The first record, agent and repository listed: their
  # @id, fetched as JSON-LD (redirects followed), describes itself by the same @id. Fetched as a browser would,
  # it should not be 404; that part is advisory (a SHOULD), shown without failing the run (27 Nov 2026).
  for list in records agents repositories; do
    one=${list%s}; [[ "$list" == repositories ]] && one=repository
    iri=$(jq -r '(."openric:items" // ."ric:items" // [])[0]["@id"] // empty' "$CD_DIR/_${list}.json" 2>/dev/null)
    if [[ -z "$iri" ]]; then
      record "SKIP (list empty)" "a listed ${one} @id dereferences to itself" "--"; continue
    fi
    out=$(curl -s -L --max-time 15 -w '\n%{http_code}' -H 'Accept: application/ld+json' "$iri" 2>/dev/null || true)
    got=$(printf '%s' "${out%$'\n'*}" | jq -r '."@id" // empty' 2>/dev/null || true)
    [[ "$got" == "$iri" ]] && record PASS "a listed ${one} @id dereferences to itself" "${out##*$'\n'}" \
                           || record FAIL "a listed ${one} @id dereferences to itself" "${iri} -> ${got:-no @id} (${out##*$'\n'})"
    html=$(curl -s -o /dev/null -L --max-time 15 -w '%{http_code}' -H 'Accept: text/html' "$iri" 2>/dev/null || true)
    [[ "$html" =~ ^2 ]] && record PASS "a listed ${one} @id opens in a browser (advisory)" "$html" \
                        || record "SKIP (advisory: ${html})" "a listed ${one} @id opens in a browser (advisory)" "$html"
  done
  if [[ ${#CD_DOCS[@]} -gt 0 ]]; then
    check_validate "shacl core-discovery: the entities above" shacl "${SPEC_DIR}/shapes/profiles/core-discovery.shacl.ttl" "${CD_DOCS[@]}"
  else
    record "SKIP (lists empty)" "shacl core-discovery" "--"
  fi
  rm -rf "$CD_DIR"
fi

# ---- §2 Authority & Context — places, rules, activities ----
if in_profile "authority-context"; then
  probe "list-places"     required GET "/places"     "$LIST_SHAPE"
  probe_show_first "show-place"    "/places"     "/places"
  probe "list-rules"      required GET "/rules"      "$LIST_SHAPE"
  probe_show_first "show-rule"     "/rules"      "/rules"
  probe "list-activities" required GET "/activities" "$LIST_SHAPE"
  probe_show_first "show-activity" "/activities" "/activities"
  probe "places-flat"     optional GET "/places/flat" '.items | type == "array"'
fi

# ---- §2b Provenance & Event - activity bodies (provenance-event.md §6) ----
# Read-only. Checks the list and up to PE_MAX activities (default 25) against
# §6 rules 1-6 in jq, which approximates the profile's SHACL shapes; rule 7
# needs a graph walk and is reported as skipped.
if in_profile "provenance-event"; then
  PE_MAX="${PE_MAX:-25}"
  PE_DIR=$(mktemp -d)
  code=$(curl -s -o "$PE_DIR/list.json" -w '%{http_code}' --max-time 15 \
    -H 'Accept: application/json' "${BASE}/activities?limit=${PE_MAX}" 2>/dev/null)
  ids=$(jq -r '(."openric:items" // ."ric:items" // [])[]["@id"] // empty' "$PE_DIR/list.json" 2>/dev/null | sed 's|.*/||')
  n=0
  for id in $ids; do
    curl -s --max-time 15 -H 'Accept: application/json' "${BASE}/activities/${id}" >"$PE_DIR/a-${id}.json" 2>/dev/null
    n=$((n+1)); sleep "${PE_PAUSE:-1}"
  done

  # One line per broken rule: "<rule> <activity id>". Targets may be one stub or
  # an array; @type may be a string or an array.
  PE_RULES='
    def many: if type == "array" then .[] else . end;
    def types: [."@type"? // empty | many];
    def kind: ((."rico:hasActivityType" // empty | many | (."@id"? // .)) // "") | tostring;
    def dated: [."rico:isAssociatedWithDate" // empty | many | select(type == "object" and (types | index("openricx:DateRange")))] | length > 0;
    def results: [(."rico:resultsOrResultedIn", ."rico:affectsOrAffected") // empty | many];
    def agents: [(."rico:hasOrHadParticipant", ."rico:isOrWasPerformedBy") // empty | many];
    ."@id" as $id
    | (if types != ["rico:Activity"] then "1 \($id)" else empty end),
      (if (kind | test("/production$")) and ((results | length) == 0 or (agents | length) == 0 or (dated | not)) then "2 \($id)" else empty end),
      (if (kind | test("/accumulation$")) and ((results | length) == 0 or (dated | not)) then "3 \($id)" else empty end),
      (if dated | not then "4 \($id)" else empty end),
      (agents[] | select((types | length) == 0 or ((types - ["rico:Person","rico:CorporateBody","rico:Family","rico:Mechanism","rico:Agent"]) | length) > 0) | "5 \($id)"),
      (results[] | select((types | length) == 0 or ((types - ["rico:RecordSet","rico:Record","rico:RecordPart","rico:Instantiation"]) | length) > 0) | "6 \($id)")'
  : >"$PE_DIR/broken"
  jq -r '(."openric:items" // ."ric:items" // [])[] | ."@id" as $id | [."@type" // empty] | flatten | select(. != ["rico:Activity"]) | "1 \($id) (list)"' \
    "$PE_DIR/list.json" >>"$PE_DIR/broken" 2>/dev/null
  for f in "$PE_DIR"/a-*.json; do
    [[ -e "$f" ]] || continue
    jq -r "$PE_RULES" "$f" >>"$PE_DIR/broken" 2>/dev/null || echo "0 ${f##*/a-}" >>"$PE_DIR/broken"
  done
  has_kind() { jq -e --arg k "$1" '[(."rico:hasActivityType" // empty) | if type == "array" then .[] else . end | (."@id"? // .) | tostring | select(test("/" + $k + "$"))] | length > 0' "$PE_DIR"/a-*.json 2>/dev/null | grep -q true; }

  if [[ "$n" == 0 ]]; then
    record "SKIP (no activities)" "activity bodies follow §6 (none to check)" "$code"
  else
    pe_rule() {  # pe_rule <rule> <label> [kind that must exist]
      local first; first=$(awk -v r="$1" '$1 == r {print $2, $3; exit}' "$PE_DIR/broken")
      if [[ -n "${3:-}" ]] && ! has_kind "$3"; then
        record "SKIP (no $3 activity in sample)" "$2" "n=$n"
      elif [[ -n "$first" ]]; then
        record "FAIL" "$2 - e.g. ${first##*/}" "n=$n"
      else
        record PASS "$2" "n=$n"
      fi
    }
    pe_rule 0 "every activity body is JSON (§6)"
    pe_rule 1 "@type is rico:Activity, in the list too (§6.1)"
    pe_rule 2 "production: results, participant, DateRange (§6.2)" production
    pe_rule 3 "accumulation: results and DateRange (§6.3)" accumulation
    pe_rule 4 "every activity has a DateRange (§6.4)"
    pe_rule 5 "participants are Agent types (§6.5)"
    pe_rule 6 "results are record resources or instantiations (§6.6)"
  fi
  record "SKIP (needs a graph walk)" "activity reachable from a record (§6.7)" "--"
  rm -rf "$PE_DIR"
fi

# ---- §3 Digital Object Linkage — instantiations, functions ----
if in_profile "digital-object-linkage"; then
  probe "list-instantiations" required GET "/instantiations" "$LIST_SHAPE"
  probe_show_first "show-instantiation" "/instantiations" "/instantiations"
  probe "list-functions"      optional GET "/functions"      "$LIST_SHAPE"
  probe_show_first "show-function"      "/functions"      "/functions"
fi

# ---- §4 Graph Traversal — graph, relation-types ----
if in_profile "graph-traversal"; then
  # /relation-types is defined by the Viewing API (viewing-api.md), not named by the Graph Traversal profile, so a
  # server without it is not failed here (openric/spec#75, 27 Nov 2026). Its shape is still checked where it exists.
  probe "relation-types" optional GET "/relation-types" '.items | type == "array"'

  # Discover a seed URI for the graph probe. Uses the first place returned
  # (requires Authority & Context on the server to produce a seed; falls back
  # to records if places aren't available).
  SEED_URI=$(curl -s --max-time 10 "${BASE}/places?limit=1" | \
    jq -r '(."openric:items" // ."ric:items" // .items // [])[0]["@id"] // empty' 2>/dev/null || true)
  if [[ -z "$SEED_URI" ]]; then
    SEED_URI=$(curl -s --max-time 10 "${BASE}/records?limit=1" | \
      jq -r '(."openric:items" // ."ric:items" // .items // [])[0]["@id"] // empty' 2>/dev/null || true)
  fi

  if [[ -n "$SEED_URI" ]]; then
    SEED_ENC=$(printf '%s' "$SEED_URI" | jq -sRr @uri)
    probe "graph-seed" required GET "/graph?uri=${SEED_ENC}&depth=1" '."@type" == "openric:Subgraph"'

    # Graph Primitives section 6, invariant 7 (spec v0.51.0): a node that stands
    # for an API entity carries the entity's API @id. The seed came from the
    # server's own list endpoint, so the root must be exactly that @id; and one
    # other record or agent node, fetched as JSON-LD, must describe itself by
    # the same id. Places are not sampled: a server may type place access-point
    # terms as rico:Place, and the invariant lets those keep their own ids.
    GRAPH_BODY=$(curl -s --max-time 15 -H 'Accept: application/json' "${BASE}/graph?uri=${SEED_ENC}&depth=1" 2>/dev/null || true)
    SEEN_TYPES=$(node_types "$GRAPH_BODY")
    ROOT_ID=$(printf '%s' "$GRAPH_BODY" | jq -r '."openric:root" // .root // empty' 2>/dev/null || true)
    if [[ "$ROOT_ID" == "$SEED_URI" ]]; then
      record PASS "graph root is the seed's API @id (invariant 7)" "ok"
    else
      record FAIL "graph root is the seed's API @id (invariant 7)" "${ROOT_ID:-none}"
    fi
    # The seed may be a place, and a record's graph may hold only a finding
    # aid, so the second check walks the first records' graphs. A record or
    # agent node is dereferenced: 404 or 410 means the API does not serve it
    # as an entity, which the invariant allows, so the next node is tried; a
    # document whose @id differs from the node id is a failure. Every graph
    # walked also feeds the invariant 5 check below.
    DEREF_RESULT=""
    DEREF_TRIED=" "
    for REC_URI in $(curl -s --max-time 10 "${BASE}/records?limit=10" | \
        jq -r '(."openric:items" // ."ric:items" // .items // [])[]["@id"] // empty' 2>/dev/null || true); do
      GRAPH_BODY=$(curl -s --max-time 15 -H 'Accept: application/json' "${BASE}/graph?uri=$(printf '%s' "$REC_URI" | jq -sRr @uri)&depth=1" 2>/dev/null || true)
      SEEN_TYPES+=$'\n'$(node_types "$GRAPH_BODY")
      [[ -n "$DEREF_RESULT" ]] && continue
      for OTHER_ID in $(printf '%s' "$GRAPH_BODY" | jq -r --arg r "$REC_URI" '(."openric:nodes" // .nodes // [])[] | select(.id != $r) | select((.type // "") | test("(Record|RecordSet|RecordPart|Person|CorporateBody|Family|Agent)$")) | .id' 2>/dev/null || true); do
        [[ "$DEREF_TRIED" == *" $OTHER_ID "* ]] && continue
        DEREF_TRIED+="$OTHER_ID "
        DEREF_OUT=$(curl -s -L --max-time 15 -w '\n%{http_code}' -H 'Accept: application/ld+json' "$OTHER_ID" 2>/dev/null || true)
        DEREF_CODE=${DEREF_OUT##*$'\n'}
        [[ "$DEREF_CODE" == "404" || "$DEREF_CODE" == "410" ]] && continue
        DEREF_ID=$(printf '%s' "${DEREF_OUT%$'\n'*}" | jq -r '."@id" // empty' 2>/dev/null || true)
        if [[ "$DEREF_ID" == "$OTHER_ID" ]]; then
          DEREF_RESULT="PASS|ok"
        else
          DEREF_RESULT="FAIL|${OTHER_ID} -> ${DEREF_ID:-no @id} (${DEREF_CODE})"
        fi
        break
      done
    done
    if [[ -n "$DEREF_RESULT" ]]; then
      record "${DEREF_RESULT%%|*}" "a record or agent node dereferences to itself (invariant 7)" "${DEREF_RESULT#*|}"
    else
      record "SKIP (no record or agent node the API serves)" "a record or agent node dereferences to itself (invariant 7)" "--"
    fi
    # Invariant 5 over every node of every graph fetched above.
    BAD_TYPES=""
    TYPE_COUNT=0
    while IFS= read -r T; do
      [[ -z "$T" ]] && continue
      TYPE_COUNT=$((TYPE_COUNT+1))
      case "$T" in
        rico:*) [[ "$RICO_CLASSES" == *" ${T#rico:} "* ]] && continue ;;
        https://www.ica.org/standards/RiC/ontology\#*) [[ "$RICO_CLASSES" == *" ${T#*#} "* ]] && continue ;;
        openricx:*) [[ "$OPENRICX_CLASSES" == *" ${T#openricx:} "* ]] && continue ;;
        https://openric.org/ns/ext/v1\#*) [[ "$OPENRICX_CLASSES" == *" ${T#*#} "* ]] && continue ;;
      esac
      [[ " $BAD_TYPES " == *" $T "* ]] || BAD_TYPES="${BAD_TYPES:+$BAD_TYPES }$T"
    done <<< "$SEEN_TYPES"
    if (( TYPE_COUNT == 0 )); then
      record "SKIP (no nodes)" "every node type is a RiC-O or OpenRiC class (invariant 5)" "--"
    elif [[ -z "$BAD_TYPES" ]]; then
      record PASS "every node type is a RiC-O or OpenRiC class (invariant 5)" "${TYPE_COUNT} nodes"
    else
      record FAIL "every node type is a RiC-O or OpenRiC class (invariant 5)" "$BAD_TYPES"
    fi
  else
    printf '%s%-5s%s  GET  %-50s  [--]\n' "$Y" "SKIP" "$Z" "/graph (no seed URI available)"
    SKIP=$((SKIP+1))
    RESULTS+=("SKIP|GET /graph|no-seed")
  fi
fi

# ---- SPARQL Access (draft profile) ----
# Required when the run asks for sparql-access by name; optional in a full
# run, because servers that do not offer SPARQL legitimately 404 here.
if in_profile "sparql-access"; then
  SPARQL_LEVEL=optional
  [[ ",${PROFILE}," == *",sparql-access,"* ]] && SPARQL_LEVEL=required

  # SPARQL probe — URL-encode the query body via jq @uri to avoid curl
  # globbing the `{...}` and to escape `?` in variables (`?s ?p ?o`).
  # Asserts canonical SPARQL Results JSON shape (head.vars is an array)
  # so a server wrapping the result in a non-canonical envelope is
  # caught here, not silently passed.
  SPARQL_Q=$(printf '%s' 'SELECT * WHERE { ?s ?p ?o } LIMIT 1' | jq -sRr @uri)
  probe "sparql"      "$SPARQL_LEVEL" GET "/sparql?query=${SPARQL_Q}" '(.head.vars | type) == "array"'

  # SPARQL dataset description: the void:Dataset endpoint at /sparql/info.
  probe "sparql-info" "$SPARQL_LEVEL" GET "/sparql/info"                '.'

  # Advisory (27 Nov 2026): the first five records and agents the API lists are subjects in the SPARQL dataset. The
  # profile has no MUST that the dataset matches the API, so a miss is shown, not failed; it is how a graph that has
  # stopped being rebuilt shows up. Proposed as a SHOULD for the first minor release after the freeze.
  SP_MISS=0; SP_ASKED=0
  for list in records agents; do
    for iri in $(curl -s --max-time 15 "${BASE}/${list}?limit=5" | jq -r '(."openric:items" // ."ric:items" // [])[]["@id"] // empty' 2>/dev/null || true); do
      q=$(printf 'ASK { <%s> ?p ?o }' "$iri" | jq -sRr @uri)
      ans=$(curl -s --max-time 15 -H 'Accept: application/sparql-results+json' "${BASE}/sparql?query=${q}" | jq -r '.boolean // empty' 2>/dev/null || true)
      [[ -z "$ans" ]] && continue
      SP_ASKED=$((SP_ASKED+1)); [[ "$ans" == "true" ]] || SP_MISS=$((SP_MISS+1))
    done
  done
  if (( SP_ASKED == 0 )); then
    record "SKIP (no SPARQL answer)" "listed entities are in the SPARQL dataset (advisory)" "--"
  elif (( SP_MISS == 0 )); then
    record PASS "listed entities are in the SPARQL dataset (advisory)" "${SP_ASKED} of ${SP_ASKED}"
  else
    record "SKIP (advisory: ${SP_MISS} of ${SP_ASKED} missing)" "listed entities are in the SPARQL dataset (advisory)" "${SP_MISS} missing"
  fi

  # Advisory (29 Nov 2026): questions an archivist asks, each as a standard SPARQL 1.1 ASK. Every relation is asked in
  # both directions (a ^ path) and in its common forms, so the answer does not depend on which way a server writes it
  # (SPARQL Access 4.4) or on a reasoner. An unanswered question is shown, not failed: it depends on the server's data.
  # It is how the reference graph's missing hierarchy (until service v0.18.16) would have shown. The idea follows the
  # competency questions of ArCo (Carriero et al. 2019); several follow the queries of T. Kuboyama, Records in
  # Contexts: An Introduction (CC BY 4.0).
  CQ_P='PREFIX rico: <https://www.ica.org/standards/RiC/ontology#> PREFIX openricx: <https://openric.org/ns/ext/v1#>'
  CQ_REC='VALUES ?rt { rico:Record rico:RecordSet rico:RecordPart } ?r a ?rt .'
  CQ_AGT='VALUES ?at { rico:Agent rico:Person rico:CorporateBody rico:Family rico:Group rico:Position rico:Mechanism }'
  CQ_ANSWERED=0; CQ_ASKED=0
  while IFS='|' read -r label query; do
    [[ -z "$label" ]] && continue
    q=$(printf '%s ASK { %s }' "$CQ_P" "$query" | jq -sRr @uri)
    ans=$(curl -s --max-time 30 -H 'Accept: application/sparql-results+json' "${BASE}/sparql?query=${q}" | jq -r '.boolean // empty' 2>/dev/null || true)
    CQ_ASKED=$((CQ_ASKED+1))
    case "$ans" in
      true) CQ_ANSWERED=$((CQ_ANSWERED+1)); record PASS "question: ${label} (advisory)" "answered" ;;
      false) record "SKIP (advisory: no answer in the data)" "question: ${label} (advisory)" "--" ;;
      *) record "SKIP (advisory: the endpoint gave no ASK answer)" "question: ${label} (advisory)" "--" ;;
    esac
  done <<CQS
what is this record called?|${CQ_REC} ?r rico:title|rico:name ?t .
which record set is this record in?|${CQ_REC} ?r rico:isOrWasIncludedIn|rico:isDirectlyIncludedIn|^rico:includesOrIncluded|^rico:directlyIncludes|rico:isOrWasPartOf ?s .
what lies two levels below a record set?|${CQ_REC} ?r (rico:isOrWasIncludedIn|rico:isDirectlyIncludedIn|^rico:includesOrIncluded|^rico:directlyIncludes)/(rico:isOrWasIncludedIn|rico:isDirectlyIncludedIn|^rico:includesOrIncluded|^rico:directlyIncludes) ?top .
who created this record?|${CQ_REC} ?r rico:hasCreator|^rico:isCreatorOf|rico:hasOrganicProvenance|^rico:isOrganicProvenanceOf|rico:hasAuthor|^rico:isAuthorOf ?a .
who holds this record?|${CQ_REC} ?r rico:hasOrHadHolder|^rico:isOrWasHolderOf ?h .
when was this record made?|${CQ_REC} { ?r rico:beginningDate|rico:endDate|rico:date|rico:hasCreationDate ?d } UNION { ?r rico:isAssociatedWithDate|openricx:hasDateRangeSet ?dn . ?dn rico:beginningDate|rico:endDate|rico:expressedDate|rico:normalizedDateValue ?d }
what is this record about?|${CQ_REC} ?r rico:hasOrHadSubject|^rico:isOrWasSubjectOf ?x .
is there a copy I can see or use?|${CQ_REC} ?r rico:hasOrHadInstantiation|^rico:isOrWasInstantiationOf ?i .
what activity produced this record, and who took part?|?act a rico:Activity ; rico:resultsOrResultedIn|^rico:resultsOrResultedFrom ?r ; rico:hasOrHadParticipant|^rico:isOrWasParticipantIn|rico:isOrWasPerformedBy|^rico:performsOrPerformed ?p .
what is this person or body called?|${CQ_AGT} ?a a ?at ; rico:name|rico:hasOrHadAgentName ?n .
which records did this agent create?|${CQ_AGT} ?a a ?at ; ^rico:hasCreator|rico:isCreatorOf|^rico:hasOrganicProvenance|rico:isOrganicProvenanceOf ?r .
which place lies within which?|?pl a rico:Place ; rico:isOrWasPartOf|^rico:hasOrHadPart|rico:isOrWasContainedBy|^rico:containsOrContained ?wider .
CQS
  echo "  archivist questions answered: ${CQ_ANSWERED} of ${CQ_ASKED}"
fi

# ---- §5 Export-Only (OAI-PMH) ----
if in_profile "export-only"; then
  probe_oai "Identify"
  probe_oai "ListMetadataFormats"
  probe_oai "ListSets"
  probe_oai "ListIdentifiers" "&metadataPrefix=oai_dc"
  probe_oai "ListRecords"     "&metadataPrefix=oai_dc"
  probe_oai "ListRecords"     "&metadataPrefix=rico_ld"

  EO_DIR=$(mktemp -d)
  # Check 6: an unknown verb gets the protocol's badVerb envelope, not problem+json.
  read -r code ctype < <(fetch "/oai?verb=Frobnicate" "$EO_DIR/badverb.xml" 'text/xml')
  if [[ "$code" == "200" && "$ctype" == *xml* ]] && grep -q '<error code="badVerb"' "$EO_DIR/badverb.xml"; then
    record PASS "OAI badVerb envelope" "$code"
  else
    record "FAIL (no badVerb error)" "OAI badVerb envelope" "$code"
  fi
  # Check 5: GetRecord in both formats, for the first record harvested.
  fetch "/oai?verb=ListIdentifiers&metadataPrefix=oai_dc" "$EO_DIR/ids.xml" 'text/xml' >/dev/null
  first=$(grep -o '<identifier>[^<]*</identifier>' "$EO_DIR/ids.xml" | head -1 | sed -e 's/<identifier>//' -e 's/<\/identifier>//')
  if [[ -n "$first" ]]; then
    probe_oai "GetRecord" "&metadataPrefix=oai_dc&identifier=${first}"
    probe_oai "GetRecord" "&metadataPrefix=rico_ld&identifier=${first}"
    # Check 4: the rico_ld document is wrapped, parses, and meets the Core Discovery shapes.
    fetch "/oai?verb=GetRecord&metadataPrefix=rico_ld&identifier=${first}" "$EO_DIR/ricold.xml" 'text/xml' >/dev/null
    check_validate "rico_ld wrapper and JSON-LD" ricold "$EO_DIR/ricold.xml" "$EO_DIR/ricold.jsonld"
    [[ -s "$EO_DIR/ricold.jsonld" ]] && check_validate "shacl core-discovery: a rico_ld document" shacl "${SPEC_DIR}/shapes/profiles/core-discovery.shacl.ttl" "$EO_DIR/ricold.jsonld"
  else
    record "SKIP (nothing harvested)" "OAI GetRecord" "--"
  fi
  # Checks 7 to 9: the per-record export, its three formats and its 404.
  key=$(curl -s --max-time 15 -H 'Accept: application/json' "${BASE}/records?limit=1" | jq -r '(."openric:items" // ."ric:items" // [])[0]["@id"] // empty' 2>/dev/null | sed 's|.*/||')
  [[ -z "$key" && -n "$first" ]] && key="${first##*:}"
  if [[ -n "$key" ]]; then
    disposition=$(curl -s -D - -o "$EO_DIR/export.jsonld" --max-time 15 -H 'Accept: application/ld+json' "${BASE}/records/${key}/export" 2>/dev/null | tr -d '\r' | grep -i '^content-disposition:')
    read -r code ctype < <(fetch "/records/${key}/export" "$EO_DIR/export.jsonld" 'application/ld+json')
    if [[ "$code" == "200" && "$ctype" == application/ld+json* && "$disposition" == *attachment* ]] && jq -e '(."@graph" | type == "array") and (."@graph" | length > 0)' "$EO_DIR/export.jsonld" >/dev/null 2>&1; then
      record PASS "GET /records/{key}/export (JSON-LD @graph)" "$code"
    else
      record "FAIL (shape)" "GET /records/{key}/export (JSON-LD @graph)" "$code"
    fi
    read -r tcode ttype < <(fetch "/records/${key}/export?format=ttl" "$EO_DIR/export.ttl" 'text/turtle')
    read -r rcode rtype < <(fetch "/records/${key}/export?format=rdf" "$EO_DIR/export.rdf" 'application/rdf+xml')
    if [[ "$tcode" == "200" && "$ttype" == text/turtle* && "$rcode" == "200" && "$rtype" == application/rdf+xml* ]]; then
      record PASS "GET /records/{key}/export?format=ttl and rdf" "$tcode"
      check_validate "export: one triple set in the three formats" triples "$EO_DIR/export.jsonld" json-ld "$EO_DIR/export.ttl" turtle "$EO_DIR/export.rdf" xml
    else
      record "FAIL (content type)" "GET /records/{key}/export?format=ttl and rdf" "$tcode/$rcode"
    fi
  else
    record "SKIP (nothing published)" "GET /records/{key}/export" "--"
  fi
  read -r code ctype < <(fetch "/records/no-such-slug-0/export" "$EO_DIR/missing.json" 'application/ld+json')
  if [[ "$code" == "404" && "$ctype" == application/problem+json* ]]; then
    record PASS "GET /records/{missing}/export is a 404 problem" "$code"
  else
    record "FAIL (not a problem+json 404)" "GET /records/{missing}/export is a 404 problem" "$code"
  fi
  rm -rf "$EO_DIR"
fi

# ---- §6 Round-Trip Editing - write surface (needs KEY) ----
# Follows round-trip-editing.md §6. Never point this at a production service:
# it creates, changes and deletes data. Run it against a disposable server.
#
#   KEY             write + delete scopes (required for this section)
#   WRITE_ONLY_KEY  write scope only - checks a delete is refused (§6.7)
#
# Covers §6.1-6.4 for all eight entity types and for relations (§6.5), §6.6,
# §6.7 (with WRITE_ONLY_KEY), §6.8 (409 deleting a record that has children)
# and §6.9 (422 for a body missing its required field, per type).

# rte_cycle <type> <create-body> <patch-field> [write-only-key]
# Create, read the href, update and see the change, delete, see 404, and find
# create, update and delete in the revision list. Prints the new id.
rte_cycle() {
  local t="$1" b="$2" field="$3" wo="${4:-}" code body id href
  read -r code body <<<"$(http POST "/$t" "$KEY" "$b")"
  id=$(jq -r '.id // empty' <<<"$body" 2>/dev/null)
  href=$(jq -r '.href // empty' <<<"$body" 2>/dev/null)
  if [[ "$code" != "201" || -z "$id" ]]; then
    record "FAIL" "POST /$t creates, with an id (§6.1)" "$code"; return
  fi
  record PASS "POST /$t creates, with an id (§6.1)" "$code"
  local show="/$t/${id}"
  if [[ -n "$href" ]]; then
    show="${href#*/api/ric/v1}"
    read -r code _ <<<"$(http GET "$show")"
    [[ "$code" == "200" ]] && record PASS "/$t create href resolves (§6.1)" "$code" \
                           || record "FAIL" "/$t create href resolves (§6.1)" "$code"
  fi

  read -r code body <<<"$(http PATCH "/$t/${id}" "$KEY" "{\"${field}\":\"updated by the probe\"}")"
  [[ "$code" == "200" ]] && jq -e '.success == true' <<<"$body" >/dev/null 2>&1 \
    && record PASS "PATCH /$t/{id} succeeds (§6.2)" "$code" \
    || record "FAIL" "PATCH /$t/{id} succeeds (§6.2)" "$code"
  read -r code body <<<"$(http GET "$show")"
  grep -q "updated by the probe" <<<"$body" \
    && record PASS "GET after PATCH shows the change on /$t (§6.2)" "$code" \
    || record "FAIL" "GET after PATCH shows the change on /$t (§6.2)" "$code"

  if [[ -n "$wo" ]]; then
    read -r code _ <<<"$(http DELETE "/$t/${id}" "$wo")"
    [[ "$code" == "403" ]] && record PASS "DELETE with a write-only key is 403 (§6.7)" "$code" \
                           || record "FAIL" "DELETE with a write-only key is 403 (§6.7)" "$code"
  fi

  read -r code body <<<"$(http DELETE "/$t/${id}" "$KEY")"
  [[ "$code" == "200" ]] && record PASS "DELETE /$t/{id} succeeds (§6.3)" "$code" \
                         || record "FAIL" "DELETE /$t/{id} succeeds (§6.3)" "$code"
  read -r code _ <<<"$(http GET "$show")"
  [[ "$code" == "404" ]] && record PASS "GET /$t after delete is 404 (§6.3)" "$code" \
                         || record "FAIL" "GET /$t after delete is 404 (§6.3)" "$code"

  read -r code body <<<"$(http GET "/$t/${id}/revisions")"
  if [[ "$code" == "200" ]] && jq -e '."@type" == "openric:RevisionList"
        and ([.items[].action] | (index("create") != null and index("update") != null and index("delete") != null))' \
        <<<"$body" >/dev/null 2>&1; then
    record PASS "/$t revisions list create, update and delete (§6.4)" "$code"
  else
    record "FAIL" "/$t revisions list create, update and delete (§6.4)" "$code"
  fi
}

if [[ -n "$KEY" ]] && in_profile "round-trip-editing"; then
  # §6.6 - a write without a key is refused.
  read -r code _ <<<"$(http POST /places "" '{"name":"Probe place without a key"}')"
  [[ "$code" == "401" ]] && record PASS "POST /places without a key is 401 (§6.6)" "$code" \
                         || record "FAIL" "POST /places without a key is 401 (§6.6)" "$code"

  # §6.9 - a body missing the type's required field is refused, for every type.
  for t in places rules activities instantiations agents records repositories functions relations; do
    read -r code _ <<<"$(http POST "/$t" "$KEY" '{}')"
    [[ "$code" == "422" ]] && record PASS "POST /$t with an empty body is 422 (§6.9)" "$code" \
                           || record "FAIL" "POST /$t with an empty body is 422 (§6.9)" "$code"
  done

  # §6.1-6.5 - the full cycle for every entity type. The write-only check
  # (§6.7) runs once, on places.
  rte_cycle places         '{"name":"Conformance probe place"}'           description "${WRITE_ONLY_KEY:-}"
  [[ -z "${WRITE_ONLY_KEY:-}" ]] && record "SKIP (no WRITE_ONLY_KEY)" "DELETE with a write-only key is 403 (§6.7)" "--"
  rte_cycle rules          '{"title":"Conformance probe rule"}'           description
  rte_cycle activities     '{"name":"Conformance probe activity"}'        description
  rte_cycle instantiations '{"title":"Conformance probe instantiation"}'  description
  rte_cycle agents         '{"name":"Conformance probe agent"}'           history
  rte_cycle records        '{"title":"Conformance probe record"}'         scope_and_content
  rte_cycle repositories   '{"name":"Conformance probe repository"}'      history
  rte_cycle functions      '{"name":"Conformance probe function"}'        description

  # §6.5 for relations: a new record and a new agent joined by a relation type
  # whose domain is Record and range Agent (has_creator on the reference
  # service), then both deleted.
  read -r _ b1 <<<"$(http POST /records "$KEY" '{"title":"Probe relation subject"}')"
  read -r _ b2 <<<"$(http POST /agents "$KEY" '{"name":"Probe relation object"}')"
  s_id=$(jq -r '.id // empty' <<<"$b1" 2>/dev/null); o_id=$(jq -r '.id // empty' <<<"$b2" 2>/dev/null)
  rtype=$(curl -s --max-time 15 "${BASE}/relation-types" | jq -r '(.items // ."openric:items" // .) as $all
    | ([$all[] | select((.metadata // "{}" | fromjson? // {}) as $m | $m.domain == "Record" and $m.range == "Agent")] + $all)[0]
    | (.code // .id // empty)' 2>/dev/null)
  if [[ -n "$s_id" && -n "$o_id" && -z "$rtype" ]]; then
    # No /relation-types catalogue to choose a type from (openric/spec#75): the profile names no fallback type.
    record "SKIP (no /relation-types catalogue)" "set up a relation between a new record and agent (§6.5)" "--"
  elif [[ -n "$s_id" && -n "$o_id" && -n "$rtype" ]]; then
    rte_cycle relations "{\"subject_id\":${s_id},\"object_id\":${o_id},\"relation_type\":\"${rtype}\"}" evidence
  else
    record "FAIL" "set up a relation between a new record and agent (§6.5)" "--"
  fi
  [[ -n "$s_id" ]] && http DELETE "/records/${s_id}" "$KEY" >/dev/null
  [[ -n "$o_id" ]] && http DELETE "/agents/${o_id}" "$KEY" >/dev/null

  # §6.8 - deleting a record that still has a child record is 409.
  read -r _ pb <<<"$(http POST /records "$KEY" '{"title":"Probe parent record"}')"
  p_id=$(jq -r '.id // empty' <<<"$pb" 2>/dev/null)
  read -r _ cb <<<"$(http POST /records "$KEY" "{\"title\":\"Probe child record\",\"parent_id\":${p_id:-0}}")"
  c_id=$(jq -r '.id // empty' <<<"$cb" 2>/dev/null)
  if [[ -n "$p_id" && -n "$c_id" ]]; then
    read -r code _ <<<"$(http DELETE "/records/${p_id}" "$KEY")"
    [[ "$code" == "409" ]] && record PASS "DELETE a record with children is 409 (§6.8)" "$code" \
                           || record "FAIL" "DELETE a record with children is 409 (§6.8)" "$code"
  else
    record "FAIL" "set up a parent and child record (§6.8)" "--"
  fi
  for i in "$c_id" "$p_id"; do [[ -n "$i" ]] && http DELETE "/records/${i}" "$KEY" >/dev/null; done
elif in_profile "round-trip-editing"; then
  # Without a key the write surface cannot be tested. Record that as skipped,
  # so a read-only run never reports Round-Trip Editing as a plain pass.
  printf '%s%-5s%s  %-54s  [--]\n' "$Y" "SKIP" "$Z" "create/update/delete round trip (no KEY; read-only run)"
  SKIP=$((SKIP+1))
  RESULTS+=("SKIP|create/update/delete round trip|no-key")
fi

# ---- summary ---------------------------------------------------

# write_json <verdict>: the run as JSON, for the published conformance matrix.
write_json() {
  [[ -z "$JSON_OUT" ]] && return 0
  local svc writes
  svc=$(curl -s --max-time 15 -H 'Accept: application/json' "${BASE}/" 2>/dev/null \
    | jq -c '{name, version, spec_version: .openric_conformance.spec_version,
              declared: [.openric_conformance.profiles[]? | {id, version, conformance}]}' 2>/dev/null)
  [[ -z "$svc" ]] && svc=null
  [[ -n "$KEY" ]] && writes=true || writes=false
  printf '%s\n' "${RESULTS[@]}" | jq -R -s \
    --arg base "$BASE" --arg profile "$PROFILE" --arg verdict "$1" \
    --arg run_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --arg probe_revision "${PROBE_REVISION:-unknown}" \
    --argjson pass "$PASS" --argjson fail "$FAIL" --argjson skip "$SKIP" \
    --argjson writes "$writes" --argjson service "$svc" \
    '{schema: "openric-probe-result/1", run_at: $run_at, probe_revision: $probe_revision,
      base: $base, profiles: ($profile | split(",") | map(select(length > 0))),
      writes_attempted: $writes, verdict: $verdict,
      counts: {pass: $pass, fail: $fail, skip: $skip}, service: $service,
      results: (split("\n") | map(select(length > 0))
                | map(split("|") | {status: .[0], check: .[1], http: .[2]}))}' > "$JSON_OUT"
}

# inconclusive: a request was still rate limited after retries, so a failure
# may be the limit, not the server. pass: nothing failed and nothing skipped.
# pass-with-skips: nothing failed, but some checks did not run (usually
# because there was no key).
RATE_LIMITED=$(wc -l <"$RL_LOG" | tr -d ' ')
if [[ $RATE_LIMITED -gt 0 ]]; then write_json inconclusive
elif [[ $FAIL -gt 0 ]]; then write_json fail
elif [[ $SKIP -gt 0 ]]; then write_json pass-with-skips
else write_json pass
fi

echo "----------------------------------------------------------------"
echo "${B}Summary${Z}: ${G}${PASS} pass${Z}, ${R}${FAIL} fail${Z}, ${Y}${SKIP} skip${Z}"
echo

if [[ $RATE_LIMITED -gt 0 ]]; then
  echo "${Y}? Inconclusive.${Z} ${RATE_LIMITED} request(s) were still refused with HTTP 429 after retrying."
  echo "  The server's rate limit, not its conformance, decided this run. Run again more slowly,"
  echo "  one profile at a time, or raise PROBE_RETRIES."
  exit 3
fi

if [[ $FAIL -gt 0 ]]; then
  echo "${R}✗ Non-conformant.${Z} Failing endpoints:"
  for r in "${RESULTS[@]}"; do
    status="${r%%|*}"; rest="${r#*|}"
    if [[ "$status" == FAIL* ]]; then
      echo "  - $rest"
    fi
  done
  exit 1
fi

echo "${G}✓ Conformant.${Z} This server implements the required OpenRiC surface."
exit 0
