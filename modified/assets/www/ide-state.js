/* Project editing state is keyed by project ID and exact relative paths. */
var IDEState = (function () {
  'use strict';

  const defaults = Object.freeze({
    engine: 'light', fontSize: 15, lineHeight: 1.55, font: 'mono', tabSize: 4, useTabs: false,
    wrap: false, indent: true, lineNumbers: true, symbols: true, autosave: true,
    matchBrackets: true, folding: true, activeLine: true, indentGuides: true, autocomplete: true, closeBrackets: true,
    gitLines: true, diagnostics: true,
    terminalSize: 14, runMode: 'project', panelHeight: 40
  });
  const layoutKey = id => 'xj:ide:layout:' + id;
  let database;

  function openDrafts() {
    if (database) return database;
    database = new Promise(function (resolve, reject) {
      const request = indexedDB.open('xj-ide-drafts', 1);
      request.onupgradeneeded = () => request.result.createObjectStore('files');
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    }).catch(function (error) { database = null; throw error; });
    return database;
  }

  async function draft(id, path, value) {
    const db = await openDrafts();
    return new Promise(function (resolve, reject) {
      const tx = db.transaction('files', value === undefined ? 'readonly' : 'readwrite');
      const store = tx.objectStore('files');
      const key = [id, path];
      const request = value === undefined ? store.get(key) : value === null ? store.delete(key) : store.put(value, key);
      tx.oncomplete = () => resolve(request.result);
      tx.onabort = () => reject(tx.error);
    });
  }
  async function projectsWithDrafts() {
    const db = await openDrafts();
    return new Promise((resolve, reject) => {
      const tx = db.transaction('files', 'readonly');
      const request = tx.objectStore('files').openKeyCursor();
      const ids = new Set();
      request.onsuccess = () => {
        const cursor = request.result;
        if (!cursor) return;
        if (Array.isArray(cursor.key)) ids.add(cursor.key[0]);
        cursor.continue();
      };
      tx.oncomplete = () => resolve(ids);
      tx.onabort = () => reject(tx.error);
    });
  }
  async function clearProject(id) {
    localStorage.removeItem(layoutKey(id));
    const db = await openDrafts();
    return new Promise(function (resolve, reject) {
      const tx = db.transaction('files', 'readwrite');
      const request = tx.objectStore('files').openCursor();
      request.onsuccess = function () {
        const item = request.result;
        if (!item) return;
        if (Array.isArray(item.key) && item.key[0] === id) item.delete();
        item.continue();
      };
      tx.oncomplete = resolve;
      tx.onabort = () => reject(tx.error);
    });
  }

  function readJSON(key) {
    try { return JSON.parse(localStorage.getItem(key) || 'null'); } catch (_) { return null; }
  }
  function saveJSON(key, value) {
    try { localStorage.setItem(key, JSON.stringify(value)); return true; } catch (_) { return false; }
  }

  function validPath(path) {
    return typeof path === 'string' && path.length <= 800 && path !== '.xinjian-project.json' &&
      path.split('/').length <= 32 && path.split('/').every(part =>
        part && part.length <= 160 && part.trim() === part && part !== '.' && part !== '..' &&
        !/[\\:*?"<>|\u0000-\u001f\u007f-\u009f]/.test(part));
  }

  function layout(id) {
    return readJSON(layoutKey(id)) || {};
  }
  function preferences() {
    const saved = readJSON('xj:ide:settings') || {};
    return Object.assign({}, defaults, saved);
  }
  const normalize = text => text.replace(/\r\n?/g, '\n');

  function project(id, changed) {
    const files = new Map();
    let saving = Promise.resolve(), loading = new Map();
    async function open(path, savedView) {
      if (!validPath(path)) throw new Error('无效的工程文件路径');
      if (files.has(path)) return files.get(path);
      if (loading.has(path)) return loading.get(path);
      const pending = (async function () {
        const disk = await Projects.request('read', id, path);
        let recovery;
        try { recovery = await draft(id, path); } catch (_) { /* A disk read is still usable. */ }
        const base = normalize(disk);
        const eol = /\r\n/.test(disk) && !/[\r\n]/.test(disk.replace(/\r\n/g, '')) ? '\r\n' : '\n';
        const file = Object.assign({}, savedView, {path, disk, base, text: base, eol, epoch: 0});
        if (recovery && recovery.text !== base) {
          file.text = recovery.text;
          file.recovered = true;
          file.conflict = recovery.base !== disk;
        }
        files.set(path, file);
        return file;
      })().finally(function () { loading.delete(path); });
      loading.set(path, pending);
      return pending;
    }
    function isDirty(file) { return file.text !== file.base; }

    function preserve(file) {
      const epoch = file.epoch;
      const task = saving.then(async function () {
        if (files.get(file.path) !== file || epoch !== file.epoch) return;
        await draft(id, file.path, isDirty(file) ? {base: file.disk, text: file.text} : null);
      });
      saving = task.catch(() => {});
      return task;
    }
    function save(file, allowConflict) {
      const task = saving.then(async function () {
        if (files.get(file.path) !== file || !isDirty(file)) return true;
        if (file.conflict && !allowConflict) throw new Error('磁盘文件已变化，请先确认如何处理恢复的草稿。');
        const path = file.path;
        const text = file.text;
        const bytes = file.eol === '\n' ? text : text.replace(/\n/g, file.eol);
        const latest = await Projects.request('read', id, path);
        if (latest !== file.disk && latest !== bytes && !allowConflict) {
          file.conflict = true;
          throw new Error('磁盘文件已变化，当前文本已保留。');
        }
        try {
          if (latest !== bytes && await Projects.request('writeExpected', id, path, JSON.stringify({expected:latest, text:bytes})) !== true) {
            throw new Error('保存失败');
          }
        } catch (error) {
          if (/磁盘文件已变化/.test(error.message)) file.conflict = true;
          throw error;
        }
        file.base = text;
        file.disk = bytes;
        file.conflict = false;
        changed(file);
        return true;
      });
      saving = task.catch(() => {});
      return task.then(async function () {
        try { await preserve(file); } catch (_) { /* Disk save has already completed. */ }
        return true;
      });
    }
    async function drop(file) {
      await saving;
      await draft(id, file.path, null).catch(function (error) { if (isDirty(file)) throw error; });
      files.delete(file.path);
    }
    async function rename(file, path) {
      await saving;
      const old = file.path;
      files.delete(old);
      file.path = path;
      files.set(path, file);
      await draft(id, old, null).catch(() => {});
    }
    async function saveAll() {
      for (const file of files.values()) await save(file, false);
    }
    function stage(changes) {
      const task = saving.then(async function () {
        const db = await openDrafts();
        const stale = () => changes.some(edit => files.get(edit.path) !== edit.file || edit.file.text !== edit.before);
        if (stale()) throw new Error('文件已变化，请重新生成建议。');
        await new Promise(function (resolve, reject) {
          const tx = db.transaction('files', 'readwrite');
          const store = tx.objectStore('files');
          for (const edit of changes) store.put({base:edit.file.disk, text:edit.after}, [id,edit.path]);
          tx.oncomplete = resolve;
          tx.onabort = () => reject(tx.error);
        });
        if (stale()) {
          // Restore drafts to the most recent source rather than apply an obsolete proposal.
          await Promise.all(changes.map(edit => draft(id, edit.path, {base:edit.file.disk, text:edit.file.text})));
          throw new Error('文件已变化，请重新生成建议。');
        }
        for (const edit of changes) { edit.file.text = edit.after; edit.file.epoch++; }
        for (const edit of changes) changed(edit.file);
      });
      saving = task.catch(() => {});
      return task;
    }
    return {files, open, preserve, save, saveAll, isDirty, drop, rename, stage};
  }

  return {defaults, validPath, layout, preferences, project, clearProject, projectsWithDrafts,
    saveLayout: (id, value) => saveJSON(layoutKey(id), value),
    savePreferences: value => saveJSON('xj:ide:settings', value)};
})();
