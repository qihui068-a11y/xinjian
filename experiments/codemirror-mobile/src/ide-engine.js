import { Compartment, EditorSelection, EditorState, StateEffect, StateField, Transaction } from '@codemirror/state';
import { Decoration, EditorView, ViewPlugin, highlightActiveLine, keymap } from '@codemirror/view';
import { defaultKeymap, history, historyKeymap, indentWithTab, insertNewline, redo, undo } from '@codemirror/commands';
import { bracketMatching, defaultHighlightStyle, foldGutter, foldKeymap, indentUnit, syntaxHighlighting } from '@codemirror/language';
import { autocompletion, closeCompletion } from '@codemirror/autocomplete';
import { javascript } from '@codemirror/lang-javascript';
import { mobileSelection } from './mobile-selection.js';

const issueEffect = StateEffect.define();
const issueLine = StateField.define({
  create: () => Decoration.none,
  update: (current, tx) => {
    if (tx.docChanged) current = Decoration.none;
    for (const effect of tx.effects) if (effect.is(issueEffect)) {
      current = Decoration.set([Decoration.line({class:'cm-xj-issue'}).range(effect.value)]);
    }
    return current;
  },
  provide: field => EditorView.decorations.from(field)
});

const indentGuides = ViewPlugin.fromClass(class {
  constructor(view) { this.updateGuides(view); }
  update(update) {
    if (update.docChanged || update.viewportChanged) this.updateGuides(update.view);
  }
  updateGuides(view) {
    const marks = [], style = Decoration.mark({class:'cm-xj-indent'});
    let last = -1;
    for (const span of view.visibleRanges) {
      for (let line = view.state.doc.lineAt(span.from); line.from <= span.to; line = view.state.doc.line(line.number + 1)) {
        if (line.from > last) {
          const prefix = /^[\t ]+/.exec(line.text);
          if (prefix) marks.push(style.range(line.from, line.from + prefix[0].length));
          last = line.from;
        }
        if (line.number === view.state.doc.lines) break;
      }
    }
    this.decorations = Decoration.set(marks);
  }
}, {decorations: plugin => plugin.decorations});

function mount(host, file, notify, settings) {
  const cached = file.cmState;
  const slots = cached ? cached.slots : {
    language: new Compartment(), display: new Compartment(), readOnly: new Compartment(), changes: new Compartment()
  };
  const {language, display, readOnly, changes} = slots;
  const grammar = ext => /^(js|mjs|cjs|javascript|jsx)$/.test(ext) ? javascript({jsx: ext === 'jsx'}) : [];
  function complete(context) {
    if (context.view?.composing || context.state.doc.length > 128 * 1024) return null;
    const source = context.state.doc.toString();
    const mirror = document.createElement('pre');
    mirror.innerHTML = window.HL.highlight(source, file.language);
    const result = window.EditorCompletion.suggestions(source, context.pos, file.language, mirror,
      context.explicit, file.completionProject?.());
    if (!result) return null;
    return {from:result.start, to:result.end, filter:false, options:result.items.map(item => ({
      label:item.name, detail:item.label,
      apply(editor, _option, from, to) {
        if (editor.composing) return;
        const text = item.text || item.name + (item.call ? '()' : '');
        editor.dispatch({changes:{from,to,insert:text},
          selection:{anchor:from + (item.caret ?? (item.call ? text.length - 1 : text.length))}, userEvent:'input.complete'});
      }
    }))};
  }
  const appearance = prefs => [
    prefs.wrap ? EditorView.lineWrapping : [],
    prefs.matchBrackets ? bracketMatching() : [],
    prefs.folding ? foldGutter() : [],
    prefs.activeLine ? highlightActiveLine() : [],
    prefs.indentGuides ? indentGuides : [],
    prefs.autocomplete ? [
      autocompletion({override:[complete], maxRenderedOptions:8}),
      EditorView.domEventObservers({compositionstart(_event, view) {
        queueMicrotask(() => { if (view.dom.isConnected) closeCompletion(view); });
      }})
    ] : [],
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
      '&': {height: '100%', fontSize: 'var(--pro-code-size, 15px)', color: 'var(--fg)', backgroundColor: 'var(--bg)'},
      '.cm-content': {fontFamily: prefs.font === 'system' ? 'system-ui,sans-serif' : 'monospace', lineHeight: String(prefs.lineHeight)},
      '.cm-gutters': {backgroundColor: 'var(--bg)', color: 'var(--fg-2)', borderColor: 'var(--sep)'},
      '.cm-activeLine': {backgroundColor: 'var(--group)'},
      '.cm-xj-issue': {backgroundColor:'rgba(218,79,65,.17)'},
      '.cm-xj-indent': {backgroundImage:'repeating-linear-gradient(to right, rgba(var(--fg-rgb),.19) 0 1px, transparent 1px ' + prefs.tabSize + 'ch)'},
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
        history(), issueLine, mobileSelection(message => host.dispatchEvent(new CustomEvent('xj:editor-notice', {detail: message, bubbles: true}))),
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
  host.style.setProperty('--pro-code-size', settings.fontSize + 'px');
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
    markIssue: offset => view.dispatch({effects:issueEffect.of(offset)}),
    configure: prefs => {
      host.style.setProperty('--pro-code-size', prefs.fontSize + 'px');
      view.dispatch({effects: display.reconfigure(appearance(prefs))});
    },
    zoom: (size, ratio, point) => {
      const restore = window.EditorAdapter.zoomScroll(scroller, scroller, ratio, point);
      host.style.setProperty('--pro-code-size', size + 'px');
      restore();
      view.requestMeasure();
    },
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
