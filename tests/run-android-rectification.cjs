/* Android QA for the 0.9.3 rectification APK, using real TXT, EPUB and ZIP files. */
'use strict';

const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { mkdirSync, readFileSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');
const { setTimeout: wait } = require('node:timers/promises');
const { adb, target, at, inspect, port, appId } = require('./run-android-093.cjs');
const python = process.env.XJ_PYTHON || 'python';
const out = process.env.XJ_SCREENSHOTS;
const fixtures = JSON.parse(execFileSync(python, [join(__dirname, 'rectification-fixtures.py')], { encoding: 'utf8' }));
const txt = '雾中邮局.txt', epub = '雾中邮局.epub';
const file = (data, name) => `new File([Uint8Array.from(atob(${JSON.stringify(data)}), c => c.charCodeAt(0))], ${JSON.stringify(name)})`;

function screenshot(name) {
  if (!out) return;
  mkdirSync(out, { recursive: true });
  writeFileSync(join(out, name), execFileSync(adb, target.concat('exec-out', 'screencap', '-p')));
}

function shellTap(bounds) {
  const coords = [...bounds.matchAll(/\d+/g)].map(value => Number(value[0]));
  at('shell', 'input', 'tap', String(Math.round((coords[0] + coords[2]) / 2)), String(Math.round((coords[1] + coords[3]) / 2)));
}

function documentNode(pattern, optional = false) {
  const dump = '/sdcard/xj-rectification-window.xml';
  at('shell', 'uiautomator', 'dump', dump);
  const xml = at('shell', 'cat', dump);
  at('shell', 'rm', '-f', dump);
  for (const node of xml.match(/<node [^>]+>/g) || []) {
    if (pattern.test(node)) {
      const bounds = node.match(/bounds="([^"]+)"/);
      if (bounds) return bounds[1];
    }
  }
  if (optional) return null;
  throw new Error('Android document picker did not show ' + pattern);
}

async function main() {
  at('shell', 'am', 'force-stop', appId);
  at('shell', 'am', 'start', '-W', '-n', appId + '/tt.xinjian.cn.MainActivity');
  const cdp = await inspect();
  const { evaluate: run, until } = cdp;
  const call = (fn, ...args) => run(`Projects.request(${[fn, ...args].map(value => JSON.stringify(value)).join(',')})`);
  const click = selector => run(`document.querySelector(${JSON.stringify(selector)}).click()`);
  const read = "document.querySelector('.reader-content')";
  const viewport = "document.querySelector('.reader-scroll')";
  const next = () => run(viewport + ".dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight',bubbles:true}))");
  try {
    await until("typeof Projects !== 'undefined' && Projects.available()");
    const versionCode = process.env.XJ_TEST_VERSION_CODE || '43';
    const installed = at('shell', 'dumpsys', 'package', appId);
    assert.match(versionCode, /^\d+$/);
    assert.equal(installed.match(/\bversionCode=(\d+)\b/)?.[1], versionCode);
    if (process.env.XJ_LEGACY_SNAPSHOT) {
      const before = JSON.parse(readFileSync(process.env.XJ_LEGACY_SNAPSHOT, 'utf8'));
      const after = await run("(async () => ({exists: await Bridge.exists('xj093-device-reader.txt'), reader: Books.record('xj093-device-reader.txt')}))()");
      assert.equal(before.exists, true);
      assert.deepEqual(after, before);
      console.log('PASS versionCode 41 → 42 preserves real bookshelf file and existing reading record');
    }
    const section = name => `Books.record(${JSON.stringify(name)}).index`;
    await run(`(async () => {
      if (!await Bridge.exists('${txt}')) await Books.importFile(${file(fixtures.txt, txt)});
      if (!await Bridge.exists('${epub}')) await Books.importFile(${file(fixtures.epub, epub)});
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', effect: 'none', theme: 'warm', size: 22, line: 1.9 }));
      Anim.setEnabled(false);
      Nav.tab('shelf');
    })()`);
    await until("document.querySelector('[data-name=\"雾中邮局.epub\"]')");

    async function openBook(name, index = 0) {
      await run(`Nav.tab('shelf'); Books.save(${JSON.stringify(name)}, {index:${index},fraction:0,textOffset:0,anchor:'',path:''});
        Nav.go('reader', {name:${JSON.stringify(name)}})`);
      await until(`!${read}.closest('.reader-frame').querySelector('.reader-status:not([hidden])') && ${read}.textContent.includes('第')`);
      await until(`document.querySelector('.reader-progress span').textContent.includes('页')`);
    }

    // Assign every visible glyph to a browser-produced column, and walk every column in sequence.
    // The glyph rectangles are inspected before clipping, so a hidden partial line fails the check.
    async function coverage(name) {
      await openBook(name);
      let pages = 0, letters = 0, chapterCount = 0, images = 0;
      for (;;) {
        const chapter = await run(section(name));
        const geometry = await run(`(() => {
          const body = ${read}, view = ${viewport}, box = view.getBoundingClientRect(), width = view.clientWidth;
          const columns = [], walker = document.createTreeWalker(body, NodeFilter.SHOW_TEXT);
          const range = document.createRange();
          let checked = 0, previous = 0, invalid = '';
          for (let node = walker.nextNode(); node; node = walker.nextNode()) {
            for (let at = 0; at < node.length; at++) {
              if (!node.data[at].trim()) continue;
              range.setStart(node, at); range.setEnd(node, at + 1);
              const glyph = range.getClientRects()[0];
              if (!glyph) { invalid = 'glyph absent'; break; }
              const page = Math.floor((glyph.left - box.left + view.scrollLeft + .2) / width);
              if (page < previous || glyph.top < box.top - .5 || glyph.bottom > box.bottom + .5) {
                invalid = JSON.stringify({ char: node.data[at], page, previous, top: glyph.top, bottom: glyph.bottom,
                  viewportTop: box.top, viewportBottom: box.bottom });
                break;
              }
              columns[page] = (columns[page] || 0) + 1; checked++; previous = page;
            }
            if (invalid) break;
          }
          const total = parseInt(document.querySelector('.reader-progress span').textContent.split(' / ').at(-1), 10);
          const pictures = [...body.querySelectorAll('img')].map(image => {
            const rect = image.getBoundingClientRect();
            return { top: rect.top, bottom: rect.bottom, natural: image.naturalHeight };
          });
          const reader = view.closest('.reader-view'), edges = reader.getBoundingClientRect(), css = getComputedStyle(reader);
          return { columns, checked, invalid, total, width, pictures, top: box.top, bottom: box.bottom,
            safe: box.top >= edges.top + parseFloat(css.paddingTop) - .5 && box.bottom <= edges.bottom - parseFloat(css.paddingBottom) + .5 };
        })()`);
        assert.equal(geometry.invalid, '', name);
        assert.ok(geometry.safe, name + ' toolbar intersections');
        for (const image of geometry.pictures) {
          assert.ok(image.natural >= 1900 && image.top >= geometry.top - 1 && image.bottom <= geometry.bottom + 1, JSON.stringify(image));
          images++;
        }
        let seen = 0;
        for (let page = 0; page < geometry.total; page++) {
          assert.equal(await run(section(name)), chapter);
          const offset = await run(viewport + '.scrollLeft');
          assert.ok(Math.abs(offset - page * geometry.width) < 2, JSON.stringify({ name, chapter, page, offset, geometry }));
          assert.equal(await run(viewport + '.scrollTop'), 0, 'unexpected vertical clipping');
          seen += geometry.columns[page] || 0;
          pages++;
          if (chapter === 4 && page === geometry.total - 1) break;
          await next();
        }
        assert.equal(seen, geometry.checked);
        letters += seen;
        chapterCount++;
        if (chapter === 4) break;
        assert.ok(chapterCount < 12, 'chapter traversal did not terminate');
        if (await run(`${read}.querySelector('img') !== null`)) await run(`${read}.querySelector('img').decode()`);
      }
      assert.ok(pages >= 31 && chapterCount >= 5);
      if (name === epub) assert.ok(images > 0);
      console.log(`PASS real ${name} · ${pages} pages · ${chapterCount} chapters · ${letters} glyphs · ${images} tall images`);
    }

    await coverage(txt);
    await coverage(epub);
    await openBook(epub);
    await next();
    await next();
    const pin = await run(`Books.record('${epub}').textOffset`);
    assert.ok(pin > 0);
    function anchorVisible() {
      return run(`(() => {
        const view = ${viewport}.getBoundingClientRect();
        const rect = ReaderTools.range(${read}, ${pin}, ${pin} + 1).getClientRects()[0];
        return rect && rect.left >= view.left - 1 && rect.right <= view.right + 1 &&
          rect.top >= view.top - 1 && rect.bottom <= view.bottom + 1;
      })()`);
    }
    const shown = await run(viewport + '.clientHeight');
    async function tapCentre() {
      const point = await run(`(() => {
        const r = ${viewport}.getBoundingClientRect();
        return [(r.left + r.width / 2) * devicePixelRatio, (r.top + r.height / 2) * devicePixelRatio].map(Math.round);
      })()`);
      at('shell', 'input', 'tap', String(point[0]), String(point[1]));
    }
    await tapCentre();
    await until("document.querySelector('.reader-view').dataset.chrome === 'open'");
    assert.equal(await run(viewport + '.clientHeight'), shown);
    assert.ok(await anchorVisible());
    await tapCentre();
    await until("document.querySelector('.reader-view').dataset.chrome === 'closed'");
    assert.equal(await run(viewport + '.clientHeight'), shown);
    assert.ok(await anchorVisible());
    screenshot('01-reading.png');
    await tapCentre();
    await click('.reader-tool-row [data-act=settings]');
    await until("document.querySelectorAll('.reader-theme-options button').length === 5");
    const palettes = { system: null, light: 'rgb(255, 255, 255)', dark: 'rgb(0, 0, 0)',
      eye: 'rgb(232, 238, 220)', warm: 'rgb(246, 237, 220)' };
    for (const [theme, color] of Object.entries(palettes)) {
      await click(`[data-choice=theme][data-value=${theme}]`);
      const style = await run(`getComputedStyle(document.querySelector('.reader-view')).backgroundColor`);
      if (color) assert.equal(style, color);
      assert.ok(await run("document.querySelector('.reader-theme-options [aria-pressed=true] .reader-theme-sample').textContent.includes('Aa')"));
    }
    await click('.reader-settings-sheet .workspace-sheet-close');
    await click('.reader-tool-row [data-act=type]');
    await click('[data-size-step="1"]');
    assert.equal(await run(`getComputedStyle(${read}).fontSize`), '23px');
    assert.ok(await anchorVisible());
    assert.equal(await run("document.querySelector('.reader-type-sheet select')"), null);
    screenshot('02-reading-settings.png');
    await click('.reader-type-sheet .workspace-sheet-close');
    await run("Nav.tab('shelf')");
    await until("document.querySelector('.shelf-view [data-act=projects]')");
    const shortcuts = await run(`[...document.querySelectorAll('.shelf-view .workspace-shortcuts button')].map(button => {
      const rect = button.getBoundingClientRect(); return [button.dataset.act, rect.left, rect.top, rect.width, rect.height];
    })`);
    assert.deepEqual(shortcuts.map(item => item[0]), ['create', 'import', 'read', 'projects']);
    assert.equal(shortcuts[0][1], shortcuts[2][1]);
    assert.equal(shortcuts[1][1], shortcuts[3][1]);
    assert.equal(shortcuts[0][2], shortcuts[1][2]);
    assert.ok(shortcuts[2][2] > shortcuts[0][2]);
    assert.ok(shortcuts.every(item => item[3] === shortcuts[0][3] && item[4] === shortcuts[0][4]));
    screenshot('03-bookshelf.png');
    console.log('PASS toolbar safe-area sizing, current anchor after toolbar/font changes, five themes, and equal bookshelf shortcuts');

    // Current versions use the IDE project flow covered by run-android-ide-storage.
    if (process.argv.includes('--reader-only')) return;

    await click('.shelf-view [data-act=projects]');
    await until("document.querySelector('.projects-view [data-project-list]')");
    const newName = 'New-Project-' + Date.now();
    await click('[data-project-action=create]');
    await until("document.querySelector('#_ipt')");
    await run(`document.querySelector('#_ipt').value = ${JSON.stringify(newName)}; document.querySelector('[data-act=ok]').click()`);
    await until("document.querySelector('.project-tree')?.textContent.includes('目录为空')");
    const created = (await call('list')).find(item => item.name === newName);
    assert.ok(created);
    assert.deepEqual((await call('tree', created.id)).nodes, []);
    await click('.project-heading button');
    await until("document.querySelector('[data-project-list]')");
    const prior = await call('list');
    const baseName = 'Atlas-Workshop';
    const name = prior.some(item => item.name === baseName) ? baseName + '-' + Date.now() : baseName;
    const imported = await run(`Projects.importFile(${file(fixtures.project, name + '.zip')}, ${JSON.stringify(name)})`);
    assert.equal(imported.entry, 'src/main.py');
    await assert.rejects(run(`Projects.importFile(${file(fixtures.invalid, 'invalid.zip')}, 'Invalid-zip')`));
    assert.equal((await call('list')).length, prior.length + 1);
    await run(`Nav.go('project', {id: ${JSON.stringify(imported.id)}, name: ${JSON.stringify(name)}})`);
    await until("document.querySelector('[data-path=\"src/utils/format.py\"]')");
    const id = imported.id;
    assert.equal(await call('read', id, 'src/main.py'), 'print("atlas")\n');
    assert.equal(await call('read', id, 'tests/main.py'), 'print("tests")\n');
    await click('[data-project-action=folder]');
    await until("document.querySelector('input#_ipt')");
    await run("document.querySelector('input#_ipt').value = 'notes'; document.querySelector('[data-act=ok]').click()");
    await until("document.querySelector('[data-path=notes]')");
    await call('mkdir', id, 'notes/archive');
    await call('make', id, 'notes/archive/main.py');
    await call('write', id, 'notes/archive/main.py', 'print("archive")\n');
    await call('entry', id, 'notes/archive/main.py');
    await call('copy', id, 'notes/archive/main.py', 'assets/archive.py');
    await assert.rejects(call('copy', id, 'src/main.py', 'tests/main.py'));
    await call('move', id, 'notes/archive/main.py', 'src/example.py');
    await call('move', id, 'src/example.py', 'src/example-renamed.py');
    assert.equal((await call('tree', id)).entry, 'src/example-renamed.py');
    await call('delete', id, 'assets/archive.py');
    await assert.rejects(call('read', id, 'assets/archive.py'));
    await run('Nav.render()');
    await until("document.querySelector('[data-path=\"src/example-renamed.py\"]')");
    await click('[data-path="src/example-renamed.py"]');
    await until("document.querySelector('#ta')?.value.includes('archive')");
    await run("const input = document.querySelector('#ta'); input.value = 'print(42)\\n'; input.dispatchEvent(new Event('input'));");
    await click('#edBar [data-act=leave]');
    await until("document.querySelector('.project-tree')");
    assert.equal(await call('read', id, 'src/example-renamed.py'), 'print(42)\n');
    assert.ok((await run('Bridge.list()')).every(item => item.name !== 'src/main.py'), 'project file leaked into the flat bookshelf');
    await until("document.querySelector('[data-path=\"src/main.py\"]')");
    screenshot('04-project-management.png');

    await click('[data-project-action=export]');
    await wait(600);
    if (!documentNode(/text="(?:下载|下載|Downloads)" resource-id="[^"]+:id\/breadcrumb_text"/, true)) {
      shellTap(documentNode(/content-desc="(?:显示根目录|顯示根目錄|Show roots|Open navigation drawer)"/));
      shellTap(documentNode(/text="(?:下载|下載|Downloads)" resource-id="android:id\/title"/));
    }
    if (documentNode(/text="(?:保存文档|儲存文件|Save document)" resource-id=""/, true)) {
      at('shell', 'input', 'keyevent', '4');
    }
    shellTap(documentNode(/text="(?:保存|檔案儲存|儲存|存储|Save|SAVE)" resource-id="(?:android:id\/button1|[^"]+:id\/(?:action_menu_save|button_save|save))"/));
    try {
      await until("document.querySelector('.toast')?.textContent.includes('ZIP 已保存')");
    } catch (error) {
      const active = at('shell', 'dumpsys', 'activity', 'activities').split(/\r?\n/).find(line => /topResumedActivity=/.test(line));
      const toast = await run("document.querySelector('.toast')?.textContent");
      throw new Error('Project export was not confirmed: ' + active + ' / ' + (toast || 'no toast'), {cause: error});
    }
    const path = at('shell', `find /sdcard/Download /sdcard/Documents -type f -name '${name}.zip' 2>/dev/null | head -n 1`);
    assert.ok(path, 'ZIP saved by Android picker could not be found');
    const zip = execFileSync(adb, target.concat('exec-out', 'cat', path)).toString('base64');
    const zipped = JSON.parse(execFileSync(python, ['-c', `import base64,io,json,sys,zipfile
with zipfile.ZipFile(io.BytesIO(base64.b64decode(sys.argv[1]))) as z:
 print(json.dumps({'files':z.namelist(), 'entry':json.loads(z.read('.xinjian-project.json'))['entry'], 'source':z.read('src/example-renamed.py').decode(), 'binary':list(z.read('assets/sample.bin'))}))
`, zip], { encoding: 'utf8' }));
    assert.equal(zipped.entry, 'src/example-renamed.py');
    assert.equal(zipped.source, 'print(42)\n');
    assert.deepEqual(zipped.binary, [0, 255, 7]);
    assert.ok(zipped.files.includes('notes/archive/'));
    assert.ok(zipped.files.includes('src/main.py') && zipped.files.includes('tests/main.py'));
    await click('.project-heading button');
    await until("document.querySelector('[data-project-recent] [data-project-id]')");
    await run(`const search = document.querySelector('[aria-label="搜索工程"]'); search.value = ${JSON.stringify(name)};
      search.dispatchEvent(new Event('input'));`);
    assert.equal(await run("document.querySelectorAll('[data-project-list] [data-project-id]').length"), 1);
    console.log('PASS native ZIP import/export, folder creation, same names, copy/move/rename/delete, entry, flat bookshelf isolation, editor and overview');
  } finally {
    cdp.close();
    at('forward', '--remove', 'tcp:' + port);
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
