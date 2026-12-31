import json
import pathlib
import re
import shutil
import subprocess

EXAMS_ROOT = pathlib.Path(r'E:\cka-practice\CK-X\facilitator\assets\exams')
CKA_ROOT = EXAMS_ROOT / 'cka'
INDIV_ROOT = EXAMS_ROOT / 'cka-individual'
LABS_JSON = EXAMS_ROOT / 'labs.json'
GIT_BASH = r'C:\Program Files\Git\bin\bash.exe'

EXAM_META = {
    '003': ('cka-003', 'cka-003 | CKA-2026-Practice-Bank-1 (16 Qs)'),
    '004': ('cka-004', 'cka-004 | CKA-2026-Practice-Bank-2 (16 Qs)'),
    '005': ('cka-005', 'cka-005 | CKA-2026-Drill-Networking (10 Qs)'),
    '006': ('cka-006', 'cka-006 | CKA-2026-Drill-Storage-Workloads (10 Qs)'),
}

BUILTIN_RENAMES = {
    'cka-001': 'cka-001 | CKA Practice Lab - Core Concepts',
    'cka-002': 'cka-002 | CKA Practice Lab - Advanced Administration',
}

def read_lf(p: pathlib.Path) -> str:
    return p.read_bytes().replace(b'\r\n', b'\n').replace(b'\r', b'\n').decode('utf-8')

def write_lf(p: pathlib.Path, text: str) -> None:
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_bytes(text.replace('\r\n', '\n').replace('\r', '\n').encode('utf-8'))

def parse_answers(md: str):
    """Return dict mapping question int -> (title, full_section_md)."""
    sections = {}
    matches = list(re.finditer(r'^##\s+Q(\d+)\s*[—–-]\s*(.+?)\s*$', md, re.M))
    for i, m in enumerate(matches):
        qnum = int(m.group(1))
        title = re.sub(r'\s*\(`[^`]+`\)\s*$', '', m.group(2)).strip()
        start = m.start()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(md)
        body = md[start:end].rstrip()
        body = re.sub(r'\n---\s*$', '', body).rstrip()
        sections[qnum] = (title, body)
    return sections

if INDIV_ROOT.exists():
    shutil.rmtree(INDIV_ROOT)
INDIV_ROOT.mkdir(parents=True, exist_ok=True)

labs_data = json.loads(LABS_JSON.read_text(encoding='utf-8'))
# Remove any prior CKA-Individual entries so script is idempotent
kept_labs = [l for l in labs_data['labs'] if l.get('category') != 'CKA-Individual']

# Rename built-in and custom parent exam names cleanly
for l in kept_labs:
    lid = l.get('id')
    if lid in BUILTIN_RENAMES:
        l['name'] = BUILTIN_RENAMES[lid]
    for eid, (parent_id, parent_name) in EXAM_META.items():
        if lid == parent_id:
            l['name'] = parent_name

indiv_entries = []
total_sh = 0
errors = []

for eid, (parent_id, parent_name) in EXAM_META.items():
    ed = CKA_ROOT / eid
    ass = json.loads((ed / 'assessment.json').read_text(encoding='utf-8'))
    answers_md = read_lf(ed / 'answers.md')
    parsed_ans = parse_answers(answers_md)

    for q in ass['questions']:
        qnum = int(q['id'])
        qcode = f'q{qnum:02d}'
        lab_id = f'{parent_id}-{qcode}'
        title, ans_body = parsed_ans.get(qnum, (f'Question {qnum}', f'## Q{qnum}\nSee `{parent_id}` answers.md.'))

        ld = INDIV_ROOT / lab_id
        setup_dir = ld / 'scripts' / 'setup'
        val_dir = ld / 'scripts' / 'validation'
        setup_dir.mkdir(parents=True, exist_ok=True)
        val_dir.mkdir(parents=True, exist_ok=True)

        # Copy setup script -> q1_setup.sh (LF enforced)
        src_setup = ed / 'scripts' / 'setup' / f'q{qnum}_setup.sh'
        if src_setup.exists():
            dst_setup = setup_dir / 'q1_setup.sh'
            write_lf(dst_setup, read_lf(src_setup))
            total_sh += 1
        else:
            errors.append(f'Missing setup script: {src_setup}')

        # Copy only this question's validation scripts (LF enforced)
        new_verif = []
        total_weight = 0
        for idx, v in enumerate(q['verification'], 1):
            src_val = ed / 'scripts' / 'validation' / v['verificationScriptFile']
            if not src_val.exists():
                errors.append(f'Missing validation script: {src_val}')
                continue
            dst_val = val_dir / v['verificationScriptFile']
            write_lf(dst_val, read_lf(src_val))
            total_sh += 1
            w = int(v.get('weightage', 1))
            total_weight += w
            new_verif.append({
                'id': str(idx),
                'description': v['description'],
                'verificationScriptFile': v['verificationScriptFile'],
                'expectedOutput': v.get('expectedOutput', '0'),
                'weightage': w,
            })

        cfg = {
            'lab': lab_id,
            'workerNodes': 2,
            'answers': f'assets/exams/cka-individual/{lab_id}/answers.md',
            'questions': 'assessment.json',
            'totalMarks': total_weight,
            'lowScore': max(1, round(total_weight * 0.5)),
            'mediumScore': max(1, round(total_weight * 0.75)),
            'highScore': total_weight,
        }
        write_lf(ld / 'config.json', json.dumps(cfg, indent=2) + '\n')

        single_ass = {
            'questions': [
                {
                    'id': '1',
                    'namespace': q['namespace'],
                    'machineHostname': q.get('machineHostname', 'ckad9999'),
                    'question': q['question'],
                    'concepts': q.get('concepts', []),
                    'verification': new_verif,
                }
            ]
        }
        write_lf(ld / 'assessment.json', json.dumps(single_ass, indent=2) + '\n')

        ans_header = f'# {parent_id} Q{qnum:02d} — {title}\n\n'
        write_lf(ld / 'answers.md', ans_header + ans_body + '\n')

        # Validate generated .sh files with bash -n
        for sp in list(setup_dir.glob('*.sh')) + list(val_dir.glob('*.sh')):
            raw = sp.read_bytes()
            if b'\r' in raw:
                errors.append(f'CRLF found: {sp}')
            r = subprocess.run([GIT_BASH, '-n', str(sp)], capture_output=True, text=True)
            if r.returncode != 0:
                errors.append(f'bash -n failed: {sp}: {r.stderr.strip()}')

        indiv_entries.append({
            'id': lab_id,
            'assetPath': f'assets/exams/cka-individual/{lab_id}',
            'name': f'{parent_id} Q{qnum:02d} — {title}',
            'category': 'CKA-Individual',
            'description': f'Single auto-graded question from {parent_name}. Namespace: {q["namespace"]}. Concepts: {", ".join(q.get("concepts", []))}.',
            'warmUpTimeInSeconds': 90,
            'difficulty': 'Medium',
            'examDurationInMinutes': 15,
        })

labs_data['labs'] = kept_labs + indiv_entries
write_lf(LABS_JSON, json.dumps(labs_data, indent=2) + '\n')

print(f'Generated {len(indiv_entries)} individual labs in {INDIV_ROOT}')
print(f'Updated labs.json: {len(labs_data["labs"])} total labs ({len(kept_labs)} packs + {len(indiv_entries)} individual)')
print(f'Total .sh checked with bash -n: {total_sh}, errors: {len(errors)}')
if errors:
    for e in errors:
        print('ERROR:', e)
    raise SystemExit(1)
print('ALL CHECKS PASSED')
