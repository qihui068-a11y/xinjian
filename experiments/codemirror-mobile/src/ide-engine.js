import { Compartment, EditorSelection, EditorState, Transaction } from '@codemirror/state';
import { EditorView, highlightActiveLine, keymap } from '@codemirror/view';
import { defaultKeymap, history, historyKeymap, indentWithTab, insertNewline, redo, undo } from '@codemirror/commands';
import { bracketMatching, defaultHighlightStyle, foldGutter, foldKeymap, indentUnit, syntaxHighlighting } from '@codemirror/language';
import { javascript } from '@codemirror/lang-javascript';
import { mobileSelection } from './mobile-selection.js';

function mount(host, file, notify, settings) {
  const cached = file.cmState;
  const slots = cached ? cached.slots : {
    language: new Compartment(), display: new Compartment(), readOnly: new Compartment(), changes: new Compartment()
  };
  const {language, display, readOnly, changes} = slots;
  const grammar = ext => /^(js|mjs|cjs|javascript|jsx)$/.test(ext) ? javascript({jsx: ext === 'jsx'}) : [];
  const appearance = prefs => [
    prefs.wrap ? EditorView.lineWrapping : [],
    prefs.matchBrackets ? bracketMatching() : [],
    prefs.folding ? foldGutter() : [],
    prefs.activeLine ? highlightActiveLine() : [],
    EditorState.tabSize.of(prefs.tabSize),
    indentUnit.of(prefs.useTabs ? '\t' : ' '.repeat(prefs.tabSize)),
    prefs.indent ? [] : keymap.of([{key:'Enter', run:insertNewline}]),
    prefs.closeBrackets ? EditorView.inputHandler.of((view, from, to, value) => {
      if (view.composing || value.length !== 1) return false;
      const [left,right] = window.EditorTools.parts(value);
      if (!right) return false;
      const chosen = view.state.sliceDoc(from,to);
      view.dispatch({changes:{from,to,insert:left + chosen + right},
        selection:{anchor:from + left.length + chosen.length}, userEvent:'input.type'});
      return true;
    }) : [],
    EditorView.theme({
      '&': {height: '100%', fontSize: prefs.fontSize + 'px', color: 'var(--fg)', backgroundColor: 'var(--bg)'},
      '.cm-content': {fontFamily: prefs.font === 'system' ? 'system-ui,sans-serif' : 'monospace', lineHeight: String(prefs.lineHeight)},
      '.cm-gutters': {backgroundColor: 'var(--bg)', color: 'var(--fg-2)', borderColor: 'var(--sep)'},
      '.cm-activeLine': {backgroundColor: 'var(--group)'},
      '.cm-lineNumbers': {display: prefs.lineNumbers ? '' : 'none', userSelect: 'none'}
    })
  ];
  const doNotify = EditorView.updateListener.of(update => { if (update.docChanged) notify(!update.view.composing); });
  const notifyEnd = EditorView.domEventObservers({
    compositionend(_event, view) { queueMicrotask(() => { if (view.dom.isConnected) notify(true); }); }
  });
  function clamp(value, text) { return Math.max(0, Math.min(text.length, Number.isSafeInteger(value) ? value : 0)); }
  const selection = file.selection || {};
  // A state may keep undo history for this file. Reconfigure callbacks each time a view is mounted.
  let state = cached && cached.state;
  if (!state || state.doc.toString() !== file.text) {
    state = EditorState.create({
      doc: file.text, selection: {anchor: clamp(selection.anchor, file.text), head: clamp(selection.head, file.text)},
      extensions: [
        history(), mobileSelection(message => host.dispatchEvent(new CustomEvent('xj:editor-notice', {detail: message, bubbles: true}))),
        keymap.of([indentWithTab, ...defaultKeymap, ...historyKeymap, ...foldKeymap]),
        syntaxHighlighting(defaultHighlightStyle, {fallback: true}),
        EditorView.contentAttributes.of({'aria-label': '工程 CodeMirror 编辑区', spellcheck: 'false'}),
        readOnly.of([]), language.of(grammar(file.language)), display.of(appearance(settings)), changes.of([doNotify, notifyEnd])
      ]
    });
  } else {
    state = state.update({effects: [display.reconfigure(appearance(settings)), language.reconfigure(grammar(file.language)),
      readOnly.reconfigure([]), changes.reconfigure([doNotify, notifyEnd])]}).state;
  }
  const view = new EditorView({parent: host, state});
  const scroller = view.scrollDOM;
  if (file.scroll) scroller.scrollTo(file.scroll.left, file.scroll.top);

  function setSelection(anchor, head) {
    const length = view.state.doc.length;
    const offset = value => Math.min(length, Math.max(0, Number.isSafeInteger(value) ? value : 0));
    view.dispatch({selection: EditorSelection.single(offset(anchor), offset(head)),
      annotations: Transaction.addToHistory.of(false)});
  }
  function replace(text, from, to, caret) {
    if (view.composing || view.state.readOnly) return false;
    const range = view.state.selection.main;
    const start = from == null ? range.from : from, end = to == null ? range.to : to;
    view.dispatch({changes: {from: start, to: end, insert: text},
      selection: {anchor: caret == null ? start + text.length : caret}, scrollIntoView: true, userEvent: 'input'});
    return true;
  }
  return {
    kind: 'cm6',
    getText: () => view.state.doc.toString(),
    setText: value => replace(String(value), 0, view.state.doc.length),
    getSelection: () => ({anchor: view.state.selection.main.anchor, head: view.state.selection.main.head}),
    setSelection, replace,
    focus: () => view.focus(), blur: () => view.contentDOM.blur(),
    getScroll: () => ({left: scroller.scrollLeft, top: scroller.scrollTop}),
    setScroll: scroll => scroller.scrollTo(scroll.left, scroll.top),
    setLanguage: ext => view.dispatch({effects: language.reconfigure(grammar(ext))}),
    setTheme: () => view.requestMeasure(),
    configure: prefs => view.dispatch({effects: display.reconfigure(appearance(prefs))}),
    setReadOnly: value => view.dispatch({effects: readOnly.reconfigure([EditorState.readOnly.of(value), EditorView.editable.of(!value)])}),
    isComposing: () => view.composing,
    reveal: offset => { setSelection(offset, offset); view.dispatch({effects: EditorView.scrollIntoView(offset, {y: 'center'})}); },
    undo: () => !view.composing && undo(view), redo: () => !view.composing && redo(view),
    snapshot: () => ({text: view.state.doc.toString(), cmState: {state: view.state, slots},
      selection: {anchor: view.state.selection.main.anchor, head: view.state.selection.main.head},
      scroll: {left: scroller.scrollLeft, top: scroller.scrollTop}}),
    destroy: () => view.destroy()
  };
}
window.XJCodeMirror = {mount};
