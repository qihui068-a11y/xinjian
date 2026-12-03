'use strict';
const assert = require('node:assert/strict');
const {device, ready, editor, seed, openProject, openFile, changeEditor, js} = require('./run-android-ide.cjs');
const clear = selector => 'document.querySelector(' + js(selector) + ')';

async function changeSettings(c, options) {
  await c.evalJS(clear('[data-ide=settings]') + '.click()');
  await c.until('!!document.querySelector(".pro-form")');
  await c.evalJS('(([settings])=>{const form=document.querySelector(".pro-form-fields");' +
    'for(const [key,value] of Object.entries(settings)){const input=form.elements.namedItem(key);' +
    'if(input.type==="checkbox")input.checked=value;else input.value=value;}form.requestSubmit();})(' + js([options]) + ')');
  await c.until('!document.querySelector(".pro-form")');
}
async function terminal(c, text, success) {
  await c.evalJS(clear('[data-ide=run]') + '.click()');
  const stage = 'document.querySelector(".run-status").dataset.stage';
  await c.until(stage + '==="success" || ' + stage + '==="failed"', 70000);
  const output = await c.evalJS('({stage:' + stage + ',body:document.querySelector(".run-body").textContent})');
  assert.equal(output.stage, success ? 'success' : 'failed', output.body);
  assert.ok(output.body.includes(text), output.body);
  return output;
}
async function smoke() {
  device.restart();
  let c = await device.attach(ready);
  const results = {};
  const stamp = Date.now().toString(36);
  function record(name,data) { results[name] = data; device.save('android-ide-advanced.json',results); console.log(name,JSON.stringify(data)); }
  try {
    await c.evalJS('localStorage.removeItem("xj:ide:settings")');
    const jsProject = await seed(c,'JS-' + stamp,'app/start.mjs',{
      'app/start.mjs':'import {word} from "../modules/word.js"; console.log("ESM:"+word);',
      'modules/word.js':'export const word = "fresh-local";'
    });
    await openProject(c,jsProject);
    await terminal(c,'ESM:fresh-local',true);
    record('javascript',{esm:true,relativeParentImport:true,offline:true});

    for (const spec of [
      {label:'c',entry:'main.c',unit:'src/word.c',header:'include/word.h',
        main:'#include <stdio.h>\n#include "include/word.h"\nint main(void) { puts(word()); return 0; }\n',
        code:'#include "include/word.h"\nconst char *word(void) { return "linked-c"; }\n'},
      {label:'cpp',entry:'main.cpp',unit:'src/word.cpp',header:'include/word.h',
        main:'#include <iostream>\n#include "include/word.h"\nint main() { std::cout << word() << "\\n"; }\n',
        code:'#include "include/word.h"\nconst char *word(void) { return "linked-cpp"; }\n'}
    ]) {
      const project = await seed(c,spec.label+'-'+stamp,spec.entry,{
        [spec.entry]:spec.main,[spec.unit]:spec.code,[spec.header]:'const char *word(void);\n'
      });
      await openProject(c,project);
      try {
        await terminal(c,'linked-'+spec.label,true);
        record(spec.label,{linked:true,nestedHeader:true});
      } catch (error) { record(spec.label,{linked:false,error:String(error.message).slice(0,1500)}); }
    }

    const edit = await seed(c, 'Edit-' + stamp, 'app/main.js', {
      'app/main.js':'const base = "起点";\r\nconsole.log(base);\r\n',
      'other/main.js':'const same = "other";\n'
    });
    await openProject(c,edit);
    await changeSettings(c,{autosave:false});
    await changeEditor(c,'const edit = "草稿";\nconsole.log(edit);\n');
    await c.evalJS(clear(editor) + '.setSelectionRange(6,10)');
    await changeSettings(c,{engine:'cm6'});
    await c.until('!!document.querySelector(".cm-content")');
    assert.ok(await c.evalJS('document.querySelector(".cm-content").textContent.includes("草稿")'));
    assert.ok(await c.evalJS('performance.getEntriesByType("resource").some(e=>e.name.endsWith("/ide-engine/codemirror.js"))'));
    await changeSettings(c,{engine:'light'});
    await c.until('!!' + clear(editor));
    assert.equal(await c.evalJS(clear(editor) + '.value'),'const edit = "草稿";\nconsole.log(edit);\n');
    assert.equal(await c.evalJS(clear(editor) + '.selectionStart'),6);
    assert.equal(await c.evalJS(clear(editor) + '.selectionEnd'),10);
    await openFile(c,'other/main.js');
    assert.ok(await c.evalJS(clear(editor) + '.value.includes("other")'));
    await c.evalJS(clear('[data-tab-open="app/main.js"]') + '.click()');
    await c.until(clear(editor) + '.value.includes("草稿")');
    record('engines',{offlineBundle:true,selection:true,unsaved:true,sameNamePaths:true});

    const disk = 'const base = "起点";\r\nconsole.log(base);\r\n';
    assert.equal(await c.evalJS('Projects.request("read",' + js(edit.id) + ',"app/main.js")'),disk);
    await device.wait(460);
    c.close();
    device.restart();
    c=await device.attach(ready);
    await openProject(c,edit);
    assert.equal(await c.evalJS(clear(editor) + '.value'),'const edit = "草稿";\nconsole.log(edit);\n');
    assert.equal(await c.evalJS('document.querySelectorAll(".pro-tab").length'),2);
    record('draft',{forceStop:true,restored:true,diskUnchanged:true,tabs:2});

    await c.evalJS(clear('[data-panel=fuo]') + '.click()');
    await c.evalJS('window.__ideTestRequests=[]; AI.active=()=>({endpoint:"https://model.invalid/api",key:"fixture-only",model:"fixture"});' +
      'AI.chat=async function(messages){window.__ideTestRequests.push(JSON.parse(messages[1].content));return JSON.stringify({summary:"fixture",edits:[' +
      '{path:"app/main.js",text:"console.log(1);\\n"},{path:"other/main.js",text:"console.log(2);\\n"},' +
      '{path:"../ignored.js",text:"ignored"}]});};window.confirmBox=async (...args)=>{window.__ideTestConfirm=args[0];return true;};');
    await c.evalJS(clear('.pro-ai-refresh') + '.click()');
    await c.evalJS('for(const input of document.querySelectorAll(".pro-ai-scopes input")) if(input.value.endsWith("main.js"))input.checked=true');
    await c.evalJS(clear('.pro-ai-send') + '.click()');
    await c.until('document.querySelectorAll(".pro-ai-result details").length===2');
    assert.ok(await c.evalJS('window.__ideTestConfirm.includes("model.invalid") && window.__ideTestRequests[0].files.length===2'));
    await c.evalJS('for(const input of document.querySelectorAll(".pro-ai-result input")) input.checked=true; document.querySelector(".pro-ai-result > button").click()');
    await c.until(clear(editor) + '.value==="console.log(1);\\n"');
    await c.evalJS(clear('[data-tab-open="other/main.js"]') + '.click()');
    await c.until(clear(editor) + '.value==="console.log(2);\\n"');
    await c.evalJS(clear('.pro-ai-undo') + '.click()');
    await c.until(clear(editor) + '.value.includes("other")');
    record('fuo',{mockProvider:true,scope:true,diff:true,batch:true,undo:true});
    device.screenshot('06-ide-fuo-diff.png');

    const kill = await seed(c,'Cancel-'+stamp,'main.py',{'main.py':'while True:\\n    pass\\n'.replaceAll('\\n','\n')});
    await openProject(c,kill);
    await c.evalJS(clear('[data-ide=run]') + '.click()');
    await c.until('document.querySelector(".run-status").dataset.stage==="running"',60000);
    await c.evalJS(clear('[data-ide=stop]') + '.click()');
    await c.until('document.querySelector(".run-status").dataset.stage==="cancelled"');
    record('cancel',{stoppedWhileRunning:true});

    const java = await seed(c,'Java-' + stamp,'app/Main.java',{
      'app/Main.java':'package app; import tools.Word; public class Main { public static void main(String[] args) { System.out.print(Word.text()); } }',
      'tools/Word.java':'package tools; public class Word { public static String text() { return "y"; } }',
      'data/test-note.txt':'local-only'
    });
    await openProject(c,java);
    await c.evalJS('window.__ideNetwork=0;const send=XMLHttpRequest.prototype.send;' +
      'XMLHttpRequest.prototype.send=function(){window.__ideNetwork++;return Reflect.apply(send,this,arguments);};');
    await c.evalJS(clear('[data-ide=run]') + '.click()');
    await c.until('!!document.querySelector(".run-submit")');
    const disclosure = await c.evalJS(clear('.run-online') + '.textContent');
    assert.ok(disclosure.includes('app/Main.java') && disclosure.includes('tools/Word.java') &&
      !disclosure.includes('test-note.txt') && disclosure.includes('wandbox.org'));
    assert.equal(await c.evalJS('window.__ideNetwork'),0);
    await changeEditor(c,'// changed after confirmation prompt\n');
    await c.evalJS(clear('.run-submit') + '.click()');
    await c.until(clear('.run-status') + '.dataset.stage==="failed"');
    assert.equal(await c.evalJS('window.__ideNetwork'),0);
    assert.ok(await c.evalJS(clear('.run-body') + '.textContent.includes("发送范围已变化")'));
    record('java',{disclosedPaths:true,excludedNonSource:true,staleRejected:true,networkRequests:0});

    const origin = await seed(c,'Isolation-Source-' + stamp,'main.py',{
      'main.py':'from pathlib import Path\nPath("export").mkdir()\nPath("export/result.txt").write_text("only-this-run")\nprint("CREATED")\n'
    });
    await openProject(c,origin);
    await terminal(c,'CREATED',true);
    const separate = await seed(c,'Isolation-' + stamp,'main.py',{
      'main.py':'from pathlib import Path\nprint("ISOLATED:" + str(not Path("export/result.txt").exists()))\n'
    });
    await openProject(c,separate);
    await terminal(c,'ISOLATED:True',true);
    record('isolation',{separatePythonWorkingDirectory:true});

    const height = () => c.evalJS('parseFloat(document.querySelector(".pro-ide").style.getPropertyValue("--pro-panel-height"))');
    const [left,top,right,bottom] = await c.bounds('.pro-resize');
    const viewport = await c.evalJS('innerHeight*devicePixelRatio');
    const start = await height();
    device.swipe((left+right)/2,(top+bottom)/2,(left+right)/2,viewport*.33,575);
    await c.until('[24,42,60,78].includes(parseFloat(document.querySelector(".pro-ide").style.getPropertyValue("--pro-panel-height")))');
    assert.ok(await height()>start);
    device.screenshot('10-ide-expanded-terminal.png');
    device.key(4);
    await c.until('document.querySelector(".pro-panel-content").hidden');
    record('panel',{nativeDrag:true,snap:true,androidBackClosed:true});

  } catch (error) {
    device.screenshot('android-advanced-failure.png');
    throw error;
  } finally { c.close(); }
}
smoke().catch(error => { console.error(error);process.exitCode=1; });
