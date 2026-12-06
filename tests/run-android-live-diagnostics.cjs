'use strict';
const assert = require('node:assert/strict');
const {mkdirSync} = require('node:fs');
const {device,ready,seed,changeEditor,js} = require('./run-android-ide.cjs');

const field = '.pro-light-editor textarea';
const count = 'document.querySelector(".pro-problem-count")';
const issues = 'document.querySelector(".pro-issues")';
const run = '.pro-top [data-ide=run]';
const panel = 'document.querySelector(".pro-run")';
const basic = 'package app; public class Main { public static void main(String[] args) { System.out.println("你好，信笺"); System.out.println(new A().sum(3)); } }';

async function click(c, selector) {
  await c.evalJS('document.querySelector(' + js(selector) + ').click()');
}
async function open(c,path) {
  const tab='[data-tab-open=' + JSON.stringify(path) + ']';
  if (await c.evalJS('!!document.querySelector(' + js(tab) + ')')) await click(c,tab);
  else {
    if (await c.evalJS('document.querySelector(".pro-explorer").hidden')) await click(c,'.pro-top [data-ide=tree]');
    await c.until('!!document.querySelector(' + js('[data-open=' + JSON.stringify(path) + ']') + ')');
    await click(c,'[data-open=' + JSON.stringify(path) + ']');
  }
  await c.until('document.querySelector(' + js(tab) + ')?.getAttribute("aria-selected")==="true"');
}
async function problem(c, text) {
  await c.until(issues + '.textContent.includes(' + js(text) + ')');
}
async function show(c) {
  await c.until('!' + count + '.hidden');
  await click(c,'.pro-problem-count');
  await c.until('!document.querySelector(".pro-issues").hidden');
}
async function clean(c) {
  await c.until(count + '.hidden');
}
function findRow(c,text) {
  return c.evalJS('Array.from(document.querySelectorAll(".pro-problem-row")).find(node=>node.textContent.includes(' + js(text) + '))?.click()');
}
function collapse(c) {
  return c.evalJS('if (!document.querySelector(".pro-panel-content").hidden) document.querySelector("[data-ide=collapse]").click()');
}

(async()=>{
  mkdirSync(device.output,{recursive:true});
  device.restart();
  const c=await device.attach(ready);
  console.log('Android WebView ready');
  const evidence={};
  try {
    await c.evalJS('IDEState.savePreferences({...IDEState.defaults,engine:"light",autosave:false,autocomplete:false})');
    const project=await seed(c,'Diagnostics-'+Date.now().toString(36),'1101_14.py',{
      '1101_14.py':'', 'script.js':'const x = ;', 'index.html':'<main><script src="./missing.js"></script></main>',
      'style.css':'p { color: ; }','src/app/Main.java':basic.replace('public class Main','public class Wrong'),
      'src/app/A.java':'package app; class A { int sum(int n) { return n + 1; } }'
    });
    await c.evalJS('Nav.tab("shelf")');
    await c.until('!!document.querySelector("[data-act=projects]")');
    await click(c,'[data-act=projects]');
    const selector='[data-project-id=' + js(project.id) + ']';
    await c.until('!!document.querySelector(' + js(selector) + ')');
    await click(c,selector);
    await c.until('!!document.querySelector(' + js(field) + ')');
    console.log('Diagnostic fixture opened');
    await device.wait(440);
    await c.click(field,.35,.18);
    await c.until('document.documentElement.classList.contains("editor-ime-visible")',12000);
    device.device('shell','input','text','a=');
    await c.until('document.querySelector(' + js(field) + ').value==="a="');
    await c.until(count + '.textContent.includes("1 错误")');
    await c.until('!!document.querySelector(".pro-diagnostic-dot.error")');
    await problem(c,'SyntaxError');
    await c.until(issues + '.textContent.includes("invalid syntax")',25000);
    device.key(4);
    await c.until('!document.documentElement.classList.contains("editor-ime-visible")');
    await show(c);
    await findRow(c,'1101_14.py:1:2');
    assert.equal(await c.evalJS('document.querySelector(' + js(field) + ').selectionStart'),1);
    device.screenshot('0913-python-light.png');
    await changeEditor(c,'a=1');
    await clean(c);
    await c.until('!'+issues+'.textContent.includes("1101_14.py:")');
    evidence.pythonLight={nativeInput:true,exactPython:true,position:'1:2',clears:true};
    device.save('0913-live-diagnostics.json',evidence);
    console.log('Native Python input and exact SyntaxError passed');

    await open(c,'script.js');
    await problem(c,'script.js:');
    await open(c,'index.html');
    await problem(c,'/missing.js');
    await c.until(count + '.textContent.includes("1 警告")');
    await open(c,'style.css');
    await problem(c,'CSS 声明缺少属性值');
    assert.equal(await c.evalJS(issues + '.textContent.includes("script.js:") && ' + issues + '.textContent.includes("index.html:")'),true);
    await findRow(c,'script.js:');
    await c.until('document.querySelector(\'[data-tab-open="script.js"]\').getAttribute("aria-selected")==="true"');
    await changeEditor(c,'const x = 1;');
    await clean(c);
    await collapse(c);
    await click(c,'.pro-status [data-ide=settings]');
    await c.until('!!document.querySelector(".pro-form-fields")');
    await c.evalJS('(()=>{const form=document.querySelector(".pro-form-fields");form.elements.engine.value="cm6";form.requestSubmit()})()');
    await c.until('!!document.querySelector(".cm-content")');
    await open(c,'1101_14.py');
    await c.evalJS('(()=>{const v=document.querySelector(".cm-content").cmTile.root.view;v.dispatch({changes:{from:0,to:v.state.doc.length,insert:"a="}});})()');
    await c.until('!!document.querySelector(".cm-lintRange-error")');
    await show(c);
    device.screenshot('0913-python-cm6.png');
    evidence.bothEngines={python:true,jsClear:true,cssError:true,htmlMissingWarning:true,jumpAcrossFiles:true};
    device.save('0913-live-diagnostics.json',evidence);
    console.log('Both engines, file switching and warning levels passed');

    await open(c,'src/app/Main.java');
    await problem(c,'Wrong.java');
    await c.evalJS(`window.__xjRealXHR=window.XMLHttpRequest;
      window.__xjRequests=[];
      window.XMLHttpRequest=class {
        open(_method,url){this.url=url;}
        setRequestHeader(){}
        abort(){}
        send(data){
          window.__xjRequests.push(JSON.parse(data).codes.map(x=>x.file));
          const mode=window.__xjReply;
          if(mode==="network")return queueMicrotask(()=>this.onerror());
          const payload=mode==="oci" ? {status:"126",program_error:"Error: OCI runtime error: crun: clone: Resource temporarily unavailable"} :
            mode==="compile" ? {status:"1",compiler_error:"app/A.java:1:5: error: cannot find symbol"} :
            {status:"0",program_output:"你好，信笺\\n4\\n"};
          this.status=200;this.responseText=JSON.stringify(payload);queueMicrotask(()=>this.onload());
        }
      };`);
    await c.evalJS('document.querySelector(".pro-top [data-ide=more]").click()');
    await c.until('Array.from(document.querySelectorAll(".pop-item")).some(node=>node.textContent.trim()==="运行配置")');
    await c.evalJS('Array.from(document.querySelectorAll(".pop-item")).find(node=>node.textContent.trim()==="运行配置").click()');
    await c.until('!!document.querySelector(".pro-form-fields")');
    await c.evalJS('(()=>{const form=document.querySelector(".pro-form-fields");form.elements.entry.value="src/app/Main.java";form.requestSubmit()})()');
    await c.until('!document.querySelector(".pro-form-fields")');
    await device.wait(350);
    await click(c,run);
    await c.until('Array.from(document.querySelectorAll(".toast")).some(node=>node.textContent.includes("Java 本地检查发现问题"))');
    assert.equal(await c.evalJS('__xjRequests.length'),0);
    assert.equal(await c.evalJS('!!document.querySelector(".run-submit")'),false);
    console.log('Java preflight blocked the invalid filename');
    await c.evalJS('(()=>{const v=document.querySelector(".cm-content").cmTile.root.view;v.dispatch({changes:{from:0,to:v.state.doc.length,insert:' + js(basic) + '}});})()');
    await clean(c);
    async function remote(mode,times) {
      await c.evalJS('window.__xjReply=' + js(mode));
      await click(c,times === 1 ? run : '.run-repeat');
      await c.until('!!document.querySelector(".run-submit")');
      assert.equal(await c.evalJS('__xjRequests.length'),times-1);
      await click(c,'.run-submit');
      await c.until('__xjRequests.length === ' + times);
      return c.until(panel + '.dataset.failure || (document.querySelector(".run-status").dataset.stage==="success" && "success")');
    }
    assert.equal(await remote('oci',1),'oci');
    await c.until('document.querySelector(".run-body").textContent.includes("crun: clone:")');
    assert.equal(await remote('network',2),'network');
    assert.equal(await remote('compile',3),'compile');
    await problem(c,'src/app/A.java:1:5');
    assert.equal(await remote('success',4),'success');
    await c.until('document.querySelector(".run-body").textContent.includes(' + js('你好，信笺\n4') + ')');
    assert.deepEqual(await c.evalJS('__xjRequests[3]'),['app/Main.java','app/A.java']);
    evidence.java={preflightNoRequest:true,ociFixture:true,networkFixture:true,manualRetries:3,compilerFile:true,multiSourceUnicode:true};
    device.save('0913-live-diagnostics.json',evidence);
    if (process.env.XJ_REAL_WANDBOX === '1') {
      await c.evalJS('window.XMLHttpRequest=window.__xjRealXHR');
      await click(c,'.run-repeat');
      await c.until('!!document.querySelector(".run-submit")');
      await click(c,'.run-submit');
      evidence.realJava=await c.until('(()=>{const status=document.querySelector(".run-status");return ["success","failed"].includes(status.dataset.stage) && {label:status.textContent,kind:' +
        panel + '.dataset.failure||"success",output:document.querySelector(".run-body").textContent}})()',65000);
      device.save('0913-live-diagnostics.json',evidence);
    }
    console.log(JSON.stringify(evidence));
  } finally { c.close(); }
})().catch(error=>{console.error(error);process.exitCode=1});
