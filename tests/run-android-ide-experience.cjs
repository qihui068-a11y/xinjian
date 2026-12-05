'use strict';
const assert = require('node:assert/strict');
const {device, ready, seed, openProject, js} = require('./run-android-ide.cjs');

const editor = '.pro-light-editor textarea, .cm-content';
const keyboard = 'document.documentElement.classList.contains("editor-ime-visible")';
const field = 'document.querySelector(' + js(editor) + ')';
const undo = '[data-ide=undo]';
const toggle = '[data-ide=collapse]';
const source = Array.from({length:160}, (_, i) => '// line ' + (i + 1) + ' alpha bravo charlie').join('\n');
const read = c => c.evalJS('(()=>{const field=' + field +
  ';return field?.cmTile?.root?.view?.state.doc.toString() ?? field?.value})()');

async function point(c, selector, xRatio = .5, yRatio = .5) {
  return c.evalJS('(()=>{const rect=document.querySelector(' + js(selector) + ').getBoundingClientRect();' +
    'return {x:rect.left+rect.width*' + xRatio + ',y:rect.top+rect.height*' + yRatio + '}})()');
}
async function tapAt(c, coordinates, hold = 0) {
  await c.call('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[coordinates]});
  if (hold) await device.wait(hold);
  await c.call('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await device.wait(110);
}
async function tap(c, selector, hold) {
  if (!hold) return c.click(selector);
  const [left,top,right,bottom]=await c.bounds(selector);
  const x=(left+right)/2, y=(top+bottom)/2;
  device.swipe(x,y,x,y,hold);
  await device.wait(120);
}
async function choose(c, label) {
  const selector = await c.until('Array.from(document.querySelectorAll(".pop-content button")).some(b=>b.textContent.trim()===' + js(label) + ')');
  assert.ok(selector);
  await c.evalJS('Array.from(document.querySelectorAll(".pop-content button")).find(b=>b.textContent.trim()===' + js(label) + ').click()');
  await device.wait(110);
}
async function modal(c) {
  await tap(c,'.pro-top [data-ide=more]');
  await choose(c,'运行配置');
  await c.until('!!document.querySelector(".pro-form[aria-label=运行配置]")');
}
function geometry() {
  return `(()=>{
    const rect=selector=>document.querySelector(selector).getBoundingClientRect();
    return {editor:rect('.pro-editor').height, bar:rect('.pro-bottom').height,
      status:document.querySelector('.pro-status').hidden,
      resize:document.querySelector('.pro-resize').hidden,
      symbols:document.querySelector('.pro-symbols').hidden,
      symbolBottom:rect('.pro-symbols').bottom,
      viewportBottom:visualViewport.offsetTop+visualViewport.height,
      imeBottom:parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--editor-ime-bottom')) || 0}
  })()`;
}
async function verify(c, kind) {
  if (kind === 'cm6') {
    await tap(c,'.pro-status [data-ide=settings]');
    await c.until('!!document.querySelector(".pro-form-fields")');
    await c.evalJS('(()=>{const f=document.querySelector(".pro-form-fields");f.elements.engine.value="cm6";f.requestSubmit()})()');
    await c.until('!!document.querySelector(".cm-content")');
  }
  const snapshot=await read(c);
  assert.equal(snapshot,source);
  assert.equal(await c.evalJS('document.querySelector(' + js(undo) + ').disabled'),true);
  await device.wait(330);
  if (kind === 'cm6') await c.click('.cm-content .cm-line',.2,.5);
  else await c.click(editor,.35,.22);
  await c.until(keyboard,14000);
  await device.wait(280);
  const collapsed=await c.evalJS(geometry());
  assert.equal(collapsed.status,true);
  assert.equal(collapsed.resize,true);
  assert.equal(collapsed.symbols,false);
  assert.ok(Math.abs(collapsed.symbolBottom-collapsed.imeBottom) <= 3,JSON.stringify(collapsed));
  assert.ok(collapsed.bar<=34,JSON.stringify(collapsed));
  console.log(kind,'IME layout',JSON.stringify(collapsed));
  await tap(c,toggle);
  await c.until('!document.querySelector(".pro-panel-content").hidden');
  await device.wait(280);
  const expanded=await c.evalJS(geometry());
  assert.ok(expanded.bar > collapsed.bar && expanded.editor < collapsed.editor,JSON.stringify(expanded));
  await tap(c,toggle);
  await c.until('document.querySelector(".pro-panel-content").hidden');
  await device.wait(280);
  assert.equal((await c.evalJS(geometry())).editor,collapsed.editor);
  assert.equal(await c.evalJS(keyboard),true);

  await c.call('Input.insertText',{text:'/*edit*/'});
  await c.until('!document.querySelector(' + js(undo) + ').disabled');
  const edited=await read(c);
  assert.equal(edited.length,snapshot.length+8);
  await tap(c,undo);
  assert.equal(await read(c),snapshot);
  assert.equal(await c.evalJS(keyboard),true);
  assert.equal(await c.evalJS('document.querySelector(' + js(undo) + ').classList.contains("is-unavailable")'),true);
  device.key(4);
  await c.until('!' + keyboard);
  await device.wait(350);
  await tap(c,undo,850);
  await choose(c,'重做');
  assert.equal(await read(c),edited);
  console.log(kind,'undo and redo passed');
  await device.wait(850);

  await modal(c);
  await c.until('!' + keyboard);
  const backdrop = {x:2,y:(await point(c,'.pro-editor')).y};
  assert.equal(await c.evalJS('document.elementFromPoint(' + backdrop.x + ',' + backdrop.y + ').className'),'pro-form-mask');
  await tapAt(c,backdrop,650);
  const runPoint=await point(c,'.pro-top [data-ide=run]');
  if (await c.evalJS('document.elementFromPoint(' + runPoint.x + ',' + runPoint.y + ').classList.contains("pro-form-mask")')) {
    await tapAt(c,runPoint);
  }
  await c.call('Input.dispatchKeyEvent',{type:'keyDown',key:'z',code:'KeyZ',windowsVirtualKeyCode:90,modifiers:2});
  await c.call('Input.dispatchKeyEvent',{type:'keyUp',key:'z',code:'KeyZ',windowsVirtualKeyCode:90,modifiers:2});
  assert.equal(await read(c),edited);
  await tap(c,'.pro-form [name=args]');
  await c.until(keyboard,14000);
  await c.call('Input.insertText',{text:'test argument'});
  const form=await c.evalJS(`(()=>{
    const container=document.querySelector('.pro-form-scroll');
    return {scroll:container.scrollHeight>container.clientHeight,
      actionBottom:document.querySelector('.pro-form-actions').getBoundingClientRect().bottom,
      viewportBottom:visualViewport.offsetTop+visualViewport.height,
      imeBottom:parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--editor-ime-bottom')) || 0,
      focused:document.activeElement.name,value:document.querySelector('[name=args]').value}
  })()`);
  assert.ok(form.actionBottom<=form.imeBottom+2,JSON.stringify(form));
  assert.equal(form.focused,'args');
  assert.match(form.value,/test argument/);
  assert.equal(await read(c),edited);
  console.log(kind,'modal background and form input passed',JSON.stringify(form));
  device.screenshot('ide-run-form-' + kind + '.png');
  device.key(4);
  await c.until('!' + keyboard);
  await device.wait(420);
  assert.ok(await c.evalJS('document.querySelector(".pro-form") !== null'));
  await tap(c,'.pro-form-actions button:first-child');
  await c.until('!document.querySelector(".pro-form")');
  const restored=await c.evalJS(geometry());
  assert.equal(restored.status,false);
  assert.equal(restored.resize,false);
  assert.equal(await read(c),edited);
  await tap(c,undo);
  assert.equal(await read(c),snapshot);

  await modal(c);
  await tap(c,'.pro-form-actions [type=submit]');
  await c.until('!document.querySelector(".pro-form")');
  await modal(c);
  device.key(4);
  await c.until('!document.querySelector(".pro-form")');
  assert.equal(await read(c),snapshot);
  return {collapsed,expanded,form,restored,undoRedo:true,backgroundUnchanged:true,systemBack:true};
}
(async()=>{
  device.restart();
  const c=await device.attach(ready);
  const result={};
  try {
    await c.evalJS('IDEState.savePreferences({...IDEState.defaults,engine:"light",autosave:false})');
    await openProject(c,await seed(c,'UX-'+Date.now().toString(36),'main.js',{
      'main.js':source, 'second.js':'let independent = 1;\n'
    }));
    await device.wait(400);
    const names=process.env.XJ_IDE_ENGINE ? [process.env.XJ_IDE_ENGINE] : ['light','cm6'];
    for (const name of names) {
      assert.ok(name === 'light' || name === 'cm6');
      result[name]=await verify(c,name);
      device.save('android-ide-experience-' + name + '.json',result[name]);
      console.log('PASS',name,JSON.stringify(result[name]));
    }
  } finally { c.close(); }
})().catch(error=>{console.error(error);process.exitCode=1;});
