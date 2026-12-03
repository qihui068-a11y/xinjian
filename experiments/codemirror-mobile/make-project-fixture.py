"""Build an original fixture for later project-runner tests."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
import json

workspace = Path(__file__).resolve().parents[3]
out = workspace / 'test-builds/cm6-mobile/cm6-multiple-files-fixture.zip'
files = {
    '.xinjian-project.json': json.dumps({'entry': 'src/main.py'}),
    'src/main.py': 'from report.text import format_value\n\nprint(format_value(42))\n',
    'src/report/__init__.py': '',
    'src/report/text.py': 'def format_value(value):\n    return f"fixture:{value}"\n',
    'tests/main.py': 'print("same name, different path")\n',
    'web/index.html': ('<!doctype html><meta charset="utf-8"><link rel="stylesheet" href="./style.css">'
                       '<main id="message"></main><script type="module" src="./scripts/main.js"></script>'),
    'web/style.css': 'main { font: 16px system-ui; }\n',
    'web/scripts/main.js': ('import { label } from "./labels.js";\n'
                            'document.querySelector("#message").textContent = label;\n'),
    'web/scripts/labels.js': 'export const label = "fixture:42";\n',
}
out.parent.mkdir(parents=True, exist_ok=True)
with ZipFile(out, 'w', ZIP_DEFLATED) as archive:
    for name, value in files.items():
        archive.writestr(name, value.encode('utf-8'))
with ZipFile(out) as archive:
    assert archive.testzip() is None
    assert json.loads(archive.read('.xinjian-project.json'))['entry'] == 'src/main.py'
    assert set(archive.namelist()) == set(files)
print(out)
