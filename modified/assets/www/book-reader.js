/* File formats and state shared by the bookshelf and the reader. */
'use strict';

var Books = (function () {
  var CHUNK = 256 * 1024;
  var LIMIT = 64 * 1024 * 1024;
  var SEGMENT = 12000;
  var KEY = 'xj:reader:v1';
  var DEFAULTS = { size: 18, line: 1.75, theme: 'system', mode: 'scroll', font: 'system',
    tracking: 0, paragraph: .85, margin: 20, indent: false, brightness: -1, effect: 'slide',
    volume: false, auto: false, speed: 36 };
  var ENCODINGS = [['auto', '自动识别'], ['utf-8', 'UTF-8'], ['utf-16le', 'UTF-16 LE'],
    ['utf-16be', 'UTF-16 BE'], ['gb18030', 'GBK / GB18030']];

  function format(name) {
    var ext = Bridge.extOf(name);
    return ext === 'txt' || ext === 'epub' ? ext : '';
  }

  function unsupported(name) {
    return ['pdf', 'mobi', 'azw3'].indexOf(Bridge.extOf(name)) !== -1;
  }

  function readState() {
    try {
      var data = JSON.parse(localStorage.getItem(KEY));
      if (data && data.books && typeof data.books === 'object') return data;
    } catch (error) {}
    return { books: {}, settings: {} };
  }

  var state = readState();

  function saveState() {
    try {
      localStorage.setItem(KEY, JSON.stringify(state));
      return true;
    } catch (error) { return false; }
  }

  function key(name) { return 'bookcase/' + String(name).trim(); }

  function record(name) {
    return state.books[key(name)] || {};
  }

  function save(name, changes) {
    var id = key(name), previous = state.books[id];
    state.books[id] = Object.assign({}, previous, changes);
    if (saveState()) return true;
    if (previous) state.books[id] = previous;
    else delete state.books[id];
    return false;
  }

  function rename(oldName, newName) {
    if (key(oldName) === key(newName) || !state.books[key(oldName)]) return;
    if (format(newName) === format(oldName)) state.books[key(newName)] = state.books[key(oldName)];
    delete state.books[key(oldName)];
    saveState();
  }

  function remove(name) {
    if (!state.books[key(name)]) return;
    delete state.books[key(name)];
    saveState();
  }

  function settings() { return Object.assign({}, DEFAULTS, state.settings); }
  function saveSettings(values) { state.settings = values; saveState(); }

  function localDay(date) { return [date.getFullYear(), date.getMonth() + 1, date.getDate()].join('-'); }
  function minutesRecord(old, start, end) {
    old = old || {};
    var ended = new Date(end), today = localDay(ended);
    var midnight = new Date(ended.getFullYear(), ended.getMonth(), ended.getDate());
    var elapsed = Math.max(0, end - start);
    return { day: today, today: (today === old.day ? old.today || 0 : 0) + Math.max(0, end - Math.max(start, midnight)),
      total: (old.total || 0) + elapsed };
  }
  function addTime(name, start, end) {
    if (end <= start) return;
    var previous = state.stats;
    state.stats = minutesRecord(state.stats, start, end);
    if (!save(name, { stats: minutesRecord(record(name).stats, start, end) })) state.stats = previous;
  }
  function stats(name) {
    var data = (name ? record(name).stats : state.stats) || {};
    return { today: data.day === localDay(new Date()) ? data.today || 0 : 0, total: data.total || 0 };
  }

  function clearRecent() {
    Object.keys(state.books).forEach(function (id) { delete state.books[id].openedAt; });
    saveState();
  }

  function recent(names) {
    return names.filter(function (name) { return !!record(name).openedAt; }).sort(function (left, right) {
      return record(right).openedAt - record(left).openedAt;
    }).slice(0, 3);
  }

  function native(method) {
    var bridge = window.XinJianBridge;
    return bridge && typeof bridge[method] === 'function' ? bridge[method].bind(bridge) : null;
  }

  function bytes(encoded) {
    if (typeof encoded !== 'string') throw new Error('无法读取书籍内容。');
    var binary = atob(encoded), result = new Uint8Array(binary.length);
    for (var i = 0; i < binary.length; i++) result[i] = binary.charCodeAt(i);
    return result;
  }

  function base64(buffer) {
    var data = new Uint8Array(buffer), chunks = [];
    for (var offset = 0; offset < data.length; offset += 8192) {
      chunks.push(String.fromCharCode.apply(null, data.subarray(offset, offset + 8192)));
    }
    return btoa(chunks.join(''));
  }

  function yieldUi() { return new Promise(function (resolve) { setTimeout(resolve, 0); }); }

  function readBlob(blob, binary) {
    return new Promise(function (resolve, reject) {
      var reader = new FileReader();
      reader.onload = function () { resolve(reader.result); };
      reader.onerror = function () { reject(new Error('读取所选文件失败。')); };
      reader.onabort = reader.onerror;
      if (binary) reader.readAsArrayBuffer(blob);
      else reader.readAsText(blob);
    });
  }

  async function importFile(file) {
    if (!format(file.name)) return Bridge.create(file.name, String(await readBlob(file, false)));
    if (file.size > LIMIT) throw new Error('书籍超过 64 MiB。');
    var name = file.name.trim(), start = native('bookBegin');
    if (!start) {
      if (format(name) === 'epub') throw new Error('请在 Android 应用中导入 EPUB。');
      if (file.size > 1024 * 1024) throw new Error('请在 Android 应用中导入较大的 TXT。');
      return Bridge.create(name, decode(new Uint8Array(await readBlob(file, true)), 'auto').text);
    }
    var token = start(name, file.size);
    if (!token) return false;
    var committed = false;
    try {
      var append = native('bookAppend');
      for (var offset = 0; offset < file.size; offset += CHUNK) {
        var buffer = await readBlob(file.slice(offset, offset + CHUNK), true);
        if (!append(name, token, offset, base64(buffer))) throw new Error('写入所选文件失败。');
      }
      committed = native('bookFinish')(name, token, file.size);
      return committed;
    } finally {
      if (!committed) native('bookCancel')(name, token);
    }
  }

  function exportFile(name) {
    var direct = format(name) && native('bookExport');
    if (direct) return Promise.resolve().then(function () { return direct(name); });
    return Bridge.read(name).then(function (text) { return Bridge.exportOne(name, text); });
  }

  function chooseEncoding(sample, requested) {
    if (requested !== 'auto') return requested;
    if (sample[0] === 255 && sample[1] === 254) return 'utf-16le';
    if (sample[0] === 254 && sample[1] === 255) return 'utf-16be';
    var count = Math.min(512, sample.length) & ~1, even = 0, odd = 0;
    for (var i = 0; i < count; i += 2) {
      if (sample[i] === 0) even++;
      if (sample[i + 1] === 0) odd++;
    }
    if (count >= 8 && even > count / 8 && odd === 0) return 'utf-16be';
    if (count >= 8 && odd > count / 8 && even === 0) return 'utf-16le';
    return 'utf-8';
  }

  function decode(sample, requested) {
    var encoding = chooseEncoding(sample, requested);
    return { text: new TextDecoder(encoding, { fatal: true }).decode(sample), encoding: encoding };
  }

  function segmenter(compact) {
    var sections = [], toc = [];
    var heading = '正文', partial = '', body = '', offset = 0, start = 0;

    function flush() {
      if (body) sections.push(compact ? { title: heading, length: body.length, offset: start } :
        { title: heading, text: body, offset: start });
      body = '';
      start = offset;
    }

    function write(line, complete) {
      var title = complete && line.length <= 160 &&
        /^\s*(?:第\s*[0-9０-９零〇一二两三四五六七八九十百千万上中下]+\s*[章节卷回部篇集]|chapter\s+(?:\d+|[ivxlcdm]+)\b)/i.test(line);
      if (title) {
        flush();
        heading = line.trim();
        toc.push({ title: heading, index: sections.length });
      }
      if (body.length + line.length > SEGMENT) flush();
      body += line;
      offset += line.length;
    }

    return {
      push: function (text) {
        var input = partial + text, startAt = 0;
        for (var end = input.indexOf('\n'); end !== -1; end = input.indexOf('\n', startAt)) {
          appendRange(end + 1, true);
        }
        appendRange(input.length, false);
        partial = input.slice(startAt);

        function appendRange(endAt, complete) {
          while (endAt - startAt > SEGMENT) {
            var at = startAt + SEGMENT;
            if (/[\uDC00-\uDFFF]/.test(input.charAt(at))) at--;
            write(input.slice(startAt, at), false);
            startAt = at;
          }
          if (complete) {
            write(input.slice(startAt, endAt), true);
            startAt = endAt;
          }
        }
      },
      end: function () {
        write(partial, true);
        flush();
        if (!sections.length) sections.push(compact ? { title: '正文', length: 0, offset: 0 } :
          { title: '正文', text: '', offset: 0 });
        if (!toc.length || toc[0].index > 0) toc.unshift({ title: '正文', index: 0 });
        return { sections: sections, toc: toc };
      }
    };
  }

  // End every checkpoint at a complete encoded character, so it can be independently decoded.
  function completeLength(part, encoding) {
    var length = part.length;
    if (encoding === 'utf-16le' || encoding === 'utf-16be') {
      length -= length % 2;
      var high = part[length - (encoding === 'utf-16le' ? 1 : 2)];
      return high >= 0xd8 && high <= 0xdb ? length - 2 : length;
    }
    if (encoding === 'gb18030') {
      for (var i = 0; i < length;) {
        var lead = part[i], next = part[i + 1];
        var size = lead >= 0x81 && lead <= 0xfe ? (next >= 0x30 && next <= 0x39 ? 4 : 2) : 1;
        if (i + size > length) return i;
        i += size;
      }
      return length;
    }
    var at = length - 1;
    while (at >= 0 && (part[at] & 0xc0) === 0x80) at--;
    if (at < 0 || part[at] < 0xc0) return length;
    var expected = part[at] < 0xe0 ? 2 : part[at] < 0xf0 ? 3 : 4;
    return length - at < expected ? at : length;
  }

  async function textBook(name, encoding, current) {
    var size = native('bookSize'), chunk = native('bookChunk'), pieces = segmenter(!!size && !!chunk);
    if (!size || !chunk) {
      var text = await Bridge.read(name);
      pieces.push(text);
      var fallback = pieces.end();
      return Object.assign(fallback, { encoding: 'utf-8', title: name, text: function (i) { return fallback.sections[i].text; } });
    }
    var length = size(name);
    if (length < 0) throw new Error('书籍已移动或删除。');
    if (length > LIMIT) throw new Error('书籍超过 64 MiB。');
    var detected = encoding === 'auto' ? 'utf-8' : encoding;
    var checkpoints = [], characters = 0, cache = new Map();
    for (var offset = 0; offset < length;) {
      if (!current()) return null;
      var requested = Math.min(CHUNK, length - offset);
      try {
        var part = bytes(chunk(name, offset, requested));
        if (part.length !== requested) throw new Error();
        if (!offset) detected = chooseEncoding(part, encoding);
        var count = offset + requested < length ? completeLength(part, detected) : requested;
        if (!count) throw new Error();
        var decoded = decodedChunk(part.subarray(0, count), offset);
        if (decoded.indexOf('\0') !== -1) throw new Error();
        if (decoded.length) checkpoints.push({ byte: offset, count: count, char: characters, end: characters + decoded.length });
        characters += decoded.length;
        pieces.push(decoded);
        offset += count;
      } catch (error) {
        throw new Error('无法用所选编码读取，请在阅读设置中更换编码。');
      }
      if (offset < length) await yieldUi();
    }
    var result = pieces.end();
    result.sections.forEach(function (section, index) {
      Object.defineProperty(section, 'text', { get: function () { return sectionText(index); } });
    });
    return Object.assign(result, { encoding: detected, title: name, text: sectionText });

    function decodedChunk(data, offset) {
      return new TextDecoder(detected, { fatal: true, ignoreBOM: offset > 0 }).decode(data);
    }

    function sectionText(index) {
      var section = result.sections[index], end = section.offset + section.length, output = '';
      var low = 0, high = checkpoints.length;
      while (low < high) {
        var middle = (low + high) >> 1;
        if (checkpoints[middle].end <= section.offset) low = middle + 1;
        else high = middle;
      }
      for (var position = low; position < checkpoints.length && checkpoints[position].char < end; position++) {
        var check = checkpoints[position], decoded = cache.get(position);
        cache.delete(position);
        if (decoded === undefined) {
          var data = bytes(chunk(name, check.byte, check.count));
          if (data.length !== check.count) throw new Error('书籍内容已变化，请重新打开。');
          decoded = decodedChunk(data, check.byte);
        }
        cache.set(position, decoded);
        if (cache.size > 3) cache.delete(cache.keys().next().value);
        output += decoded.slice(Math.max(0, section.offset - check.char), end - check.char);
      }
      return output;
    }
  }

  return {
    format: format, unsupported: unsupported, record: record, save: save, rename: rename, remove: remove,
    settings: settings, defaults: DEFAULTS, saveSettings: saveSettings, recent: recent, clearRecent: clearRecent, native: native,
    addTime: addTime, stats: stats,
    bytes: bytes, decode: decode, importFile: importFile, exportFile: exportFile, textBook: textBook,
    encodings: ENCODINGS
  };
})();
