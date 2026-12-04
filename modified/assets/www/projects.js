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

  async function importAsset(id, path, file) {
    if (file.size > 4 * 1024 * 1024) throw new Error('单文件导入最大为 4 MiB。');
    return request('importAsset', id, path, await bytesForBridge(file));
  }

  const templates = {
    python: {entry:'main.py', files:{'main.py':'from utils import greet\n\nprint(greet("信笺"))\n',
      'utils.py':'def greet(name):\n    return f"你好，{name}"\n'}},
    web: {entry:'index.html', files:{
      'index.html':'<!doctype html>\n<meta charset="utf-8">\n<link rel="stylesheet" href="./style.css">\n<main id="app"></main>\n<script type="module" src="./src/main.js"></script>\n',
      'style.css':'body { font: 18px system-ui; padding: 24px; }\n',
      'src/main.js':'import { greeting } from "./labels.js";\ndocument.querySelector("#app").textContent = greeting;\n',
      'src/labels.js':'export const greeting = "你好，信笺";\n'
    }},
    javascript: {entry:'main.js', files:{'main.js':'console.log("你好，信笺");\n'}},
    java: {entry:'Main.java', files:{'Main.java':'public class Main {\n    public static void main(String[] args) {\n        System.out.println("你好，信笺");\n    }\n}\n'}},
    c: {entry:'main.c', files:{'main.c':'#include <stdio.h>\n\nint main(void) {\n    puts("你好，信笺");\n    return 0;\n}\n'}},
    cpp: {entry:'main.cpp', files:{'main.cpp':'#include <iostream>\n\nint main() {\n    std::cout << "你好，信笺\\n";\n    return 0;\n}\n'}}
  };

  function create(name, template) {
    if (!Object.hasOwn(templates, template)) return request('create', '', name);
    const definition = templates[template];
    const files = Object.entries(definition.files).map(([path, text]) => ({path, text}));
    return request('createTemplate', '', name, JSON.stringify({entry:definition.entry, files}));
  }

  async function importFile(file, name, onProgress, onReady) {
    var token = await request('importBegin', '', file.size), finished = false;
    try {
      for (var offset = 0; offset < file.size; offset += 256 * 1024) {
        var end = Math.min(file.size, offset + 256 * 1024);
        await request('importChunk', token, offset, await bytesForBridge(file.slice(offset, end)));
        if (onProgress) onProgress(Math.round(end / file.size * 100));
      }
      await new Promise(function (resolve) { setTimeout(resolve, 0); });
      var project = onReady ? await onReady(token) : await request('importFinish', token, name);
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
  async function archiveMode(title, hasGit) {
    if (!hasGit) return 'source';
    return sheet(title, [
      {label:'仅源码和工程文件', value:'source'},
      {label:'包含 Git 提交、分支及标签', value:'history'}
    ]);
  }
  function newFile(id, folder) {
    return inputBox('新建工程文件', '', '例如 main.py').then(async function (name) {
      if (!name) return null;
      if (name.includes('/')) throw new Error('请填写文件名。');
      var path = join(folder, name);
      await request('make', id, path);
      return path;
    });
  }

  return { available: available, request: request, importFile: importFile, importAsset: importAsset, create: create, basename: basename,
    archiveMode: archiveMode,
    parent: parent, join: join, label: label, newFile: newFile, openTabs: openTabs };
})();

window.__xjProjectExport = function (state) {
  if (state !== 'cancel') toast(state === 'saved' ? '工程 ZIP 已保存' : '无法保存工程 ZIP');
};
