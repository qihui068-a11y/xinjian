'use strict';
const assert = require('node:assert/strict');
const d = require('./android.cjs');

const sample = '// 你好，世界\nconst mixed变量 = "中文<&> {}";\n  return mixed变量;\n// 最后一行终';
const lines = sample.split('\n');
const flat = lines[0].length + 1;
const equals = (c, text) => c.evalJS('cmLab.equals(' + JSON.stringify(text) + ')');
const selected = (c, text) => c.evalJS('cmLab.selectionEquals(' + JSON.stringify(text) + ')');
const state = c => c.evalJS('cmLab.metrics()');

function windows() {
  const report = d.device('shell', 'dumpsys', 'window', 'windows');
  return report.split(/(?=  Window #\d+ Window)/).filter(part =>
    part.includes('PopupWindow:') && part.includes('package=' + d.packageName + ' ') &&
    part.includes('mHasSurface=true') && part.includes('isVisible=true')).map(part => ({
    toolbar: part.includes('APPLICATION_ABOVE_SUB_PANEL'),
    region: part.match(/touchable region=SkRegion\(\((\d+),(\d+),(\d+),(\d+)\)\)/)?.slice(1).map(Number),
    frame: part.match(/mFrame=\[(\d+),(\d+)\]\[(\d+),(\d+)\]/)?.slice(1).map(Number)
  }));
}

async function pressAction(c, action, kind, capture) {
  const bounds = windows().find(win => win.toolbar && win.region)?.region;
  if (!bounds) return false;
  const [left, top, right, bottom] = bounds;
  const ratio = await c.evalJS('devicePixelRatio');
  // MuMu Android 12 zh-CN text actions occupy approximately 50 dp apiece.
  // The slots are proven by Android screenshots and by each claimed result.
  const count = Math.round((right - left - 18 * ratio) / (50 * ratio));
  const actions = kind === 'caret' ? ['paste', 'all'] :
    count === 4 ? ['cut', 'copy', 'paste', 'all'] : ['cut', 'copy', 'all'];
  if (count !== actions.length || !actions.includes(action)) return false;
  if (capture) d.screenshot(capture);
  d.tap(left + (right-left) * (actions.indexOf(action)+.5) / count, (top+bottom)/2);
  await d.wait(210);
  return true;
}

function position(c, row, offset) {
  const locate = ([rowIndex, character]) => {
    const line = document.querySelectorAll('.cm-line')[rowIndex];
    if (!line) return null;

    const walker = document.createTreeWalker(line, NodeFilter.SHOW_TEXT);
    for (let node = walker.nextNode(); node; node = walker.nextNode()) {
      if (character >= node.length) {
        character -= node.length;
        continue;
      }
      const range = document.createRange();
      range.setStart(node, character);
      range.setEnd(node, character + 1);
      const rect = range.getBoundingClientRect();
      return [(rect.left + rect.right) / 2, (rect.top + rect.bottom) / 2]
        .map(value => Math.round(value * devicePixelRatio));
    }
    const rect = line.getBoundingClientRect();
    return [rect.left + 8, (rect.top + rect.bottom) / 2]
      .map(value => Math.round(value * devicePixelRatio));
  };
  return c.evalJS('(' + locate.toString() + ')(' + JSON.stringify([row, offset]) + ')');
}
async function gesture(c, row, offset, duration = 840) {
  const point = await position(c, row, offset);
  assert.ok(point, 'The requested sample text must be visible.');
  if (duration) d.swipe(...point, ...point, duration);
  else d.tap(...point);
  await d.wait(310);
}
async function focus(c) {
  await gesture(c, 0, 0, 0);
  if (!(await state(c)).active) await gesture(c, 0, 0, 0);
  await c.until('cmLab.metrics().active');
}
async function fixture(c, name) {
  // Clear the OS action mode before staging a different synthetic document.
  await c.evalJS('document.querySelector(".cm-content").blur()');
  await d.wait(150);
  await c.evalJS('cmLab.fixture(' + JSON.stringify(name) + '); cmLab.clear()');
  await focus(c);
}
async function openSelection(c, row, offset) {
  await gesture(c, row, offset, 0);
  await gesture(c, row, offset);
}
async function events(c, type) {
  return c.evalJS('cmLab.trace().filter(e=>e.type===' + JSON.stringify(type) + '&&e.trusted)' +
    '.map(({seq,anchor,head,length})=>({seq,anchor,head,length}))');
}
function range(m) { return [Math.min(m.anchor,m.head), Math.max(m.anchor,m.head)]; }

async function continuous(c) {
  const rows = [];
  const alternatives = [[1, 7, 'mixed'], [0, 4, '好'], [2, 4, 'return']];
  for (let i = 0; i < 10; i++) {
    const [row, offset, token] = alternatives[i % alternatives.length];
    await fixture(c, 'clipboard');
    await openSelection(c, row, offset);
    const selection = range(await state(c));
    const copyText = sample.slice(...selection);
    const nativeSelected = copyText.includes(token) && await selected(c,copyText);
    const copyTapped = await pressAction(c,'copy','selection',i===0?'01-native-copy.png':null);
    const copy = await events(c,'copy');
    await fixture(c, 'empty');
    await openSelection(c, 0, 0);
    const pasteTapped = await pressAction(c,'paste','caret',i===0?'02-native-paste.png':null);
    const pasted = await equals(c,copyText);
    const paste = await events(c,'paste');

    await fixture(c, 'clipboard');
    // Cut a distinct source so stale clipboard contents cannot pass.
    await openSelection(c, 1, 2);
    const cutText = 'const';
    const cutSelected = await selected(c,cutText);
    const cutTapped = await pressAction(c,'cut','selection',i===0?'03-native-cut.png':null);
    const cut = await events(c,'cut');
    const after = await state(c);
    const removedOnce = await equals(c, sample.slice(0,flat) + sample.slice(flat+cutText.length));
    await c.click('#undo');
    const undoRestored = await equals(c,sample);
    await fixture(c, 'empty');
    await openSelection(c, 0, 0);
    const cutPasteTapped = await pressAction(c,'paste','caret');
    const cutClipboardExact = await equals(c,cutText);
    const cutPaste = await events(c,'paste');
    rows.push({i:i+1,nativeSelected,copyTapped,copy,pasteTapped,pasted,paste,
      cutSelected,cutTapped,cut,removedOnce,caretAtCut: after.anchor===flat && after.head===flat,undoRestored,
      cutPasteTapped,cutClipboardExact,cutPaste});
    d.save('android-clipboard.json',rows);
    console.log('round',i+1,JSON.stringify(Object.fromEntries(Object.entries(rows.at(-1)).map(([k,v])=>[k,Array.isArray(v)?v.length:v]))));
  }
  return rows;
}
async function touch(c) {
  await fixture(c, 'clipboard');
  await openSelection(c,1,7);
  const start = range(await state(c));
  const startSelected = start[0] < start[1];
  const handles = windows().filter(win=>!win.toolbar && win.frame).map(win=>win.frame).sort((a,b)=>a[0]-b[0]);
  let anchoredStart=false, anchoredEnd=false;
  if(handles.length===2) {
    d.screenshot('04-native-handles.png');
    const left = handles[0];
    const [x,y] = await position(c,0,3);
    d.swipe((left[0]+left[2])/2,(left[1]+left[3])/2,x-13,y+16,550);
    await d.wait(310);
    const first = range(await state(c));
    anchoredStart=first[0]<start[0] && first[1]===start[1];
    const right = windows().filter(win=>!win.toolbar && win.frame).map(w=>w.frame)
      .find(frame=>Math.abs(frame[0]-handles[1][0])<6 && Math.abs(frame[1]-handles[1][1])<6);
    if(right){
      const [endX,endY]=await position(c,2,15);
      d.swipe((right[0]+right[2])/2,(right[1]+right[3])/2,endX+17,endY+17,550);
      await d.wait(320);
      const second = range(await state(c));
      anchoredEnd=second[0]===first[0]&&second[1]>first[1];
    }
  }
  const full = range(await state(c));
  const exact = full[0]<full[1] && await selected(c,sample.slice(...full));
  const multiline = sample.slice(...full).includes('\n');
  const copied = await pressAction(c,'copy','selection','05-native-multiline.png') && (await events(c,'copy')).length===1;
  const clip = sample.slice(...full);
  await fixture(c,'empty');
  await openSelection(c,0,0);
  const exactMultilinePaste = copied && await pressAction(c,'paste','caret') && await equals(c,clip);
  await fixture(c,'clipboard');
  const point=await position(c,1,8);
  d.tap(...point);d.tap(...point);
  await d.wait(190);
  const doubleTap=await selected(c,'mixed');
  await fixture(c,'clipboard');
  const gutter=await c.evalJS('(()=>{const e=[...document.querySelectorAll(".cm-lineNumbers .cm-gutterElement")].find(e=>e.textContent==="2");' +
    'const r=e.getBoundingClientRect();return [(r.left+r.right)/2,(r.top+r.bottom)/2].map(v=>v*devicePixelRatio);})()');
  d.swipe(...gutter,...gutter,830);
  await d.wait(230);
  const wholeLine=await selected(c,lines[1]+'\n');
  d.screenshot('06-gutter-line.png');
  return {startSelected,handleCount:handles.length,anchoredStart,anchoredEnd,exact,multiline,copied,exactMultilinePaste,doubleTap,wholeLine};
}
async function selectAll(c) {
  const rows=[];
  for (const [name,n] of [['empty',0],['clipboard',0],['word',45],['large',50000]]) {
    if(n===50000){
      await c.evalJS('cmLab.load(50000)');
      await focus(c);
    } else await fixture(c,name);
    await openSelection(c,n>=45?2:name==='clipboard'?1:0,n>=45?9:name==='clipboard'?8:0);
    const requested=await pressAction(c,'all',name==='empty'?'caret':'selection',n===50000?'07-select-all-large.png':null);
    const m=await state(c);
    const exact= n ? await c.evalJS('cmLab.sampleSelected('+n+')') : await selected(c,name==='empty'?'':sample);
    rows.push({name,requested,covered:range(m)[0]===0&&range(m)[1]===m.length,exact,length:m.length});
  }
  return rows;
}
async function replaceSelection(c) {
  // The preceding ten rounds leave the last native cut's "const" on the clipboard.
  await fixture(c,'clipboard');
  const point = await position(c,2,4);
  d.tap(...point);
  await d.wait(390);
  await gesture(c,2,4);
  const chosen = await selected(c,'return');
  const pressed = await pressAction(c,'paste','selection','08-paste-replacement.png');
  return {chosen,pressed,exact:await equals(c,sample.replace('return','const')),paste:await events(c,'paste')};
}
async function largeProtection(c) {
  await c.evalJS('cmLab.load(50000);cmLab.clear()');
  await focus(c);
  await openSelection(c,2,9);
  const fromSystemMenu = await pressAction(c,'all','selection');
  const exactBefore = await c.evalJS('cmLab.sampleSelected(50000)');
  // Browser-initiated clipboard commands exercise the WebView event path here.
  // This test does not claim that Android displays actions for an off-screen selection.
  await c.call('Runtime.evaluate', {expression:'document.execCommand("cut")',userGesture:true,returnByValue:true});
  await d.wait(230);
  const exactAfter = await c.evalJS('cmLab.sampleSelected(50000)');
  const guardCheckpoints = 'cmLab.trace().filter(e=>e.type==="checkpoint"&&e.name==="clipboard-limit").length';
  const protectedCut = await c.evalJS(guardCheckpoints) === 1;
  await c.call('Runtime.evaluate', {expression:'document.execCommand("copy")',userGesture:true,returnByValue:true});
  await d.wait(230);
  const protectedCopy = await c.evalJS(guardCheckpoints) === 2 &&
    await c.evalJS('cmLab.sampleSelected(50000)');
  return {fromSystemMenu, exactBefore, exactAfter, protectedCut, protectedCopy,
    cut: await events(c, 'cut'), copy: await events(c, 'copy')};
}
async function fullDocumentActions(c) {
  async function revealAll() {
    await fixture(c,'clipboard');
    await openSelection(c,1,7);
    return await pressAction(c,'all','selection') && await selected(c,sample);
  }
  const nativeAllForCopy = await revealAll();
  const menuCopy = nativeAllForCopy && await pressAction(c,'copy','selection');
  if(nativeAllForCopy && !menuCopy) {
    await c.call('Runtime.evaluate', {expression:'document.execCommand("copy")',userGesture:true,returnByValue:true});
  }
  const copy = await events(c,'copy');
  await fixture(c,'empty');
  await openSelection(c,0,0);
  const pastedAll = await pressAction(c,'paste','caret') && await equals(c,sample);
  const nativeAllForCut = await revealAll();
  const menuCut = nativeAllForCut && await pressAction(c,'cut','selection');
  if(nativeAllForCut && !menuCut) {
    await c.call('Runtime.evaluate', {expression:'document.execCommand("cut")',userGesture:true,returnByValue:true});
  }
  const cut = await events(c,'cut');
  const empty = await equals(c,'');
  await c.click('#undo');
  const undoRestored = await equals(c,sample);

  await c.evalJS('document.querySelector(".cm-content").blur(); cmLab.load(500); cmLab.clear()');
  await focus(c);
  await openSelection(c,2,9);
  const before = range(await state(c));
  const [x,y,r,b] = await c.bounds('#host');
  d.swipe(x+(r-x)*.55,y+(b-y)*.78,x+(r-x)*.55,y+(b-y)*.39,590);
  await d.wait(280);
  const after = range(await state(c));
  const scrollY = (await c.evalJS('cmLab.scroll()'))[1];
  return {nativeAllForCopy,menuCopy,copy,pastedAll,nativeAllForCut,menuCut,cut,empty,undoRestored,
    selectionStayedWhileScrolling:before[0]<before[1] && before[0]===after[0]&&before[1]===after[1],scrollY};
}
async function main() {
  d.restart();
  const c=await d.attach();
  try {
    await c.click('#trace');
    const tests=new Set(process.argv.slice(2));
    if(!tests.size||tests.has('clipboard')) await continuous(c);
    if(!tests.size||tests.has('replace')){
      const data=await replaceSelection(c);
      d.save('android-paste-replacement.json',data);console.log('replace',JSON.stringify(data));
    }
    if(!tests.size||tests.has('touch')) {
      const data=await touch(c);
      d.save('android-handles.json',data);console.log('touch',JSON.stringify(data));
    }
    if(!tests.size||tests.has('all')) {
      const data=await selectAll(c);
      d.save('android-select-all.json',data);console.log('select all',JSON.stringify(data));
    }
    if(!tests.size||tests.has('guard')){
      const data=await largeProtection(c);
      d.save('android-large-clipboard.json',data);console.log('large clipboard',JSON.stringify(data));
    }
    if(!tests.size||tests.has('advanced')){
      const data=await fullDocumentActions(c);
      d.save('android-full-document.json',data);console.log('full document',JSON.stringify(data));
    }
  } finally {c.close();}
}
if (require.main === module) main().catch(error=>{console.error(error);process.exitCode=1;});
module.exports = {gesture, pressAction, position, windows};
