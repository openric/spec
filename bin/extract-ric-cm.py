#!/usr/bin/env python3
# Copyright (C) 2026 Johan Pieterse / Plain Sailing Information Systems
# SPDX-License-Identifier: AGPL-3.0-or-later
"""
Build the RiC-CM entity reference from the official text, so the page, the
CSV and the reconciliation all come from one source.

Input: the RiC-CM 1.0.1 PDF from ICA-EGAD (CC BY 4.0), turned to text with
    pdftotext -layout RiC-CM-1.0.1.pdf ric-cm.txt
Output:
    _data/ric_cm.json                  read by /learn/entities/
    learn/ric-cm-1.0.1-entities.csv    the download

Nothing is invented: definitions are quoted, parents come from each entity's
"X is a kind of Y (RiC-Exx)" scope note, declared attributes are those in an
entity's attribute table (RiC-CM section 4) that its parent's table lacks,
and relations are read from the relation templates (section 5). The script
stops if the counts do not reconcile.

Optional, for the relation crosswalk:
    the RiC-O 1.1 list of object properties (CSV, from ICA-EGAD/RiC-O), whose
    "Corresponding component in RiC-CM" column names the RiC-CM relation; and
    the reference service's relation codes, saved from
    https://ric.openric.org/api/ric/v1/vocabulary/ric_relation_type with an
    "emitted" field per item: the predicate the service sends, which renames
    older names to RiC-O 1.1 (openric/service, AhgRic\\Support\\RicoTerms)

Usage: bin/extract-ric-cm.py ric-cm.txt [RiC-O_1-1_list-of-object-properties.csv relation-types.json]
"""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = 'https://github.com/ICA-EGAD/RiC-CM/blob/1.0.1_final/current-version/RiC-CM-1.0.1.pdf'
NAV = 'https://ric.openric.org/reference/ric-cm/1.0.1'
FIELDS = ('ID', 'Name', 'Definition', 'Scope Notes', 'Examples', 'Comments', 'Domain/Range', 'Cardinality',
          'Relation types', 'Broader relations', 'Narrower relations', 'Datatype', 'Value schema', 'Obligation',
          'Repeatability')


def clean(lines):
    """Drop page footers, page breaks and footnote markers between template lines."""
    out = []
    for line in lines:
        if line.startswith('RiC-CM Version') or line.startswith('\f'):
            continue
        out.append(line.replace('\f', ''))
    return out


def templates(lines, prefix):
    """Yield {field: [text lines]} for each ' ID   RiC-E04' style template."""
    starts = [i for i, l in enumerate(lines) if re.match(rf'^\s*ID\s+{prefix}\d+\s*$', l)]
    for n, s in enumerate(starts):
        end = starts[n + 1] if n + 1 < len(starts) else min(len(lines), s + 80)
        block, field = {}, None
        for line in lines[s:end]:
            m = re.match(r'^\s*(\S.*?)\s{2,}(\S.*)$', line)
            label = m.group(1).strip() if m else None
            if label == 'ID' and 'ID' in block:
                break  # the next template (an attribute or relation template) starts here
            if label in FIELDS:
                field = label
                block.setdefault(field, []).append(line)
            elif field and line.strip() and not re.match(r'^\d+(\.\d+)+\s', line.strip()):
                block[field].append(line)
            elif re.match(r'^\d+(\.\d+)+\s', line.strip()):
                field = None
        yield block


def text(block, field):
    out = []
    for i, line in enumerate(block.get(field, [])):
        out.append((re.sub(r'^\s*' + re.escape(field), '', line, count=1) if i == 0 else line).strip())
    return re.sub(r'\s+', ' ', ' '.join(out)).strip()


def two_columns(block, field):
    """Split a two-column field (Domain/Range, Name + inverse) by the column the right side starts at."""
    rows = block.get(field, [])
    if not rows:
        return '', ''
    first = rows[0]
    m = re.match(r'^(\s*' + re.escape(field) + r'\s+)(.*?\S)(\s{2,})(\S.*)$', first)
    if not m:
        return re.sub(r'^\s*' + re.escape(field), '', first).strip(), ''
    split = len(m.group(1)) + len(m.group(2)) + len(m.group(3))
    left, right = [m.group(2)], [m.group(4)]
    for line in rows[1:]:
        left.append(line[:split].strip())
        right.append(line[split:].strip())
    j = lambda parts: re.sub(r'\s+', ' ', ' '.join(p for p in parts if p)).strip()
    return j(left), j(right)


def crosswalk(relations, rico_csv, aliases_json):
    """RiC-O property per RiC-CM relation, and the service's codes mapped through both."""
    col = 'Corresponding component in RiC-CM (rico:RiCCMCorrespondingComponent)'
    rico = {}
    with open(rico_csv, encoding='utf-8') as f:
        for row in csv.DictReader(f):
            m = re.match(r'RiC-R(\d{3})(i?)', row[col].strip(), re.I)  # RiC-O 1.1 writes one as "RIC-R016"
            if m:
                rico[row['Object property name (compact URI)']] = ('RiC-R' + m.group(1), m.group(2) == 'i')
    by_code = {r['code']: r for r in relations}
    for prop, (code, inverse) in sorted(rico.items()):
        if code in by_code:
            by_code[code].setdefault('rico', []).append({'property': prop, 'direction': 'inverse' if inverse else 'as named'})
    aliases = []
    items = json.loads(Path(aliases_json).read_text(encoding='utf-8'))['items']
    for item in items:
        meta = json.loads(item.get('metadata') or '{}')
        pred = item.get('emitted') or meta.get('predicate', '')  # what the service sends, after its RiC-O 1.1 renames
        code, inverse = rico.get(pred, (None, False))
        aliases.append({
            'alias': item['code'], 'label': item['label'], 'predicate': pred,
            'ric_cm': (code + ('i' if inverse else '')) if code else None, 'ric_cm_name': (by_code[code]['inverse'] if inverse else by_code[code]['name']) if code in by_code else None,
            'status': 'RiC-O 1.1' if code else ('OpenRiC extension (openricx:)' if pred.startswith('openricx:') else 'RiC-O 1.1 property with no RiC-CM relation'),
        })
    return aliases


def main(path, rico_csv=None, aliases_json=None):
    lines = clean(Path(path).read_text(encoding='utf-8').splitlines())

    entities = {}
    for b in templates(lines, 'RiC-E'):
        code = text(b, 'ID')
        if code in entities or not b.get('Definition'):
            continue
        scope = text(b, 'Scope Notes')
        # RiC-CM 1.0.1 writes Position's parent as "(RiC-07)"; the short form is read and noted.
        parent = re.search(r'is a kind of [^(]+\(RiC-E?(\d\d)\)', scope)
        entities[code] = {
            'code': code, 'name': text(b, 'Name'), 'definition': text(b, 'Definition'),
            'scope_note': scope, 'parent': f'RiC-E{parent.group(1)}' if parent else None,
            'url': f'{NAV}/entities/{code}',
        }

    # Attribute tables, RiC-CM section 4: every attribute an entity has.
    start = next(i for i, l in enumerate(lines) if re.match(r'^\s*RiC-E01\s{2,}Thing\s*$', l))
    tables, cur = {}, None
    for line in lines[start:]:
        m = re.match(r'^\s*(RiC-E\d\d)\s{2,}(\S.*?)\s*$', line)
        if m:
            cur = m.group(1)
            tables[cur] = []
            if len(tables) > len(entities):
                break
            continue
        m = re.match(r'^\s*(RiC-A\d\d)\s{2,}(\S.*?)\s*$', line)
        if m and cur:
            tables[cur].append({'code': m.group(1), 'name': m.group(2)})
        if re.match(r'^\s*5(\.\d+)?\s', line):
            break
    tables = {k: v for k, v in tables.items() if k in entities}

    # Relations, RiC-CM section 5 templates.
    by_name = {e['name'].lower(): c for c, e in entities.items()}
    relations = []
    for b in templates(lines, 'RiC-R'):
        code = text(b, 'ID')
        name, inverse = two_columns(b, 'Name')
        dom, rng = two_columns(b, 'Domain/Range')
        to_codes = lambda s: [by_name[p.strip().lower()] for p in re.split(r'\bor\b|,|;', s) if p.strip().lower() in by_name]
        relations.append({
            'code': code, 'name': name, 'inverse': inverse.replace('inverse relation:', '').strip(),
            'domain': to_codes(dom), 'range': to_codes(rng), 'domain_text': dom, 'range_text': rng,
            'definition': text(b, 'Definition'), 'url': f'{NAV}/relations/{code}',
        })

    # Assemble per entity: ancestors, declared and inherited attributes and relations.
    def ancestors(c):
        out = []
        while entities[c]['parent']:
            c = entities[c]['parent']
            out.append(c)
        return out

    for c, e in entities.items():
        e['ancestors'] = ancestors(c)
        e['children'] = [k for k, v in entities.items() if v['parent'] == c]
        have = tables.get(c, [])
        parent_codes = {a['code'] for a in tables.get(e['parent'], [])} if e['parent'] else set()
        e['attributes_declared'] = [a for a in have if a['code'] not in parent_codes]
        e['attributes_inherited'] = []
        for anc in e['ancestors']:
            mine = {a['code'] for a in e['attributes_declared']} | {a['code'] for g in e['attributes_inherited'] for a in g['attributes']}
            anc_parent = {a['code'] for a in tables.get(entities[anc]['parent'], [])} if entities[anc]['parent'] else set()
            got = [a for a in tables.get(anc, []) if a['code'] not in anc_parent and a['code'] not in mine]
            if got:
                e['attributes_inherited'].append({'from': anc, 'from_name': entities[anc]['name'], 'attributes': got})
        e['relations_declared'] = [r['code'] for r in relations if c in r['domain'] or c in r['range']]
        e['relations_inherited'] = [{'from': a, 'from_name': entities[a]['name'],
                                     'relations': [r['code'] for r in relations if a in r['domain'] or a in r['range']]}
                                    for a in e['ancestors']]

    # Reconcile, or stop.
    problems = []
    if len(entities) != 19:
        problems.append(f'{len(entities)} entities, the 1.0.1 hierarchy has 19')
    for c, e in entities.items():
        if c != 'RiC-E01' and not e['parent']:
            problems.append(f'{c} has no parent')
        n = len(e['attributes_declared']) + sum(len(g['attributes']) for g in e['attributes_inherited'])
        if n != len(tables.get(c, [])):
            problems.append(f'{c}: {n} attributes placed, its table has {len(tables.get(c, []))}')
    for r in relations:
        if not r['domain'] or not r['range']:
            problems.append(f"{r['code']}: domain or range not read ({r['domain_text']!r} / {r['range_text']!r})")
    if problems:
        sys.exit('Does not reconcile:\n  ' + '\n  '.join(problems))

    aliases = crosswalk(relations, rico_csv, aliases_json) if rico_csv and aliases_json else []

    data = {
        'version': '1.0.1', 'source': SOURCE, 'navigator': NAV,
        'licence': 'RiC-CM 1.0.1, ICA Expert Group on Archival Description, CC BY 4.0',
        'entity_count': len(entities), 'relation_count': len(relations),
        'entities': list(entities.values()), 'relations': relations, 'aliases': aliases,
        'notes': [
            'RiC-CM 1.0.1 has 19 entities. Codes RiC-E19 to RiC-E21 are not used.',
            'RiC-CM 1.0.1 has 85 relations, RiC-R001 to RiC-R086; RiC-R043 is not used.',
            'Position (RiC-E12) gives its parent as "RiC-07" in its scope note; it is Agent, RiC-E07.',
        ],
    }
    (ROOT / '_data' / 'ric_cm.json').write_text(json.dumps(data, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')

    out = ROOT / 'learn' / 'ric-cm-1.0.1-entities.csv'
    out.parent.mkdir(exist_ok=True)
    rel = {r['code']: r for r in relations}
    with out.open('w', newline='', encoding='utf-8') as f:
        w = csv.writer(f)
        w.writerow(['RiC-CM version', 'Entity code', 'Name', 'Parent', 'Children', 'Definition (RiC-CM 1.0.1)',
                    'Declared attributes', 'Inherited attributes (from)', 'Relations declared on this entity',
                    'Navigator', 'Source'])
        for e in entities.values():
            w.writerow([
                '1.0.1', e['code'], e['name'], e['parent'] or '', '; '.join(e['children']), e['definition'],
                '; '.join(f"{a['code']} {a['name']}" for a in e['attributes_declared']),
                '; '.join(f"{a['code']} {a['name']} ({g['from']})" for g in e['attributes_inherited'] for a in g['attributes']),
                '; '.join(f"{c} {rel[c]['name']}" for c in e['relations_declared']),
                e['url'], SOURCE,
            ])
    print(f"{len(entities)} entities, {len(relations)} relations; wrote _data/ric_cm.json and {out.relative_to(ROOT)}")


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(*sys.argv[1:4])
