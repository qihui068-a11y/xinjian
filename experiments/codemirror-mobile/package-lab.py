"""Build a developer-signed side-by-side APK with the bundled CM6 lab as its start page."""
import os
import json
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile

here = Path(__file__).resolve().parent
repo = here.parents[1]
workspace = repo.parent
apktool = workspace / '.xj-reader-dev/.local/reader-tools/apktool.jar'
reference = workspace / '.xj-partners/.local/release-0.9.4/xinjian-run-0.9.4-xj093test.apk'
home = Path.home()
tools = home / 'AppData/Local/Temp/xinjian-android-build-tools-pl29ibcf'
key = home / 'Documents/信笺/xinjian-090/.local/tools/dev.jks'
version = json.loads((here / 'lab-version.json').read_text(encoding='utf-8'))
version_name, version_code = version['versionName'], version['versionCode']
assert re.fullmatch(r'[\d.]+-cm6\.\d+', version_name) and version_code > 43
out = Path(os.environ.get('XJ_CM6_OUTPUT', workspace / f'test-builds/cm6-mobile-{version_name}')).resolve()
apk = f'xinjian-cm6-input-lab-{version_name}.apk'

with TemporaryDirectory(prefix='xj-cm6-lab-') as folder:
    stage = Path(folder)
    app = stage / 'modified'
    shutil.copytree(repo / 'modified', app, ignore=shutil.ignore_patterns('build', 'dist', 'python-runtime'))
    web = app / 'assets/www'
    with ZipFile(reference) as baseline:
        for name in baseline.namelist():
            if name.startswith('assets/www/python-runtime/') and not name.endswith('/'):
                path = app / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(baseline.read(name))
    bundle = here / 'dist'
    shutil.copytree(bundle, web / 'cm6-lab', ignore=shutil.ignore_patterns('index.html'))
    shutil.copyfile(bundle / 'index.html', web / 'index.html')
    manifest = app / 'AndroidManifest.xml'
    xml = manifest.read_text(encoding='utf-8')
    assert 'package="tt.xinjian.cn.codeedit.run"' in xml
    xml = xml.replace('tt.xinjian.cn.codeedit.run', 'tt.xinjian.cn.cm6lab').replace('android:label="信笺"', 'android:label="信笺·CM6 输入实验"')
    # Only the formal app should answer its public homepage protocol.
    xml, removed = re.subn(
        r'(?m)^[ \t]*<intent-filter>\s*<action android:name="android.intent.action.VIEW"\s*/>'
        r'(?:(?!</intent-filter>)[\s\S])*?<data android:scheme="xinjian" android:host="open"\s*/>'
        r'\s*</intent-filter>\n', '', xml)
    assert removed == 1 and 'android:scheme="xinjian"' not in xml
    manifest.write_text(xml, encoding='utf-8')
    settings = app / 'apktool.yml'
    yml = settings.read_text(encoding='utf-8')
    yml, code_count = re.subn(r'(?m)^  versionCode: 43$', f"  versionCode: {version_code}", yml)
    yml, name_count = re.subn(r'(?m)^  versionName: 0\.9\.4$', f"  versionName: {version_name}", yml)
    assert code_count == name_count == 1
    settings.write_text(yml, encoding='utf-8')
    subprocess.run(['java', '-Dfile.encoding=UTF-8', '-jar', str(apktool), 'b', 'modified',
                    '-p', 'framework', '-o', 'raw.apk'], cwd=stage, check=True)
    subprocess.run([str(tools / 'zipalign.exe'), '-f', '4', 'raw.apk', 'aligned.apk'], cwd=stage, check=True)
    script = (repo / 'dev.ps1').read_text(encoding='utf-8-sig')
    password = re.search(r"(?m)^\$DevKsPass = '([^']+)'", script).group(1)
    env = dict(os.environ, XJ_CM6_LAB_SIGNING_PASSWORD=password)
    signer = ['java', '-jar', str(tools / 'lib/apksigner.jar')]
    subprocess.run(signer + ['sign', '--ks', str(key), '--ks-key-alias', 'dev',
                            '--ks-pass', 'env:XJ_CM6_LAB_SIGNING_PASSWORD',
                            '--key-pass', 'env:XJ_CM6_LAB_SIGNING_PASSWORD',
                            '--v4-signing-enabled', 'false', '--out', apk, 'aligned.apk'], cwd=stage, env=env, check=True)
    subprocess.run(signer + ['verify', apk], cwd=stage, check=True)
    binary = stage / apk
    metadata = subprocess.check_output([str(tools / 'aapt.exe'), 'dump', 'badging', apk], cwd=stage)
    assert f"name='tt.xinjian.cn.cm6lab' versionCode='{version_code}' versionName='{version_name}'".encode() in metadata
    packed_manifest = subprocess.check_output([str(tools / 'aapt.exe'), 'dump', 'xmltree', apk, 'AndroidManifest.xml'], cwd=stage)
    assert b'android.intent.category.LAUNCHER' in packed_manifest and b'android.intent.category.BROWSABLE' not in packed_manifest
    with ZipFile(binary) as packed, ZipFile(reference) as baseline:
        assert packed.read('classes.dex') == baseline.read('classes.dex')
        assert packed.read('assets/www/index.html') == (bundle / 'index.html').read_bytes()
        assert packed.read('assets/www/cm6-lab/editor.js') == (bundle / 'editor.js').read_bytes()
        assert packed.getinfo('assets/www/cm6-lab/THIRD-PARTY-NOTICES.txt').file_size > 0
        added = sum(item.compress_size for item in packed.infolist() if item.filename.startswith('assets/www/cm6-lab/'))
        print(f'Local CM6 lab assets {added:,} compressed bytes')
    out.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(binary, out / apk)
    print(out / apk)
