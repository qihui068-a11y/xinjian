"""Synthetic archives for the Android project storage regression."""
from pathlib import Path
import json
import stat
import sys
from zipfile import ZipFile, ZipInfo

folder = Path(sys.argv[1])
folder.mkdir(parents=True, exist_ok=True)
with ZipFile(folder/'python-project-fixture.zip','w') as archive:
    archive.writestr('.xinjian-project.json', json.dumps({'entry':'main.py'}))
    archive.writestr('main.py', 'from utilities.words import text\nprint(text())\n')
    archive.writestr('utilities/words.py', 'def text():\n    return "fixture-imported"\n')
with ZipFile(folder/'case-conflict.zip','w') as archive:
    archive.writestr('src/A.py', '')
    archive.writestr('SRC/b.py', '')
with ZipFile(folder/'parent-reference.zip','w') as archive:
    archive.writestr('../should-not-exist.py','')
with ZipFile(folder/'link.zip','w') as archive:
    link = ZipInfo('link.py')
    link.create_system = 3
    link.external_attr = (stat.S_IFLNK | 0o777) << 16
    archive.writestr(link,'nowhere.py')
