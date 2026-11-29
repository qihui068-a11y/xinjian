/* Engineering files use their own Android store and keep full relative paths. */
'use strict';

var Projects = (function () {
  var openTabs = new Map();
  function available() { return !!(window.XinJianProjects && typeof window.XinJianProjects.request === 'function'); }
  function request(action, id, path, value) {
    return Promise.resolve().then(function () {
      if (!available()) throw new Error('请在 Android 应用中使用工程管理。');
      var result = JSON.parse(window.XinJianProjects.request(action,
        id == null ? '' : String(id), path == null ? '' : String(path), value == null ? '' : String(value)));
      if (result.error) throw new Error(result.error);
      if ((action === 'move' || action === 'delete') && openTabs.has(id)) {
        var updated = openTabs.get(id).flatMap(function (item) {
          if (item !== path && !item.startsWith(path + '/')) return [item];
          return action === 'move' ? [value + item.slice(path.length)] : [];
        });
        openTabs.set(id, updated);
      }
      return result.data;
    });
  }

  function bytesForBridge(blob) {
    return new Promise(function (resolve, reject) {
      var reader = new FileReader();
      reader.onload = function () { resolve(String(reader.result).split(',')[1]); };
      reader.onerror = function () { reject(new Error('无法读取 ZIP 文件。')); };
      reader.onabort = reader.onerror;
      reader.readAsDataURL(blob);
    });
  }

  async function importFile(file, name, onProgress) {
    var token = await request('importBegin', '', file.size), finished = false;
    try {
      for (var offset = 0; offset < file.size; offset += 256 * 1024) {
        var end = Math.min(file.size, offset + 256 * 1024);
        await request('importChunk', token, offset, await bytesForBridge(file.slice(offset, end)));
        if (onProgress) onProgress(Math.round(end / file.size * 100));
      }
      await new Promise(function (resolve) { setTimeout(resolve, 0); });
      var project = await request('importFinish', token, name);
      finished = true;
      return project;
    } finally {
      if (!finished) await request('importCancel', token).catch(function () {});
    }
  }

  function basename(path) { return path.slice(path.lastIndexOf('/') + 1); }
  function parent(path) { return path.slice(0, Math.max(0, path.lastIndexOf('/'))); }
  function join(folder, name) { return folder ? folder + '/' + name : name; }
  function label(error) { toast(error && error.message || '工程文件操作失败。'); }
  function newFile(id, folder) {
    return inputBox('新建工程文件', '', '例如 main.py').then(async function (name) {
      if (!name) return null;
      if (name.includes('/')) throw new Error('请填写文件名。');
      var path = join(folder, name);
      await request('make', id, path);
      return path;
    });
  }

  return { available: available, request: request, importFile: importFile, basename: basename,
    parent: parent, join: join, label: label, newFile: newFile, openTabs: openTabs };
})();

window.__xjProjectExport = function (state) {
  if (state !== 'cancel') toast(state === 'saved' ? '工程 ZIP 已保存' : '无法保存工程 ZIP');
};
