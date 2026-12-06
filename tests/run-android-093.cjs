/* Device regression for the parallel 0.9.3 test build. Enable its dev.flag first. */
'use strict';

const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { execFileSync } = require('node:child_process');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { setTimeout: wait } = require('node:timers/promises');

const adb = process.env.XJ_ADB || 'adb';
const target = [];
if (process.env.XJ_ADB_PORT) target.push('-P', process.env.XJ_ADB_PORT);
if (process.env.XJ_ANDROID_SERIAL) target.push('-s', process.env.XJ_ANDROID_SERIAL);
const appId = process.env.XJ_TEST_APP || 'tt.xinjian.cn.xj093test';
assert.match(appId, /^tt\.xinjian\.cn\.(?:xj093test|readerdev|dshreader|dev|xj098review|xj10reader)$/);
const port = Number(process.env.XJ_CDP_PORT || 19492);
const home = 'xinjian://open?tab=home';
const at = (...args) => execFileSync(adb, target.concat(args), { encoding: 'utf8', timeout: 15000 }).trim();
const pid = () => at('shell', 'pidof', appId);
const launch = (uri, action = 'android.intent.action.VIEW') =>
  at('shell', "am start -W -a " + action + " -d '" + uri + "' -p " + appId);
const key = code => at('shell', 'input', 'keyevent', String(code));

async function inspect() {
  await wait(400);
  at('forward', 'tcp:' + port, 'localabstract:webview_devtools_remote_' + pid());
  const targets = await (await fetch('http://127.0.0.1:' + port + '/json/list')).json();
  const page = targets.find(target => target.type === 'page' && target.url === 'https://app.xinjian.local/index.html');
  assert.ok(page, 'Expected the test app WebView');
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve, { once: true });
    ws.addEventListener('error', reject, { once: true });
  });
  let id = 0;
  const pending = new Map();
  ws.addEventListener('message', event => {
    const response = JSON.parse(event.data);
    if (pending.has(response.id)) pending.get(response.id)(response);
  });
  async function evaluate(expression) {
    const request = ++id;
    return new Promise((resolve, reject) => {
      const timeout = setTimeout(() => { pending.delete(request); reject(new Error('CDP evaluation timed out')); }, 8000);
      pending.set(request, response => {
        pending.delete(request);
        clearTimeout(timeout);
        if (response.error || response.result.exceptionDetails) reject(new Error(JSON.stringify(response)));
        else resolve(response.result.result.value);
      });
      ws.send(JSON.stringify({ id: request, method: 'Runtime.evaluate',
        params: { expression, awaitPromise: true, returnByValue: true } }));
    });
  }
  async function until(expression) {
    for (let i = 0; i < 60; i++) {
      if (await evaluate(expression)) return;
      await wait(100);
    }
    throw new Error('Timed out: ' + expression);
  }
  return { evaluate, until, close: () => ws.close() };
}

function brightness() {
  const line = at('shell', 'dumpsys', 'power').match(/mScreenBrightnessOverrideFromWindowManager=([^\s]+)/);
  assert.ok(line, 'Expected brightness override in Android power state');
  return line[1];
}

function fixtureEpub() {
  return execFileSync(process.env.XJ_PYTHON || 'python', ['-c', `
import base64, io, zipfile
buffer = io.BytesIO()
with zipfile.ZipFile(buffer, 'w') as book:
    book.writestr('mimetype', 'application/epub+zip')
    book.writestr('META-INF/container.xml', '<container><rootfiles><rootfile full-path="book.opf"/></rootfiles></container>')
    book.writestr('book.opf', '<package><metadata><title>Device regression</title></metadata><manifest>'
        '<item id="a" href="first.xhtml" media-type="application/xhtml+xml"/>'
        '<item id="b" href="second.xhtml" media-type="application/xhtml+xml"/>'
        '</manifest><spine><itemref idref="a"/><itemref idref="b"/></spine></package>')
    book.writestr('first.xhtml', '<html><body><p>First chapter</p><script>window.deviceInjected=true</script></body></html>')
    book.writestr('second.xhtml', '<html><body><p>Second chapter</p></body></html>')
print(base64.b64encode(buffer.getvalue()).decode())
`], { encoding: 'utf8' }).trim();
}

async function main() {
  at('shell', 'am', 'force-stop', appId);
  at('shell', "am start -a android.intent.action.VIEW -d 'xinjian://open?tab=reader' -p " + appId);
  await wait(1000);
  assert.ok(!at('shell', 'dumpsys', 'activity', 'activities').split('\n').some(
    line => /Hist\s+#\d+/.test(line) && line.includes(appId + '/tt.xinjian.cn.MainActivity')));
  at('shell', 'am', 'force-stop', appId);
  assert.match(launch(home), /Status: ok/);
  const processId = pid();
  const cdp = await inspect();
  const { evaluate: run, until } = cdp;
  try {
    await until("typeof Nav !== 'undefined' && Nav.stack.at(-1).name === 'home'");
    await run(`window.externalCalls = 0; window.externalOriginal = window.__xjExternalHome;
      window.__xjExternalHome = () => { externalCalls++; externalOriginal(); };
      Nav.tab('shelf');`);
    await until("Nav.stack.at(-1).name === 'shelf'");
    for (const uri of ['xinjian://open?tab=shelf', 'xinjian://open?tab=home&extra=1',
      'xinjian://open?tab=home&tab=home', 'xinjian://open?tab=home#notes', 'xinjian://open/?tab=home',
      'xinjian://open?tab=%68ome', 'xinjian://other?tab=home', 'other://open?tab=home']) {
      await run("Nav.tab('shelf')");
      try { launch(uri); } catch (error) { assert.match(String(error.stderr || error.stdout), /unable to resolve Intent/i); }
      await wait(130);
      assert.equal(await run("Nav.stack.at(-1).name"), 'shelf', uri);
    }
    assert.equal(await run('externalCalls'), 0);
    assert.match(launch(home), /Status: ok/);
    await until("externalCalls === 1 && Nav.stack.at(-1).name === 'home'");
    assert.equal(pid(), processId);
    key(3);
    await wait(380);
    launch(home);
    await until("externalCalls === 2 && Nav.stack.at(-1).name === 'home'");
    assert.equal(pid(), processId);
    const activities = at('shell', 'dumpsys', 'activity', 'activities');
    assert.equal(activities.split('\n').filter(line => /Hist\s+#\d+/.test(line) && line.includes(appId + '/tt.xinjian.cn.MainActivity')).length, 1);
    console.log('PASS Android cold, foreground and background home link, single Activity and malformed links');

    const originalBrightness = brightness();
    const book = 'xj093-device-reader.txt', code = 'xj093-device-editor.py';
    await run(`(async () => {
      if (!await Bridge.exists('${book}')) await Bridge.create('${book}', '第一章 测试\\n' + '阅读位置与亮度验证。\\n'.repeat(500));
      Books.save('${book}', { index: 0, fraction: 0, textOffset: 0 });
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', brightness: 37, volume: true }));
      Nav.tab('shelf'); Nav.go('reader', { name: '${book}' });
    })()`);
    await until("document.querySelector('.reader-content')?.textContent.includes('阅读位置')");
    assert.equal(brightness(), '0.37');
    key(25);
    await until("document.querySelector('.reader-scroll').scrollLeft > 0");
    key(24);
    await until("document.querySelector('.reader-scroll').scrollLeft === 0");
    key(25);
    await until("document.querySelector('.reader-scroll').scrollLeft > 0");
    launch(home);
    await until("Nav.stack.at(-1).name === 'home'");
    assert.ok(await run(`Books.record('${book}').textOffset > 0`));
    for (let i = 0; i < 20 && brightness() !== originalBrightness; i++) await wait(100);
    assert.equal(brightness(), originalBrightness);
    await run(`(async () => {
      if (!await Bridge.exists('${code}')) await Bridge.create('${code}', 'print(1)');
      Nav.tab('shelf'); Nav.go('editor', { name: '${code}', mode: 'edit' });
    })()`);
    await until("document.querySelector('#ta')?.value.startsWith('print')");
    await run("(() => { const input = document.querySelector('#ta'); input.value = 'print(93)'; input.dispatchEvent(new Event('input')); })()");
    launch(home);
    await until("Nav.stack.at(-1).name === 'home'");
    assert.equal(await run(`Bridge.read('${code}')`), 'print(93)');
    console.log('PASS Android reader-only volume keys, window brightness restoration, and home-link saves');

    const epub = 'xj093-device-book.epub';
    await run(`(async () => {
      if (!await Bridge.exists('${epub}')) {
        const bytes = Uint8Array.from(atob('${fixtureEpub()}'), c => c.charCodeAt(0));
        if (!await Books.importFile(new File([bytes], '${epub}'))) throw new Error('EPUB fixture import failed');
      }
      Books.save('${epub}', { index: 0, fraction: 0, anchor: '', path: '', textOffset: 0 });
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', effect: 'none' }));
      Nav.tab('shelf'); Nav.go('reader', { name: '${epub}' });
    })()`);
    await until("document.querySelector('.reader-content')?.textContent.includes('First chapter')");
    for (let i = 0; i < 3; i++) {
      await run("document.querySelector('.reader-scroll').dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight',bubbles:true}))");
      await until("document.querySelector('.reader-content')?.textContent.includes('Second chapter')");
      await run("document.querySelector('.reader-scroll').dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowLeft',bubbles:true}))");
      await until("document.querySelector('.reader-content')?.textContent.includes('First chapter')");
    }
    assert.equal(await run('Boolean(window.deviceInjected)'), false);
    console.log('PASS Android native EPUB import, repeat paging, and inert EPUB scripts');

    await run("Nav.tab('me'); document.querySelector('[data-act=officialQQ]').click()");
    await until("document.querySelector('.qq-qr img')?.naturalWidth === 720");
    await run("applyTheme(true)");
    assert.equal(await run("getComputedStyle(document.querySelector('.qq-qr')).backgroundColor"), 'rgb(250, 250, 250)');
    await run("document.querySelector('[data-qq=copy]').click()");
    await until("document.querySelector('.toast')?.textContent.includes('已复制群号')");
    const expected = crypto.createHash('sha256').update(
      readFileSync(join(__dirname, '../modified/assets/www/community/qq-qr.jpg'))).digest('hex');
    await run("document.querySelector('[data-qq=save]').click()");
    await until("document.querySelector('.toast')?.textContent.includes('二维码已保存')");
    assert.match(at('shell', "find /sdcard/Pictures -type f -exec sha256sum {} +"), new RegExp(expected));
    if (!at('shell', 'pm', 'list', 'packages', 'com.tencent.mobileqq')) {
      await run("document.querySelector('[data-qq=open]').click()");
      await until("document.querySelector('.toast')?.textContent.includes('无法打开 QQ')");
    }
    key(4);
    await until("!document.querySelector('.qq-sheet')");
    assert.equal(await run("Nav.stack.at(-1).name"), 'me');
    console.log('PASS Android official QQ entry, original-resolution QR, dark theme, clipboard, original JPEG, and system back');
  } finally {
    cdp.close();
    at('forward', '--remove', 'tcp:' + port);
  }
}

if (require.main === module) main().catch(error => { console.error(error); process.exitCode = 1; });
else module.exports = { adb, target, at, inspect, port, appId };
