/* Reader overlay regression and device captures on the parallel APK. */
'use strict';

const assert = require('node:assert/strict');
const { execFileSync, spawn } = require('node:child_process');
const { once } = require('node:events');
const { mkdirSync, readFileSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');
const { setTimeout: wait } = require('node:timers/promises');
const { adb, target, at, inspect, port, appId } = require('./run-android-093.cjs');
const out = process.env.XJ_SCREENSHOTS;
const epub = '雾中邮局.epub', txt = '雾中邮局.txt', long = '长篇目录锚点.txt';
const fixtures = JSON.parse(execFileSync(process.env.XJ_PYTHON || 'python',
  [join(__dirname, 'rectification-fixtures.py')], { encoding: 'utf8' }));
const dom = "document.querySelector('.reader-view')";
const scroll = "document.querySelector('.reader-scroll')";
const reference = name => JSON.stringify(name);
const quote = data => JSON.stringify(data);
const onDevice = (...args) => spawn(adb, target.concat(args), { windowsHide: true, stdio: 'ignore' });

async function main() {
  if (out) mkdirSync(out, { recursive: true });
  at('shell', 'am', 'force-stop', appId);
  at('shell', 'am', 'start', '-W', '-n', appId + '/tt.xinjian.cn.MainActivity');
  const { evaluate: run, until, close } = await inspect();
  const click = selector => run(`document.querySelector(${quote(selector)}).click()`);
  function screenshot(name) {
    if (out) writeFileSync(join(out, name), execFileSync(adb, target.concat('exec-out', 'screencap', '-p')));
  }
  async function tap(selector, h = .5, v = .5) {
    const point = await run(`(() => {
      const r = document.querySelector(${quote(selector)}).getBoundingClientRect();
      return [(r.left+r.width*${h})*devicePixelRatio,(r.top+r.height*${v})*devicePixelRatio].map(Math.round);
    })()`);
    at('shell', 'input', 'tap', ...point.map(String));
  }
  async function chrome(open) {
    await until(dom + ".dataset.chrome === " + quote(open ? 'open' : 'closed'));
  }
  const centre = () => tap('.reader-scroll');
  function position(name) {
    return run(`(() => {
      const s = ${scroll}, c = document.querySelector('.reader-content'), r = c.getBoundingClientRect();
      const b = Books.record(${reference(name)});
      return [s.clientWidth,s.clientHeight,s.scrollTop,s.scrollLeft,r.x,r.y,r.width,r.height,
        b.index,b.fraction,b.textOffset,b.percent,b.openedAt,
        document.querySelector('.reader-progress span').textContent];
    })()`);
  }
  async function open(name, index = 0) {
    await run(`Nav.tab('shelf'); Books.save(${reference(name)}, {index:${index},fraction:0,textOffset:0,anchor:'',path:''});
      Nav.go('reader',{name:${reference(name)}})`);
    await until(`document.querySelector('.reader-content')?.textContent.includes('第')`);
    await chrome(false);
    await wait(420);
  }
  async function closePanel() {
    at('shell', 'input', 'keyevent', '4');
    await until("!document.querySelector('.reader-sheet')");
  }
  try {
    await until("typeof Books !== 'undefined'");
    if (process.env.XJ_LEGACY_SNAPSHOT) {
      const before = JSON.parse(readFileSync(process.env.XJ_LEGACY_SNAPSHOT, 'utf8'));
      const after = await run("(async () => ({exists: await Bridge.exists('xj093-device-reader.txt'), reader: Books.record('xj093-device-reader.txt')}))()");
      assert.deepEqual(after, before);
      console.log('PASS old installed bookshelf fixture and reading record unchanged after APK replacement');
    }
    await run(`(async () => {
      async function put(name, data) {
        if (!await Bridge.exists(name)) await Books.importFile(new File([data],name));
      }
      await put(${reference(txt)}, Uint8Array.from(atob(${quote(fixtures.txt)}),c=>c.charCodeAt(0)));
      await put(${reference(epub)}, Uint8Array.from(atob(${quote(fixtures.epub)}),c=>c.charCodeAt(0)));
      const sections=Array.from({length:2200}, (_,i)=>'第'+(i+1)+'章 目录检索\\n渡口来信。').join('\\n');
      await put(${reference(long)}, new TextEncoder().encode(sections));
      applyTheme(false);
      Anim.setEnabled(true);
      Books.saveSettings(Object.assign({},Books.defaults,{mode:'page',effect:'none',theme:'warm',size:21,line:1.8}));
    })()`);
    await open(epub);
    await tap('.reader-scroll', .87);
    await tap('.reader-scroll', .87);
    await wait(700);
    const before = await position(epub);
    assert.ok(before[3] > 0);
    assert.equal(await run("getComputedStyle(document.querySelector('.reader-bar')).pointerEvents"), 'none');
    assert.equal(await run("!!document.querySelector('.reader-view .main-tabs')"), false);
    screenshot('01-immersive.png');
    for (let i = 0; i < 20; i++) {
      await centre();
      await chrome(true);
      assert.deepEqual(await position(epub), before);
      await centre();
      await chrome(false);
      assert.deepEqual(await position(epub), before);
    }
    await wait(280);
    await centre();
    await chrome(true);
    const intermediate = await run(`['.reader-bar','.reader-controls'].map(sel => {
      const e = document.querySelector(sel);return [e.getAnimations().some(a=>a.transitionProperty==='transform'),new DOMMatrix(getComputedStyle(e).transform).m42];
    })`);
    assert.ok(intermediate.every(item => item[0]) && intermediate[0][1] < 0 && intermediate[1][1] > 0, JSON.stringify(intermediate));
    await centre();
    await chrome(false);
    assert.deepEqual(await position(epub), before);
    await wait(320);
    console.log('PASS 20 physical show/hide cycles and synchronized mid-flight reversal; dimensions, offsets, chapter, page and progress identical');
    await centre();
    await chrome(true);
    await wait(340);
    screenshot('02-overlay-toolbars.png');
    assert.ok(await run("document.querySelector('[data-act=chapterPrev]').disabled"));

    const slider = await run(`(() => {
      const r = document.querySelector('.reader-chapter-progress input').getBoundingClientRect();
      return [r.left + 8, r.top+r.height/2, r.left+r.width*.78, r.top+r.height/2].map(v=>Math.round(v*devicePixelRatio));
    })()`);
    const drag = onDevice('shell', 'input', 'swipe', ...slider.map(String), '1000');
    const dragging = once(drag, 'exit');
    await until("document.querySelector('.reader-progress span').textContent.includes('约')");
    assert.equal(await run(`Books.record(${reference(epub)}).index`), 0);
    assert.equal((await dragging)[0], 0);
    await until(`Books.record(${reference(epub)}).index > 0`);
    console.log('PASS real chapter-slider preview without loading, followed by one chapter jump on release');

    await open(epub, 1);
    await tap('.reader-scroll', .87);
    await wait(700);
    await centre(); await chrome(true); await wait(340);
    await tap('[data-act=toc]');
    await until("document.querySelector('.reader-toc-item[aria-current=true]')");
    await wait(350);
    screenshot('03-contents.png');
    await closePanel();
    await tap('[data-act=type]');
    await until("document.querySelector('.reader-type-sheet')");
    await wait(350);
    screenshot('04-typography.png');
    const oldPin = await run(`Books.record(${reference(epub)}).textOffset`);
    await click('[data-size-step="1"]');
    await until("getComputedStyle(document.querySelector('.reader-content')).fontSize === '22px'");
    await click('[data-pref=indent]');
    assert.equal(await run(dom + '.dataset.readerIndent'), 'true');
    await closePanel();
    await until(`Books.record(${reference(epub)}).textOffset === ${oldPin}`);
    await tap('[data-act=settings]');
    await until("document.querySelector('.reader-settings-sheet')");
    await wait(350);
    screenshot('05-reader-settings.png');
    for (const theme of ['system', 'light', 'eye', 'warm', 'dark']) {
      await click(`[data-choice=theme][data-value=${theme}]`);
      assert.equal(await run(dom + '.dataset.readerTheme'), theme);
      assert.equal(await run("document.querySelector('.reader-settings-sheet').dataset.readerTheme"), theme);
    }
    await closePanel();
    await centre(); await chrome(false); await wait(350);
    screenshot('06-black-theme.png');
    console.log('PASS separate typography/settings panels, five themes, indentation, live size and exact saved text anchor');

    if (out) {
      await run(`Books.saveSettings(Object.assign(Books.settings(),{theme:'warm'}))`);
      await open(epub);
      const remote = '/sdcard/xj-reader-overlay-qa.mp4';
      const recorder = onDevice('shell', 'screenrecord', '--time-limit', '16', '--bit-rate', '4500000', remote);
      const recording = once(recorder, 'exit');
      await wait(750);
      await centre(); await wait(760);
      await centre(); await wait(690);
      await centre(); await wait(520);
      for (const act of ['toc','type','settings']) {
        await tap('[data-act=' + act + ']');
        await wait(1650);
        await tap('.reader-sheet .workspace-sheet-close');
        await wait(460);
      }
      await centre();
      const [status] = await recording;
      assert.equal(status, 0);
      at('pull', remote, join(out, '07-reader-interaction.mp4'));
      at('shell', 'rm', '-f', remote);
    }

    await open(long, 1900);
    await centre(); await chrome(true); await wait(330);
    await tap('[data-act=toc]');
    await until("document.querySelector('.reader-toc-item[aria-current=true]')?.textContent.includes('1901')");
    assert.ok(await run("document.querySelectorAll('.reader-toc-item').length < 40"));
    await run(`(() => {
      const search=document.querySelector('[aria-label="搜索章节"]');
      search.value='2199'; search.dispatchEvent(new Event('input',{bubbles:true}));
    })()`);
    await until("document.querySelector('.reader-toc-item')?.textContent.includes('2199')");
    await click('.reader-toc-item');
    await until(`Books.record(${reference(long)}).index === 2198`);

    await chrome(true);
    await tap('[data-act=type]');
    await until("document.querySelector('.reader-type-sheet')");
    await wait(350);
    const outside = await run(`(() => {
      const sheet = document.querySelector('.reader-type-sheet');
      const mask = sheet.closest('.workspace-sheet-mask');
      const rect = mask.getBoundingClientRect();
      const x = (rect.left + rect.right) / 2;
      const y = (rect.top + parseFloat(getComputedStyle(mask).paddingTop) + sheet.getBoundingClientRect().top) / 2;
      return document.elementFromPoint(x, y) === mask ? [x, y].map(v => Math.round(v * devicePixelRatio)) : null;
    })()`);
    assert.ok(outside, 'An unobstructed point outside the sheet must belong to the mask');
    at('shell', 'input', 'tap', ...outside.map(String));
    await until("!document.querySelector('.reader-type-sheet')");
    await tap('[data-act=settings]');
    await until("document.querySelector('.reader-settings-sheet')");
    await wait(350);
    const swipe = await run(`(() => {
      const grab = document.querySelector('.reader-settings-sheet .sheet-grab').getBoundingClientRect();
      const x = grab.left + grab.width / 2, y = grab.top + grab.height / 2;
      return [x,y,x,y+Math.min(210,innerHeight*.28)].map(v=>Math.round(v*devicePixelRatio));
    })()`);
    at('shell', 'input', 'swipe', ...swipe.map(String), '280');
    await until("!document.querySelector('.reader-settings-sheet')");

    await run("Books.saveSettings(Object.assign(Books.settings(),{mode:'scroll'}))");
    await open(txt);
    const vertical = await run("[innerWidth*.45,innerHeight*.73,innerWidth*.45,innerHeight*.32].map(v=>Math.round(v*devicePixelRatio))");
    at('shell', 'input', 'swipe', ...vertical.map(String), '360');
    await until(scroll + '.scrollTop > 100');
    await wait(1350);
    const scrolled = await position(txt);
    await centre(); await chrome(true);
    assert.deepEqual(await position(txt), scrolled);
    await centre(); await chrome(false);
    assert.deepEqual(await position(txt), scrolled);
    console.log('PASS tap outside and pull-down dismissal; real TXT scroll offset and reading record identical across overlay toggles');

    await run('Anim.setEnabled(false)');
    await centre(); await chrome(true);
    assert.equal(await run("document.querySelector('.reader-bar').getAnimations().length"), 0);
    await tap('[data-act=toc]');
    await closePanel();
    at('shell', 'input', 'keyevent', '4');
    await until("Nav.stack.at(-1).name === 'shelf'");
    console.log('PASS 2,200-chapter virtual contents, auto-positioning, number search, jump, system Back layers and motion disabled');
  } finally {
    close();
    at('forward', '--remove', 'tcp:' + port);
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
