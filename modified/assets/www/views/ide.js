/* Professional workbench. The bookshelf's plain editor keeps its existing route. */
'use strict';

VIEWS.ide = function (el, params) {
  el.classList.add('pro-ide');
  const id = params.id;
  const settings = IDEState.preferences();
  const saved = IDEState.layout(id);
  const viewPositions = new Map(Object.entries(saved.positions || {}));
  const tabs = [];
  const tabRows = new Map(), fileRows = new Map();
  const collapsed = new Set(Array.isArray(saved.collapsed) ? saved.collapsed : []);
  const jobs = new Map();
  const updates = new AbortController();
  let active, adapter, info, dead = false, ticket = 0, busy = false, runIssue, pendingRun = 0;
  let applying = false;
  let runTab = 'terminal', saveIssue = '';
  const config = Object.assign({mode: 'project', args: [], stdin: '', cwd: '', interactive: true}, saved.run);
  const icon = (act, name, label) => '<button class="icon-btn" type="button" data-ide="' + act +
    '" aria-label="' + label + '" title="' + label + '">' + svg(name) + '</button>';

  el.innerHTML = '<header class="pro-top">' +
    icon('back', 'back', '返回工程管理') + icon('tree', 'folder', '资源管理器') +
    '<div class="pro-title"><strong></strong><small></small></div>' +
    icon('run', 'play', '运行') + '<button data-ide="stop" class="icon-btn" disabled aria-label="停止运行">' +
    svg('stop') + '<span class="sr-only">停止</span></button>' +
    icon('more', 'more', '工程操作') + '</header>' +
    '<div class="pro-tabs" role="tablist" aria-label="打开的文件"></div>' +
    '<div class="pro-work"><button class="pro-scrim" data-ide="tree" aria-label="关闭资源管理器" hidden></button>' +
    '<aside class="pro-explorer" aria-label="资源管理器" hidden><header><strong>资源管理器</strong>' +
    icon('file','file-plus','新建文件') + icon('folder','folder-plus','新建文件夹') +
    icon('tree','close','关闭目录') + '</header>' +
    '<label class="pro-search">' + svg('search') + '<input aria-label="搜索工程文件" type="search" placeholder="搜索文件"></label>' +
    '<div class="pro-files"></div></aside>' +
    '<div class="pro-edit-column"><div class="pro-editor"></div><p class="pro-empty" role="status">正在打开工程…</p></div></div>' +
    '<section class="pro-bottom"><div class="pro-resize" role="separator" tabindex="0" aria-orientation="horizontal" aria-label="调整运行面板高度"></div>' +
    '<div class="pro-panels" role="tablist" aria-label="运行面板">' +
    ['terminal:终端','issues:问题','output:输出','fuo:FUO'].map(function (item) {
      const [key,label] = item.split(':');
      return '<button type="button" role="tab" data-panel="' + key + '" aria-selected="false">' + label + '</button>';
    }).join('') + '<button type="button" data-ide="collapse" aria-label="展开或收起运行面板">' + svg('chevron') + '</button></div>' +
    '<div class="pro-panel-content" hidden><section class="pro-run run-panel" hidden>' +
    '<div class="run-status" role="status"></div><div class="run-body"></div><div class="run-actions" hidden>' +
    '<button type="button" class="run-clear">清屏</button><button type="button" class="run-copy">复制</button>' +
    '<button type="button" class="run-repeat" hidden>重新运行</button></div></section>' +
    '<section class="pro-issues" hidden></section><section class="pro-fuo" hidden></section>' +
    '<p class="pro-run-empty">等待运行</p></div></section>' +
    '<div class="pro-status"><span data-caret></span><span data-ide-language></span><span data-save role="status"></span>' +
    '<button type="button" data-ide="settings" aria-label="编辑器设置">' + svg('more') + '</button></div>' +
    '<div class="pro-symbols" data-keep-focus hidden></div>' +
    '<input class="pro-import" type="file" hidden>';
  const get = selector => el.querySelector(selector);
  const host = get('.pro-editor'), empty = get('.pro-empty'), tabbar = get('.pro-tabs');
  const explorer = get('.pro-explorer'), files = get('.pro-files');
  const panel = get('.pro-panel-content'), run = get('.pro-run');
  const model = IDEState.project(id, refresh);
  const runner = CodeRunner.attach(run, function (visible) {
    if (visible) showPanel(runTab === 'output' ? 'output' : 'terminal');
    else updatePanel();
  }, get('[data-ide=stop]'), function (issue) {
    runIssue = issue;
    renderIssue();
  }, function (running) {
    get('[data-ide=run]').disabled = running;
  });
  const fuo = IDEAssistant.attach(get('.pro-fuo'), {model, capture, current: () => active, issue: () => runIssue,
    files: () => info ? info.nodes : [], selection: () => adapter && adapter.getSelection(), applyBatch});

  let currentHeight = Number.isFinite(saved.panelHeight) ? Math.max(20, Math.min(78, saved.panelHeight)) : 40;
  el.style.setProperty('--pro-panel-height', currentHeight + '%');
  let layoutTimer = 0;

  function layout() {
    return IDEState.saveLayout(id, {tabs: tabs.slice(), active: active && active.path,
      positions: Object.fromEntries(viewPositions), collapsed: [...collapsed], run: config, panelHeight: currentHeight});
  }
  function saveLayoutSoon() {
    clearTimeout(layoutTimer);
    layoutTimer = setTimeout(function () { capture(false); layout(); }, 300);
  }
  function tabState(file) {
    viewPositions.set(file.path, {selection: file.selection, scroll: file.scroll});
  }
  function capture(checkpoint) {
    if (!adapter || !active || adapter.isComposing()) return;
    const snapshot = adapter.snapshot();
    if (snapshot.text !== active.text) {
      active.text = snapshot.text;
      active.epoch++;
    }
    Object.assign(active, snapshot);
    tabState(active);
    if (checkpoint) layout();
    return active;
  }

  function refresh(file) {
    if (dead) return;
    const dirty = file && model.isDirty(file);
    if (file) for (const node of [tabRows.get(file.path), fileRows.get(file.path)]) {
      if (node) node.classList.toggle('is-dirty', dirty);
    }
    const special = active && (active.conflict ? '草稿冲突' : model.isDirty(active) ? saveIssue || '未保存' : '已保存');
    get('[data-save]').textContent = special || '';
    if (active) {
      const cursor = adapter ? adapter.getCursor() : 0;
      const chunks = active.text.slice(0, cursor).split('\n');
      get('[data-caret]').textContent = chunks.length + ':' + (chunks[chunks.length - 1].length + 1);
      get('[data-ide-language]').textContent = active.language.toUpperCase() + (adapter && adapter.kind === 'cm6' ? ' · CM6 实验' : ' · 轻量');
    } else {
      get('[data-caret]').textContent = '';
      get('[data-ide-language]').textContent = '';
    }
  }
  function clearJobs(file) {
    const job = jobs.get(file);
    if (job) { clearTimeout(job.draft); clearTimeout(job.save); jobs.delete(file); }
  }
  function failSave(error) {
    saveIssue = '保存失败';
    if (!dead) get('[data-save]').title = error.message;
    refresh(active);
  }
  function changeFile(file, autosave) {
    if (!file || dead) return;
    clearJobs(file);
    saveIssue = '';
    get('[data-save]').title = '';
    refresh(file);
    const job = {
      draft: setTimeout(function () { model.preserve(file).catch(failSave); }, 160),
      save: autosave && settings.autosave ? setTimeout(function () { model.save(file, false).catch(failSave); }, 950) : 0
    };
    jobs.set(file, job);
    saveLayoutSoon();
  }
  function afterEdit(finished) {
    if (!applying && finished && capture(false)) changeFile(active, true);
  }

  function renderTabs() {
    const scroll = tabbar.scrollLeft;
    tabbar.innerHTML = tabs.map(function (path) {
      const name = Projects.basename(path);
      const file = model.files.get(path);
      return '<div class="pro-tab' + (file === active ? ' active' : '') + '">' +
        '<button type="button" role="tab" aria-selected="' + (file === active) + '" class="' +
        (file && model.isDirty(file) ? 'is-dirty' : '') + '" data-tab-open="' + esc(path) + '" title="' + esc(path) + '">' +
        svg('file-code') + '<span>' + esc(name) + '</span></button>' +
        '<button type="button" data-tab-close="' + esc(path) + '" aria-label="关闭 ' + esc(name) + '">×</button></div>';
    }).join('');
    tabRows.clear();
    for (const row of tabbar.querySelectorAll('[data-tab-open]')) tabRows.set(row.dataset.tabOpen, row);
    tabbar.scrollLeft = scroll;
  }
  function renderTree() {
    if (!info) return;
    const query = get('.pro-search input').value.trim().toLowerCase();
    const oldScroll = files.scrollTop;
    const children = new Map();
    for (const node of info.nodes) {
      const folder = Projects.parent(node.path);
      if (!children.has(folder)) children.set(folder, []);
      children.get(folder).push(node);
    }
    function row(node, depth) {
      const file = model.files.get(node.path);
      const selected = !!active && active.path === node.path;
      const path = esc(node.path), name = esc(Projects.basename(node.path));
      return '<div class="pro-file-row" style="--pro-depth:' + Math.min(depth, 7) + '">' +
        '<button type="button" data-open="' + path + '" class="' + (selected ? 'active ' : '') +
        (file && model.isDirty(file) ? 'is-dirty' : '') + '"' + (node.directory ? ' aria-expanded="' + !collapsed.has(node.path) + '"' : '') +
        ' title="' + path + '">' + svg(node.directory ? 'folder' : 'file-code') + '<span>' + name + '</span>' +
        (node.path === info.entry ? '<small>入口</small>' : '') + '</button>' +
        '<button type="button" data-node-menu="' + path + '" aria-label="' + name + '的操作">' + svg('more') + '</button></div>';
    }
    function branch(folder, depth) {
      return (children.get(folder) || []).slice().sort((a,b) => Number(b.directory) - Number(a.directory) ||
        a.path.localeCompare(b.path, 'zh-CN', {numeric: true})).map(function (node) {
        return row(node, depth) + (node.directory && !collapsed.has(node.path) ? branch(node.path, depth + 1) : '');
      }).join('');
    }
    files.innerHTML = (query ? info.nodes.filter(node => node.path.toLowerCase().includes(query)).map(node => row(node, 0)).join('') :
      branch('', 0)) || '<p class="pro-message">' + (query ? '没有匹配的文件' : '工程目录为空') + '</p>';
    fileRows.clear();
    for (const row of files.querySelectorAll('[data-open]')) fileRows.set(row.dataset.open, row);
    files.scrollTop = oldScroll;
  }

  async function reload() {
    const result = await Projects.request('tree', id);
    if (dead) return;
    info = result;
    get('.pro-title strong').textContent = info.name;
    get('.pro-title small').textContent = info.entry ? '入口 ' + info.entry : '未设置入口';
    renderTree();
  }
  function setExplorer(visible) {
    explorer.hidden = !visible;
    get('.pro-scrim').hidden = !visible;
    el.classList.toggle('tree-open', visible);
  }
  function renderSymbols() {
    const box = get('.pro-symbols');
    const keys = active ? EditorTools.keys(active.language) : [];
    box.innerHTML = '<button data-edit="Tab">Tab</button><button data-edit="left" aria-label="光标左移">←</button>' +
      '<button data-edit="right" aria-label="光标右移">→</button>' + keys.map(key =>
        '<button data-symbol="' + esc(key) + '">' + esc(key) + '</button>').join('') +
      '<button data-edit="undo" aria-label="撤销">↶</button><button data-edit="redo" aria-label="重做">↷</button>';
    keyboard();
  }
  function keyboard() {
    const viewport = window.visualViewport;
    const open = viewport && window.innerHeight - viewport.height > 100;
    const native = document.documentElement.classList.contains('editor-ime-visible');
    get('.pro-symbols').hidden = !active || !settings.symbols || !host.contains(document.activeElement) || (!open && !native);
  }
  async function openFile(path, remount) {
    if (!path || dead || applying) return false;
    if (adapter && adapter.isComposing()) { toast('请先完成输入法选词'); return false; }
    if (active && active.path === path && !remount) return true;
    const change = ++ticket;
    const old = capture(false);
    if (old && settings.autosave) model.save(old, false).catch(failSave);
    if (remount && adapter) adapter.setReadOnly(true);
    const mount = document.createElement('div');
    mount.className = 'pro-engine-host';
    mount.hidden = true;
    let next;
    try {
      const file = await model.open(path, viewPositions.get(path));
      if (dead || change !== ticket) return false;
      file.language = path.includes('.') ? path.split('.').pop().toLowerCase() : 'txt';
      if (file.undo && file.lightText !== file.text) { file.undo = []; file.redo = []; }
      host.append(mount);
      try {
        next = await EditorAdapter.mount(mount, file, afterEdit, settings);
      } catch (error) {
        if (settings.engine !== 'cm6') throw error;
        settings.engine = 'light';
        IDEState.savePreferences(settings);
        mount.replaceChildren();
        next = await EditorAdapter.mount(mount, file, afterEdit, settings);
        toast('CodeMirror 加载失败，已回到轻量编辑器');
      }
      if (dead || change !== ticket || (adapter && adapter.isComposing())) return false;
      const leaving = capture(false);
      if (leaving && adapter.kind === 'light') leaving.lightText = leaving.text;
      if (adapter) adapter.destroy();
      for (const child of Array.from(host.children)) if (child !== mount) child.remove();
      active = file;
      adapter = next;
      next = null;
      mount.hidden = false;
      if (active.scroll) adapter.setScroll(active.scroll);
      empty.hidden = true;
      if (!tabs.includes(path)) tabs.push(path);
      if (window.innerWidth < 850) setExplorer(false);
      renderTabs();
      renderTree();
      renderSymbols();
      refresh(active);
      layout();
      if (file.conflict) toast('检测到磁盘内容变化，已保留恢复的草稿');
      return true;
    } finally {
      if (next) next.destroy();
      if (mount.hidden) mount.remove();
      if (!dead && change === ticket && adapter) adapter.setReadOnly(false);
    }
  }

  async function saveActive() {
    if (!adapter || adapter.isComposing()) return toast('请先完成输入');
    const file = capture(true);
    if (!file) return;
    const accepted = !file.conflict || await confirmBox('磁盘文件已变化，是否用当前草稿替换？', '保存草稿');
    if (!accepted) return;
    await model.save(file, file.conflict);
    refresh(file);
  }
  async function closeTab(path) {
    if (active && active.path === path && adapter.isComposing()) return toast('请先完成输入');
    capture(false);
    const file = model.files.get(path);
    if (file && model.isDirty(file)) {
      const choice = await sheet('关闭未保存的文件', [
        {label: '保存并关闭', value: 'save'}, {label: '放弃并关闭', value: 'discard'}
      ]);
      if (!choice || dead) return;
      if (choice === 'save') await model.save(file, false);
    }
    if (file) {
      clearJobs(file);
      await model.drop(file);
    }
    const index = tabs.indexOf(path);
    if (index < 0) return;
    tabs.splice(index, 1);
    if (file === active) {
      adapter.destroy();
      host.replaceChildren();
      adapter = active = null;
      if (tabs.length) await openFile(tabs[Math.min(index, tabs.length - 1)]);
      else { empty.textContent = '从资源管理器打开文件'; empty.hidden = false; }
    }
    renderTabs(); renderTree(); renderSymbols(); refresh(active); layout();
  }

  async function treeMenu(path, button) {
    const node = info.nodes.find(item => item.path === path);
    if (!node) return;
    const choice = await popover((node.directory ?
      [{label:'新建文件', value:'file'}, {label:'新建文件夹', value:'folder'}, {label:'导入到文件夹', value:'import'}] :
      [{label:'设为入口', value:'entry'}]).concat([
      {label:'重命名', value:'rename'}, {label:'移动', value:'move'},
      {label:'复制', value:'copy'}, {label:'删除', value:'delete'}
    ]), button);
    if (!choice || dead) return;
    if (['file','folder','import'].includes(choice)) return createItem(choice, path);
    if (choice === 'entry') { await Projects.request('entry', id, path); return reload(); }
    if (adapter && adapter.isComposing()) return toast('请先完成输入');
    capture(false);
    await model.saveAll();
    if (choice === 'delete') {
      if (!await confirmBox('删除「' + path + '」及其内容？', '删除') || dead) return;
      capture(false);
      await model.saveAll();
      await Projects.request('delete', id, path);
      await remap(path, '');
      return reload();
    }
    let target;
    if (choice === 'rename') {
      const name = await inputBox('重命名', Projects.basename(path), '新名称');
      if (!name || name.includes('/')) return;
      target = Projects.join(Projects.parent(path), name);
    } else {
      const folders = [{label: '工程根目录', value: '/'}].concat(info.nodes.filter(node => node.directory &&
        node.path !== path && !node.path.startsWith(path + '/')).map(node => ({label:node.path,value:node.path})));
      const folder = await sheet(choice === 'copy' ? '复制到' : '移动到', folders);
      if (!folder) return;
      const name = choice === 'copy' && (folder === '/' ? '' : folder) === Projects.parent(path) ?
        await inputBox('副本名称', '副本-' + Projects.basename(path), '新名称') : Projects.basename(path);
      if (!name || name.includes('/')) return;
      target = Projects.join(folder === '/' ? '' : folder, name);
    }
    if (dead || path === target) return;
    capture(false);
    await model.saveAll();
    await Projects.request(choice === 'copy' ? 'copy' : 'move', id, path, target);
    if (choice !== 'copy') await remap(path, target);
    await reload();
  }
  async function remap(from, to) {
    const includes = path => path === from || path.startsWith(from + '/');
    const old = active && active.path;
    for (const file of [...model.files.values()]) {
      if (!includes(file.path)) continue;
      clearJobs(file);
      await model.drop(file);
    }
    for (let i = tabs.length - 1; i >= 0; i--) {
      if (!includes(tabs[i])) continue;
      const path = tabs[i];
      const state = viewPositions.get(path);
      viewPositions.delete(path);
      if (to) {
        tabs[i] = to + path.slice(from.length);
        if (state) viewPositions.set(tabs[i], state);
      } else tabs.splice(i, 1);
    }
    if (old && includes(old)) {
      adapter.destroy();
      host.replaceChildren();
      adapter = active = null;
      const next = to ? to + old.slice(from.length) : tabs[0];
      if (next) await openFile(next);
      else { empty.textContent = '从资源管理器打开文件'; empty.hidden = false; }
    }
    renderTabs(); renderSymbols(); refresh(active); layout();
  }

  let importFolder = '';
  async function createItem(which, folder) {
    if (which === 'import') {
      importFolder = folder;
      get('.pro-import').click();
      return;
    }
    if (which === 'file') {
      const path = await Projects.newFile(id, folder);
      if (path && !dead) { collapsed.delete(folder); await reload(); await openFile(path); }
    } else {
      const name = await inputBox('新建文件夹', '', '文件夹名称');
      if (name && !name.includes('/') && !dead) {
        await Projects.request('mkdir', id, Projects.join(folder, name));
        collapsed.delete(folder);
        await reload();
      }
    }
  }

  function updatePanel() {
    for (const button of el.querySelectorAll('[data-panel]')) button.setAttribute('aria-selected', !panel.hidden && button.dataset.panel === runTab);
    run.classList.toggle('pro-run-inactive', runTab !== 'terminal' && runTab !== 'output');
    run.classList.toggle('pro-artifacts-only', runTab === 'output');
    get('.pro-issues').hidden = runTab !== 'issues';
    get('.pro-fuo').hidden = runTab !== 'fuo';
    get('.pro-run-empty').hidden = !(run.hidden && (runTab === 'terminal' || runTab === 'output'));
  }
  function showPanel(tab) {
    runTab = tab;
    panel.hidden = false;
    updatePanel();
  }
  function renderIssue() {
    const area = get('.pro-issues');
    area.replaceChildren();
    if (!runIssue) { area.textContent = '暂无运行诊断'; return; }
    const button = document.createElement('button');
    button.type = 'button';
    button.textContent = [runIssue.path, runIssue.line + ':' + runIssue.column, runIssue.message].filter(Boolean).join(' · ');
    button.onclick = async function () {
      if (!runIssue.path || await openFile(runIssue.path)) gotoLine(runIssue.line, runIssue.column);
    };
    area.append(button);
  }
  function gotoLine(line, column) {
    if (!adapter) return;
    const split = adapter.getText().split('\n');
    const index = Math.max(0, Math.min(split.length - 1, line - 1));
    const start = split.slice(0, index).reduce((total, value) => total + value.length + 1, 0);
    adapter.reveal(start + Math.max(0, Math.min(split[index].length, (column || 1) - 1)));
    adapter.focus();
    refresh(active);
  }
  async function applyBatch(changes) {
    if (applying || adapter && adapter.isComposing()) throw new Error('请先完成输入。');
    capture(false);
    const editor = adapter;
    applying = true;
    if (editor) editor.setReadOnly(true);
    try {
      for (const edit of changes) clearJobs(edit.file);
      await model.stage(changes);
      if (!dead && active && changes.some(edit => edit.file === active) && editor === adapter) {
        editor.setReadOnly(false);
        editor.setText(active.text);
        capture(true);
      }
      refresh(active);
    } finally {
      if (!dead && editor === adapter && editor) editor.setReadOnly(false);
      applying = false;
    }
  }
  async function runIDE() {
    if (!info || (adapter && adapter.isComposing())) return toast('请先完成输入或等待工程打开');
    capture(true);
    runIssue = null;
    renderIssue();
    const generation = ++pendingRun;
    const entry = config.mode === 'file' ? active && active.path : info.entry;
    if (!entry) return toast(config.mode === 'file' ? '请先打开文件' : '请先设置工程入口');
    showPanel('terminal');
    const selection = () => generation === pendingRun && !dead;
    const job = await IDEProjectRun.prepare(id, entry, info.nodes, model.files, config);
    if (!selection()) return;
    if (job.kind === 'preview') {
      await model.saveAll();
      if (!selection()) return;
      if ([...model.files.values()].some(model.isDirty)) throw new Error('预览前请保存最新内容');
      await Projects.request('preview', id, entry);
    } else if (job.kind !== 'single') {
      if (job.kind === 'remote-java') job.ensureFresh = async function () {
        if (adapter && adapter.isComposing()) throw new Error('请先完成输入并重新确认运行范围。');
        capture(false);
        await reload();
        if (dead || !info || info.entry !== entry || config.mode === 'file') throw new Error('工程入口已变化，请重新运行。');
        const check = await IDEProjectRun.prepare(id, entry, info.nodes, model.files, config);
        if (JSON.stringify(check.payload) !== JSON.stringify(job.payload) ||
            JSON.stringify(check.names) !== JSON.stringify(job.names)) throw new Error('代码或发送范围已变化，请重新运行后确认。');
      };
      runner.startProject(job, runIDE);
    } else {
      runner.start(() => job.source, job.name, job.ext);
    }
  }

  function settingButton(label, key) {
    const checkbox = document.createElement('input');
    checkbox.type = 'checkbox';
    checkbox.checked = settings[key];
    checkbox.name = key;
    const item = document.createElement('label');
    item.append(checkbox, ' ' + label);
    return item;
  }
  async function form(title, make) {
    const form = document.createElement('form');
    const wrapper = document.createElement('section');
    wrapper.className = 'pro-form';
    const heading = document.createElement('h2');
    heading.textContent = title;
    form.className = 'pro-form-fields';
    wrapper.append(heading, form);
    make(form);
    const actions = document.createElement('div');
    actions.className = 'pro-form-actions';
    actions.innerHTML = '<button type="button">取消</button><button type="submit">应用</button>';
    form.append(actions);
    el.append(wrapper);
    return new Promise(function (resolve) {
      const layer = Back.open(() => finish(null));
      function finish(value) { Back.done(layer); wrapper.remove(); resolve(value); }
      actions.firstElementChild.onclick = () => finish(null);
      form.onsubmit = event => { event.preventDefault(); finish(new FormData(form)); };
    });
  }

  function field(form, title, name, value, options) {
    const label = document.createElement('label');
    label.append(title);
    const input = document.createElement(options ? 'select' : name === 'stdin' ? 'textarea' : 'input');
    input.name = name;
    for (const [key, text] of options || []) input.append(new Option(text, key));
    input.value = value;
    label.append(input);
    form.append(label);
  }
  async function runConfig() {
    const data = await form('运行配置', function (form) {
      field(form, '运行方式', 'mode', config.mode, [['project','运行整个工程'],['file','运行当前文件']]);
      field(form, '工程入口', 'entry', info.entry, [['','未设置']].concat(info.nodes.filter(node => !node.directory).map(node => [node.path,node.path])));
      field(form, 'Python 工作目录', 'cwd', config.cwd, [['','工程根目录']].concat(info.nodes.filter(node => node.directory).map(node => [node.path,node.path])));
      field(form, 'Python／C 与 C++ 参数（每行一个）', 'args', (config.args || []).join('\n'));
      form.querySelector('[name=args]').replaceWith(Object.assign(document.createElement('textarea'), {name:'args', value:(config.args || []).join('\n')}));
      field(form, '预填标准输入', 'stdin', config.stdin);
      field(form, '本地 Python／C 与 C++ 输入方式', 'interactive', config.interactive ? 'live' : 'batch',
        [['live','运行中可继续输入'],['batch','仅用预填输入']]);
    });
    if (!data || dead) return;
    const path = data.get('entry');
    if (path !== info.entry) await Projects.request('entry', id, path);
    Object.assign(config, {mode:data.get('mode'), cwd:data.get('cwd'), stdin:RunIO.stdin(data.get('stdin')),
      args:data.get('args').split('\n').filter(Boolean), interactive:data.get('interactive') === 'live'});
    layout();
    await reload();
  }
  async function editorSettings() {
    const data = await form('工程编辑器设置', function (form) {
      field(form, '编辑器内核', 'engine', settings.engine, [['light','轻量编辑器'],['cm6','CodeMirror 6（实验）']]);
      field(form, '字体', 'font', settings.font, [['mono','系统等宽'],['system','系统界面字体']]);
      field(form, '字号', 'fontSize', settings.fontSize);
      field(form, '行高', 'lineHeight', settings.lineHeight);
      field(form, 'Tab 宽度', 'tabSize', settings.tabSize);
      for (const [key, label] of Object.entries({useTabs:'用 Tab 缩进', wrap:'自动换行', indent:'自动缩进',
        lineNumbers:'行号', symbols:'键盘上沿快捷符号', autosave:'自动保存', matchBrackets:'CM6 括号匹配',
        activeLine:'CM6 当前行高亮', folding:'CM6 代码折叠', autocomplete:'轻量内核关键词及片段补全',
        closeBrackets:'自动闭合括号和引号'})) form.append(settingButton(label, key));
      const reset = document.createElement('button');
      reset.type = 'button';
      reset.textContent = '恢复默认';
      reset.onclick = function () {
        for (const [key,value] of Object.entries(IDEState.defaults)) {
          const control = form.elements.namedItem(key);
          if (control) { if (control.type === 'checkbox') control.checked = value; else control.value = value; }
        }
      };
      form.append(reset);
    });
    if (!data || dead) return;
    if (adapter && adapter.isComposing()) return toast('请先完成输入');
    const previous = settings.engine;
    const bounded = (key, min, max, fallback) => Math.max(min, Math.min(max, Number(data.get(key)) || fallback));
    Object.assign(settings,{engine:data.get('engine'), font:data.get('font'), fontSize:bounded('fontSize',11,30,15),
      lineHeight:bounded('lineHeight',1.2,2.5,1.55), tabSize:Math.round(bounded('tabSize',1,8,4))});
    for (const key of Object.keys(settings)) if (typeof settings[key] === 'boolean') settings[key] = data.has(key);
    IDEState.savePreferences(settings);
    if (adapter && previous !== settings.engine) {
      await openFile(active.path, true);
      if (adapter && adapter.kind !== previous) toast('已保留当前内容和选区，撤销历史按内核保留');
    } else if (adapter) adapter.configure(settings);
    keyboard();
  }

  async function searchSource() {
    if (!adapter) return;
    const data = await form('查找与替换', function (form) {
      field(form, '查找', 'find', adapter.getSelectedText());
      field(form, '替换文本', 'replace', '');
      field(form, '操作', 'mode', 'find', [['find','查找下一处'],['replace','替换一处'],['all','全部替换']]);
    });
    if (!data || dead || !adapter) return;
    const needle = data.get('find');
    if (!needle) return;
    const current = adapter.getText();
    const mode = data.get('mode');
    const from = adapter.find(needle, adapter.getCursor());
    if (from < 0) return toast('未找到匹配项');
    if (mode === 'all') {
      const count = current.split(needle).length - 1;
      if (await confirmBox('替换全部 ' + count + ' 处？', '全部替换') && !dead && adapter.getText() === current) {
        adapter.setText(current.split(needle).join(data.get('replace')));
      }
    } else if (mode === 'replace') adapter.replace(data.get('replace'), from, from + needle.length);
    else { adapter.reveal(from); adapter.setSelection(from, from + needle.length); adapter.focus(); }
  }
  async function more(button) {
    const actions = [
      {label:'保存文件', value:'save'},{label:'查找与替换',value:'find'},{label:'跳转到行',value:'line'},
      {label:'编辑操作',value:'edit'},{label:'运行配置',value:'config'},{label:'工程编辑器设置',value:'settings'},
      {label:'导入文件',value:'import'},{label:'导出工程 ZIP',value:'export'}
    ];
    const action = await popover(actions, button);
    if (dead) return;
    if (action === 'save') return saveActive();
    if (action === 'find') return searchSource();
    if (action === 'settings') return editorSettings();
    if (action === 'config') return runConfig();
    if (action === 'import') return createItem('import', '');
    if (action === 'export') {
      capture(true);
      await model.saveAll();
      return Projects.request('export', id);
    }
    if (action === 'line') {
      const line = Number(await inputBox('跳转到行', '', '行号'));
      if (line > 0) gotoLine(Math.floor(line), 1);
    }
    if (action === 'edit' && adapter && !adapter.isComposing()) {
      const command = await sheet('编辑操作', [
        {label:'复制当前行',value:'duplicate'},{label:'删除当前行',value:'delete'},{label:'切换行注释',value:'comment'},
        {label:'缩进',value:'indent'},{label:'取消缩进',value:'unindent'},{label:'格式化',value:'format'},
        {label:'添加快捷符号',value:'symbol'}
      ].filter(item => item.value !== 'format' || EditorTools.canFormat(active.language)));
      if (!command || dead || !adapter || adapter.isComposing()) return;
      if (command === 'symbol') {
        const key = await inputBox('添加快捷符号', '', '符号');
        if (key) { EditorTools.changeKey(active.language, key, true); renderSymbols(); }
      } else if (command === 'format') adapter.setText(EditorTools.format(adapter.getText(), active.language));
      else editLines(command);
    }
  }
  function editLines(command) {
    const value = adapter.getText();
    const range = adapter.getSelection();
    const start = value.lastIndexOf('\n', Math.min(range.anchor, range.head) - 1) + 1;
    const next = value.indexOf('\n', Math.max(range.anchor, range.head));
    const end = next < 0 ? value.length : next;
    const lines = value.slice(start,end);
    const indent = settings.useTabs ? '\t' : ' '.repeat(settings.tabSize);
    const marker = /^(py|pyw|python|sh|rb|yml|yaml)$/.test(active.language) ? '#' : '//';
    if (command === 'duplicate') adapter.replace(lines + '\n', start, start);
    if (command === 'delete') adapter.replace('', start, end < value.length ? end + 1 : end);
    if (command === 'indent') adapter.replace(indent + lines.split('\n').join('\n' + indent), start, end);
    if (command === 'unindent') adapter.replace(lines.split('\n').map(line =>
      line.startsWith('\t') ? line.slice(1) : line.replace(new RegExp('^ {1,' + settings.tabSize + '}'), '')).join('\n'), start, end);
    if (command === 'comment') {
      const all = lines.split('\n');
      const remove = all.every(line => line.trimStart().startsWith(marker));
      adapter.replace(all.map(line => line.replace(/^([ \t]*)(.*)$/, function (_, space, code) {
        return space + (remove ? code.slice(marker.length).replace(/^ /, '') : marker + ' ' + code);
      })).join('\n'), start, end);
    }
  }
  function symbol(button) {
    if (!adapter || adapter.isComposing()) return;
    const key = button.dataset.edit || button.dataset.symbol;
    if (key === 'undo' || key === 'redo') adapter[key]();
    else if (key === 'left' || key === 'right') adapter.setCursor(adapter.getCursor() + (key === 'left' ? -1 : 1));
    else if (key === 'Tab') adapter.replace(settings.useTabs ? '\t' : ' '.repeat(settings.tabSize));
    else {
      const [left,right] = EditorTools.parts(key);
      const {anchor,head} = adapter.getSelection();
      const start = Math.min(anchor,head), stop = Math.max(anchor,head);
      const value = adapter.getSelectedText();
      adapter.replace(left + value + right, start, stop, start + left.length + value.length);
    }
    adapter.focus();
    refresh(active);
  }

  async function leave() {
    if (busy || applying) return;
    if (adapter && adapter.isComposing()) return toast('请先完成输入');
    busy = true;
    try {
      capture(true);
      for (const file of model.files.values()) {
        if (settings.autosave && model.isDirty(file)) await model.save(file, false).catch(failSave);
        if (model.isDirty(file)) await model.preserve(file);
      }
      ++pendingRun;
      Nav.back();
    } catch (error) { failSave(error); toast('草稿保存失败，请留在当前工程重试'); }
    finally { busy = false; }
  }

  const reportError = error => toast(error && error.message || '工程操作失败');
  el.addEventListener('click', function (event) {
    const button = event.target.closest('button');
    if (!button) return;
    const action = async function () {
      if (button.dataset.tabOpen) return openFile(button.dataset.tabOpen);
      if (button.dataset.tabClose) return closeTab(button.dataset.tabClose);
      if (button.dataset.panel) return showPanel(button.dataset.panel);
      if (button.dataset.symbol || button.dataset.edit) return symbol(button);
      if (button.dataset.open && info) {
        const node = info.nodes.find(item => item.path === button.dataset.open);
        if (node && node.directory) {
          if (collapsed.has(node.path)) collapsed.delete(node.path); else collapsed.add(node.path);
          renderTree(); layout(); return;
        }
        return openFile(button.dataset.open);
      }
      if (button.dataset.nodeMenu) return treeMenu(button.dataset.nodeMenu, button);
      switch (button.dataset.ide) {
        case 'back': return leave();
        case 'tree': return setExplorer(explorer.hidden);
        case 'stop': ++pendingRun; return runner.cancel();
        case 'run': return runIDE();
        case 'more': return info && more(button);
        case 'file': case 'folder': return info && createItem(button.dataset.ide, '');
        case 'settings': return editorSettings();
        case 'collapse': panel.hidden = !panel.hidden; return updatePanel();
      }
    };
    action().catch(reportError);
  });
  el.addEventListener('contextmenu', function (event) {
    const row = event.target.closest('.pro-file-row');
    if (row) {
      event.preventDefault();
      const trigger = row.querySelector('[data-node-menu]');
      treeMenu(trigger.dataset.nodeMenu, trigger).catch(reportError);
    }
  });
  el.addEventListener('pointerdown', function (event) {
    if (event.target.closest('[data-keep-focus] button')) event.preventDefault();
  });
  el.addEventListener('xj:editor-notice', event => toast(event.detail));
  host.addEventListener('keyup', function () { refresh(active); saveLayoutSoon(); });
  host.addEventListener('pointerup', function () { setTimeout(() => refresh(active), 30); });
  host.addEventListener('scroll', saveLayoutSoon, true);
  get('.pro-search input').addEventListener('input', renderTree);
  get('.pro-import').addEventListener('change', async function (event) {
    const file = event.target.files[0];
    event.target.value = '';
    if (!file || dead) return;
    try {
      await Projects.importAsset(id, Projects.join(importFolder, file.name), file);
      if (!dead) { collapsed.delete(importFolder); await reload(); }
    } catch (error) { reportError(error); }
  });
  const resize = get('.pro-resize');
  let dragHeight = null;
  resize.addEventListener('pointerdown', function (event) {
    if (panel.hidden) showPanel(runTab);
    resize.setPointerCapture(event.pointerId);
  });
  resize.addEventListener('pointermove', function (event) {
    if (!resize.hasPointerCapture(event.pointerId)) return;
    const bounds = el.getBoundingClientRect();
    dragHeight = (bounds.bottom - event.clientY) * 100 / bounds.height;
    currentHeight = Math.max(14, Math.min(78, dragHeight));
    el.style.setProperty('--pro-panel-height', currentHeight + '%');
  });
  resize.addEventListener('lostpointercapture', function () {
    if (dragHeight !== null) {
      if (dragHeight < 17) { panel.hidden = true; updatePanel(); }
      currentHeight = [24, 42, 60, 78].reduce((nearest, height) =>
        Math.abs(height - currentHeight) < Math.abs(nearest - currentHeight) ? height : nearest);
      el.style.setProperty('--pro-panel-height', currentHeight + '%');
      dragHeight = null;
    }
    layout();
  });
  resize.addEventListener('keydown', function (event) {
    if (!['ArrowUp','ArrowDown','Home','End'].includes(event.key)) return;
    event.preventDefault();
    if (panel.hidden) showPanel(runTab);
    currentHeight = Math.max(20, Math.min(78, event.key === 'Home' ? 20 : event.key === 'End' ? 78 :
      currentHeight + (event.key === 'ArrowUp' ? 8 : -8)));
    el.style.setProperty('--pro-panel-height', currentHeight + '%');
    layout();
  });

  function checkpoint() {
    capture(true);
    for (const file of model.files.values()) if (model.isDirty(file)) model.preserve(file).catch(failSave);
  }
  document.addEventListener('visibilitychange', function () { if (document.hidden) checkpoint(); }, {signal: updates.signal});
  window.addEventListener('pagehide', checkpoint, {signal: updates.signal});
  window.addEventListener('resize', keyboard, {signal: updates.signal});
  window.visualViewport?.addEventListener('resize', keyboard, {signal: updates.signal});
  el.addEventListener('focusin', keyboard, {signal: updates.signal});
  el.addEventListener('focusout', () => queueMicrotask(keyboard), {signal: updates.signal});
  const keyboardWatcher = new MutationObserver(keyboard);
  keyboardWatcher.observe(document.documentElement, {attributes: true, attributeFilter: ['class']});
  el.__onBack = function () {
    if (!explorer.hidden && window.innerWidth < 850) setExplorer(false);
    else if (!panel.hidden) { panel.hidden = true; updatePanel(); }
    else queueMicrotask(leave);
    return true;
  };
  el.__cleanup = function () {
    checkpoint();
    dead = true;
    ++ticket;
    for (const file of jobs.keys()) clearJobs(file);
    clearTimeout(layoutTimer);
    updates.abort();
    keyboardWatcher.disconnect();
    runner.close();
    fuo.destroy();
    if (adapter) adapter.destroy();
    layout();
  };

  Projects.request('open', id).then(reload).then(async function () {
    if (dead || !info) return;
    const paths = new Set(info.nodes.filter(node => !node.directory).map(node => node.path));
    for (const tab of Array.isArray(saved.tabs) ? saved.tabs : []) if (paths.has(tab) && !tabs.includes(tab)) tabs.push(tab);
    const start = paths.has(saved.active) ? saved.active : paths.has(info.entry) ? info.entry : tabs[0] || paths.values().next().value;
    if (start) await openFile(start);
    else { empty.textContent = '从资源管理器打开或新建文件'; setExplorer(true); }
    renderTabs(); renderIssue(); updatePanel();
  }).catch(function (error) { if (!dead) empty.textContent = error.message; });
};
