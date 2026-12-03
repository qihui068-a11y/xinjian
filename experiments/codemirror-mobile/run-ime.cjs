'use strict';
const assert = require('node:assert/strict');
const d = require('./android.cjs');
const letters = {n:[756,1698], i:[811,1407], h:[648,1548], a:[108,1548], o:[917,1407],
  b:[648,1698], comma:[215,1848], period:[864,1848], erase:[1003,1698],
  globe:[324,1848], first:[82,1309], second:[250,1309]};
const imeShown = c => c.evalJS('cmLab.metrics().viewport < cmLab.metrics().height - 100');
const equals = (c, text) => c.evalJS('cmLab.equals(' + JSON.stringify(text) + ')');

async function type(...names) {
  for (const name of names) {
    d.tap(...letters[name]);
    await d.wait(150);
  }
}
async function hide(c) {
  if (await imeShown(c)) {
    d.key(4);
    await c.until('cmLab.metrics().viewport >= cmLab.metrics().height - 40');
  }
}
async function open(c, engine, fixture = 'empty') {
  await hide(c);
  await c.evalJS('cmLab.fixture(' + JSON.stringify(fixture) + '); cmLab.clear()');
  const field = engine === 'textarea' ? '#native-control' : '.cm-line';
  const [left, top,, bottom] = await c.bounds(field);
  d.tap(left + 45, top + Math.min((bottom-top)/2, 17));
  await c.until('cmLab.metrics().active && cmLab.metrics().viewport < cmLab.metrics().height - 100');
  // Android reports insets before the keyboard finishes its entrance animation.
  await d.wait(830);
}
function recognized(trace) {
  function count(type) {
    const events = trace.filter(item => item.type === type);
    return {total: events.length, trusted: events.filter(event => event.trusted).length,
      scopes: [...new Set(events.flatMap(event => event.scopes))]};
  }
  return {start: count('compositionstart'), update: count('compositionupdate'), end: count('compositionend'),
    composingTransactions: trace.filter(item => item.type === 'transaction' && item.userEvent?.startsWith('input.type.compose')).length};
}
async function result(c, extra = {}) {
  const trace = await c.evalJS('cmLab.trace()');
  assert.ok(trace.every(item => !Object.hasOwn(item, 'data') && !Object.hasOwn(item, 'text') && !Object.hasOwn(item, 'value')));
  return { ...extra, current: await c.evalJS('cmLab.metrics()'), events: recognized(trace),
    jsDispatches: await c.evalJS('window.__cmLabCompositionDispatches'), trace };
}
async function mixed(c, engine) {
  await open(c, engine);
  await type('n','i');
  const first = await equals(c, 'ni');
  await type('erase');
  const backspace = await equals(c, 'n');
  await type('i','h','a','o');
  const preedit = await equals(c, 'ni hao');
  if (engine === 'cm6') d.screenshot('03-cn-preedit.png');
  await type('first');
  const candidate = await equals(c, '你好');
  if (engine === 'cm6') d.screenshot('04-cn-commit.png');
  await type('n','i','h','a','o','first');
  const consecutive = await equals(c, '你好你好');
  await type('period');
  const punctuation = await equals(c, '你好你好。');
  await type('globe','a','b');
  const mixedText = await equals(c, '你好你好。ab');
  await type('globe');
  await c.click('#blur');
  await d.wait(260);
  const afterBlur = await equals(c, '你好你好。ab');
  return result(c, {first, backspace, preedit, candidate, consecutive, punctuation, mixedText, afterBlur});
}
async function history(c) {
  await open(c, 'cm6');
  await type('n','i','h','a','o','first');
  const before = await equals(c, '你好');
  const selected = await c.evalJS('cmLab.metrics()');
  await c.click('#undo');
  await d.wait(200);
  const immediateUndo = await equals(c, '');
  const undoDeferred = (await c.evalJS('document.querySelector("#status").textContent')).includes('先选词');
  if (!immediateUndo) {
    await c.click('#blur');
    await d.wait(280);
    await c.click('#undo');
  }
  const afterUndo = await equals(c, '');
  const undoCursor = await c.evalJS('cmLab.metrics().head');
  await c.click('#redo');
  const afterRedo = await equals(c, '你好');
  const redoCursor = await c.evalJS('cmLab.metrics().head');
  return result(c, {before, selected, immediateUndo, undoDeferred, afterUndo, undoCursor, afterRedo, redoCursor});
}
async function removal(c, engine) {
  await open(c, engine);
  await type('n','i','h','a','o','first');
  const committed = await equals(c,'你好');
  await type('erase');
  const firstErased = await equals(c,'你'), firstRetained = await equals(c,'你好');
  if (!firstErased) await type('erase');
  return result(c, {committed, firstErased, firstRetained, erased: await equals(c,'你')});
}
async function alternate(c) {
  await open(c, 'cm6');
  await type('n','i','h','a','o');
  d.screenshot('06-alternate-candidates.png');
  const composing = await equals(c,'ni hao');
  await type('second');
  const patterns = ['👋', '拟好', '泥好', '你号'];
  const alternatives = await Promise.all(patterns.map(text => equals(c,text)));
  return result(c, {composing, alternativeSelected: alternatives.some(Boolean)});
}
async function copyChinese(c) {
  await open(c, 'cm6');
  await type('n','i','h','a','o','first');
  const before = await equals(c,'你好');
  const [x,y] = await c.evalJS('(()=>{const n=document.querySelector(".cm-line").firstChild;if (!n) return []; ' +
    'const range=document.createRange();range.selectNodeContents(n);const rect=range.getBoundingClientRect();' +
    'return [(rect.left+rect.right)/2,(rect.top+rect.bottom)/2].map(v=>Math.round(v*devicePixelRatio));})()');
  d.swipe(x,y,x,y,840);
  await d.wait(570);
  let selected = await c.evalJS('cmLab.selectionEquals("你好")');
  if (!selected && d.nativeMenu('全选')) {
    await d.wait(270);
    selected = await c.evalJS('cmLab.selectionEquals("你好")');
  }
  const copied = selected && d.nativeMenu('复制');
  if (copied) {
    await c.evalJS('cmLab.fixture("empty")');
    const [left,top,,bottom] = await c.bounds('.cm-line');
    d.swipe(left+25,(top+bottom)/2,left+25,(top+bottom)/2,830);
    await d.wait(350);
  }
  const pasted = copied && d.nativeMenu('粘贴');
  return result(c, {before, selected, copied, pasted, exact: pasted && await equals(c,'你好')});
}
async function switching(c) {
  await open(c, 'cm6');
  await type('n','i');
  const pending = await equals(c, 'ni');
  await c.click('#fileB');
  const rejectedActive = await c.evalJS('cmLab.metrics().file === 0') && await equals(c, 'ni');
  await type('h','a','o','first','period');
  await c.click('#blur');
  await d.wait(340);
  const committedBeforeSwitch = await equals(c, '你好。');
  await c.click('#fileB');
  const openedDifferentFile = await c.evalJS('cmLab.metrics().file === 1') &&
    await equals(c, '// 测试目录下的同名文件\nconst testOnly = 2;\n');
  if (openedDifferentFile) await c.click('#fileA');
  return result(c, {pending, rejectedActive, committedBeforeSwitch, openedDifferentFile,
    originalRetained: await equals(c, '你好。')});
}
async function background(c) {
  await open(c, 'cm6');
  await type('n','i');
  const before = await c.evalJS('cmLab.metrics()');
  d.key(3);
  await d.wait(670);
  d.ready();
  await d.wait(380);
  const after = await c.evalJS('cmLab.metrics()');
  return result(c, {before, after, pendingRetained: await equals(c,'ni'),
    noExtraText: await equals(c,'ni') || await equals(c,'') || await equals(c,'你')});
}
async function focusTransfer(c) {
  await open(c, 'cm6');
  await type('n','i');
  const before = await c.evalJS('cmLab.metrics()');
  const preedit = await equals(c,'ni');
  const caretVisible = await c.evalJS('(()=>{const s=document.getSelection();const r=s.rangeCount&&s.getRangeAt(0).getBoundingClientRect();' +
    'const tools=document.querySelector("#tools").getBoundingClientRect();return !!r&&r.bottom<=tools.top+1&&tools.bottom<=document.body.clientHeight;})()');
  await c.click('#blur');
  await d.wait(350);
  const lostFocus = !(await c.evalJS('cmLab.metrics().active'));
  await hide(c);
  const after = await c.evalJS('cmLab.metrics()');
  const noDuplicate = await equals(c,'ni') || await equals(c,'') || await equals(c,'你');
  return result(c,{before,after,preedit,caretVisible,lostFocus,keyboardRestored:!(await imeShown(c)),noDuplicate});
}
async function main() {
  assert.match(d.device('shell','settings','get','secure','default_input_method'), /^org\.fcitx\.fcitx5\.android\//);
  const modes = process.argv.slice(2);
  const selected = modes.length ? modes : ['cm6', 'textarea'];
  const only = new Set((process.env.XJ_IME_CASES || '').split(',').filter(Boolean));
  const label = process.env.XJ_IME_LABEL || '';
  assert.match(label, /^[a-z0-9-]*$/);
  for (const engine of selected) {
    console.log(d.restart().split('\n').find(line => line.includes('LaunchState')));
    const c = await d.attach();
    const evidence = {engine, offline: await c.evalJS('!navigator.onLine'), cases: {}};
    try {
      // Observe whether any JS calls dispatchEvent during the native run without sending events.
      await c.evalJS('(()=>{const dispatch=EventTarget.prototype.dispatchEvent;' +
        'window.__cmLabCompositionDispatches=0;' +
        'EventTarget.prototype.dispatchEvent=function(event){if(event.type==="compositionend")window.__cmLabCompositionDispatches++;' +
        'return Reflect.apply(dispatch,this,[event]);};})()');
      const device = await c.evalJS('[innerWidth*devicePixelRatio,innerHeight*devicePixelRatio].map(Math.round)');
      assert.ok(Math.abs(device[0]-1080)<4 && Math.abs(device[1]-1920)<4, device.toString());
      if (engine === 'textarea') await c.click('#control');
      await c.click('#trace');
      await c.until('document.querySelector("#trace").checked');
      const scenarios = {mixed: () => mixed(c, engine), removal: () => removal(c, engine)};
      if (engine === 'cm6') Object.assign(scenarios, {history: () => history(c), alternate: () => alternate(c),
        switchFile: () => switching(c), background: () => background(c), focusTransfer: () => focusTransfer(c),
        clipboard: () => copyChinese(c)});
      for (const [name, execute] of Object.entries(scenarios)) {
        if (only.size && !only.has(name)) continue;
        await c.evalJS('window.__cmLabCompositionDispatches=0');
        const stop = engine === 'cm6' && name === 'mixed' && process.env.XJ_IME_RECORD ? d.record('08-android-ime.mp4') : null;
        if (stop) await d.wait(660);
        try { evidence.cases[name] = await execute(); }
        catch (error) { evidence.cases[name] = await result(c, { error: String(error).slice(0, 200) }); }
        finally { if (stop) await stop(); }
        const {trace, ...summary} = evidence.cases[name];
        console.log(engine, name, JSON.stringify(summary));
        d.save('android-ime-' + engine + (label ? '-' + label : '') + '.json', evidence);
      }
    } finally { c.close(); }
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
