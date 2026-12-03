"""Create a side-by-side IDE APK from an isolated copy and the existing offline runtime bundle."""
from argparse import ArgumentParser
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import os
import re
import shutil
import subprocess

repo = Path(__file__).resolve().parent.parent
config_relative = Path('modified/apktool.yml')
version_config = (repo / config_relative).read_text(encoding='utf-8')
formal_version = re.search(r'(?m)^  versionName: (\d+\.\d+\.\d+)$', version_config).group(1)
formal_code = int(re.search(r'(?m)^  versionCode: (\d+)$', version_config).group(1))
parser = ArgumentParser(description=__doc__)
parser.add_argument('--apktool', required=True, type=Path)
parser.add_argument('--build-tools', required=True, type=Path)
parser.add_argument('--runtime-apk', required=True, type=Path)
parser.add_argument('--dev-keystore', required=True, type=Path)
parser.add_argument('--output', required=True, type=Path)
parser.add_argument('--test-version', default=f'{formal_version}-ide.test')
parser.add_argument('--test-code', type=int, default=formal_code)
parser.add_argument('--test-package', default='tt.xinjian.cn.idetest')
args = parser.parse_args()
version = args.test_version
package = args.test_package
assert re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+-[a-z]+\.test', version)
assert re.fullmatch(r'tt\.xinjian\.cn\.[a-z][a-z0-9]+', package)
assert (repo/'modified/assets/www/ide-engine/codemirror.js').is_file(), 'Build the existing CM6 modules with build-ide.mjs first.'
build = args.build_tools.resolve()
signer = ['java', '-jar', str(build / 'lib/apksigner.jar')]
env = os.environ.copy()
if not env.get('XJ_IDE_DEV_PASSWORD'):
    password = re.search(r"(?m)^\$DevKsPass = '([^']+)'", (repo/'dev.ps1').read_text(encoding='utf-8-sig'))
    if not password:
        raise SystemExit('Configuration for the existing development key is unavailable.')
    env['XJ_IDE_DEV_PASSWORD'] = password.group(1)

with TemporaryDirectory(prefix='xj-pro-ide-') as directory:
    root = Path(directory)
    staged = root/'modified'
    shutil.copytree(repo/'modified', staged, ignore=shutil.ignore_patterns('build', 'dist', 'python-runtime'))
    with ZipFile(args.runtime_apk) as runtime:
        for asset in runtime.namelist():
            if asset.startswith('assets/www/python-runtime/') and not asset.endswith('/'):
                target = staged/asset
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(runtime.read(asset))
    c_worker = staged/'assets/www/python-runtime/xcc/runner.js'
    if c_worker.is_file():
        shutil.copyfile(repo/'runner/c-worker.js', c_worker)

    manifest = staged/'AndroidManifest.xml'
    xml = manifest.read_text(encoding='utf-8')
    assert 'package="tt.xinjian.cn.codeedit.run"' in xml
    xml = xml.replace('tt.xinjian.cn.codeedit.run', package).replace('android:label="信笺"', 'android:label="信笺·工程测试"')
    xml, count = re.subn(
        r'(?m)^[ \t]*<intent-filter>\s*<action android:name="android.intent.action.VIEW"\s*/>'
        r'(?:(?!</intent-filter>)[\s\S])*?<data android:scheme="xinjian" android:host="open"\s*/>'
        r'\s*</intent-filter>\n', '', xml)
    assert count == 1
    manifest.write_text(xml, encoding='utf-8')
    config = root / config_relative
    text, count = re.subn(r'(?m)^  versionName: [^\n]+$', '  versionName: ' + version, version_config)
    assert count == 1
    text, count = re.subn(r'(?m)^  versionCode: \d+$', '  versionCode: ' + str(args.test_code), text)
    assert count == 1 and args.test_code >= formal_code
    config.write_text(text, encoding='utf-8')

    def run(command, **options):
        subprocess.run([str(item) for item in command], cwd=root, check=True, **options)

    run(['java', '-Dfile.encoding=UTF-8', '-jar', args.apktool.resolve(), 'b', 'modified', '-p', 'framework', '-o', 'raw.apk'])
    run([build/'zipalign.exe', '-f', '4', 'raw.apk', 'aligned.apk'])
    run(signer+['sign','--ks',args.dev_keystore.resolve(),'--ks-key-alias','dev','--ks-pass','env:XJ_IDE_DEV_PASSWORD',
        '--key-pass','env:XJ_IDE_DEV_PASSWORD','--v4-signing-enabled','false','--out','ide.apk','aligned.apk'], env=env)
    run(signer+['verify','ide.apk'])
    badging = subprocess.check_output([str(build/'aapt.exe'),'dump','badging','ide.apk'],cwd=root)
    assert f"name='{package}' versionCode='{args.test_code}' versionName='{version}'".encode() in badging
    with ZipFile(root/'ide.apk') as apk:
        for filename in ('index.html','views/ide.js','ide-engine/codemirror.js','ide-engine/NOTICE.txt',
                         'python-worker.js','python-runtime/runtime.json'):
            assert apk.getinfo('assets/www/' + filename).file_size > 0
    args.output.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(root/'ide.apk', args.output)
print(args.output)
