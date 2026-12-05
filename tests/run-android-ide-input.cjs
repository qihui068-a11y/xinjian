'use strict';

const assert = require('node:assert/strict');
const {device, ready, seed, openProject, js} = require('./run-android-ide.cjs');
const {gesture, pressAction, position, windows} = require('../experiments/codemirror-mobile/run-native-selection.cjs');
const cm = 'document.querySelector(".cm-content").cmTile.root.view';
const body = cm + '.state.doc.toString()';
const ime = 'org.fcitx.fcitx5.android/.input.FcitxInputMethodService';
const positions = {n:[756,1698], i:[811,1407], h:[648,1548], a:[108,1548], o:[917,1407],
  b:[648,1698], erase:[1003,1698], first:[82,1309], globe:[324,1848]};

async function type(...keys) {
  for (const key of keys) { device.tap(...positions[key]); await device.wait(155); }
}

const sample = count => {
  const lines = ['// ', '// 触屏选择示例 甲乙丙丁', 'const scrollTarget = 1;'];
  for (let line = lines.length; line < count; line++)
    lines.push(line % 11 === 0 ? 'const longer' + line + ' = "' + 'relativePath/'.repeat(18) + 'file.js";' :
      'const value' + line + ' = ' + line + '; // fixture');
  return lines.join('\n');
};

async function setup(c, large, light) {
  await c.evalJS('localStorage.removeItem("xj:ide:settings")');
  const project = await seed(c,'Input-'+Date.now().toString(36),'input.js',{'input.js':''});
  if (large) {
    await c.evalJS('Projects.request("make",' + js(project.id) + ',"sample.js")');
    await c.evalJS('Projects.request("write",' + js(project.id) + ',"sample.js",' + js(sample(50000)) + ')');
  }
  await openProject(c,project);
  await c.evalJS('document.querySelector("[data-ide=settings]").click()');
  await c.until('!!document.querySelector(".pro-form")');
  await c.evalJS('(()=>{const form=document.querySelector(".pro-form-fields");' +
    'form.elements.engine.value=' + js(light ? 'light' : 'cm6') + ';form.elements.autosave.checked=false;form.requestSubmit()})()');
  await c.until(light ? '!document.querySelector(".pro-form")' : '!!document.querySelector(".cm-content")');
  return project;
}

async function testIME(c, light, plain = false) {
  const fieldSelector = plain ? '#ide-ime-plain-control' : light ? '.pro-light-editor textarea' : '.cm-content';
  const field = 'document.querySelector(' + js(fieldSelector) + ')';
  const source = light ? field + '.value' : body;
  const composing = light ? 'window.ideNativeComposing' : cm + '.composing';
  await c.evalJS(`(() => {
    const monitor = window.ideInputTrace = [];
    window.ideNativeComposing = false;
    const observed = ['compositionstart','compositionupdate','compositionend','beforeinput','input','keydown','keyup','selectionchange','focus','blur'];
    for (const type of observed) document.addEventListener(type, event => {
      const field = document.querySelector(${js(fieldSelector)});
      if (!field || (!field.contains(event.target) && type !== 'selectionchange')) return;
      const view = field.cmTile?.root?.view;
      if (type === 'compositionstart') window.ideNativeComposing = true;
      if (type === 'compositionend' || type === 'blur') window.ideNativeComposing = false;
      const {anchor, head} = view?.state.selection.main || {anchor:field.selectionStart,head:field.selectionEnd};
      monitor.push({type, trusted:event.isTrusted, inputType:event.inputType || null,
        deleteKey:event.key === 'Backspace' || event.key === 'Delete',
        composing:view?.composing ?? window.ideNativeComposing, anchor, head,
        length:view?.state.doc.length ?? field.value.length, time:Math.round(performance.now())});
    }, true);
    window.ideCompositionDispatches = 0;
    const dispatch = EventTarget.prototype.dispatchEvent;
    EventTarget.prototype.dispatchEvent = function(event) {
      if (event.type === 'compositionend') window.ideCompositionDispatches++;
      return Reflect.apply(dispatch,this,[event]);
    };
  })()`);
  assert.ok(Math.abs(await c.evalJS('Math.round(innerWidth * devicePixelRatio)')-1080)<4);
  const report = [];
  for (let round=1;round<=3;round++) {
    if (round > 1) {
      // Reset only the synthetic fixture between runs. All test input below comes from Fcitx.
      await c.evalJS(light ? `(() => {const input=${field};input.value='';input.dispatchEvent(new Event('input'));})()` :
        cm + '.dispatch({changes:{from:0,to:' + cm + '.state.doc.length,insert:""},selection:{anchor:0}})');
    }
    await c.evalJS('window.ideInputTrace.length=0;window.ideCompositionDispatches=0');
    await c.click(light ? fieldSelector : '.cm-line',.04,.035);
    await c.until('document.documentElement.classList.contains("editor-ime-visible")');
    await device.wait(670);
    if (round===1 && process.env.XJ_IDE_FCITX_STARTS_ENGLISH) await type('globe');
    const equals = expected => c.evalJS(source + '===' + js(expected));
    await type('n','i');
    const preedit=await equals('ni') && await c.evalJS(composing);
    await type('erase');
    const erased=await equals('n');
    await type('i','h','a','o');
    const candidateShown=await equals('ni hao');
    if (round===1) device.screenshot('09-ide-native-pinyin.png');
    await type('first');
    await device.wait(180);
    const committed=await equals('你好');
    await type('erase');
    const afterCommit=await equals('你');
    const firstBackspaceRetained=await equals('你好');
    if (firstBackspaceRetained) await type('erase');
    const afterSecond=await equals('你');
    await type('globe','a','b');
    const mixed=await equals('你ab');
    await type('globe');
    if (round===1) device.screenshot('08-ide-native-ime.png');
    device.key(4);
    await c.until('!document.documentElement.classList.contains("editor-ime-visible")');
    const evidence=await c.evalJS('({trace:window.ideInputTrace,dispatches:window.ideCompositionDispatches,length:' +
      source + '.length})');
    const record={round,preedit,erased,candidateShown,committed,afterCommit,firstBackspaceRetained,afterSecond,mixed,keyboardDismissed:true,
      finalExact:await equals('你ab'),...evidence};
    report.push(record);
    const {trace,...summary}=record;
    console.log('IME',JSON.stringify(summary));
    device.save(plain ? 'android-webview-plain-ime.json' : light ? 'android-ide-ime-light.json' : 'android-ide-ime.json',report);
  }
}

async function testMemory(c, startup, light, loadOnly) {
  const evidence={startup,offline:await c.evalJS('!navigator.onLine')};
  const filename=light ? 'android-ide-light-pss.json' : 'android-ide-pss.json';
  const field='document.querySelector(".pro-light-editor textarea")';
  const text=light ? field+'.value' : body;
  const length=light ? field+'.value.length' : cm+'.state.doc.length';
  const fixture=sample(50000);
  if (light) await c.evalJS(field+'.blur()');
  else if (await c.evalJS(cm + '.hasFocus')) await c.evalJS(cm + '.contentDOM.blur()');
  await c.evalJS('document.querySelector(".pro-top [data-ide=tree]").click()');
  await c.until('!!document.querySelector("[data-open=\\\"sample.js\\\"]")');
  await device.wait(280);
  await c.click('[data-open="sample.js"]');
  await c.until(light ? length+'==='+fixture.length : cm+'.state.doc.lines===50000');
  assert.equal(await c.evalJS(text),fixture);
  evidence.lines=50000;
  evidence.exactLoaded=true;
  evidence.loaded=device.memoryPss();
  device.save(filename,evidence);
  if (loadOnly) {
    console.log('PSS after exact 50000-line load',JSON.stringify(evidence));
    return;
  }
  if (light) {
    await c.click('.pro-light-editor textarea',.06,.08);
    await c.until(field + '===document.activeElement');
  } else {
    await c.click('.cm-line',.04);
    await c.until(cm + '.hasFocus');
  }
  await device.wait(600);
  await c.evalJS(light ? field+'.setSelectionRange(0,0)' : cm+'.dispatch({selection:{anchor:0}})');
  assert.equal(await c.evalJS(length),fixture.length);
  // CDP input is deliberate synthetic pressure, independent from the native IME run.
  const started=Date.now();
  let pairs=0, missed=0;
  const key={key:'Backspace',code:'Backspace',windowsVirtualKeyCode:8,nativeVirtualKeyCode:67};
  do {
    await c.call('Input.insertText',{text:'x'});
    try {
      await c.until(length+'==='+(fixture.length+1),850);
      await c.call('Input.dispatchKeyEvent',{type:'rawKeyDown',...key});
      await c.call('Input.dispatchKeyEvent',{type:'keyUp',...key});
      await c.until(length+'==='+fixture.length,1500);
      pairs++;
    } catch (error) {
      assert.equal(await c.evalJS(length),fixture.length,error.message);
      missed++;
    }
    await device.wait(1000);
  } while (Date.now()-started < 180000);
  assert.ok(pairs >= 100,'Too few verified edit pairs');
  assert.equal(await c.evalJS(text),fixture);
  evidence.edit={timeMs:Date.now()-started,pairs,missed,exact:true,pss:device.memoryPss()};
  if (await c.evalJS('document.documentElement.classList.contains("editor-ime-visible")')) device.key(4);
  await c.evalJS('document.querySelector("[data-tab-close=\\\"sample.js\\\"]").click()');
  await c.until('!document.querySelector("[data-tab-close=\\\"sample.js\\\"]")');
  await device.wait(500);
  evidence.closed=device.memoryPss();
  device.save(filename,evidence);
  console.log('PSS',JSON.stringify(evidence));
}

async function testClipboard(c) {
  await c.evalJS(`window.ideClipboardEvents=[];
    for (const type of ['copy','cut','paste']) document.addEventListener(type, event =>
      window.ideClipboardEvents.push({type,trusted:event.isTrusted}), true)`);
  const results = [];
  const reset = async text => {
    await c.evalJS(cm + '.contentDOM.blur()');
    await device.wait(210);
    await c.evalJS(cm + '.dispatch({changes:{from:0,to:' + cm + '.state.doc.length,insert:' +
      js(text) + '},selection:{anchor:0}})');
    await device.wait(160);
  };
  const longPress = async (line, column) => {
    await gesture(c,line,column,0);
    await c.until(cm + '.hasFocus');
    await device.wait(520);
    await gesture(c,line,column);
  };
  const selection = async () => c.evalJS('(()=>{const {from,to}=' + cm + '.state.selection.main;return [from,to]})()');
  for (let round=1; round<=3; round++) {
    const text = '// copyword 丙\nconst cutword' + round + ' = "中文";\n// finalω';
    const evidence = {round};
    await c.evalJS('window.ideClipboardEvents.length=0');
    await reset(text);
    await longPress(0,5);
    let [from,to] = await selection();
    const expected = text.slice(from,to);
    evidence.selected = expected==='copyword';
    evidence.copy = evidence.selected && await pressAction(c,'copy','selection');
    const target = '// first\nconst replaceword = 7;\n// last';
    await reset(target);
    await longPress(1,12);
    const [pasteFrom,pasteTo] = await selection();
    evidence.pasteSelected = target.slice(pasteFrom,pasteTo)==='replaceword';
    if (round===1) device.screenshot('12-ide-native-paste-menu.png');
    evidence.pasteMenu = await pressAction(c,'paste','selection');
    evidence.paste = evidence.pasteMenu && (await c.evalJS(body))===target.replace('replaceword',expected);
    await reset(text);
    await longPress(1,11);
    [from,to] = await selection();
    evidence.cut = text.slice(from,to)==='cutword'+round && await pressAction(c,'cut','selection') &&
      (await c.evalJS(body))===text.slice(0,from)+text.slice(to);
    if (evidence.cut) {
      await c.evalJS('document.querySelector(".pro-symbols [data-edit=undo]").click()');
      evidence.undo = (await c.evalJS(body))===text;
    }
    await reset(text);
    await longPress(1,11);
    if (round===1) device.screenshot('13-ide-native-all-menu.png');
    evidence.allMenu = await pressAction(c,'all','selection');
    [from,to] = await selection();
    evidence.all = evidence.allMenu && from===0 && to===text.length;
    evidence.native = await c.evalJS('window.ideClipboardEvents');
    results.push(evidence);
    device.save('android-ide-clipboard.json',results);
    console.log('Clipboard',JSON.stringify(evidence));
  }
  await c.evalJS(cm + '.contentDOM.blur()');
}

async function testHandles(c) {
  const records=[];
  const fixture='// 你好，世界\nconst mixed变量 = "中文<&> {}";\n  return mixed变量;\n// 最后一行终';
  const range=()=>c.evalJS('(()=>{const {from,to}='+cm+'.state.selection.main;return [from,to]})()');
  const handles=()=>windows().filter(win=>!win.toolbar && win.frame).map(win=>win.frame).sort((a,b)=>a[0]-b[0]);
  for (let round=1;round<=3;round++) {
    await c.evalJS(cm + '.contentDOM.blur()');
    await device.wait(210);
    await c.evalJS(cm + '.dispatch({changes:{from:0,to:'+cm+'.state.doc.length,insert:'+js(fixture)+'},selection:{anchor:0}})');
    await gesture(c,1,7,0);
    await device.wait(550);
    await gesture(c,1,7);
    const initial=await range();
    const nativeHandles=handles();
    const result={round,initialWord:initial[1]>initial[0],handles:nativeHandles.length};
    if (nativeHandles.length===2) {
      const [left,originalRight]=nativeHandles;
      const [x,y]=await position(c,0,3);
      device.swipe((left[0]+left[2])/2,(left[1]+left[3])/2,x-13,y+16,550);
      await device.wait(330);
      const first=await range();
      result.dragStart=first[0]<initial[0] && first[1]===initial[1];
      const right=handles().find(frame=>Math.abs(frame[0]-originalRight[0])<6 && Math.abs(frame[1]-originalRight[1])<6);
      if (right) {
        const [x,y]=await position(c,2,15);
        device.swipe((right[0]+right[2])/2,(right[1]+right[3])/2,x+17,y+17,550);
        await device.wait(330);
        const final=await range();
        result.dragEnd=final[0]===first[0] && final[1]>first[1];
        result.multiLine=fixture.slice(...final).split('\n').length>=3;
      }
    }
    records.push(result);
    console.log('Handles',JSON.stringify(result));
    device.save('android-ide-handles.json',records);
  }
}

async function main() {
  const mode=process.env.XJ_IDE_INPUT_MODE;
  const plain=mode==='ime-plain';
  const runIME=!mode || mode==='ime' || mode==='ime-light' || plain;
  const light=mode==='light-pss' || mode==='ime-light' || plain;
  const runMemory=!mode || mode==='pss' || mode==='light-pss' || mode==='load-only';
  const runClipboard=!mode || mode==='clipboard';
  const runHandles=!mode || mode==='handles';
  const usesNativeInput=runIME || runClipboard || runHandles;
  const original=usesNativeInput && device.device('shell','settings','get','secure','default_input_method');
  if (usesNativeInput) device.device('shell','ime','set',ime);
  device.restart();
  const c=await device.attach(ready);
  try {
    const startup=device.memoryPss();
    await setup(c,runMemory,light);
    if (runIME) {
      if (plain) await c.evalJS(`(() => {
        const control = document.createElement('textarea');
        control.id = 'ide-ime-plain-control';
        control.setAttribute('aria-label', 'Plain WebView textarea control');
        control.style.cssText = 'position:fixed;z-index:10000;inset:90px 10px auto;height:180px;font-size:18px';
        document.body.append(control);
      })()`);
      try { await testIME(c,light,plain); }
      catch (error) { console.error(error);device.screenshot('android-ide-ime-failure.png');process.exitCode=1; }
    }
    if (runClipboard) {
      try { await testClipboard(c); }
      catch (error) { console.error(error);device.screenshot('android-ide-clipboard-failure.png');process.exitCode=1; }
    }
    if (runHandles) await testHandles(c);
    if (await c.evalJS('document.documentElement.classList.contains("editor-ime-visible")')) {
      device.key(4);
      await c.until('!document.documentElement.classList.contains("editor-ime-visible")');
    }
    if (runMemory) await testMemory(c,startup,light,mode==='load-only');
  } finally {
    c.close();
    if (original) device.device('shell','ime','set',original);
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
