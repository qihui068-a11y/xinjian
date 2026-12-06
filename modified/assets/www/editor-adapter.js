/* DOM details stay inside the engine. The workspace uses UTF-16 offsets. */
var EditorAdapter = (function () {
  'use strict';

  function range(text, anchor, head) {
    function clamp(value) {
      return Math.max(0, Math.min(text.length, Number.isSafeInteger(value) ? value : 0));
    }
    return {anchor: clamp(anchor), head: clamp(head)};
  }

  function zoomScroll(node, area, ratio, point) {
    const rect = area.getBoundingClientRect();
    const left = Math.max(0, point.x - rect.left), top = Math.max(0, point.y - rect.top);
    const x = (node.scrollLeft + left) * ratio, y = (node.scrollTop + top) * ratio;
    return function () {
      const next = area.getBoundingClientRect();
      node.scrollLeft = x - Math.max(0, point.x - next.left);
      node.scrollTop = y - Math.max(0, point.y - next.top);
    };
  }

  function light(host, saved, notify, settings) {
    const pane = document.createElement('div');
    pane.className = 'pro-light-editor';
    pane.innerHTML = '<div class="pro-line-numbers" aria-hidden="true"></div><canvas class="pro-code-marks" aria-hidden="true"></canvas><pre aria-hidden="true"></pre>' +
      '<textarea aria-label="工程代码编辑区" autocapitalize="off" autocomplete="off" spellcheck="false"></textarea>' +
      '<div class="pro-diagnostic-gutter"></div>' +
      '<div class="editor-completion pro-completion" role="listbox" aria-label="代码补全" hidden></div>';
    const input = pane.querySelector('textarea');
    const highlight = pane.querySelector('pre');
    const numbers = pane.querySelector('.pro-line-numbers');
    const marks = pane.querySelector('.pro-code-marks');
    const gutter = pane.querySelector('.pro-diagnostic-gutter');
    const completion = EditorCompletion.attach(input, pane.querySelector('.pro-completion'), write, saved.completionProject);
    let language = saved.language, text = saved.text, composing = false, compositionStart = null;
    let frame = 0, draw = true, readonly = false, issue = -1, rows = [], opaque = [];
    let diagnostics = [], announce;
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
    function decorate() {
      const visible = rows.length && !pane.classList.contains('pro-code-plain');
      marks.hidden = !visible;
      gutter.replaceChildren();
      if (!visible) return;
      const {width, height} = marks.getBoundingClientRect();
      if (!width || !height) return;
      const scale = window.devicePixelRatio || 1;
      if (marks.width !== Math.ceil(width * scale)) marks.width = Math.ceil(width * scale);
      if (marks.height !== Math.ceil(height * scale)) marks.height = Math.ceil(height * scale);
      const ctx = marks.getContext('2d');
      if (!ctx) return;
      ctx.setTransform(marks.width / width, 0, 0, marks.height / height, 0, 0);
      ctx.clearRect(0,0,width,height);
      const css = getComputedStyle(input), lineHeight = parseFloat(css.lineHeight);
      const rgb = css.getPropertyValue('--fg-rgb').trim() || '127,127,127';
      ctx.font = css.fontSize + ' ' + css.fontFamily;
      const originX = parseFloat(css.paddingLeft) - input.scrollLeft;
      const originY = parseFloat(css.paddingTop) - input.scrollTop;
      const lineAt = at => {
        let low = 0, high = rows.length;
        while (low + 1 < high) {
          const mid = (low + high) >> 1;
          if (rows[mid] <= at) low = mid; else high = mid;
        }
        return low;
      };
      const tint = (row, color) => {
        ctx.fillStyle = color;
        ctx.fillRect(0, originY + row * lineHeight, width, lineHeight);
      };
      if (settings.activeLine) tint(lineAt(input.selectionEnd), 'rgba(' + rgb + ',.065)');
      if (issue >= 0) tint(lineAt(issue), 'rgba(218,79,65,.17)');
      if (settings.indentGuides && !input.wrap.includes('soft')) {
        ctx.fillStyle = 'rgba(' + rgb + ',.20)';
        const first = Math.max(0, Math.floor(-originY / lineHeight));
        const last = Math.min(rows.length, first + Math.ceil(height / lineHeight) + 1);
        const unit = settings.tabSize, columnWidth = ctx.measureText(' ').width;
        for (let line = first; line < last; line++) {
          const indent = /^[ \t]*/.exec(text.slice(rows[line], rows[line+1] || text.length))[0];
          let columns = 0;
          for (const char of indent) columns += char === '\t' ? unit - columns % unit : 1;
          for (let column = 0; column < columns; column += unit) {
            ctx.fillRect(originX + column * columnWidth, originY + line * lineHeight, 1, lineHeight);
          }
        }
      }
      const tabWidth = ctx.measureText(' ').width * settings.tabSize;
      function advance(before) {
        let x = 0;
        const chunks = before.split('\t');
        for (let i=0;i<chunks.length;i++) {
          if (i && tabWidth) x = (Math.floor((x + .001) / tabWidth) + 1) * tabWidth;
          x += ctx.measureText(chunks[i]).width;
        }
        return x;
      }
      const visibleRows = new Set();
      for (const issue of diagnostics) {
        const row = lineAt(issue.from), top = originY + row * lineHeight;
        if (top+lineHeight < 0 || top > height) continue;
        const start = originX + advance(text.slice(rows[row],issue.from));
        const end = Math.max(start + 4,originX + advance(text.slice(rows[row],
          Math.min(issue.to,(rows[row+1] ?? (text.length+1))-1))));
        const color = issue.severity === 'warning' ? '#bd7000' : '#dc434b';
        if (start < width && end >= 0) {
          const y = top + lineHeight - 2;
          ctx.strokeStyle = color;
          ctx.lineWidth = 1.2;
          ctx.beginPath();
          const first = Math.max(0,start);
          ctx.moveTo(first,y);
          for (let x=first+2, up=true;x<=Math.min(end+2,width);x+=2,up=!up) ctx.lineTo(x,y+(up?-1:1));
          ctx.stroke();
        }
        if (!settings.lineNumbers || visibleRows.has(row)) continue;
        visibleRows.add(row);
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'pro-diagnostic-dot ' + issue.severity;
        button.style.top = top + (lineHeight - 12) / 2 + 'px';
        button.title = issue.message;
        button.setAttribute('aria-label',issue.message);
        button.onclick = () => announce?.(issue,button);
        gutter.append(button);
      }
      if (!settings.matchBrackets || input.selectionStart !== input.selectionEnd) return;
      const braces = '()[]{}';
      const skip = at => opaque.some(range => at >= range[0] && at < range[1]);
      let at = input.selectionStart, id = braces.indexOf(text.charAt(at - 1));
      if (at && id >= 0) at--; else id = text[at] ? braces.indexOf(text[at]) : -1;
      if (id < 0 || !text[at] || skip(at)) return;
      const direction = id % 2 ? -1 : 1, peer = braces[id ^ 1], own = braces[id];
      let depth = 1;
      for (let pos = at + direction; pos >= 0 && pos < text.length && Math.abs(pos - at) <= 4096; pos += direction) {
        if (text[pos] !== own && text[pos] !== peer || skip(pos)) continue;
        if (text[pos] === own) depth++; else depth--;
        if (depth) continue;
        ctx.fillStyle = 'rgba(' + rgb + ',.23)';
        for (const offset of [at,pos]) {
          const row = lineAt(offset), before = text.slice(rows[row],offset).replace(/\t/g, ' '.repeat(settings.tabSize));
          ctx.fillRect(originX + ctx.measureText(before).width, originY + row * lineHeight, ctx.measureText(text[offset]).width, lineHeight);
        }
        break;
      }
    }
    // Observe the shared grid row so resizing the terminal repaints the canvas before
    // Chromium can stretch an old drawing over the new editor dimensions.
    const resize = typeof ResizeObserver === 'function' ? new ResizeObserver(() => {
      if (draw) return;
      sync();
      decorate();
    }) : null;
    resize?.observe(input);
    function paint() {
      if (frame) return;
      frame = requestAnimationFrame(function () {
        frame = 0;
        if (draw) {
          const plain = text.length > 160000 || input.wrap === 'soft';
          pane.classList.toggle('pro-code-plain', plain);
          highlight.innerHTML = plain ? '' : HL.highlight(text, language) + '\u200b';
          rows = plain ? [] : [0];
          opaque = [];
          if (!plain) {
            for (let at = text.indexOf('\n'); at >= 0; at = text.indexOf('\n', at+1)) rows.push(at+1);
            let offset = 0;
            for (const node of highlight.childNodes) {
              const end = offset + node.textContent.length;
              if (node.matches?.('.tk-s,.tk-c,.tk-r')) opaque.push([offset,end]);
              offset = end;
            }
          }
          const lines = !settings.lineNumbers || plain ? 0 : text.split('\n').length;
          numbers.hidden = !lines;
          if (numbers.dataset.lines !== String(lines)) {
            numbers.dataset.lines = lines;
            numbers.textContent = Array.from({length: lines}, (_, i) => i + 1).join('\n');
            pane.style.setProperty('--pro-gutter', lines ? 'calc(' + Math.max(2, String(lines).length) + 'ch + 12px)' : '0px');
          }
          draw = false;
        }
        sync();
        decorate();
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
      issue = -1;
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
      completion.hide();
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
    input.addEventListener('scroll', function () { sync(); paint(); }, {passive: true});
    for (const event of ['click','select','keyup']) input.addEventListener(event, paint);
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
      setDiagnostics: (issues, show) => { diagnostics = settings.diagnostics ? issues : []; announce = show; paint(); },
      markIssue: offset => { issue = offset; paint(); },
      setReadOnly: value => { readonly = input.readOnly = value; },
      configure: update,
      zoom: function (size, ratio, point) {
        const restore = zoomScroll(input, input, ratio, point);
        pane.style.setProperty('--pro-code-size', size + 'px');
        restore();
        sync();
        paint();
      },
      isComposing: () => composing,
      canUndo: () => !readonly && !composing && undo.length > 0,
      canRedo: () => !readonly && !composing && redo.length > 0,
      undo: () => operation(undo, redo, true), redo: () => operation(redo, undo, false),
      snapshot: () => ({text: input.value, selection: selection(), scroll: {top: input.scrollTop, left: input.scrollLeft}, undo, redo}),
      destroy: () => { resize?.disconnect(); cancelAnimationFrame(frame); pane.remove(); }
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
  return {mount, range, zoomScroll};
})();
