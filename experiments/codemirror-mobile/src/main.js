import { Compartment, EditorState } from '@codemirror/state';
import { EditorView, highlightActiveLine, keymap } from '@codemirror/view';
import { defaultKeymap, history, historyKeymap, redo, redoDepth, undo, undoDepth } from '@codemirror/commands';
import { bracketMatching, foldGutter, foldKeymap, HighlightStyle, syntaxHighlighting } from '@codemirror/language';
import { javascript } from '@codemirror/lang-javascript';
import { tags } from '@lezer/highlight';
import { inputTrace } from './input-trace.js';
import { mobileClipboard, mobileLineNumbers } from './mobile-selection.js';

const started = performance.now();
const host = document.querySelector('#host');
const status = document.querySelector('#status');
const native = document.createElement('textarea');
native.id = 'native-control';
native.hidden = true;
native.setAttribute('aria-label', '原生输入对照');
native.setAttribute('wrap', 'off');
native.setAttribute('spellcheck', 'false');
host.append(native);

const names = ['src/main.js', 'tests/main.js'];
const fileTabs = [document.querySelector('#fileA'), document.querySelector('#fileB')];
const theme = new Compartment();
const storage = new Map();
let activeFile = 0;
let nativeMode = false;
let nativeComposing = false;
let dark = false;
let nativeHeight = 0;
let view;
let startup;
let keyboardUpdates = 0;
const themeFor = mode => EditorView.theme({
  '&': {backgroundColor: 'var(--background)', color: 'var(--foreground)'},
  '.cm-content': {fontSize: '15px', lineHeight: '22px', caretColor: 'var(--foreground)'},
  '.cm-gutters': {backgroundColor: 'var(--background)', color: mode ? '#aaa' : '#616161', borderColor: 'var(--line)'},
  '.cm-activeLine': {backgroundColor: mode ? '#121212' : '#f5f5f5'}
}, {dark: mode});
const syntax = HighlightStyle.define([
  {tag: [tags.keyword, tags.operatorKeyword], color: 'var(--keyword)'},
  {tag: tags.string, color: 'var(--string)'},
  {tag: [tags.number, tags.bool], color: 'var(--number)'},
  {tag: tags.comment, color: 'var(--comment)'}
]);

function identify(target) {
  if (target === native) return 'textarea';
  if (target instanceof Node && view?.dom.contains(target)) return 'cm6';
  return null;
}

function snapshot(engine) {
  const target = engine || (nativeMode ? 'textarea' : 'cm6');
  if (target === 'textarea') {
    return {file: null, length: native.value.length, anchor: native.selectionStart, head: native.selectionEnd,
      composing: nativeComposing, active: native === document.activeElement, domMatches: true};
  }
  if (!view) return {};
  const {doc, selection} = view.state;
  const ranges = view.visibleRanges;
  const full = ranges.length === 1 && ranges[0].from === 0 && ranges[0].to === doc.length;
  const rendered = full ? Array.from(view.contentDOM.querySelectorAll('.cm-line'), line => line.textContent).join('\n') : null;
  const browserSelection = document.getSelection();
  let domHead = null;
  if (browserSelection?.focusNode && view.contentDOM.contains(browserSelection.focusNode)) {
    try { domHead = view.posAtDOM(browserSelection.focusNode, browserSelection.focusOffset); } catch {}
  }
  return {file: activeFile, length: doc.length, anchor: selection.main.anchor, head: selection.main.head,
    domLength: rendered?.length ?? null, domMatches: rendered == null ? null : rendered === doc.toString(),
    domHead, composing: view.composing, compositionStarted: view.compositionStarted, active: view.hasFocus,
    undo: undoDepth(view.state), redo: redoDepth(view.state)};
}
const trace = inputTrace(host, identify, snapshot);
function clipboardNotice(message) {
  status.value = message;
  trace.checkpoint('clipboard-limit');
}
const extensions = [
  mobileClipboard(clipboardNotice), mobileLineNumbers(), history(), javascript(), syntaxHighlighting(syntax),
  highlightActiveLine(), bracketMatching(), foldGutter(), keymap.of([...defaultKeymap, ...historyKeymap, ...foldKeymap]),
  EditorView.contentAttributes.of({'aria-label': 'CodeMirror 实验编辑区', spellcheck: 'false'}),
  theme.of(themeFor(false)), EditorView.updateListener.of(update => trace.transaction(update))
];

function newState(doc) {
  const state = EditorState.create({doc, extensions});
  return dark ? state.update({effects: theme.reconfigure(themeFor(true))}).state : state;
}
function sample(lines) {
  const code = ['// ', '// 触屏选择示例 甲乙丙丁', 'const scrollTarget = 1;'];
  for (let line = code.length; line < lines; line++) {
    code.push(line % 11 === 0 ? 'const longer' + line + ' = "' + 'relativePath/'.repeat(18) + 'file.js";' :
      'const value' + line + ' = ' + line + '; // fixture');
  }
  return code.join('\n');
}
const initial = sample(1000);
view = new EditorView({parent: host, state: newState(initial)});
storage.set(names[1], {state: newState('// 测试目录下的同名文件\nconst testOnly = 2;\n'), scroll: [0, 0]});
function fit() {
  const viewport = visualViewport?.height || innerHeight;
  document.body.style.setProperty('--editor-viewport', Math.min(viewport, nativeHeight || viewport) + 'px');
  view?.requestMeasure();
}
window.__xjKeyboardViewport = (height, visible) => {
  nativeHeight = visible ? height / devicePixelRatio : 0;
  keyboardUpdates++;
  fit();
};
visualViewport?.addEventListener('resize', fit);
window.addEventListener('resize', fit);
fit();
const paint = () => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
paint().then(() => { startup = Math.round(performance.now() - started); });

function deferWhileComposing() {
  if (!(nativeMode ? nativeComposing : view.composing)) return false;
  status.value = '请先选词或结束输入';
  trace.checkpoint('operation-deferred');
  return true;
}
function switchFile(index) {
  if (nativeMode || index === activeFile || deferWhileComposing()) return false;
  const previous = [view.scrollDOM.scrollLeft, view.scrollDOM.scrollTop];
  storage.set(names[activeFile], {state: view.state, scroll: previous});
  activeFile = index;
  const cached = storage.get(names[index]);
  view.setState(cached.state.update({effects: theme.reconfigure(themeFor(dark))}).state);
  view.scrollDOM.scrollTo(...cached.scroll);
  fileTabs.forEach((item, i) => item.setAttribute('aria-pressed', String(i === index)));
  status.value = '已打开 ' + names[index];
  trace.checkpoint('file-switch');
  return true;
}
function setNative(on) {
  if (deferWhileComposing()) return false;
  if (on === nativeMode) return true;
  if (on) view.contentDOM.blur();
  else native.blur();
  nativeMode = on;
  view.dom.hidden = on;
  native.hidden = !on;
  document.querySelector('#control').setAttribute('aria-pressed', String(on));
  fileTabs.forEach(button => { button.disabled = on; });
  status.value = on ? '原生 textarea 输入对照' : '已打开 ' + names[activeFile];
  fit();
  trace.checkpoint('control-switch');
  return true;
}
function reset(doc) {
  if (nativeMode) {
    native.value = doc;
    native.setSelectionRange(0, 0);
    native.scrollTo(0, 0);
  } else {
    view.setState(newState(doc));
    view.scrollDOM.scrollTo(0, 0);
  }
}
function setColor(mode) {
  dark = mode;
  document.documentElement.dataset.theme = mode ? 'dark' : 'light';
  const button = document.querySelector('#theme');
  button.textContent = mode ? '白色' : '黑色';
  button.setAttribute('aria-pressed', String(mode));
  view.dispatch({effects: theme.reconfigure(themeFor(mode))});
}
native.addEventListener('compositionstart', () => { nativeComposing = true; });
native.addEventListener('compositionend', () => { nativeComposing = false; });
document.querySelector('#trace').addEventListener('change', event => trace.enable(event.target.checked));
document.querySelector('#theme').onclick = () => setColor(!dark);
document.querySelector('#control').onclick = () => setNative(!nativeMode);
document.querySelector('#blur').onclick = () => {
  (nativeMode ? native : view.contentDOM).blur();
  trace.checkpoint('blur-action');
};
for (const button of [...fileTabs, ...document.querySelectorAll('#tools button')]) {
  // A command button should not take focus away from an active composition.
  // The editor surface itself keeps its native pointer and text-selection behavior.
  button.addEventListener('pointerdown', event => event.preventDefault());
}
fileTabs.forEach((button, index) => { button.onclick = () => switchFile(index); });
document.querySelector('#undo').onclick = () => { if (!nativeMode && !deferWhileComposing()) undo(view); };
document.querySelector('#redo').onclick = () => { if (!nativeMode && !deferWhileComposing()) redo(view); };
for (const button of document.querySelectorAll('[data-insert]')) {
  button.onclick = () => {
    if (nativeMode || deferWhileComposing()) return;
    const value = button.dataset.insert;
    view.dispatch(view.state.replaceSelection(value), {userEvent: 'input'});
    view.focus();
  };
}

window.cmLab = {
  metrics: () => ({startup, keyboardUpdates, viewport: document.body.clientHeight, height: innerHeight, ...snapshot()}),
  trace: trace.read,
  clear: trace.clear,
  // The debug tests compare synthetic strings in the page. Diagnostics never return document text.
  equals: expected => (nativeMode ? native.value : view.state.doc.toString()) === expected,
  selectionEquals: expected => nativeMode ? native.value.slice(native.selectionStart, native.selectionEnd) === expected :
    view.state.sliceDoc(view.state.selection.main.from, view.state.selection.main.to) === expected,
  sampleSelected(lines) {
    const {doc, selection: {main}} = view.state;
    return main.from === 0 && main.to === doc.length && doc.toString() === sample(lines);
  },
  fixture(which) {
    const fixtures = {
      empty: '', word: sample(45), code: initial,
      clipboard: '// 你好，世界\nconst mixed变量 = "中文<&> {}";\n  return mixed变量;\n// 最后一行终'
    };
    if (!Object.hasOwn(fixtures, which)) throw new Error('Unknown test fixture');
    reset(fixtures[which]);
  },
  async load(lines) {
    const text = sample(lines);
    const start = performance.now();
    reset(text);
    await paint();
    return {lines, length: text.length, exact: view.state.doc.toString() === text, ms: Math.round(performance.now() - start)};
  },
  scroll: () => [view.scrollDOM.scrollLeft, view.scrollDOM.scrollTop],
  cacheSamples() {
    for (let i = 1; i <= 9; i++) {
      storage.set('sample-' + i, {state: newState(initial + '\n// ' + i), scroll: [0, 0]});
    }
    return [...storage.keys()].filter(key => key.startsWith('sample-')).length + 1;
  },
  closeSamples() {
    for (const key of storage.keys()) if (key.startsWith('sample-')) storage.delete(key);
    return 1;
  },
  destroy() {
    trace.enable(false);
    view.destroy();
    view = null;
    storage.clear();
    visualViewport?.removeEventListener('resize', fit);
    window.removeEventListener('resize', fit);
    delete window.__xjKeyboardViewport;
  }
};
