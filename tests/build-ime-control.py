"""Build a separate Android EditText fixture for the 0.9.9 IME comparison."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZIP_DEFLATED

parser = argparse.ArgumentParser(description=__doc__)
for name in ('android', 'r8', 'build-tools', 'dev-keystore', 'output'):
    parser.add_argument('--' + name, type=lambda path: Path(path).resolve(), required=True)
args = parser.parse_args()
source = Path(__file__).with_name('ImeNativeControl.java').resolve()
assert os.environ.get('XJ_TEST_KEY_PASSWORD')

with TemporaryDirectory(prefix='xj-native-ime-') as directory:
    stage = Path(directory)
    def run(*command):
        subprocess.run([str(part) for part in command], cwd=stage, check=True)

    (stage/'AndroidManifest.xml').write_text('''<manifest xmlns:android="http://schemas.android.com/apk/res/android"
package="tt.xinjian.cn.imecontrol" android:versionCode="1" android:versionName="1">
<uses-sdk android:minSdkVersion="21" android:targetSdkVersion="34"/>
<application android:label="XinJian IME Control" android:theme="@android:style/Theme.Material.Light.NoActionBar">
<activity android:name=".ImeNativeControl" android:exported="true"/>
</application></manifest>''', encoding='utf-8')
    (stage/'classes').mkdir()
    run('javac', '--release', 8, '-Xlint:-options', '-cp', args.android, '-d', 'classes', source)
    run('jar', 'cf', 'control.jar', '-C', 'classes', '.')
    run('java', '-cp', args.r8, 'com.android.tools.r8.D8', '--min-api', 21, '--lib', args.android,
        '--output', stage, 'control.jar')
    shutil.copyfile(args.android, stage/'android.jar')
    run(args.build_tools/'aapt.exe', 'package', '-f', '-M', 'AndroidManifest.xml', '-I', 'android.jar', '-F', 'raw.apk')
    with ZipFile(stage/'raw.apk', 'a', ZIP_DEFLATED) as archive:
        archive.write(stage/'classes.dex', 'classes.dex')
    run(args.build_tools/'zipalign.exe', '-f', 4, 'raw.apk', 'aligned.apk')
    run('java', '-jar', args.build_tools/'lib/apksigner.jar', 'sign', '--ks', args.dev_keystore,
        '--ks-pass', 'env:XJ_TEST_KEY_PASSWORD', '--v4-signing-enabled', 'false', '--out', 'control.apk', 'aligned.apk')
    args.output.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(stage/'control.apk', args.output)
