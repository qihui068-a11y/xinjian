'use strict';

const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { resolve } = require('node:path');
const { device, ready, seed, js } = require('./run-android-ide.cjs');

const migrationPackage = 'tt.xinjian.cn.xj10migration';
const productionPackage = 'tt.xinjian.cn.codeedit.run';
const official = device.packageName === productionPackage;
assert.ok(device.packageName === migrationPackage || official);
if (official) assert.equal(process.env.XJ_ANDROID_SERIAL, '127.0.0.1:16384', 'Use an emulator for the official signed upgrade fixture');
const nextApk = resolve(process.argv[2]);
const fixtures = JSON.parse(execFileSync(process.env.XJ_PYTHON || 'python',
  [resolve(__dirname, 'rectification-fixtures.py')], { encoding: 'utf8' }));

function identity() {
  const output = device.device('shell', 'dumpsys', 'package', device.packageName);
  const field = name => output.match(new RegExp('^\\s*' + name + '=([^\\r\\n]+)', 'm'))?.[1].trim();
  return { version: field('versionName'), code: field('versionCode')?.split(' ')[0],
    uid: field('userId'), firstInstall: field('firstInstallTime') };
}

async function main() {
  const before = identity();
  assert.equal(before.version, '0.9.13');
  assert.equal(before.code, '52');
  assert.ok(before.uid && before.firstInstall);
  const stamp = Date.now();
  const txt = `升级阅读-${stamp}.txt`, epub = `升级阅读-${stamp}.epub`;
  const disk = 'print("正式文件 · 你好")\n';
  const draft = 'print("保存前的草稿 · 你好")\n';
  const chapter = { index: 1, path: 'OEBPS/chapter1.xhtml', fraction: .2, anchor: '', textOffset: 12 };
  const note = { id: 'upgrade-note', kind: 'note', index: 1, start: 15, end: 27, text: '带过的摘录', note: '复读这里' };
  let project, hash, initial, restored;
  const request = (c, op, ...args) => c.evalJS('Projects.request(' + [op, ...args].map(js).join(',') + ')');
  const git = (c, op, args = {}) => c.evalJS('GitService.run(' + [op, project.id, args].map(js).join(',') + ')');
  const snapshot = c => c.evalJS(`(() => {
    const names = ${js([txt, epub])};
    return { prefs: Books.settings(), recent: Books.recent(names),
      books: names.map(name => Books.record(name)),
      bytes: names.map(name => Books.native('bookChunk')(name, 0, Books.native('bookSize')(name))) };
  })()`);

  device.restart();
  let c = await device.attach(ready);
  try {
    await c.evalJS(`(async () => {
      for (const [name, base64] of ${js([[txt, fixtures.txt], [epub, fixtures.epub]])}) {
        await Books.importFile(new File([Uint8Array.from(atob(base64), c => c.charCodeAt(0))], name));
      }
      const location = ${js(chapter)};
      Books.save(${js(txt)}, {index:1, path:'', fraction:.4, textOffset:20, openedAt:${stamp}});
      Books.save(${js(epub)}, {...location, openedAt:${stamp + 1},
        bookmarks:[{...location, title:'已留书签', savedAt:${stamp}}], annotations:[${js(note)}]});
      Books.saveSettings({...Books.settings(), size:23, theme:'warm', mode:'page', effect:'curl'});
    })()`);
    initial = await snapshot(c);
    assert.deepEqual(initial.bytes, [fixtures.txt, fixtures.epub]);
    assert.deepEqual(initial.recent, [epub, txt]);
    project = await seed(c, `Upgrade Reader ${stamp}`, 'src/main.py', {'src/main.py': disk});
    await git(c, 'init', { branch: 'main', author: 'Upgrade QA', email: 'fixture@example.invalid' });
    const stage = await git(c, 'addAll');
    hash = (await git(c, 'commit', { message: 'Project before updating', signature: stage.signature })).commit;
    assert.match(hash, /^[a-f0-9]{40}$/);
    await c.evalJS(`(async () => {
      const model = IDEState.project(${js(project.id)}, () => {});
      const file = await model.open('src/main.py');
      file.text = ${js(draft)};
      await model.preserve(file);
    })()`);
  } finally { c.close(); }

  assert.match(device.device('install', '-r', '--no-incremental', nextApk), /Success/);
  const after = identity();
  assert.deepEqual(after, official ? {...before, version:'1.0', code:'53'} : before);
  device.restart();
  c = await device.attach(ready);
  try {
    restored = await snapshot(c);
    assert.deepEqual(restored, initial);
    assert.equal(await request(c, 'read', project.id, 'src/main.py'), disk);
    assert.equal((await git(c, 'log'))[0].id, hash);
    const recovered = await c.evalJS(`IDEState.project(${js(project.id)}, () => {}).open('src/main.py')`);
    assert.equal(recovered.recovered, true);
    assert.equal(recovered.text, draft);
  } finally { c.close(); }
  const result = { before, after, txtAndEpubBytes: true, positionsAndBookmarks: true,
    annotationsPreferencesRecent: true, projectAndRecoveredDraft: true, existingCommit: hash };
  device.save(official ? 'reader-upgrade-official.json' : 'reader-upgrade-mirror.json', result);
  console.log('PASS retained package identity, TXT/EPUB, reading data, project, Git and IDE draft', JSON.stringify(result));
}

main().catch(error => { console.error(error); process.exitCode = 1; });
