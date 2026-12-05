'use strict';
const assert = require('node:assert/strict');
const {device, ready, seed, js} = require('./run-android-ide.cjs');

const source = Array.from({length:180}, (_,i) => {
  const indent = i % 4 === 2 ? '\t' + ' '.repeat(80) : ' '.repeat((i % 4 + 1) * 4);
  return indent + 'const row' + i + ' = "' + (i % 4 === 2 ? 'x'.repeat(180) : 'value') + '";';
}).join('\n');
const ime = 'document.documentElement.classList.contains("editor-ime-visible")';
const panel = 'document.querySelector(".pro-panel-content").hidden';
const guideMetrics = String.raw`(() => {
  const input = document.querySelector('.pro-light-editor textarea');
  if (!input) {
    const cm = document.querySelector('.cm-content').cmTile.root.view;
    const nodes = [...cm.dom.querySelectorAll('.cm-xj-indent')];
    const bounds = cm.scrollDOM.getBoundingClientRect();
    const visible = nodes.filter(node => {
      const rect = node.getBoundingClientRect();
      return rect.bottom > bounds.top && rect.top < bounds.bottom;
    });
    const checked = visible.filter(node => {
      const prefix = node.closest('.cm-line').firstChild;
      return prefix.contains(node) && /repeating-linear-gradient/.test(getComputedStyle(node).backgroundImage);
    });
    return {kind:'cm6', guides:checked.length, visible:visible.length,
      scroll:[cm.scrollDOM.scrollLeft,cm.scrollDOM.scrollTop], text:cm.state.doc.toString()};
  }
  const pre = input.previousElementSibling;
  const marks = document.querySelector('.pro-code-marks');
  const numbers = document.querySelector('.pro-line-numbers');
  const bounds = input.getBoundingClientRect(), canvas = marks.getBoundingClientRect();
  const ctx = marks.getContext('2d'), sx = marks.width / canvas.width, sy = marks.height / canvas.height;
  const tab = Number(getComputedStyle(input).tabSize);
  const locator = document.createTreeWalker(pre, NodeFilter.SHOW_TEXT);
  const segments = [];
  let at = 0;
  for (let node; (node=locator.nextNode()); ) {
    segments.push({node,from:at,to:at+node.length});
    at += node.length;
  }
  let offset = 0, samples = 0, matched = 0;
  const range = document.createRange();
  for (const line of input.value.split('\n')) {
    let column = 0;
    for (let index=0; index<line.length && /[\t ]/.test(line[index]); index++) {
      if (column % tab === 0) {
        const point = offset + index;
        const segment = segments.find(value => value.from <= point && point < value.to);
        range.setStart(segment.node, point - segment.from);
        range.setEnd(segment.node, point - segment.from + 1);
        const rect = range.getBoundingClientRect();
        if (rect.x > canvas.left + 1 && rect.x < canvas.right - 2 && rect.y > canvas.top && rect.bottom < canvas.bottom) {
          const x = Math.round((rect.x - canvas.left) * sx), y = Math.round((rect.y + rect.height / 2 - canvas.top) * sy);
          const row = ctx.getImageData(Math.max(0, x - 2), y, 7, 1).data;
          if ([...row].some((alpha, i) => i % 4 === 3 && alpha >= 25)) matched++;
          samples++;
        }
      }
      column += line[index] === '\t' ? tab - column % tab : 1;
    }
    offset += line.length + 1;
  }
  return {kind:'light', guides:samples, matched, scroll:[input.scrollLeft,input.scrollTop],
    mirrored:[pre.scrollLeft,pre.scrollTop,numbers.scrollTop],
    rectDelta:[canvas.left-bounds.left,canvas.top-bounds.top,canvas.width-bounds.width,canvas.height-bounds.height],
    backingDelta:[marks.width-Math.ceil(bounds.width*devicePixelRatio),marks.height-Math.ceil(bounds.height*devicePixelRatio)],
    text:input.value};
})()`;
const layout = `(() => {
  const q = selector => document.querySelector(selector);
  const rect = selector => q(selector).getBoundingClientRect();
  return {visibleTop:visualViewport.offsetTop, ratio:visualViewport.scale*devicePixelRatio,
    keyboard:document.documentElement.classList.contains('editor-ime-visible'),
    symbolBottom:rect('.pro-symbols').bottom, symbolScroll:q('.pro-symbols').scrollLeft,
    status:q('.pro-status').hidden, resize:q('.pro-resize').hidden, closed:q('.pro-panel-content').hidden,
    bars:rect('.pro-bottom').height, tabs:rect('.pro-panels').height,
    editor:rect('.pro-editor').height,
    dark:document.documentElement.classList.contains('dark')};
})()`;

async function point(c, selector, x = .5, y = .5) {
  return c.evalJS(`(() => {
    const r=document.querySelector(${js(selector)}).getBoundingClientRect();
    const v=visualViewport, m=devicePixelRatio*v.scale;
    return [(r.x+r.width*${x}-v.offsetLeft)*m,(r.y+r.height*${y}-v.offsetTop)*m];
  })()`);
}
async function tap(c, selector, x, y) {
  device.tap(...await point(c,selector,x,y));
  await device.wait(330);
}
async function swipe(c, selector, from, to) {
  const start = await point(c,selector,...from);
  const end = await point(c,selector,...to);
  device.swipe(...start,...end,450);
  await device.wait(450);
}
function nativeImeEdge() {
  const input = device.device('shell','dumpsys','window','displays');
  const source = input.split(/\r?\n/).find(line => /type=ime .*visible=true|type=ITYPE_IME .*visible=true/.test(line));
  const frame = source?.match(/\bframe=\[\d+,(\d+)\]\[\d+,\d+\]/);
  assert.ok(frame,'A bottom-docked native keyboard must be visible');
  return +frame[1];
}
async function check(c, expanded) {
  const state = await c.evalJS(layout);
  const edge = (state.symbolBottom-state.visibleTop)*state.ratio;
  assert.ok(state.keyboard && state.status && state.resize);
  assert.equal(state.closed,!expanded);
  assert.ok(Math.abs(edge-nativeImeEdge()) <= 4, JSON.stringify(state));
  if (!expanded) assert.ok(Math.abs(state.bars-state.tabs-1)<1,JSON.stringify(state));
  const guides = await c.evalJS(guideMetrics);
  assert.equal(guides.text,source);
  delete guides.text;
  assert.ok(guides.guides >= 2,JSON.stringify(guides));
  if (guides.kind === 'light') {
    assert.equal(guides.matched,guides.guides,JSON.stringify(guides));
    assert.ok(guides.rectDelta.every(value=>Math.abs(value)<.1),JSON.stringify(guides));
    assert.ok(guides.backingDelta.every(value=>value===0),JSON.stringify(guides));
    assert.deepEqual(guides.mirrored,[...guides.scroll,guides.scroll[1]]);
  }
  return {state,guides};
}
async function layoutCase(c, kind, dark) {
  await c.evalJS('document.activeElement.blur()');
  await c.evalJS('applyTheme(' + js(dark) + ')');
  await device.wait(330);
  const field = kind === 'light' ? '.pro-light-editor textarea' : '.cm-scroller';
  await tap(c,field,.39,.13);
  await c.until(ime,12000);
  await device.wait(320);
  await c.evalJS('document.querySelector(".pro-symbols").scrollLeft=0');
  const closed = await check(c,false);
  assert.equal(closed.state.dark,dark);
  await swipe(c,'.pro-symbols',[.53,.55],[.53,-4.7]);
  const verticalSymbols = await check(c,false);
  await swipe(c,'.pro-panels',[.67,.55],[.67,-5]);
  const verticalTerminal = await check(c,false);
  assert.equal(verticalSymbols.state.editor,closed.state.editor);
  assert.equal(verticalTerminal.state.editor,closed.state.editor);
  await swipe(c,'.pro-symbols',[.86,.48],[.16,.48]);
  const horizontalSymbols = await check(c,false);
  assert.ok(horizontalSymbols.state.symbolScroll>closed.state.symbolScroll);
  await tap(c,'[data-panel=output]');
  assert.equal(await c.evalJS(panel),true);
  await tap(c,'[data-ide=collapse]');
  await c.until('!' + panel);
  const open = await check(c,true);
  assert.ok(Math.abs(closed.state.editor-open.state.editor-(open.state.bars-closed.state.bars)) < 1);
  await swipe(c,'.pro-editor',[.86,.52],[.34,.52]);
  await swipe(c,'.pro-editor',[.55,.75],[.55,.27]);
  const scrolled = await check(c,true);
  assert.ok(scrolled.guides.scroll[0]>0 && scrolled.guides.scroll[1]>0,JSON.stringify(scrolled.guides));
  await tap(c,'[data-ide=collapse]');
  const restored = await check(c,false);
  assert.equal(restored.state.editor,closed.state.editor);
  device.screenshot('092-layout-' + kind + (dark ? '-dark' : '-light') + '.png');
  device.key(4);
  await c.until('!' + ime);
  await device.wait(360);
  return {closed,verticalSymbols,verticalTerminal,horizontalSymbols,open,scrolled,restored};
}

(async()=>{
  device.restart();
  const c=await device.attach(ready);
  console.log('WebView ready');
  const result={};
  try {
    const project=await seed(c,'Dock-'+Date.now().toString(36),'main.js',{'main.js':source});
    await c.evalJS('IDEState.savePreferences({...IDEState.defaults,engine:"light",indentGuides:true,activeLine:false,matchBrackets:false,autocomplete:false,autosave:false})');
    await c.evalJS('Nav.tab("shelf")');
    await c.until('!!document.querySelector("[data-act=projects]")');
    await tap(c,'[data-act=projects]');
    const projectSelector='[data-project-id="' + project.id + '"]';
    await c.until('!!document.querySelector(' + js(projectSelector) + ')');
    await tap(c,projectSelector);
    await c.until('!!document.querySelector(".pro-light-editor textarea")');
    await device.wait(420);
    const kinds=process.env.XJ_IDE_ENGINE ? [process.env.XJ_IDE_ENGINE] : ['light','cm6'];
    for (const kind of kinds) {
      assert.ok(kind === 'light' || kind === 'cm6');
      if (kind==='cm6') {
        await tap(c,'.pro-status [data-ide=settings]');
        await c.until('!!document.querySelector(".pro-form-fields")');
        await c.evalJS('(()=>{const form=document.querySelector(".pro-form-fields");form.elements.engine.value="cm6";form.requestSubmit()})()');
        await c.until('!!document.querySelector(".cm-content")');
      }
      const themes=process.env.XJ_LAYOUT_THEME ? [process.env.XJ_LAYOUT_THEME === 'dark'] : [false,true];
      for (const dark of themes) {
        await c.evalJS('document.querySelector(".pro-light-editor textarea, .cm-scroller")?.scrollTo(0,0)');
        const key=kind+(dark?'-dark':'-light');
        result[key]=await layoutCase(c,kind,dark);
        device.save('0.9.12-ide-dock-' + key + '.json',result[key]);
        console.log('PASS',key);
      }
    }
  } finally { c.close(); }
})().catch(error=>{console.error(error);process.exitCode=1});
