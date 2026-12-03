'use strict';
const assert = require('node:assert/strict');
const {device, ready, seed, openProject, openFile, changeEditor, js} = require('./run-android-ide.cjs');
const field = '.pro-light-editor textarea';
const probe = kind => kind === 'light' ? field : '.cm-content';

async function configure(c, values) {
  await c.evalJS('document.querySelector("[data-ide=settings]").click()');
  await c.until('!!document.querySelector(".pro-form-fields")');
  await c.evalJS(`(() => {
    const form = document.querySelector('.pro-form-fields');
    for (const [name, value] of Object.entries(${js(values)})) {
      const input = form.elements[name];
      if (input.type === 'checkbox') input.checked = value;
      else input.value = value;
    }
    form.requestSubmit();
  })()`);
}

async function zoom(c, kind, source) {
  const selector = probe(kind), engine = `document.querySelector(${js(selector)})`;
  await c.until('!!' + engine);
  const original = await c.evalJS(`(() => {
    window.zoom096Node = ${engine};
    const r = window.zoom096Node.getBoundingClientRect();
    return {x:Math.max(100, r.left+105), y:Math.min(innerHeight-90, r.top+140),
      top:document.querySelector('.pro-top').offsetHeight,
      tabs:document.querySelector('.pro-tabs').offsetHeight, bottom:document.querySelector('.pro-bottom').offsetHeight,
      size:parseFloat(getComputedStyle(window.zoom096Node).fontSize)};
  })()`);
  await c.call('Input.dispatchMouseEvent', {type:'mouseWheel',x:original.x,y:original.y,deltaX:0,deltaY:-80,modifiers:2});
  await c.until(`parseFloat(getComputedStyle(${engine}).fontSize)>${original.size}`);
  const wheelSize = await c.evalJS(`parseFloat(getComputedStyle(${engine}).fontSize)`);
  const points = gap => [{x:original.x-gap,y:original.y,id:0},{x:original.x+gap,y:original.y,id:1}];
  await c.call('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:points(30)});
  await c.call('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:points(48)});
  await c.until(`parseFloat(getComputedStyle(${engine}).fontSize)>${wheelSize}`);
  const spreadSize = await c.evalJS(`parseFloat(getComputedStyle(${engine}).fontSize)`);
  await c.call('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:points(36)});
  await c.until(`parseFloat(getComputedStyle(${engine}).fontSize)<${spreadSize}`);
  await c.call('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await device.wait(220);
  assert.ok(await c.evalJS(`${engine} === window.zoom096Node`));
  const sizes = await c.evalJS(`[
    document.querySelector('.pro-top').offsetHeight, document.querySelector('.pro-tabs').offsetHeight,
    document.querySelector('.pro-bottom').offsetHeight]`);
  assert.deepEqual(sizes,[original.top,original.tabs,original.bottom]);
  const editorText = kind === 'light' ? engine+'.value' : engine+'.cmTile.root.view.state.doc.toString()';
  assert.equal(await c.evalJS(editorText),source);
  const size = await c.evalJS(`parseFloat(getComputedStyle(${engine}).fontSize)`);
  assert.equal(size,await c.evalJS('IDEState.preferences().fontSize'));
  return {starting:original.size,wheel:wheelSize,spread:spreadSize,final:size,exactDraft:true,inPlace:true};
}

async function main() {
  device.restart();
  const c = await device.attach(ready);
  const record = {};
  const result = () => device.save('android-0.9.6.json',record);
  try {
    await c.evalJS('IDEState.savePreferences(IDEState.defaults)');
    const stamp = Date.now().toString(36);
    const source = 'function readSample() {\n    const hello = "中文";\n    return hello;\n}\n' +
      '// additional page\n'.repeat(35);
    const entry = await seed(c,'Experience-'+stamp,'src/main.js',{
      'src/main.js':source,'src/utils.js':'export const value = 1;\n','shared/utils.js':'export const value = 2;\n'
    });
    await openProject(c,entry);
    record.light = await zoom(c,'light',source);
    result();
    await configure(c,{engine:'cm6',fontSize:15});
    record.cm6 = await zoom(c,'cm6',source);
    result();
    await configure(c,{engine:'light',fontSize:15});
    await c.until('!!document.querySelector(".pro-light-editor textarea")');
    await openFile(c,'src/utils.js');
    await changeEditor(c,'export const preserved = "草稿";\n');
    await openFile(c,'shared/utils.js');
    await c.evalJS('Array.from(document.querySelectorAll("[data-tab-open]")).find(x=>x.dataset.tabOpen==="src/utils.js").click()');
    await c.until('document.querySelector(".pro-light-editor textarea").value.includes("草稿")');
    const [x,y,right,bottom] = await c.bounds('[data-tab-open="src/utils.js"]');
    device.swipe((x+right)/2,(y+bottom)/2,(x+right)/2,(y+bottom)/2,650);
    await c.until('document.body.textContent.includes("关闭其他文件") && document.body.textContent.includes("查看文件路径")');
    device.key(4);
    const suggestions = await c.evalJS(`(() => {
      const text = 'import { value } from "./ut';
      const pre = document.createElement('pre');
      pre.innerHTML = HL.highlight(text,'js');
      return EditorCompletion.suggestions(text,text.length,'js',pre,false,{path:'src/main.js',
        nodes:[{path:'src/utils.js'},{path:'shared/utils.js'}]}).items.map(item=>item.name);
    })()`);
    assert.deepEqual(suggestions,['./utils.js']);
    record.project = {sameNameTabsPreserveDraft:true,relativeCompletion:true,tabLongPress:true};
    result();

    const java = await seed(c,'JavaTheme-'+stamp,'Main.java',{'Main.java':
      'public class Main { public static void main(String[] args) { System.out.println("你好"); } }'});
    await openProject(c,java);
    await c.evalJS('document.querySelector("[data-ide=run]").click()');
    await c.until('!!document.querySelector(".run-submit")');
    assert.equal(await c.evalJS('document.querySelector(".run-submit").textContent'),'确认发送给 Wandbox');
    const colors = () => c.evalJS(`(() => {const css = getComputedStyle(document.querySelector('.run-submit'));
      return [css.backgroundColor, css.color];})()`);
    await c.evalJS('document.documentElement.classList.remove("dark")');
    assert.deepEqual(await colors(),['rgb(23, 23, 23)','rgb(255, 255, 255)']);
    await c.evalJS('document.documentElement.classList.add("dark")');
    assert.deepEqual(await colors(),['rgb(245, 245, 245)','rgb(0, 0, 0)']);
    record.themes = {light:true,dark:true,scopeConfirmation:true};
    record.terminal = await c.evalJS(`(() => {
      const box=document.createElement('div');
      box.style.cssText='position:fixed;height:80px;width:160px;overflow:auto';
      document.body.append(box);
      let pending = false;
      const output = RunIO.output(box, flag => { pending=flag; });
      output.emit({kind:'stdout',text:'先到的输出\\n'.repeat(40)});
      box.scrollTop = 0;
      output.emit({kind:'stderr',text:'新错误\\n'.repeat(8)});
      const retained = box.scrollTop === 0 && pending && !!box.querySelector('.run-error');
      output.scrollEnd();
      const latest = box.scrollTop > 0 && !pending;
      output.dispose(); box.remove();
      return {retained,latest};
    })()`);
    assert.deepEqual(record.terminal,{retained:true,latest:true});
    result();
    console.log('PASS Android 0.9.6',JSON.stringify(record));
  } finally { c.close(); }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
