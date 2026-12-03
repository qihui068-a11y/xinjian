'use strict';

const assert = require('node:assert/strict');
const {device, ready, seed, openProject, openFile, changeEditor, js} = require('./run-android-ide.cjs');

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

async function inspect(c, label, source, previousOrigin, expectCharset) {
  await c.click('.pro-top [data-ide=run]');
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
    assert.equal(state.classic,'function');
    assert.equal(state.helper,'辅助脚本');
    assert.equal(state.module,'模块执行成功');
    await page.click('#run');
    await page.until('document.querySelector("#result").textContent===' + js(label + ' / 辅助脚本'));
    const response = await page.evalJS(`Promise.all(['./script.js?probe=1','./modules/main.mjs','./missing.js','./.hidden.js'].map(async path=>{
      const value = await fetch(path);
      return {status:value.status,type:value.headers.get('Content-Type'),nosniff:value.headers.get('X-Content-Type-Options'),
        body:await value.text()};
    }))`);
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
    assert.equal(await c.evalJS('navigator.onLine'),false);
    await c.evalJS('IDEState.savePreferences({...IDEState.defaults,autosave:false})');
    const project = await seed(c,'WebVerify-'+Date.now().toString(36),'index.html',files);
    await openProject(c,project);
    await device.wait(370);
    phases.first = await inspect(c,'第一次',files['script.js'],null,label!=='baseline');
    device.save(label + '-web-preview.json', phases);

    await openFile(c,'script.js');
    const changed = mainScript('保存后的脚本');
    await changeEditor(c,changed);
    const read = () => c.evalJS('Projects.request("read",'+js(project.id)+',"script.js")');
    assert.equal(await read(),files['script.js']);
    phases.second = await inspect(c,'保存后的脚本',changed,phases.first.origin,label!=='baseline');
    assert.equal(await read(),changed);
    phases.offline = true;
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
    console.log('PASS',label,'classic, modules, nested and multiple scripts, offline, fresh save, MIME and bridge isolation');
  } finally {
    c.close();
    if (expectLogs) device.device('shell','setprop',logSetting,previousLog || '""');
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
