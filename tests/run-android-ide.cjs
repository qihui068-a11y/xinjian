'use strict';
const assert = require('node:assert/strict');
process.env.XJ_ANDROID_PACKAGE ||= 'tt.xinjian.cn.idetest';
const device = require('../experiments/codemirror-mobile/android.cjs');
const ready = {ready:'window.Nav && window.Projects && window.IDEProjectRun'};
const editor = '.pro-light-editor textarea';

function js(value) { return JSON.stringify(value); }

async function seed(connection, label, entry, files) {
  const seed = Object.entries(files).map(([path,text]) => ({path,text}));
  return connection.evalJS('Projects.request("createTemplate","","' + label + '",' +
    js(JSON.stringify({entry,files:seed})) + ')');
}
async function openProject(c, project) {
  await c.evalJS('Nav.tab("shelf")');
  await c.until('document.querySelector("[data-act=projects]")');
  await c.click('[data-act=projects]');
  const selector = '[data-project-id="' + project.id + '"]';
  await c.until('document.querySelector(' + js(selector) + ')');
  await c.click(selector);
  await c.until('document.querySelector(' + js(editor) + ')');
}
async function openFile(c, path) {
  const selector = '[data-open="' + path + '"]';
  if (await c.evalJS('document.querySelector(".pro-explorer").hidden')) await c.click('.pro-top [data-ide=tree]');
  await c.until('!document.querySelector(".pro-explorer").hidden');
  await device.wait(280);
  await c.click(selector);
  await c.until('document.querySelector("[data-tab-open="+ CSS.escape(' + js(path) + ') +"]")?.getAttribute("aria-selected")==="true"');
}
async function changeEditor(c, text) {
  await c.evalJS('(()=>{const field=document.querySelector(' + js(editor) + '); ' +
    'field.value=' + js(text) + '; field.dispatchEvent(new Event("input",{bubbles:true}));})()');
}

async function main() {
  device.restart();
  const c = await device.attach(ready);
  const output = {};
  const stamp = Date.now().toString(36);
  function announce(key, record) {
    output[key] = record;
    device.save('android-ide.json', output);
    console.log(key, JSON.stringify(record));
  }
  try {
    await c.evalJS('localStorage.removeItem("xj:ide:settings")');
    const python = await seed(c,'Python-' + stamp,'main.py',{
      'main.py': 'from pathlib import Path\nimport sys\nfrom src.helper import render\nvalue = input("value: ")\nprint(render(value, Path("data/input.txt").read_text().strip()))\nPath("export").mkdir(exist_ok=True)\nPath("export/result.txt").write_text(value)\n',
      'src/helper.py': 'def render(value, info):\n    return f"OLD:{value}:{info}"\n',
      'tests/helper.py':'raise RuntimeError("different path")\n',
      'data/input.txt': 'disk-data\n'
    });
    const video = process.env.XJ_IDE_RECORD ? device.record('07-android-ide.mp4',15) : null;
    try {
    await openProject(c,python);
    await device.wait(360);
    assert.equal(await c.evalJS('document.querySelector(".main-tabs").hidden'),true);
    assert.equal(await c.evalJS('document.querySelector(".pro-title strong").textContent'),python.name);
    device.screenshot('01-ide-light.png');
    await openFile(c, 'src/helper.py');
    assert.ok(await c.evalJS('document.querySelector(' + js(editor) + ').value.includes("OLD")'));
    await changeEditor(c,'def render(value, info):\n    return f"NEW:{value}:{info}"\n');
    assert.ok(await c.evalJS('document.querySelector("[data-tab-open=\\"src/helper.py\\"]").classList.contains("is-dirty")'));
    await c.click('[data-ide=run]');
    await c.until('document.querySelector(".run-terminal input")', 65000);
    await c.evalJS('(()=>{const f=document.querySelector(".run-terminal"); f.querySelector("input").value="现场"; f.requestSubmit();})()');
    await c.until('document.querySelector(".run-status")?.dataset.stage==="success"', 25000);
    assert.ok(await c.evalJS('document.querySelector(".run-body").textContent.includes("NEW:现场:disk-data")'));
    assert.ok(await c.evalJS('!!document.querySelector("a[download=\\"export_result.txt\\"]")'));
    device.screenshot('02-ide-run.png');
    announce('python',{enteredFromNonEntry:true,nestedModule:true,latestOpenBuffer:true,relativeData:true,liveInput:true,artifact:true});
    await c.click('[data-panel=fuo]');
    await c.evalJS('document.documentElement.classList.add("dark")');
    device.screenshot('03-ide-dark-fuo.png');
    await c.click('.pro-top [data-ide=tree]');
    await device.wait(260);
    device.screenshot('04-ide-dark-files.png');
    await c.evalJS('document.documentElement.classList.remove("dark")');
    if (await c.evalJS('!document.querySelector(".pro-explorer").hidden')) await c.click('.pro-top [data-ide=tree]');
    } finally { if (video) await video(); }

    await changeEditor(c,'def render(value, info):\n    raise ValueError("helper error")\n');
    await c.click('[data-ide=run]');
    await c.until('document.querySelector(".run-terminal input")',65000);
    await c.evalJS('(()=>{const f=document.querySelector(".run-terminal"); f.querySelector("input").value="test"; f.requestSubmit();})()');
    await c.until('document.querySelector(".run-status")?.dataset.stage==="failed"',25000);
    await c.click('[data-panel=issues]');
    const issue = '.pro-issues .pro-problem-row';
    await c.until('document.querySelector(' + js(issue) + ')?.textContent.includes("src/helper.py:2:1")');
    await c.click(issue);
    await c.until('document.querySelector("[data-caret]").textContent==="2:1"');
    announce('diagnostics',{errorFile:'src/helper.py',line:2,jump:true});

    await c.click('[data-ide=back]');
    await c.until('document.querySelector(".projects-view [data-project-list]")');
    const entry = '[data-project-id="' + python.id + '"]';
    await c.until('document.querySelector(' + js(entry) + ')');
    await c.click(entry);
    await c.until('document.querySelector(' + js(editor) + ')');
    assert.ok(await c.evalJS('document.querySelector(' + js(editor) + ').value.includes("helper error")'));
    assert.equal(await c.evalJS('document.querySelectorAll(".pro-tab").length'),2);
    announce('reopen',{sameFile:true,tabCount:2});

    const web = await seed(c,'Web-' + stamp,'index.html',{
      'index.html':'<!doctype html><meta charset="utf-8"><link rel="stylesheet" href="./style.css"><div id="preview">waiting</div><script type="module" src="./src/main.js"></script>',
      'style.css':'#preview { color: rgb(23, 57, 91); padding: 24px; }',
      'src/main.js':'import { text } from "./text.js"; document.querySelector("#preview").textContent=text;',
      'src/text.js':'export const text = "实际 Web 项目";'
    });
    await openProject(c,web);
    await c.click('[data-ide=run]');
    const preview = await device.attach({origin:'https://preview-',ready:'document.querySelector("#preview")'});
    try {
      await preview.until('document.querySelector("#preview").textContent==="实际 Web 项目"');
      assert.equal(await preview.evalJS('getComputedStyle(document.querySelector("#preview")).color'),'rgb(23, 57, 91)');
      assert.equal(await preview.evalJS('typeof XinJianBridge + "/" + typeof XinJianProjects'), 'undefined/undefined');
      device.screenshot('05-web-preview.png');
      announce('web',{relativeCSS:true,relativeModule:true,bridgeExposed:false});
    } finally { preview.close(); }
    device.key(4);
    await device.wait(250);
    announce('environment',{offline:await c.evalJS('!navigator.onLine'),emulator:true});
  } catch (error) {
    device.screenshot('android-failure.png');
    try { console.error(await c.evalJS('({status:document.querySelector(".run-status")?.textContent,view:Nav.stack.at(-1).name,text:document.querySelector(".view")?.innerText.slice(0,700)})')); } catch (_) {}
    throw error;
  } finally { c.close(); }
}
if (require.main === module) main().catch(error => { console.error(error); process.exitCode = 1; });
module.exports = {device, ready, editor, seed, openProject, openFile, changeEditor, js};
