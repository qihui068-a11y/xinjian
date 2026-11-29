/* Text coordinates refer to the sanitized chapter, independently of its layout. */
'use strict';

var ReaderTools = (function () {
  function txtChapter(text) {
    var fragment = document.createDocumentFragment();
    var lines = text.match(/[^\r\n]*(?:\r\n|\r|\n)|[^\r\n]+$/g) || [];
    lines.forEach(function (line) {
      var paragraph = document.createElement('p');
      if (!line.trim()) paragraph.className = 'reader-empty-line';
      else if (/^\s*(?:第\s*[0-9０-９零〇一二两三四五六七八九十百千万上中下]+\s*[章节卷回部篇集]|chapter\s+(?:\d+|[ivxlcdm]+)\b)/i.test(line)) paragraph.className = 'reader-heading-line';
      paragraph.textContent = line;
      fragment.appendChild(paragraph);
    });
    return fragment;
  }

  function position(root, node, offset) {
    if (!root.contains(node)) return null;
    var head = document.createRange();
    head.selectNodeContents(root);
    head.setEnd(node, offset);
    return head.toString().length;
  }

  function range(root, start, end) {
    if (!Number.isFinite(start) || start < 0) return null;
    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    var length = 0, result = document.createRange(), started = false;
    for (var node = walker.nextNode(); node; node = walker.nextNode()) {
      var size = node.length;
      if (!started && start < length + size) {
        result.setStart(node, start - length);
        started = true;
      }
      if (started && end <= length + size) {
        result.setEnd(node, Math.max(start, end) - length);
        return result;
      }
      length += size;
    }
    if (started) result.setEnd(root, root.childNodes.length);
    return started ? result : null;
  }

  function selection(root) {
    var selected = window.getSelection();
    if (!selected || selected.isCollapsed || selected.rangeCount !== 1) return null;
    var item = selected.getRangeAt(0);
    var start = position(root, item.startContainer, item.startOffset), end = position(root, item.endContainer, item.endOffset);
    if (start == null || end == null || end <= start || !item.toString().trim()) return null;
    return { start: start, end: end, quote: item.toString() };
  }

  function visible(root, scroll, pageWidth) {
    var area = scroll.getBoundingClientRect(), box = root.getBoundingClientRect();
    if (!document.caretRangeFromPoint || !box.width || !box.height) return null;
    var x = Math.max(area.left, box.left) + 3, top = Math.max(area.top, box.top) + 2;
    if (pageWidth) x = area.left + ((box.left - area.left) % pageWidth + pageWidth) % pageWidth + 3;
    if (scroll.scrollTop < 1 && scroll.scrollLeft < 1) return 0;
    for (var dy = 0; dy < Math.min(180, area.height * .7) && top + dy < box.bottom; dy += 8) {
      var caret = document.caretRangeFromPoint(x, top + dy);
      if (caret && root.contains(caret.startContainer)) {
        return position(root, caret.startContainer, caret.startOffset);
      }
    }
    return null;
  }

  function marks(root, records, active) {
    root.querySelectorAll('mark[data-reader-mark]').forEach(function (mark) {
      var parent = mark.parentNode;
      mark.replaceWith.apply(mark, Array.from(mark.childNodes));
      parent.normalize();
    });
    var spans = records.slice();
    if (active) spans.push(Object.assign({ kind: 'search' }, active));
    if (!spans.length) return;
    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT), nodes = [], offset = 0;
    for (var node = walker.nextNode(); node; node = walker.nextNode()) nodes.push(node);
    nodes.forEach(function (node) {
      var from = offset, to = offset += node.length;
      var hits = spans.filter(function (item) { return item.start < to && item.end > from; });
      if (!hits.length) return;
      var edges = [from, to], output = document.createDocumentFragment();
      hits.forEach(function (hit) { edges.push(Math.max(from, hit.start), Math.min(to, hit.end)); });
      edges = Array.from(new Set(edges)).sort(function (a, b) { return a - b; });
      for (var i = 1; i < edges.length; i++) {
        var start = edges[i - 1], end = edges[i], text = node.data.slice(start - from, end - from);
        var covering = hits.filter(function (hit) { return hit.start <= start && hit.end >= end; });
        if (!covering.length) output.appendChild(document.createTextNode(text));
        else {
          var mark = document.createElement('mark');
          mark.dataset.readerMark = covering.some(function (hit) { return hit.kind === 'search'; }) ? 'search' : 'note';
          mark.textContent = text;
          output.appendChild(mark);
        }
      }
      node.replaceWith(output);
    });
  }

  async function search(book, value, current, update) {
    if (!value) return { total: 0, unreadable: 0, list: function () { return []; } };
    var source = new RegExp(value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'giu');
    var groups = [], total = 0, unreadable = 0, started = performance.now(), cachedIndex = -1, cached;
    for (var i = 0; i < book.sections.length && current(); i++) {
      var count = 0;
      try { count = scan(section(i)); } catch (error) { unreadable++; }
      if (count) { groups.push({ index: i, first: total, end: total + count }); total += count; }
      if (performance.now() - started >= 11 || i % 8 === 0) {
        if (update) update(i + 1, total);
        await new Promise(function (resolve) { setTimeout(resolve, 0); });
        started = performance.now();
      }
    }
    return { total: total, unreadable: unreadable, list: list };

    function section(index) {
      if (index === cachedIndex) return cached;
      var text = book.text(index), extra = '';
      if (book.encoding && value.length > 1 && index + 1 < book.sections.length) {
        try { extra = book.text(index + 1).slice(0, value.length - 1); } catch (error) {}
      }
      cached = { text: text + extra, length: text.length };
      cachedIndex = index;
      return cached;
    }

    function scan(chapter, visit) {
      var count = 0;
      source.lastIndex = 0;
      for (var match = source.exec(chapter.text); match && match.index < chapter.length; match = source.exec(chapter.text)) {
        if (visit && visit(match, count) === false) break;
        count++;
      }
      return count;
    }

    function list(first, limit) {
      var output = [], low = 0, high = groups.length;
      while (low < high) {
        var middle = (low + high) >> 1;
        if (groups[middle].end <= first) low = middle + 1;
        else high = middle;
      }
      for (var at = low; at < groups.length && output.length < limit; at++) {
        var group = groups[at], chapter = section(group.index);
        scan(chapter, function (match, position) {
          if (group.first + position < first) return;
          var start = match.index, end = start + match[0].length;
          output.push({ index: group.index, start: start, end: end, value: match[0],
            before: chapter.text.slice(Math.max(0, start - 28), start), after: chapter.text.slice(end, end + 36) });
          return output.length < limit;
        });
      }
      return output;
    }
  }

  var installedFont;
  function fontStorage(mode, record) {
    return new Promise(function (resolve, reject) {
      var request = indexedDB.open('xj:reader-font', 1);
      request.onupgradeneeded = function () { request.result.createObjectStore('fonts'); };
      request.onerror = function () { reject(request.error); };
      request.onsuccess = function () {
        var db = request.result, tx = db.transaction('fonts', mode), store = tx.objectStore('fonts');
        var task = mode === 'readonly' ? store.get('local') : store.put(record, 'local');
        tx.oncomplete = function () { db.close(); resolve(task.result); };
        tx.onabort = function () { db.close(); reject(tx.error); };
      };
    });
  }

  async function loadFont(file) {
    var record;
    if (file) {
      if (file.size > 8 * 1024 * 1024) throw new Error('本地字体最大支持 8 MiB。');
      var bytes = await file.arrayBuffer(), signature = Array.from(new Uint8Array(bytes, 0, Math.min(4, bytes.byteLength)));
      if (!['0,1,0,0', '79,84,84,79', '116,116,99,102', '119,79,70,70', '119,79,70,50'].includes(signature.join(','))) {
        throw new Error('请选择有效的 TTF、OTF、TTC、WOFF 或 WOFF2 文件。');
      }
      record = { name: file.name, bytes: bytes };
    } else {
      if (installedFont) return installedFont.name;
      record = await fontStorage('readonly');
      if (!record) throw new Error('未找到已导入的字体。');
    }
    var face = await new FontFace('XjReaderLocal', record.bytes).load();
    if (file) await fontStorage('readwrite', record);
    if (installedFont) document.fonts.delete(installedFont.face);
    document.fonts.add(face);
    installedFont = { face: face, name: record.name };
    return record.name;
  }

  return { txtChapter: txtChapter, range: range, visible: visible, selection: selection, marks: marks, search: search, loadFont: loadFont };
})();
