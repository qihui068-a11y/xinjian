/* DOM details stay inside the engine. The workspace uses UTF-16 offsets. */
var EditorAdapter = (function () {
  'use strict';

  function range(text, anchor, head) {
    function clamp(value) {
      return Math.max(0, Math.min(text.length, Number.isSafeInteger(value) ? value : 0));
    }
    return {anchor: clamp(anchor), head: clamp(head)};
  }

  function light(host, saved, notify, settings) {
    const pane = document.createElement('div');
    pane.className = 'pro-light-editor';
    pane.innerHTML = '<div class="pro-line-numbers" aria-hidden="true"></div><pre aria-hidden="true"></pre>' +
      '<textarea aria-label="工程代码编辑区" autocapitalize="off" autocomplete="off" spellcheck="false"></textarea>' +
      '<div class="editor-completion pro-completion" role="listbox" aria-label="代码补全" hidden></div>';
    const input = pane.querySelector('textarea');
    const highlight = pane.querySelector('pre');
    const numbers = pane.querySelector('.pro-line-numbers');
    const completion = EditorCompletion.attach(input, pane.querySelector('.pro-completion'), write);
    let language = saved.language, text = saved.text, composing = false, compositionStart = null;
    let frame = 0, draw = true, readonly = false;
    const undo = saved.undo || [], redo = saved.redo || [];

    function selection() {
      return input.selectionDirection === 'backward' ?
        {anchor: input.selectionEnd, head: input.selectionStart} :
        {anchor: input.selectionStart, head: input.selectionEnd};
    }
    function select(anchor, head) {
      const current = range(input.value, anchor, head);
      input.setSelectionRange(Math.min(current.anchor, current.head), Math.max(current.anchor, current.head),
        current.anchor > current.head ? 'backward' : 'forward');
    }
    function sync() {
      highlight.scrollTop = input.scrollTop;
      highlight.scrollLeft = input.scrollLeft;
      numbers.scrollTop = input.scrollTop;
    }
    function paint() {
      if (frame) return;
      frame = requestAnimationFrame(function () {
        frame = 0;
        if (draw) {
          const plain = text.length > 160000 || input.wrap === 'soft';
          pane.classList.toggle('pro-code-plain', plain);
          highlight.innerHTML = plain ? '' : HL.highlight(text, language) + '\u200b';
          const lines = !settings.lineNumbers || plain ? 0 : text.split('\n').length;
          numbers.hidden = !lines;
          if (numbers.dataset.lines !== String(lines)) {
            numbers.dataset.lines = lines;
            numbers.textContent = Array.from({length: lines}, (_, i) => i + 1).join('\n');
          }
          draw = false;
        }
        sync();
        if (!composing && !readonly && settings.autocomplete) completion.render(highlight, language);
      });
    }
    function record(before, after, left, right) {
      if (before === after) return;
      let from = 0;
      while (from < before.length && from < after.length && before[from] === after[from]) from++;
      let oldEnd = before.length, newEnd = after.length;
      while (oldEnd > from && newEnd > from && before[oldEnd - 1] === after[newEnd - 1]) {
        oldEnd--;
        newEnd--;
      }
      undo.push({from, removed: before.slice(from, oldEnd), inserted: after.slice(from, newEnd), left, right});
      while (undo.length > 40) undo.shift();
      redo.length = 0;
    }
    let previous = saved.selection || {anchor: 0, head: 0};
    function change(finished) {
      const next = input.value;
      const current = selection();
      if (!composing) {
        const start = compositionStart;
        record(start ? start.text : text, next, start ? start.selection : previous, current);
        compositionStart = null;
      }
      text = next;
      previous = current;
      draw = true;
      paint();
      notify(finished);
    }
    function install(value, nextSelection) {
      input.value = text = value;
      select(nextSelection.anchor, nextSelection.head);
      previous = selection();
      draw = true;
      paint();
    }
    function operation(history, destination, backwards) {
      if (!history.length || readonly || composing) return;
      const edit = history.pop();
      const removed = backwards ? edit.inserted : edit.removed;
      const inserted = backwards ? edit.removed : edit.inserted;
      install(text.slice(0, edit.from) + inserted + text.slice(edit.from + removed.length), backwards ? edit.left : edit.right);
      destination.push(edit);
      notify(true);
    }
    input.addEventListener('beforeinput', function (event) {
      if (!composing) previous = selection();
      if (event.inputType === 'historyUndo' || event.inputType === 'historyRedo') {
        if (!event.cancelable) return;
        event.preventDefault();
        if (event.inputType === 'historyUndo') operation(undo, redo, true);
        else operation(redo, undo, false);
      } else if (settings.closeBrackets && !composing && !event.isComposing && event.cancelable &&
          event.inputType === 'insertText' && typeof event.data === 'string' && event.data.length === 1) {
        const [left,right] = EditorTools.parts(event.data);
        if (right) {
          const from = input.selectionStart, to = input.selectionEnd;
          event.preventDefault();
          write(left + text.slice(from,to) + right, from, to, to + left.length);
        }
      }
    });
    input.addEventListener('compositionstart', function () {
      composing = true;
      compositionStart = {text, selection: selection()};
    });
    input.addEventListener('compositionend', function () {
      composing = false;
      change(true);
    });
    input.addEventListener('input', function () {
      if (!composing && settings.autocomplete) completion.request(false);
      change(!composing);
    });
    input.addEventListener('scroll', sync, {passive: true});
    input.addEventListener('keydown', function (event) {
      if (event.isComposing || composing || readonly) return;
      if (settings.autocomplete && completion.key(event)) return;
      if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'z') {
        event.preventDefault();
        if (event.shiftKey) operation(redo, undo, false);
        else operation(undo, redo, true);
      } else if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'y') {
        event.preventDefault();
        operation(redo, undo, false);
      } else if (event.key === 'Tab') {
        event.preventDefault();
        write(settings.useTabs ? '\t' : ' '.repeat(settings.tabSize));
      } else if (event.key === 'Enter' && settings.indent) {
        const start = input.selectionStart;
        const line = text.slice(text.lastIndexOf('\n', start - 1) + 1, start);
        const indent = (line.match(/^[ \t]*/) || [''])[0];
        event.preventDefault();
        write('\n' + indent + (/[:{]\s*$/.test(line) ? settings.useTabs ? '\t' : ' '.repeat(settings.tabSize) : ''));
      }
    });
    function write(value, from, to, caret) {
      if (readonly || composing) return false;
      previous = selection();
      const start = from == null ? input.selectionStart : from;
      const end = to == null ? input.selectionEnd : to;
      input.setRangeText(value, start, end, 'end');
      if (caret != null) select(caret, caret);
      change(true);
      return true;
    }
    function update(preferences) {
      settings = preferences;
      if (!settings.autocomplete) completion.hide();
      input.wrap = preferences.wrap ? 'soft' : 'off';
      pane.style.setProperty('--pro-code-size', preferences.fontSize + 'px');
      pane.style.setProperty('--pro-code-height', String(preferences.lineHeight));
      pane.style.setProperty('--pro-code-font', preferences.font === 'system' ? 'system-ui, sans-serif' : 'monospace');
      pane.style.tabSize = preferences.tabSize;
      draw = true;
      paint();
    }
    host.append(pane);
    input.value = text;
    select(previous.anchor, previous.head);
    if (saved.scroll) {
      input.scrollTop = saved.scroll.top;
      input.scrollLeft = saved.scroll.left;
    }
    update(settings);
    return {
      kind: 'light',
      getText: () => input.value,
      setText: value => write(String(value), 0, input.value.length),
      getSelection: selection, setSelection: select,
      replace: write, focus: () => input.focus(), blur: () => input.blur(),
      getScroll: () => ({top: input.scrollTop, left: input.scrollLeft}),
      setScroll: scroll => { input.scrollTop = scroll.top; input.scrollLeft = scroll.left; sync(); },
      reveal: function (offset) {
        select(offset, offset);
        input.scrollTop = Math.max(0, (text.slice(0, offset).split('\n').length - 3) * settings.fontSize * settings.lineHeight);
      },
      setLanguage: ext => { language = ext; draw = true; paint(); },
      setTheme: () => {},
      setReadOnly: value => { readonly = input.readOnly = value; },
      configure: update,
      isComposing: () => composing,
      undo: () => operation(undo, redo, true), redo: () => operation(redo, undo, false),
      snapshot: () => ({text: input.value, selection: selection(), scroll: {top: input.scrollTop, left: input.scrollLeft}, undo, redo}),
      destroy: () => { cancelAnimationFrame(frame); pane.remove(); }
    };
  }

  let loader;
  function loadCodeMirror() {
    if (window.XJCodeMirror) return Promise.resolve(window.XJCodeMirror);
    if (loader) return loader;
    loader = new Promise(function (resolve, reject) {
      const script = document.createElement('script');
      script.src = 'ide-engine/codemirror.js';
      script.onload = function () {
        script.remove();
        if (window.XJCodeMirror) resolve(window.XJCodeMirror);
        else reject(new Error('实验内核加载失败'));
      };
      script.onerror = function () {
        script.remove();
        reject(new Error('实验内核未安装'));
      };
      document.head.append(script);
    }).catch(function (error) { loader = null; throw error; });
    return loader;
  }

  function complete(engine) {
    engine.getCursor = () => engine.getSelection().head;
    engine.setCursor = offset => engine.setSelection(offset, offset);
    engine.getSelectedText = function () {
      const value = engine.getSelection();
      return engine.getText().slice(Math.min(value.anchor, value.head), Math.max(value.anchor, value.head));
    };
    engine.find = function (needle, start) {
      if (!needle) return -1;
      const value = engine.getText();
      const index = value.indexOf(needle, start);
      return index >= 0 ? index : value.indexOf(needle);
    };
    return engine;
  }
  async function mount(host, file, listener, settings) {
    if (settings.engine === 'cm6') {
      const factory = await loadCodeMirror();
      return complete(factory.mount(host, file, listener, settings));
    }
    return complete(light(host, file, listener, settings));
  }
  return {mount, range};
})();
