'use strict';

const assert = require('node:assert/strict');
const {device, ready, seed, openProject, changeEditor, js} = require('./run-android-ide.cjs');

const mainScript = label => 'function updatePage() { document.querySelector("#result").textContent = ' +
  js(label) + ' + " / " + window.previewHelper; }\nconsole.warn("preview-fixture-warning");';
const files = {
  'index.html': '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">' +
    '<link rel="stylesheet" href="./style.css"><main><h1>Web 工程预览</h1><button id="run" onclick="updatePage()">运行脚本</button>' +
    '<p id="result">等待点击</p><p id="module">等待模块</p></main><script>window.inlineReady = true;</script>' +
    '<script src="./script.js"></script><script src="./脚本/辅助 文件.js" defer></script>' +
    '<script type="module" src="./modules/main.mjs"></script><script src="./missing.js"></script>' +
    '<script src="./broken.js"></script>',
  'style.css': 'main { margin: 40px 20px; color: rgb(23, 57, 91); } button { min-height: 54px; min-width: 150px; }',
  'script.js': mainScript('第一次'),
  '脚本/辅助 文件.js': 'window.previewHelper = "辅助脚本";',
  'modules/main.mjs': 'import { status } from "./sub/status.js"; document.querySelector("#module").textContent = status;',
  'modules/sub/status.js': 'export const status = "模块执行成功";',
  'broken.js': 'const = 1;'
};

const counter = {
  'index.html': '<!doctype html><html lang="zh-CN"><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>信笺 Web 测试</title>' +
    '<link rel="stylesheet" href="./style.css"><h1>信笺 Web 测试</h1><p id="status">JS 未执行</p><div id="count">0</div>' +
    '<button id="add">增加</button><button id="reset">重置</button><script src="./script.js"></script>',
  'script.js': 'var count = 0;\ndocument.getElementById("status").textContent = "JavaScript 运行成功";\n' +
    'document.getElementById("add").onclick = function () { count++; document.getElementById("count").textContent = count; };\n' +
    'document.getElementById("reset").onclick = function () { count = 0; document.getElementById("count").textContent = count; };',
  'style.css': 'body { background:#f2f2f2;text-align:center;font-family:sans-serif;padding:30px } p {color:green;font-size:20px} button {background:black;color:white;padding:15px 30px}'
};

// CDP sends trusted input in coordinates relative to the preview WebView. Device-wide
// touch coordinates can miss the button when the native preview Dialog adds an inset.
async function webViewTap(page, selector) {
  const [x,y] = await page.evalJS('(function(){const r=document.querySelector(' + js(selector) +
    ').getBoundingClientRect();return [r.x+r.width/2,r.y+r.height/2]})()');
  await page.call('Input.dispatchMouseEvent',{type:'mousePressed',button:'left',x,y,clickCount:1});
  await page.call('Input.dispatchMouseEvent',{type:'mouseReleased',button:'left',x,y,clickCount:1});
}
async function checkCounter(c, misplaced = false) {
  const fixture = {...counter};
  if (misplaced) {
    fixture['src/script.js'] = fixture['script.js'];
    delete fixture['script.js'];
  }
  await openProject(c,await seed(c,'WebTest-' + Date.now().toString(36),'index.html',fixture));
  if (misplaced) {
    await webViewTap(c,'.pro-top [data-ide=run]');
    const broken = await device.attach({origin:'https://preview-',ready:'!!document.querySelector("#add") && document.readyState==="complete"'});
    try {
      assert.equal(await broken.evalJS('document.querySelector("#status").textContent'),'JS 未执行');
      assert.equal(await broken.evalJS('fetch("./script.js").then(response=>response.status)'),404);
      const xml = '/sdcard/xj-preview-test-warning.xml';
      device.device('shell','uiautomator','dump',xml);
      try {
        const ui = device.device('shell','cat',xml);
        assert.match(ui,/找不到脚本 \/script\.js/);
        assert.match(ui,/HTTP 404/);
        assert.match(ui,/工程内找到 src\/script\.js/);
      } finally { device.device('shell','rm','-f',xml); }
    } finally {
      broken.close();
      device.key(4);
      await device.wait(350);
    }
    await changeEditor(c,fixture['index.html'].replace('./script.js','./src/script.js'));
  }
  await webViewTap(c,'.pro-top [data-ide=run]');
  const page = await device.attach({origin:'https://preview-',ready:'!!document.querySelector("#add") && document.readyState==="complete"'});
  try {
    const before = await page.evalJS('({status:document.querySelector("#status").textContent,css:getComputedStyle(document.body).backgroundColor,count:document.querySelector("#count").textContent})');
    const count = () => page.evalJS('document.querySelector("#count").textContent');
    await page.evalJS('window.counterInput=[];document.addEventListener("click",e=>counterInput.push(e.isTrusted),true)');
    await webViewTap(page,'#add');
    const afterOne = await count();
    await webViewTap(page,'#add');
    const afterTwo = await count();
    await webViewTap(page,'#reset');
    const afterReset = await count();
    const result = {...before,afterOne,afterTwo,afterReset, misplaced, trusted:await page.evalJS('window.counterInput')};
    device.save((process.env.XJ_PREVIEW_TEST_LABEL || 'fixed') + '-counter.json',result);
    assert.equal(result.css,'rgb(242, 242, 242)');
    assert.equal(result.status,'JavaScript 运行成功');
    assert.deepEqual([result.count,afterOne,afterTwo,afterReset],['0','1','2','0']);
    assert.deepEqual(result.trusted,[true,true,true]);
    return result;
  } finally {
    page.close();
    device.key(4);
    await device.wait(330);
  }
}

async function inspect(c, label, source, previousOrigin, expectCharset) {
  await webViewTap(c,'.pro-top [data-ide=run]');
  const page = await device.attach({origin:'https://preview-', ready:'!!document.querySelector("#run") && document.readyState==="complete"'});
  try {
    const state = await page.evalJS(`({
      origin: location.origin, inline: window.inlineReady === true, classic: typeof window.updatePage,
      module: document.querySelector('#module').textContent, helper: window.previewHelper,
      css: getComputedStyle(document.querySelector('main')).color,
      bridge: [typeof XinJianBridge, typeof XinJianProjects],
      paths: performance.getEntriesByType('resource').map(entry=>new URL(entry.name).pathname)
    })`);
    assert.ok(state.origin && state.origin !== previousOrigin);
    assert.equal(state.inline,true);
    assert.equal(state.css,'rgb(23, 57, 91)');
    assert.deepEqual(state.bridge,['undefined','undefined']);
    const response = await page.evalJS(`Promise.all(['./script.js?probe=1','./modules/main.mjs','./missing.js','./.hidden.js'].map(async path=>{
      const value = await fetch(path);
      return {status:value.status,type:value.headers.get('Content-Type'),nosniff:value.headers.get('X-Content-Type-Options'),
        body:await value.text()};
    }))`);
    await webViewTap(page,'#run');
    const outcome = await page.evalJS('document.querySelector("#result").textContent');
    device.save((process.env.XJ_PREVIEW_TEST_LABEL || 'fixed') + '-last-preview-probe.json', {
      ...state, outcome, responses:response.slice(0,2),
      log:process.env.XJ_PREVIEW_TRACE === '1' ? device.device('logcat','-d','-v','brief','-s','XinJianPreview:D','*:S')
        .split(/\r?\n/).filter(line=>line.includes(new URL(state.origin).host)) : []
    });
    assert.equal(state.classic,'function');
    assert.equal(state.helper,'辅助脚本');
    assert.equal(state.module,'模块执行成功');
    assert.equal(outcome,label + ' / 辅助脚本');
    for (const [asset,expected] of [[response[0],source],[response[1],files['modules/main.mjs']]]) {
      assert.equal(asset.status,200);
      assert.equal(asset.body,expected);
      assert.match(asset.type || '', /^(?:text|application)\/javascript(?:;|$)/i);
      if (expectCharset) assert.match(asset.type, /;\s*charset=UTF-8$/i);
      assert.equal(asset.nosniff,'nosniff');
    }
    assert.equal(response[2].status,404);
    assert.equal(response[3].status,404);
    const blocked = await page.evalJS(`Promise.all(
      ['https://assets.preview-test.invalid/other.js', 'file:///android_asset/www/index.html',
       'content://settings/system', ${js(previousOrigin ? previousOrigin + '/script.js' : 'https://other-preview.invalid/script.js')}]
       .map(url=>fetch(url).then(response=>!response.ok,()=>true))
    )`);
    assert.ok(blocked.every(Boolean));
    return {...state,response:{status:response[0].status,type:response[0].type,nosniff:response[0].nosniff,exact:true},
      missing404:true,hidden404:true,blocked,button:label};
  } catch (error) {
    console.error(await page.evalJS('({source:location.pathname,result:document.querySelector("#result")?.textContent,classic:typeof updatePage})'));
    throw error;
  } finally {
    page.close();
    device.key(4);
    await device.wait(330);
  }
}

async function main() {
  const label = process.env.XJ_PREVIEW_TEST_LABEL || 'fixed';
  const expectLogs = process.env.XJ_PREVIEW_TRACE === '1';
  const logTag = 'XinJianPreview';
  const logSetting = 'log.tag.' + logTag;
  const previousLog = device.device('shell','getprop',logSetting);
  if (expectLogs) device.device('shell','setprop',logSetting,'DEBUG');
  device.restart();
  const c = await device.attach(ready);
  const phases = {};
  try {
    const webViewOffline = !await c.evalJS('navigator.onLine');
    const androidOffline = () => /^Active default network: none\s*$/m.test(device.device('shell','dumpsys','connectivity'));
    const offline = process.env.XJ_PREVIEW_NETWORK === 'adb' ? androidOffline() : webViewOffline;
    if (process.env.XJ_PREVIEW_NETWORK !== 'any') assert.equal(offline,true);
    await c.evalJS('IDEState.savePreferences({...IDEState.defaults,autosave:false})');
    const project = await seed(c,'WebVerify-'+Date.now().toString(36),'index.html',files);
    await openProject(c,project);
    await device.wait(370);
    phases.first = await inspect(c,'第一次',files['script.js'],null,label!=='baseline');
    device.save(label + '-web-preview.json', phases);

    if (await c.evalJS('document.querySelector(".pro-explorer").hidden')) {
      await webViewTap(c,'.pro-top [data-ide=tree]');
    }
    await c.until('!document.querySelector(".pro-explorer").hidden');
    await device.wait(300);
    await c.evalJS('document.querySelector(\'[data-open="script.js"]\').click()');
    await c.until('document.querySelector(\'[data-tab-open="script.js"]\')?.getAttribute("aria-selected")==="true" && ' +
      'document.querySelector(".pro-light-editor textarea")?.value.includes("function updatePage")');
    const changed = mainScript('保存后的脚本');
    await changeEditor(c,changed);
    const read = () => c.evalJS('Projects.request("read",'+js(project.id)+',"script.js")');
    assert.equal(await read(),files['script.js']);
    phases.second = await inspect(c,'保存后的脚本',changed,phases.first.origin,label!=='baseline');
    assert.equal(await read(),changed);
    phases.counter = await checkCounter(c);
    if (process.env.XJ_PREVIEW_PATH_WARNING === '1') phases.pathWarning = await checkCounter(c,true);
    phases.offline = offline;
    phases.webViewOffline = webViewOffline;
    if (process.env.XJ_PREVIEW_NETWORK === 'adb') assert.equal(androidOffline(),true);
    if (expectLogs) {
      const trace = device.device('logcat','-d','-v','brief','-s',logTag+':D','*:S');
      const ids = [phases.first.origin,phases.second.origin].map(origin=>new URL(origin).host.split('.')[0]);
      const logs=trace.split(/\r?\n/).filter(line=>ids.some(id=>line.includes(id)));
      assert.ok(logs.some(line=>line.includes('GET /script.js 200 text/javascript; charset=UTF-8')));
      assert.ok(logs.some(line=>line.includes('missing.js') && line.includes('404')));
      assert.ok(logs.some(line=>line.includes('preview-fixture-warning')));
      assert.ok(logs.some(line=>line.includes('SyntaxError') && line.includes('broken.js')));
      phases.nativeTrace = logs;
    }
    device.save(label + '-web-preview.json',phases);
    console.log('PASS',label,'classic, modules, nested and multiple scripts, fresh save, MIME and bridge isolation; offline:',offline);
  } finally {
    c.close();
    if (expectLogs) device.device('shell','setprop',logSetting,previousLog || '""');
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
