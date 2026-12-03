'use strict';
const assert = require('node:assert/strict');
const { execFileSync, spawn } = require('node:child_process');
const { once } = require('node:events');
const { mkdirSync, writeFileSync } = require('node:fs');
const { resolve } = require('node:path');
const { setTimeout: wait } = require('node:timers/promises');
const { versionName } = require('./lab-version.json');
const packageName = process.env.XJ_ANDROID_PACKAGE || 'tt.xinjian.cn.cm6lab';
const output = resolve(process.env.XJ_CM6_OUTPUT || resolve(__dirname, '../../../test-builds/cm6-mobile-' + versionName));
const apk = resolve(process.env.XJ_CM6_APK || resolve(output, 'xinjian-cm6-input-lab-' + versionName + '.apk'));
const adb = process.env.XJ_ADB || 'C:/Program Files/NetEase/MuMu/nx_main/adb.exe';
const port = String(process.env.XJ_ADB_PORT || 5049);
const serial = process.env.XJ_ANDROID_SERIAL || '127.0.0.1:16384';
const cdpPort = String(process.env.XJ_CDP_PORT || 19496);
const activity = packageName + '/tt.xinjian.cn.MainActivity';
const origin = 'https://app.xinjian.local/';
const args = ['-P', port, '-s', serial];
const device = (...command) => execFileSync(adb, args.concat(command.map(String)), {
  encoding: 'utf8', windowsHide: true, timeout: 18000, maxBuffer: 12 * 1024 * 1024
}).trim();
const tap = (x, y) => device('shell', 'input', 'tap', Math.round(x), Math.round(y));
const swipe = (x, y, toX, toY, time) => device('shell', 'input', 'swipe',
  Math.round(x), Math.round(y), Math.round(toX), Math.round(toY), time);
const key = (...keys) => device('shell', 'input', 'keyevent', ...keys);
const pid = () => device('shell', 'pidof', packageName);
function save(name, record) {
  mkdirSync(output, {recursive: true});
  writeFileSync(resolve(output, name), JSON.stringify(record, null, 2));
}
function screenshot(name) {
  const bytes = execFileSync(adb, args.concat(['exec-out', 'screencap', '-p']), {windowsHide: true, maxBuffer: 10000000});
  writeFileSync(resolve(output, name), bytes);
}
function record(name, seconds = 15) {
  const remote = '/sdcard/xj-cm6-lab-recording.mp4';
  const child = spawn(adb, args.concat(['shell', 'screenrecord', '--time-limit', String(seconds),
    '--bit-rate', '4500000', remote]), {windowsHide: true, stdio: 'ignore'});
  const ended = once(child, 'exit');
  return async () => {
    const [status] = await ended;
    assert.equal(status, 0);
    device('pull', remote, resolve(output, name));
    device('shell', 'rm', '-f', remote);
  };
}
function nativeMenu(label) {
  const file = '/sdcard/xj-cm6-native-menu.xml';
  device('shell','uiautomator','dump',file);
  try {
    const xml = device('shell','cat',file);
    const node = xml.match(/<node [^>]+>/g)?.find(item => item.includes('text="' + label + '"'));
    const coordinates = node?.match(/bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"/);
    if (!coordinates) return false;
    const [left, top, right, bottom] = coordinates.slice(1).map(Number);
    tap((left+right)/2,(top+bottom)/2);
    return true;
  } finally { device('shell','rm','-f',file); }
}
function ready() { return device('shell', 'am', 'start', '-W', '-n', activity); }
function restart() { device('shell', 'am', 'force-stop', packageName); return ready(); }
function install() {
  console.log(device('install', '-r', '--no-incremental', apk));
  ready();
  const path = '/sdcard/Android/data/' + packageName + '/files';
  device('shell', 'mkdir', '-p', path);
  device('shell', 'touch', path + '/dev.flag');
  console.log(restart());
}
async function attach(options = {}) {
  const pageOrigin = options.origin || origin;
  let page;
  for (let attempt = 0; attempt < 32; attempt++) {
    try {
      device('forward', 'tcp:' + cdpPort, 'localabstract:webview_devtools_remote_' + pid());
      const result = await fetch('http://127.0.0.1:' + cdpPort + '/json/list', {signal: AbortSignal.timeout(2500)});
      page = (await result.json()).find(item => item.type === 'page' && item.url.startsWith(pageOrigin));
      if (page) break;
    } catch (error) { if (attempt === 31) throw error; }
    await wait(160);
  }
  assert.ok(page?.webSocketDebuggerUrl);
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    ws.addEventListener('open', resolve, {once: true});
    ws.addEventListener('error', reject, {once: true});
  });
  const pending = new Map();
  const urls = [];
  let sequence = 0;
  ws.addEventListener('message', event => {
    const data = JSON.parse(event.data);
    if (data.method === 'Network.requestWillBeSent') urls.push(data.params.request.url);
    pending.get(data.id)?.(data);
  });
  const call = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++sequence;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error('CDP timeout ' + method)); }, 14000);
    pending.set(id, info => {
      clearTimeout(timer);
      pending.delete(id);
      if (info.error || info.result.exceptionDetails) reject(new Error(JSON.stringify(info.error || info.result.exceptionDetails)));
      else resolve(info.result);
    });
    ws.send(JSON.stringify({id, method, params}));
  });
  const evalJS = async expression => (await call('Runtime.evaluate', {expression, returnByValue: true, awaitPromise: true})).result.value;
  const until = async (expression, timeout = 8500) => {
    const deadline = Date.now()+timeout;
    while (Date.now() < deadline) {
      const result = await evalJS(expression);
      if (result) return result;
      await wait(120);
    }
    throw new Error('Waited for ' + expression);
  };
  const bounds = selector => evalJS('(()=>{const r=document.querySelector(' + JSON.stringify(selector) +
    ').getBoundingClientRect();return [r.left,r.top,r.right,r.bottom].map(x=>x*devicePixelRatio)})()');
  const click = async (selector, xRatio = .5, yRatio = .5) => {
    const [x, y, right, bottom] = await bounds(selector);
    tap(x + (right-x)*xRatio, y + (bottom-y)*yRatio);
    await wait(140);
  };
  await call('Network.enable');
  await call('Network.setCacheDisabled', {cacheDisabled: true});
  await until(options.ready || 'window.cmLab && cmLab.metrics().startup !== undefined');
  await wait(330);
  return {call, evalJS, until, click, bounds, urls, close: () => ws.close()};
}
function memoryPss() {
  // Avoid detailed per-process meminfo, which crashes isolated WebView 110 renderers in MuMu.
  const services = device('shell','dumpsys','activity','services',packageName);
  const renderers = [...new Set([...services.matchAll(/isolatedProc=ProcessRecord\{\S+ (\d+):/g)].map(item => item[1]))];
  assert.ok(renderers.length);
  const report = device('shell','dumpsys','meminfo').split('Total PSS by process:')[1]?.split('Total PSS by OOM')[0] || '';
  const values = new Map([...report.matchAll(/^\s*([\d,]+)K: [^\r\n]*\(pid (\d+)/gm)]
    .map(item => [item[2], Number(item[1].replaceAll(',', ''))]));
  const app = values.get(pid()), renderer = renderers.reduce((total,id)=>total + values.get(id), 0);
  assert.ok(Number.isFinite(app) && Number.isFinite(renderer));
  return {app, renderer, total: app+renderer};
}

module.exports = {device, tap, swipe, key, pid, install, restart, ready, attach, save, screenshot, record, nativeMenu, wait,
  memoryPss, origin, cdpPort, packageName, output};
if (require.main === module) {
  (async () => {
    const [action, value] = process.argv.slice(2);
    if (action === 'install') return install();
    if (action === 'restart') return console.log(restart());
    if (action === 'screen') return screenshot(value);
    const browser = await attach();
    try {
      if (action === 'eval') console.log(JSON.stringify(await browser.evalJS(value), null, 2));
      else if (action === 'tap') await browser.click(value);
      else throw new Error('Choose install, restart, screen, eval or tap');
    } finally { browser.close(); }
  })().catch(error => { console.error(error); process.exitCode = 1; });
}
