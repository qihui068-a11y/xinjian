'use strict';
const d = require('./android.cjs');
const assert = require('node:assert/strict');
const selected = (c, text) => c.evalJS('cmLab.selectionEquals(' + JSON.stringify(text) + ')');
const equals = (c, text) => c.evalJS('cmLab.equals(' + JSON.stringify(text) + ')');
const state = c => c.evalJS('cmLab.metrics()');
const ime = metrics => metrics.viewport < metrics.height - 100;

async function dismissKeyboard(c) {
  if (ime(await state(c))) {
    d.key(4);
    await c.until('cmLab.metrics().viewport >= cmLab.metrics().height - 40');
  }
}
async function targetWord(c) {
  return c.evalJS('(()=>{const line=[...document.querySelectorAll(".cm-line")].find(e=>e.textContent.includes("scrollTarget"));' +
    'const walker=document.createTreeWalker(line,NodeFilter.SHOW_TEXT);' +
    'for(let node=walker.nextNode();node;node=walker.nextNode()){const start=node.data.indexOf("scrollTarget");' +
    'if(start<0)continue;const range=document.createRange();range.setStart(node,start+3);range.setEnd(node,start+6);' +
    'const r=range.getBoundingClientRect();return [(r.left+r.right)/2,(r.top+r.bottom)/2].map(v=>Math.round(v*devicePixelRatio));}})()');
}
async function wordFixture(c) {
  await dismissKeyboard(c);
  await c.evalJS('cmLab.fixture("word")');
  const spot = await targetWord(c);
  assert.ok(spot);
  return spot;
}
async function longWord(c) {
  const spot = await wordFixture(c);
  d.swipe(...spot,...spot,850);
  await d.wait(360);
  return selected(c, 'scrollTarget');
}

async function main() {
  d.restart();
  const c = await d.attach();
  const data = {};
  try {
    await c.click('#trace');
    const [x,y,right,bottom] = await c.bounds('#host');
    d.swipe(x+(right-x)*.5, y+(bottom-y)*.77, x+(right-x)*.5, y+(bottom-y)*.31, 520);
    await d.wait(440);
    data.vertical = (await c.evalJS('cmLab.scroll()'))[1];
    d.swipe(x+(right-x)*.86, y+(bottom-y)*.30, x+(right-x)*.20, y+(bottom-y)*.30, 490);
    await d.wait(440);
    data.horizontal = (await c.evalJS('cmLab.scroll()'))[0];
    const stopRecording = process.env.XJ_RECORD ? d.record('07-android-touch.mp4') : null;
    try {
      if (stopRecording) await d.wait(730);
      data.longPress = await longWord(c);
      d.screenshot('05-native-selection.png');
      data.copied = d.nativeMenu('复制');
      await c.evalJS('cmLab.fixture("empty")');
      const [left,top,,last] = await c.bounds('.cm-line');
      d.swipe(left+28,(top+last)/2,left+28,(top+last)/2,820);
      await d.wait(270);
      data.pasteMenu = d.nativeMenu('粘贴');
      await d.wait(220);
      data.pasteExact = await equals(c, 'scrollTarget');
      await c.evalJS('cmLab.fixture("empty")');
      await c.click('[data-insert="()"]');
      data.symbol = await equals(c, '()');
      data.keyboardVisibleWithSymbols = ime(await state(c));
      await dismissKeyboard(c);
      data.restoredViewport = !ime(await state(c));
    } finally { if (stopRecording) await stopRecording(); }

    const beforeCut = await wordFixture(c);
    const length = (await state(c)).length;
    d.swipe(...beforeCut,...beforeCut,850);
    await d.wait(240);
    data.cutMenu = d.nativeMenu('剪切');
    await d.wait(220);
    data.cutExactLength = (await state(c)).length === length-'scrollTarget'.length;
    const double = await wordFixture(c);
    d.tap(...double);
    d.tap(...double);
    await d.wait(360);
    data.doubleTapWord = await selected(c, 'scrollTarget');
    const selectionLength = (await state(c)).length;
    if (!data.doubleTapWord) await longWord(c);
    data.selectAllMenu = d.nativeMenu('全选');
    await d.wait(220);
    const all = await state(c);
    data.selectAll = Math.abs(all.anchor-all.head) === selectionLength;
    const raw = await c.evalJS('cmLab.trace()');
    data.clipboardEvents = raw.filter(event => ['copy','cut','paste'].includes(event.type) && event.trusted)
      .map(event => event.type);
    d.save('android-touch.json', data);
    console.log(JSON.stringify(data));
  } finally { c.close(); }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
