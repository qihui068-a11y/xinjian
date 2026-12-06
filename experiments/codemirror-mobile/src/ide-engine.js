import { Compartment, EditorSelection, EditorState, Prec, RangeSet, StateEffect, StateField, Transaction } from '@codemirror/state';
import { Decoration, EditorView, GutterMarker, ViewPlugin, gutter, highlightActiveLine, keymap } from '@codemirror/view';
import { copyLineDown, defaultKeymap, deleteLine, history, historyKeymap, indentLess, indentMore,
  indentWithTab, insertNewline, moveLineDown, moveLineUp, redo, redoDepth, toggleComment, undo, undoDepth } from '@codemirror/commands';
import { bracketMatching, foldAll, foldGutter, foldKeymap, HighlightStyle, indentUnit,
  syntaxHighlighting, toggleFold, unfoldAll } from '@codemirror/language';
import { autocompletion, closeBrackets, closeBracketsKeymap, completionKeymap, startCompletion } from '@codemirror/autocomplete';
import { diagnosticCount, lintGutter, linter, setDiagnostics } from '@codemirror/lint';
import { closeSearchPanel, openSearchPanel, searchKeymap, selectNextOccurrence } from '@codemirror/search';
import { tags } from '@lezer/highlight';
import { mobileClipboard, mobileLineNumbers } from './mobile-selection.js';
import { grammar, languageId, languages, outline } from './ide-languages.js';
import { projectSearch } from './ide-search.js';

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

class GitMarker extends GutterMarker {
  constructor(kind) { super(); this.kind = kind; }
  eq(other) { return this.kind === other.kind; }
  toDOM(view) {
    const entry = view.dom.ownerDocument.createElement('span');
    entry.className = 'xj-cm-git-' + this.kind;
    entry.title = {add: 'Git 新增', modify: 'Git 修改', delete: 'Git 删除'}[this.kind];
    return entry;
  }
}
const gitEffect = StateEffect.define();
const gitField = StateField.define({
  create: () => RangeSet.empty,
  update: (current, tx) => {
    if (tx.docChanged) current = RangeSet.empty;
    for (const effect of tx.effects) if (effect.is(gitEffect)) current = effect.value;
    return current;
  }
});
const gitGutter = gutter({class: 'xj-cm-git', markers: view => view.state.field(gitField)});
const commands = {duplicate: copyLineDown, delete: deleteLine, comment: toggleComment,
  indent: indentMore, unindent: indentLess, up: moveLineUp, down: moveLineDown,
  'fold-toggle': toggleFold, 'fold-all': foldAll, 'unfold-all': unfoldAll,
  'select-next': selectNextOccurrence, complete: startCompletion};
const highlightStyle = HighlightStyle.define([
  {tag: tags.comment, color: 'var(--syn-comment)'},
  {tag: [tags.keyword, tags.modifier], color: 'var(--syn-keyword)'},
  {tag: [tags.typeName, tags.className, tags.tagName], color: 'var(--syn-type)'},
  {tag: [tags.string, tags.regexp], color: 'var(--syn-string)'},
  {tag: [tags.number, tags.unit], color: 'var(--syn-number)'},
  {tag: [tags.function(tags.variableName), tags.function(tags.propertyName)], color: 'var(--syn-function)'},
  {tag: [tags.bool, tags.null, tags.atom, tags.attributeName], color: 'var(--syn-literal)'},
  {tag: tags.operator, color: 'var(--syn-operator)'},
  {tag: tags.punctuation, color: 'var(--syn-punctuation)'},
  {tag: [tags.heading, tags.strong], fontWeight: 'bold'},
  {tag: tags.emphasis, fontStyle: 'italic'},
  {tag: tags.link, textDecoration: 'underline'}
]);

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
    language: new Compartment(), display: new Compartment(), readOnly: new Compartment(), changes: new Compartment(),
    assist: new Compartment()
  };
  const {language, display, readOnly, changes, assist} = slots;
  let currentLanguage = file.language;
  let prefs = settings;
  let view;
  function complete(context) {
    if (context.view?.compositionStarted || context.state.doc.length > 64 * 1024) return null;
    const source = context.state.doc.toString();
    const ext = currentLanguage;
    const paths = window.EditorCompletion.projectSuggestions(source, context.pos, ext, file.completionProject?.());
    if (!paths && /^(html|css|js|jsx|ts|tsx|xml|sql)$/.test(languageId(ext))) return null;
    const mirror = document.createElement('pre');
    if (!paths) mirror.innerHTML = window.HL.highlight(source, ext);
    const result = paths || window.EditorCompletion.suggestions(source, context.pos, ext, mirror, context.explicit);
    if (!result) return null;
    return {from:result.start, to:result.end, filter:false, options:result.items.map(item => ({
      label:item.name, detail:item.label, type:item.call ? 'function' : undefined,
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
    prefs.lineNumbers ? mobileLineNumbers() : [],
    prefs.gitLines ? gitGutter : [],
    prefs.diagnostics ? lintGutter() : [],
    prefs.matchBrackets ? bracketMatching() : [],
    prefs.folding ? foldGutter() : [],
    prefs.activeLine ? highlightActiveLine() : [],
    prefs.indentGuides ? indentGuides : [],
    EditorState.tabSize.of(prefs.tabSize),
    indentUnit.of(prefs.useTabs ? '\t' : ' '.repeat(prefs.tabSize)),
    prefs.indent ? [] : keymap.of([{key:'Enter', run:insertNewline}]),
    EditorView.theme({
      '&': {height: '100%', fontSize: 'var(--pro-code-size, 15px)', color: 'var(--fg)', backgroundColor: 'var(--bg)'},
      '.cm-content, .cm-gutters': {fontFamily: prefs.font === 'system' ? 'system-ui,sans-serif' : 'monospace', lineHeight: String(prefs.lineHeight)},
      '.cm-gutters': {backgroundColor: 'var(--bg)', color: 'var(--fg-2)', borderColor: 'var(--sep)'},
      '.cm-activeLine': {backgroundColor: 'var(--group)'},
      '.cm-xj-issue': {backgroundColor:'rgba(218,79,65,.17)'},
      '.cm-xj-indent': {backgroundImage:'repeating-linear-gradient(to right, rgba(var(--fg-rgb),.19) 0 1px, transparent 1px ' + prefs.tabSize + 'ch)'},
      '.cm-lineNumbers': {userSelect: 'none'}
    })
  ];
  const helpers = prefs => [
    autocompletion({activateOnTyping: prefs.autocomplete, maxRenderedOptions: 8}),
    EditorState.languageData.of(() => [{autocomplete: complete}]),
    prefs.closeBrackets ? [closeBrackets(), Prec.high(keymap.of(closeBracketsKeymap))] : []
  ];
  let commitFrame = 0;
  const flushComposition = () => {
    if (commitFrame) cancelAnimationFrame(commitFrame);
    commitFrame = requestAnimationFrame(() => {
      commitFrame = 0;
      if (view?.dom.isConnected && !view.composing) notify(true);
    });
  };
  const doNotify = EditorView.updateListener.of(update => {
    if (update.docChanged && !update.view.composing) notify(true);
  });
  const notifyEnd = EditorView.domEventObservers({
    compositionend: flushComposition,
    blur: flushComposition
  });
  function clamp(value, text) { return Math.max(0, Math.min(text.length, Number.isSafeInteger(value) ? value : 0)); }
  const selection = file.selection || {};
  // A state may keep undo history for this file. Reconfigure callbacks each time a view is mounted.
  let state = cached && cached.state;
  if (!state || state.doc.toString() !== file.text) {
    state = EditorState.create({
      doc: file.text, selection: {anchor: clamp(selection.anchor, file.text), head: clamp(selection.head, file.text)},
      extensions: [
        history(), issueLine, gitField, projectSearch, linter(null),
        EditorState.allowMultipleSelections.of(true),
        keymap.of([indentWithTab, ...searchKeymap, ...completionKeymap, ...defaultKeymap, ...historyKeymap, ...foldKeymap]),
        syntaxHighlighting(highlightStyle),
        EditorView.contentAttributes.of({'aria-label': '工程 CodeMirror 编辑区', spellcheck: 'false'}),
        readOnly.of([]), language.of(grammar(file.language)), display.of(appearance(settings)), assist.of(helpers(settings)),
        changes.of([doNotify, notifyEnd, mobileClipboard(message =>
          host.dispatchEvent(new CustomEvent('xj:editor-notice', {detail: message, bubbles: true})))])
      ]
    });
  } else {
    state = state.update({effects: [display.reconfigure(appearance(settings)), language.reconfigure(grammar(file.language)),
      assist.reconfigure(helpers(settings)), readOnly.reconfigure([]), gitEffect.of(RangeSet.empty),
      changes.reconfigure([doNotify, notifyEnd, mobileClipboard(message =>
        host.dispatchEvent(new CustomEvent('xj:editor-notice', {detail: message, bubbles: true})))])
    ]}).state;
  }
  view = new EditorView({parent: host, state});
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
  function diagnostics(issues) {
    const state = view.state;
    if (!prefs.diagnostics && !diagnosticCount(state)) return;
    const markers = prefs.diagnostics ? issues.filter(issue => issue.line > 0 && issue.line <= state.doc.lines).map(issue => {
      const line = state.doc.line(issue.line);
      const leading = /^\s*/.exec(line.text)[0].length;
      const start = issue.from ?? Math.min(line.to, line.from + (issue.column ? issue.column - 1 : leading));
      return {from: start, to: Math.min(state.doc.length,issue.to ?? Math.max(start,issue.column ? start + 1 : line.to)),
        severity: issue.severity === 'warning' ? 'warning' : 'error', message: issue.message};
    }) : [];
    if (markers.length || diagnosticCount(state)) view.dispatch(setDiagnostics(state, markers));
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
    setLanguage: ext => { currentLanguage = ext; view.dispatch({effects: language.reconfigure(grammar(ext))}); },
    languages, outline: () => outline(view.state), languageId,
    languageName: () => languages.find(mode => mode.id === languageId(currentLanguage)).label,
    cursorLine: () => {
      const cursor = view.state.selection.main.head, line = view.state.doc.lineAt(cursor);
      return {line: line.number, column: cursor - line.from + 1};
    },
    lineCount: () => view.state.doc.lines,
    lineOffset: (number, column) => {
      const line = view.state.doc.line(Math.max(1, Math.min(view.state.doc.lines, number)));
      return Math.min(line.to, line.from + Math.max(0, column - 1));
    },
    search: () => openSearchPanel(view), closeSearch: () => closeSearchPanel(view),
    command: name => !view.composing && !view.state.readOnly && Boolean(commands[name]?.(view)),
    supportsCommand: name => Boolean(commands[name]),
    setDiagnostics: diagnostics,
    setGitLines: lines => view.dispatch({effects: gitEffect.of(RangeSet.of(lines
      .filter(({line}) => line > 0 && line <= view.state.doc.lines)
      .map(({line, kind}) => new GitMarker(kind).range(view.state.doc.line(line).from)), true))}),
    setTheme: () => view.requestMeasure(),
    markIssue: offset => view.dispatch({effects:issueEffect.of(offset)}),
    configure: next => {
      prefs = next;
      host.style.setProperty('--pro-code-size', prefs.fontSize + 'px');
      view.dispatch({effects: [display.reconfigure(appearance(prefs)), assist.reconfigure(helpers(prefs))]});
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
    canUndo: () => !view.composing && !view.state.readOnly && undoDepth(view.state) > 0,
    canRedo: () => !view.composing && !view.state.readOnly && redoDepth(view.state) > 0,
    undo: () => !view.state.readOnly && !view.composing && undo(view),
    redo: () => !view.state.readOnly && !view.composing && redo(view),
    snapshot: () => ({text: view.state.doc.toString(), cmState: {state: view.state, slots},
      selection: {anchor: view.state.selection.main.anchor, head: view.state.selection.main.head},
      scroll: {left: scroller.scrollLeft, top: scroller.scrollTop}}),
    destroy: () => { if (commitFrame) cancelAnimationFrame(commitFrame); view.destroy(); }
  };
}
window.XJCodeMirror = {mount};
