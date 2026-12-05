'use strict';
const assert = require('node:assert/strict');
const {device, ready, seed, openProject, changeEditor, editor, js} = require('./run-android-ide.cjs');

async function main() {
  device.restart();
  let c = await device.attach(ready);
  const savedSettings = await c.evalJS('localStorage.getItem("xj:ide:settings")');
  const projectIds = [];
  const report = {};
  const pass = name => { report[name] = true; device.save('android-workspace-continuity.json',report); console.log('PASS',name); };
  function request(operation,...args) {
    return c.evalJS('Projects.request(' + [operation,...args].map(js).join(',') + ')');
  }
  async function chord(key) {
    await c.evalJS('document.querySelector(' + js(editor) + ').focus()');
    const args = {key,code:'Key' + key.toUpperCase(),modifiers:2,windowsVirtualKeyCode:key.toUpperCase().charCodeAt(0)};
    await c.call('Input.dispatchKeyEvent',{type:'rawKeyDown',...args});
    await c.call('Input.dispatchKeyEvent',{type:'keyUp',...args});
  }
  async function choice(label) {
    const element = '[...document.querySelectorAll("button")].reverse().find(b=>b.offsetWidth&&b.textContent.trim()===' + js(label) + ')';
    await c.until('!!('+element+')');
    await c.evalJS('('+element+').click()');
  }
  async function task(label) {
    await c.evalJS('document.querySelector("[data-ide=more]").click()');
    await choice(label);
  }
  try {
    await c.evalJS('IDEState.savePreferences({...IDEState.preferences(),engine:"light",autosave:false})');
    const stamp=Date.now().toString(36);
    const first=await seed(c,'Continuity First '+stamp,'main.js',{'main.js':'original\n'});
    projectIds.push(first.id);
    const second=await seed(c,'Continuity Second '+stamp,'main.js',{'main.js':'second\n'});
    projectIds.push(second.id);
    await openProject(c,first);
    await chord('p');
    await c.until('!!document.querySelector("[aria-label=\\"快速打开文件\\"]")');
    await c.evalJS('document.querySelector(".git-close").click()');
    pass('ctrl-p-opens-project-palette');

    await changeEditor(c,'saved by shortcut\n');
    await chord('s');
    await c.until('Projects.request("read",'+js(first.id)+',"main.js").then(text=>text==="saved by shortcut\\n")');
    pass('ctrl-s-saves-disk');
    for (const key of ['f','h']) {
      await chord(key);
      await c.until('!!document.querySelector(".pro-form input[name=find]")');
      await c.evalJS('document.querySelector(".pro-form-actions [type=button]").click()');
      await c.until('!document.querySelector(".pro-form input[name=find]")');
    }
    pass('ctrl-f-and-h-open-current-file-search');
    await changeEditor(c,'unsaved draft\n');
    await task('切换工程');
    await choice(second.name);
    await c.until('document.querySelector('+js(editor)+')?.value==="second\\n"');
    await task('切换工程');
    await choice(first.name);
    await c.until('document.querySelector('+js(editor)+')?.value==="unsaved draft\\n"');
    assert.equal(await request('read',first.id,'main.js'),'saved by shortcut\n');
    pass('project-switch-preserves-unsaved-draft-and-disk');
    await device.wait(650);
    c.close();
    device.restart();
    c=await device.attach(ready);
    await device.wait(650);
    await c.evalJS('Nav.go("ide",'+js({id:first.id,name:first.name})+')');
    const draft = 'document.querySelector('+js(editor)+')?.value || document.querySelector(".cm-content")?.cmTile?.root?.view?.state.doc.toString()';
    try { await c.until('(' + draft + ')==="unsaved draft\\n"'); }
    catch (error) {
      const state = await c.evalJS('({route:Nav.stack.at(-1).name,editor:' + draft +
        ',empty:document.querySelector(".pro-empty")?.textContent,layout:IDEState.layout(' + js(first.id) + ')})');
      device.save('android-workspace-restart-diagnostic.json',state);
      throw error;
    }
    assert.equal(await request('read',first.id,'main.js'),'saved by shortcut\n');
    pass('process-restart-restores-draft');
  } finally {
    await c.evalJS(savedSettings == null ? 'localStorage.removeItem("xj:ide:settings")' :
      'localStorage.setItem("xj:ide:settings",'+js(savedSettings)+')');
    for(const id of projectIds) await request('deleteProject',id);
    c.close();
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
