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
  const diskVersions = new WeakMap(), selectedFiles = new Set();
  const collapsed = new Set(Array.isArray(saved.collapsed) ? saved.collapsed : []);
  const jobs = new Map();
  const updates = new AbortController();
  let active, adapter, info, dead = false, ticket = 0, busy = false, runIssue, pendingRun = 0;
  let diagnosticEntry, diagnosticEpochs = new Map();
  let applying = false, finishForm = null;
  let gitReady = false, gitState, gitMarkers = new Map(), gitFolders = new Set(), gitRefreshTimer, gitRunning = false;
  let gitLineTimer, gitLineTicket = 0;
  let treeLimit = 160, selecting = false;
  let runTab = 'terminal', saveIssue = '';
  const config = Object.assign({mode: settings.runMode, args: [], stdin: '', cwd: '', interactive: true}, saved.run);
  const icon = (act, name, label) => '<button class="icon-btn" type="button" data-ide="' + act +
    '" aria-label="' + label + '" title="' + label + '">' + svg(name) + '</button>';

  el.innerHTML = '<div class="pro-main"><header class="pro-top">' +
    icon('back', 'back', '返回工程管理') + icon('tree', 'folder', '资源管理器') +
    '<div class="pro-title"><strong></strong><small></small></div>' +
    '<button class="icon-btn pro-undo is-unavailable" type="button" data-ide="undo" data-keep-focus ' +
    'aria-label="撤销，长按显示撤销与重做" aria-haspopup="menu" disabled>' + svg('undo') + '</button>' +
    icon('run', 'play', '运行') + '<button data-ide="stop" class="icon-btn" disabled aria-label="停止运行">' +
    svg('stop') + '<span class="sr-only">停止</span></button>' +
    icon('more', 'more', '工程操作') + '</header>' +
    '<div class="pro-tabs" role="tablist" aria-label="打开的文件"></div>' +
    '<div class="pro-work"><button class="pro-scrim" data-ide="tree" aria-label="关闭资源管理器" hidden></button>' +
    '<aside class="pro-explorer" aria-label="资源管理器" hidden><header><strong>资源管理器</strong>' +
    icon('file','file-plus','新建文件') + icon('folder','folder-plus','新建文件夹') +
    icon('tree','close','关闭目录') + '</header>' +
    '<label class="pro-search">' + svg('search') + '<input aria-label="搜索工程文件" type="search" placeholder="搜索文件"></label>' +
    '<div class="pro-batch" hidden><button data-ide="batch-open">打开所选</button><button data-ide="batch-copy">复制相对路径</button></div>' +
    '<div class="pro-files"></div></aside>' +
    '<div class="pro-edit-column"><div class="pro-editor"></div><button type="button" class="pro-problem-count" data-ide="problems" hidden></button><p class="pro-empty" role="status">正在打开工程…</p></div></div>' +
    '<section class="pro-bottom"><div class="pro-resize" role="separator" tabindex="0" aria-orientation="horizontal" aria-label="调整运行面板高度"></div>' +
    '<div class="pro-panels" role="tablist" aria-label="运行面板">' +
    ['terminal:终端','issues:问题','output:输出','fuo:FUO'].map(function (item) {
      const [key,label] = item.split(':');
      return '<button type="button" role="tab" data-panel="' + key + '" aria-selected="false">' + label + '</button>';
    }).join('') + '<button type="button" data-ide="collapse" aria-label="展开或收起运行面板">' + svg('chevron') + '</button></div>' +
    '<div class="pro-panel-content" hidden><section class="pro-run run-panel" hidden>' +
    '<div class="run-status" role="status"></div><div class="run-body"></div><div class="run-actions" hidden>' +
    '<button type="button" class="run-clear">清屏</button><button type="button" class="run-copy">复制</button>' +
    '<button type="button" class="run-latest" hidden>最新输出</button>' +
    '<button type="button" class="run-repeat" hidden>重新运行</button></div></section>' +
    '<section class="pro-issues" hidden></section><section class="pro-fuo" hidden></section>' +
    '<p class="pro-run-empty">等待运行</p></div></section>' +
    '<div class="pro-status"><span data-caret></span><span data-ide-language></span><span data-save role="status"></span>' +
    '<button type="button" data-ide="settings" aria-label="编辑器设置">' + svg('more') + '</button></div></div>' +
    '<div class="pro-symbols" data-keep-focus hidden></div>' +
    '<input class="pro-import" type="file" hidden>';
  const get = selector => el.querySelector(selector);
  const host = get('.pro-editor'), empty = get('.pro-empty'), tabbar = get('.pro-tabs');
  const fontSize = value => Math.max(10, Math.min(36, Math.round(value * 10) / 10));
  const explorer = get('.pro-explorer'), files = get('.pro-files');
  const panel = get('.pro-panel-content'), run = get('.pro-run'), bottom = get('.pro-bottom');
  const resize = get('.pro-resize'), togglePanel = get('[data-ide=collapse]'), undoButton = get('[data-ide=undo]');
  const imeOpen = () => document.documentElement.classList.contains('editor-ime-visible');
  let resizeGesture = null, panelScroll = null;
  const model = IDEState.project(id, refresh);
  const liveDiagnostics = EditorDiagnostics.workspace(problemsChanged,
    () => info?.nodes.filter(node => !node.directory).map(node => node.path));
  const runner = CodeRunner.attach(run, function (visible) {
    if (visible) showPanel(runTab === 'output' ? 'output' : 'terminal');
    else updatePanel();
  }, get('[data-ide=stop]'), function (issue) {
    runIssue = issue;
    problemsChanged();
  }, function (running) {
    get('[data-ide=run]').disabled = running;
  });
  const fuo = IDEAssistant.attach(get('.pro-fuo'), {model, capture, current: () => active, issue: () => runIssue,
    files: () => info ? info.nodes : [], selection: () => adapter && adapter.getSelection(), applyBatch});

  let currentHeight = Number.isFinite(saved.panelHeight) ? Math.max(20, Math.min(78, saved.panelHeight)) : settings.panelHeight;
  el.style.setProperty('--pro-panel-height', currentHeight + '%');
  el.style.setProperty('--pro-terminal-size', settings.terminalSize + 'px');
  let layoutTimer = 0;

  function diagnosticsFor(path) {
    if (!settings.diagnostics) return [];
    const result = liveDiagnostics.items(path).slice();
    const file = model.files.get(path);
    if ((diagnosticEpochs.get(path) ?? 0) !== (file?.epoch ?? 0)) return result;
    for (const issue of runIssue?.issues || (runIssue ? [runIssue] : [])) {
      if (!issue.line || (issue.path || diagnosticEntry) !== path) continue;
      const normalized = file ? EditorDiagnostics.span(file.text,{...issue,from:undefined,to:undefined}) : issue;
      if (!result.some(item => item.line === normalized.line && item.severity === normalized.severity &&
          (item.message === normalized.message || item.message.includes(normalized.message)))) result.push(normalized);
    }
    return result;
  }
  function problemLabel(items) {
    const errors = items.filter(item => item.severity !== 'warning').length;
    const warnings = items.length - errors;
    return [errors ? errors + ' 错误' : '',warnings ? warnings + ' 警告' : ''].filter(Boolean).join(' · ');
  }
  function problemBadge(path) {
    const row = tabRows.get(path);
    if (!row) return;
    const items = diagnosticsFor(path);
    const badge = row.querySelector('.pro-tab-problems');
    badge.hidden = !items.length;
    badge.textContent = items.length || '';
    badge.classList.toggle('warning',items.every(item => item.severity === 'warning'));
    row.setAttribute('aria-label',path + (items.length ? ' · ' + problemLabel(items) : ''));
  }
  function problemsChanged(path) {
    if (dead) return;
    if (path) problemBadge(path);
    else for (const tab of tabs) problemBadge(tab);
    if (!path || path === active?.path) showDiagnostics();
    renderIssue();
  }
  function showDiagnostics() {
    const items = active ? diagnosticsFor(active.path) : [];
    const count = get('.pro-problem-count');
    count.hidden = !items.length;
    count.textContent = problemLabel(items);
    count.classList.toggle('warning',items.every(item => item.severity === 'warning'));
    if (!adapter?.setDiagnostics || adapter.isComposing()) return;
    adapter.setDiagnostics(items,async (issue,button) => {
      const file = active;
      const choice = await popover([{label:issue.message,value:'problem'}],button);
      if (choice && active === file) gotoLine(issue.line,issue.column,true,false);
    });
  }

  function refreshGitLines() {
    clearTimeout(gitLineTimer);
    const token = ++gitLineTicket;
    if (!gitState?.initialized || !settings.gitLines || !active || !adapter?.setGitLines || dead || gitRunning) return;
    const file = active, editor = adapter, epoch = file.epoch, mark = gitMarkers.get(file.path);
    if (model.isDirty(file) || !mark || ['·', 'D', 'U'].includes(mark)) { editor.setGitLines([]); return; }
    gitLineTimer = setTimeout(async () => {
      try {
        if (dead || gitRunning || token !== gitLineTicket || editor !== adapter || file.epoch !== epoch) return;
        const result = await GitService.run('diff', id, {mode:'head', path:file.path});
        if (dead || gitRunning || token !== gitLineTicket || editor !== adapter ||
            file.epoch !== epoch || model.isDirty(file) || editor.isComposing()) return;
        const lines = result.truncated ? [] : GitWorkspaceUI.lineChanges(result.patch || '', editor.lineCount());
        editor.setGitLines(lines);
      } catch (_) { /* A Git task or external edit can make this snapshot obsolete. */ }
    }, 170);
  }

  function updateGit(state) {
    if (dead) return;
    gitState = state;
    gitMarkers = GitWorkspaceUI.markers(state);
    gitFolders = new Set();
    for (const [path, mark] of gitMarkers) {
      if (mark === '·') continue;
      for (let parent = Projects.parent(path); parent; parent = Projects.parent(parent)) gitFolders.add(parent);
    }
    if (info) {
      get('.pro-title small').textContent = [state?.initialized ? state.branch : '',
        info.entry ? '入口 ' + info.entry : '未设置入口'].filter(Boolean).join(' · ');
      renderTree();
      renderTabs();
    }
    refreshGitLines();
  }
  function refreshGitSoon(delay = 350) {
    if (!gitReady || gitRunning || dead) return;
    clearTimeout(gitRefreshTimer);
    gitRefreshTimer = setTimeout(() => {
      if (!dead && !gitRunning) GitService.run('status', id).then(updateGit, () => {});
    }, delay);
  }
  function gitMark(path, folder) {
    const mark = gitMarkers.get(path) || (folder && gitFolders.has(path) ? '•' : '');
    return mark ? '<span class="git-mark" aria-label="Git ' + esc(mark) + '">' + esc(mark) + '</span>' : '';
  }
  async function openGit() {
    if (!gitReady) return toast('工程 Git 需要受支持的 Android 版本。');
    if (gitRunning || applying) return;
    clearTimeout(gitRefreshTimer);
    await GitWorkspaceUI.workspace(id, {
      title:info.name,
      status:updateGit,
      drafts:() => [...model.files.values()].some(model.isDirty),
      async openFile(path, line) {
        if (await openFile(path) && line) gotoLine(line, 1, false, false);
      },
      active:() => active?.path,
      review(path, patch) { showPanel('fuo'); return fuo.reviewDiff(path, patch); },
      async before(operation, options, rewrites) {
        if (dead || applying || adapter?.isComposing()) throw new Error('请先完成当前编辑操作。');
        capture(true);
        const dirty = [...model.files.values()].filter(model.isDirty);
        const needsSave = rewrites || ['add','addAll','commit','resolve','unstage'].includes(operation);
        if (dirty.length && needsSave && !await confirmBox('先保存 ' + dirty.length + ' 份草稿，再执行 Git 操作？','保存草稿')) {
          throw new Error('草稿已保留，已取消操作。');
        }
        gitRunning = applying = true;
        adapter?.setReadOnly(true);
        clearTimeout(gitRefreshTimer);
        clearTimeout(gitLineTimer);
        ++gitLineTicket;
        if (needsSave) {
          for (const file of model.files.values()) clearJobs(file);
          await model.saveAll();
        }
        if (rewrites) {
          ++pendingRun;
          runner.close();
        }
      },
      async reload() {
        const current = active?.path;
        await reload();
        const paths = new Set(info.nodes.filter(item => !item.directory).map(item => item.path));
        for (const file of model.files.values()) {
          if (model.isDirty(file)) throw new Error('旧草稿已保留，请重新打开工程以检查。');
          clearJobs(file);
        }
        ++ticket;
        liveDiagnostics.reset();
        runIssue = null;
        adapter?.destroy();
        adapter = active = null;
        model.files.clear();
        host.replaceChildren();
        for (let i = tabs.length - 1; i >= 0; i--) if (!paths.has(tabs[i])) tabs.splice(i, 1);
        empty.hidden = false;
        empty.textContent = '从资源管理器打开或新建文件';
        applying = false;
        const file = paths.has(current) ? current : tabs[0] || (paths.has(info.entry) ? info.entry : null);
        if (file) await openFile(file);
        renderTabs();
        renderTree();
        layout();
      },
      after() {
        if (!gitRunning) return;
        gitRunning = applying = false;
        adapter?.setReadOnly(false);
        refreshGitSoon();
      }
    });
  }

  function layout() {
    return IDEState.saveLayout(id, {tabs: tabs.slice(), active: active && active.path,
      positions: Object.fromEntries(viewPositions), collapsed: [...collapsed], run: config, panelHeight: currentHeight});
  }
  function saveLayoutSoon() {
    clearTimeout(layoutTimer);
    layoutTimer = setTimeout(function () { capture(false); layout(); }, 300);
  }
  function tabState(file) {
    viewPositions.set(file.path, {selection: file.selection, scroll: file.scroll, language: file.manualLanguage});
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

  function refreshHistory() {
    const canUndo = !applying && adapter?.canUndo();
    const canRedo = !applying && adapter?.canRedo();
    undoButton.disabled = !canUndo && !canRedo;
    undoButton.classList.toggle('is-unavailable', !canUndo);
  }
  async function historyMenu(button) {
    const source = adapter;
    if (!source || applying || finishForm || source.isComposing()) return;
    const options = [{label:'撤销', value:'undo'}, {label:'重做', value:'redo'}]
      .filter(item => item.value === 'undo' ? source.canUndo() : source.canRedo());
    if (!options.length) return;
    const choice = await popover(options, button);
    if (choice && adapter === source && !applying && !finishForm) source[choice]();
    refreshHistory();
  }

  function refresh(file) {
    if (dead) return;
    refreshHistory();
    const dirty = file && model.isDirty(file);
    if (file) for (const node of [tabRows.get(file.path), fileRows.get(file.path)]) {
      if (node) node.classList.toggle('is-dirty', dirty);
    }
    const special = active && (active.conflict ? '草稿冲突' :
      model.isDirty(active) ? saveIssue || (active.recovered ? '已恢复草稿' : '未保存') : '已保存');
    get('[data-save]').textContent = special || '';
    if (file && !dirty && diskVersions.get(file) !== file.disk) {
      diskVersions.set(file, file.disk);
      refreshGitSoon();
    }
    if (active) {
      let position = adapter?.cursorLine?.();
      if (!position) {
        const chunks = active.text.slice(0, adapter?.getCursor() || 0).split('\n');
        position = {line:chunks.length, column:chunks[chunks.length - 1].length + 1};
      }
      get('[data-caret]').textContent = position.line + ':' + position.column;
      get('[data-ide-language]').textContent = adapter?.kind === 'cm6' ?
        adapter.languageName() + ' · CM6 实验' : active.language.toUpperCase() + ' · 轻量';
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
    liveDiagnostics.schedule(file,file === active);
    queueMicrotask(() => problemsChanged(file.path));
    saveLayoutSoon();
  }
  function afterEdit(finished) {
    if (!applying && finished && capture(false)) {
      changeFile(active, true);
    }
  }

  function renderTabs() {
    const scroll = tabbar.scrollLeft;
    tabbar.innerHTML = tabs.map(function (path) {
      const name = Projects.basename(path);
      const file = model.files.get(path);
      return '<div class="pro-tab' + (file === active ? ' active' : '') + '">' +
        '<button type="button" role="tab" aria-selected="' + (file === active) + '" class="' +
        (file && model.isDirty(file) ? 'is-dirty' : '') + '" data-tab-open="' + esc(path) + '" title="' + esc(path) +
        '" aria-label="' + esc(path) + '">' +
        fileIcon(name) + '<span>' + esc(file === active ? path : name) + '</span>' + gitMark(path, false) +
        '<span class="pro-tab-problems" aria-hidden="true" hidden></span></button>' +
        '<button type="button" data-tab-close="' + esc(path) + '" aria-label="关闭 ' + esc(name) + '">×</button></div>';
    }).join('');
    tabRows.clear();
    for (const row of tabbar.querySelectorAll('[data-tab-open]')) tabRows.set(row.dataset.tabOpen, row);
    for (const path of tabs) problemBadge(path);
    tabbar.scrollLeft = scroll;
    const selected = active && tabRows.get(active.path);
    if (selected) {
      const row = selected.parentElement;
      const offset = scroll + row.getBoundingClientRect().left - tabbar.getBoundingClientRect().left;
      if (offset < scroll) tabbar.scrollLeft = offset;
      else if (offset + row.offsetWidth > scroll + tabbar.clientWidth) {
        tabbar.scrollLeft = offset + row.offsetWidth - tabbar.clientWidth;
      }
    }
  }
  function fileIcon(name) {
    if (/\.(png|gif|jpe?g|svg|webp)$/i.test(name)) return svg('image');
    const ext = /\.([a-z]+)$/i.exec(name)?.[1].toLowerCase();
    const marks = {py:'Py',java:'J',js:'JS',mjs:'JS',c:'C',h:'H',cpp:'C+',html:'<>',css:'#',json:'{}'};
    return Object.hasOwn(marks, ext) ? '<span class="pro-kind" aria-hidden="true">' + esc(marks[ext]) + '</span>' : svg('file-code');
  }
  function renderTree() {
    if (!info) return;
    const query = get('.pro-search input').value.trim().toLowerCase();
    const oldScroll = files.scrollTop;
    const children = new Map();
    const nodes = [];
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
        (selecting && !node.directory ? ' aria-pressed="' + selectedFiles.has(node.path) + '"' : '') +
        ' title="' + path + '">' + (node.directory ? svg('folder') : fileIcon(node.path)) + '<span>' + name + '</span>' +
        (node.path === info.entry ? '<small>入口</small>' : '') + gitMark(node.path, node.directory) + '</button>' +
        '<button type="button" data-node-menu="' + path + '" aria-label="' + name + '的操作">' + svg('more') + '</button></div>';
    }
    function branch(folder, depth) {
      const entries = (children.get(folder) || []).slice().sort((a,b) => Number(b.directory) - Number(a.directory) ||
        a.path.localeCompare(b.path, 'zh-CN', {numeric:true}));
      for (const node of entries) {
        if (nodes.length > treeLimit) break;
        nodes.push([node,depth]);
        if (node.directory && !collapsed.has(node.path)) branch(node.path, depth + 1);
      }
    }
    if (query) {
      for (const node of info.nodes) {
        if (nodes.length > treeLimit) break;
        if (node.path.toLowerCase().includes(query)) nodes.push([node,0]);
      }
    } else branch('', 0);
    files.innerHTML = nodes.slice(0,treeLimit).map(([node,depth]) => row(node,depth)).join('') ||
      '<p class="pro-message">' + (query ? '没有匹配的文件' : '工程目录为空') + '</p>';
    if (nodes.length > treeLimit) files.insertAdjacentHTML('beforeend',
      '<button type="button" class="git-button pro-tree-more" data-ide="tree-more">显示更多</button>');
    fileRows.clear();
    for (const row of files.querySelectorAll('[data-open]')) fileRows.set(row.dataset.open, row);
    files.scrollTop = oldScroll;
  }

  async function reload() {
    const result = await Projects.request('tree', id);
    if (dead) return;
    const previous = info;
    info = result;
    if (previous) {
      const paths = new Set(info.nodes.filter(node => !node.directory).map(node => node.path));
      for (const path of liveDiagnostics.paths()) if (!paths.has(path) || /\.html?$/i.test(path)) {
        liveDiagnostics.clear(path);
        const file = model.files.get(path);
        if (paths.has(path) && file) queueMicrotask(() => liveDiagnostics.schedule(file,file === active));
      }
      problemsChanged();
    }
    get('.pro-title strong').textContent = info.name;
    get('.pro-title small').textContent = [gitState?.initialized ? gitState.branch : '',
      info.entry ? '入口 ' + info.entry : '未设置入口'].filter(Boolean).join(' · ');
    renderTree();
    refreshGitSoon();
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
    const open = imeOpen();
    get('.pro-status').hidden = open;
    resize.hidden = open;
    if (open) finishResize(true);
    get('.pro-symbols').hidden = !open || !active || !settings.symbols || !host.contains(document.activeElement);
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
      file.extension = path.includes('.') ? path.split('.').pop().toLowerCase() : 'txt';
      file.manualLanguage = viewPositions.get(path)?.language;
      file.language = settings.engine === 'cm6' && file.manualLanguage || file.extension;
      file.completionProject = () => ({path:file.path, nodes:info.nodes});
      if (file.undo && file.lightText !== file.text) { file.undo = []; file.redo = []; }
      host.append(mount);
      try {
        next = await EditorAdapter.mount(mount, file, afterEdit, settings);
      } catch (error) {
        if (settings.engine !== 'cm6') throw error;
        settings.engine = 'light';
        IDEState.savePreferences(settings);
        file.language = file.extension;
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
      liveDiagnostics.schedule(active,true);
      problemsChanged();
      refreshGitLines();
      layout();
      if (file.conflict) toast('检测到磁盘内容变化，已保留恢复的草稿');
      else if (file.recovered && model.isDirty(file)) toast('已恢复未保存草稿，可在工程操作中查看磁盘版本');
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
    if (active && active.path === path && adapter.isComposing()) { toast('请先完成输入'); return false; }
    capture(false);
    const file = model.files.get(path);
    if (file && model.isDirty(file)) {
      const choice = await sheet('关闭未保存的文件', [
        {label: '保存并关闭', value: 'save'}, {label: '放弃并关闭', value: 'discard'}
      ]);
      if (!choice || dead) return false;
      if (choice === 'save') await model.save(file, false);
    }
    if (file) {
      clearJobs(file);
      liveDiagnostics.clear(path);
      diagnosticEpochs.set(path,-1);
      await model.drop(file);
    }
    const index = tabs.indexOf(path);
    if (index < 0) return true;
    tabs.splice(index, 1);
    if (file === active) {
      adapter.destroy();
      host.replaceChildren();
      adapter = active = null;
      if (tabs.length) await openFile(tabs[Math.min(index, tabs.length - 1)]);
      else { empty.textContent = '从资源管理器打开文件'; empty.hidden = false; }
    }
    renderTabs(); renderTree(); renderSymbols(); refresh(active); problemsChanged(); layout();
    return true;
  }

  async function tabMenu(path, button) {
    const index = tabs.indexOf(path);
    if (index < 0) return;
    const commands = [{label:'关闭当前文件',value:'one'},{label:'关闭其他文件',value:'others'},
      {label:'关闭左侧文件',value:'left'},{label:'关闭右侧文件',value:'right'},
      {label:'关闭全部文件',value:'all'}, {label:'查看文件路径',value:'path'}];
    const choice = await popover(commands.filter(item => !(
      (item.value === 'left' && index === 0) || (item.value === 'right' && index === tabs.length-1) ||
      (item.value === 'others' && tabs.length < 2))), button);
    if (!choice || dead) return;
    if (choice === 'path') return sheet(path, [{label:'确定',value:'done'}]);
    const targets = choice === 'one' ? [path] : choice === 'others' ? tabs.filter(item => item !== path) :
      choice === 'left' ? tabs.slice(0,index) : choice === 'right' ? tabs.slice(index+1) : tabs.slice();
    const current = active && active.path;
    targets.sort((a,b) => Number(a === current) - Number(b === current));
    for (const target of targets) if (!await closeTab(target)) break;
  }

  async function treeMenu(path, button) {
    const node = info.nodes.find(item => item.path === path);
    if (!node) return;
    const choice = await popover((node.directory ?
      [{label:'新建文件', value:'file'}, {label:'新建文件夹', value:'folder'}, {label:'导入到文件夹', value:'import'}] :
      [{label:'设为入口', value:'entry'}]).concat([
      {label:'重命名', value:'rename'}, {label:'移动', value:'move'},
      {label:'复制', value:'copy'}, {label:'复制相对路径',value:'copyPath'},
      {label:'复制名称',value:'copyName'}, {label:'删除', value:'delete'}
    ]).concat(selecting ? [{label:'退出多选',value:'multi'}] :
      node.directory ? [] : [{label:'多选文件',value:'multi'}]), button);
    if (!choice || dead) return;
    if (choice === 'copyPath' || choice === 'copyName') {
      await GitWorkspaceUI.copy(choice === 'copyPath' ? path : Projects.basename(path));
      return toast('已复制');
    }
    if (choice === 'multi') {
      selecting = !selecting;
      selectedFiles.clear();
      if (selecting && !node.directory) selectedFiles.add(path);
      get('.pro-batch').hidden = !selecting;
      return renderTree();
    }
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
      liveDiagnostics.clear(file.path);
      if (to) await model.rename(file, to + file.path.slice(from.length));
      else await model.drop(file);
      if (to) liveDiagnostics.schedule(file,false);
    }
    if (includes(runIssue?.path || diagnosticEntry || '') || runIssue?.issues?.some(issue => includes(issue.path || ''))) runIssue = null;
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
    renderTabs(); renderSymbols(); refresh(active); problemsChanged(); layout();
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
    bottom.classList.toggle('is-open', !panel.hidden);
    togglePanel.setAttribute('aria-expanded', String(!panel.hidden));
    togglePanel.setAttribute('aria-label', panel.hidden ? '展开运行面板' : '收起运行面板');
    for (const button of el.querySelectorAll('[data-panel]')) button.setAttribute('aria-selected', !panel.hidden && button.dataset.panel === runTab);
    run.classList.toggle('pro-run-inactive', runTab !== 'terminal' && runTab !== 'output');
    run.classList.toggle('pro-artifacts-only', runTab === 'output');
    get('.pro-issues').hidden = runTab !== 'issues';
    get('.pro-fuo').hidden = runTab !== 'fuo';
    get('.pro-run-empty').hidden = !(run.hidden && (runTab === 'terminal' || runTab === 'output'));
  }
  function setPanelOpen(open) {
    if (open === !panel.hidden) return updatePanel();
    const body = get('.run-body');
    if (!open) panelScroll = {tab:runTab, panel:panel.scrollTop, terminal:body.scrollTop};
    panel.hidden = !open;
    updatePanel();
    if (open && panelScroll) {
      body.scrollTop = panelScroll.terminal;
      if (runTab === panelScroll.tab) panel.scrollTop = panelScroll.panel;
    }
  }
  function showPanel(tab) {
    runTab = tab;
    setPanelOpen(!imeOpen() || !panel.hidden);
  }
  function renderIssue() {
    const area = get('.pro-issues');
    area.replaceChildren();
    const paths = new Set([...liveDiagnostics.paths(), ...tabs, ...((runIssue?.issues || []).map(issue => issue.path)),
      runIssue?.path || diagnosticEntry]);
    let count = 0;
    for (const path of paths) {
      if (!path || !info?.nodes.some(node => node.path === path)) continue;
      for (const issue of diagnosticsFor(path)) {
        count++;
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'pro-problem-row ' + (issue.severity === 'warning' ? 'warning' : 'error');
        const level = document.createElement('strong'), location = document.createElement('span'), message = document.createElement('span');
        level.textContent = issue.severity === 'warning' ? '警告' : '错误';
        location.textContent = path + ':' + issue.line + ':' + (issue.column || 1);
        message.textContent = issue.message;
        button.append(level,location,message);
        button.onclick = async () => { if (await openFile(path)) gotoLine(issue.line,issue.column,true,false); };
        area.append(button);
      }
    }
    const runPath = runIssue?.path || diagnosticEntry;
    const currentRun = runIssue && (!runIssue.line || (diagnosticEpochs.get(runPath) ?? 0) === (model.files.get(runPath)?.epoch ?? 0));
    if (!currentRun || count && runIssue.line) {
      if (!count) area.textContent = settings.diagnostics ? '暂无问题' : '已关闭编辑器诊断';
      return;
    }
    const issue = runIssue;
    const location = issue.line ? [issue.line, issue.column].filter(Boolean).join(':') : '';
    const details = [
      [/cannot find symbol/i,'找不到符号','核对名称、声明和导入。'],
      [/ModuleNotFoundError|Cannot (?:find|load) module|module.*(?:not found|不存在|找不到)/i,'找不到模块','检查相对路径、文件名和大小写。'],
      [/header.*not found|fatal error.*(?:no such file|not found)/i,'找不到头文件','检查 include 路径及文件名大小写。'],
      [/SyntaxError|syntax error|unexpected token|expected .* before/i,'语法错误','检查报错位置附近的括号、引号和标点。'],
      [/timeout|timed out|超时/i,'运行超时','检查循环、等待输入和运行耗时。']
    ].find(item => item[0].test(issue.message));
    const detail = document.createElement('p');
    detail.textContent = details ? details[1] + ' · ' + details[2] : '编译或运行诊断';
    area.append(detail);
    if (details && /找不到(?:模块|头文件)/.test(details[1])) {
      const quoted = /['"`]([^'"\n`]+)['"`]/.exec(issue.message)?.[1];
      const name = quoted && Projects.basename(quoted).replace(/\.py$/, '').toLowerCase();
      const similar = name && info?.nodes.filter(node => {
        if (node.directory) return false;
        const candidate = Projects.basename(node.path).replace(/\.py$/, '').toLowerCase();
        if (candidate === name) return true;
        return candidate.length === name.length && [...candidate].filter((char, index) => char !== name[index]).length <= 2;
      }).slice(0,3);
      if (similar?.length) {
        const hint = document.createElement('p');
        hint.textContent = '可核对工程文件 ' + similar.map(node => node.path).join('、');
        area.append(hint);
      }
    }
    if (issue.line) {
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = [issue.path || active?.path, location].filter(Boolean).join(' · ');
      button.onclick = async function () {
        if (!issue.path || await openFile(issue.path)) gotoLine(issue.line, issue.column, true);
      };
      area.append(button);
    }
    const raw = document.createElement('pre');
    raw.textContent = issue.message;
    area.append(raw);
  }
  function gotoLine(line, column, issue, focus = true) {
    if (!adapter) return;
    let offset = adapter.lineOffset?.(line, column || 1);
    if (offset === undefined) {
      const split = adapter.getText().split('\n');
      const index = Math.max(0, Math.min(split.length - 1, line - 1));
      const start = split.slice(0, index).reduce((total, value) => total + value.length + 1, 0);
      offset = start + Math.max(0, Math.min(split[index].length, (column || 1) - 1));
    }
    if (issue) adapter.markIssue?.(offset);
    adapter.reveal(offset);
    if (focus) adapter.focus();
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
      for (const edit of changes) {
        liveDiagnostics.clear(edit.file.path);
        liveDiagnostics.schedule(edit.file,edit.file === active);
      }
      problemsChanged();
    } finally {
      if (!dead && editor === adapter && editor) editor.setReadOnly(false);
      applying = false;
    }
  }
  async function runIDE() {
    if (!info || (adapter && adapter.isComposing())) return toast('请先完成输入或等待工程打开');
    capture(true);
    runIssue = null;
    diagnosticEntry = config.mode === 'file' ? active?.path : info.entry;
    diagnosticEpochs = new Map([...model.files].map(([path,file]) => [path,file.epoch]));
    problemsChanged();
    const generation = ++pendingRun;
    const entry = config.mode === 'file' ? active && active.path : info.entry;
    if (!entry) return toast(config.mode === 'file' ? '请先打开文件' : '请先设置工程入口');
    showPanel('terminal');
    const selection = () => generation === pendingRun && !dead;
    let job;
    try { job = await IDEProjectRun.prepare(id, entry, info.nodes, model.files, config); }
    catch (error) {
      if (!selection()) return;
      if (!error.issues) throw error;
      runIssue = {...error.issues[0],issues:error.issues};
      showPanel('issues');
      problemsChanged();
      return toast('Java 本地检查发现问题');
    }
    if (!selection()) return;
    if (job.kind === 'preview') {
      await model.saveAll();
      if (!selection()) return;
      if (adapter?.isComposing()) throw new Error('请先完成输入，再重新运行预览');
      capture(false);
      if ([...model.files.values()].some(model.isDirty)) throw new Error('预览前请保存最新内容');
      await Projects.request('preview', id, entry);
    } else if (job.kind !== 'single') {
      if (job.kind === 'remote-java') job.ensureFresh = async function () {
        if (adapter && adapter.isComposing()) throw new Error('请先完成输入并重新确认运行范围。');
        capture(false);
        await reload();
        if (dead || !info || (config.mode === 'file' ? active?.path : info.entry) !== entry ||
            (config.mode === 'file') !== job.singleFile) throw new Error('运行范围已变化，请重新运行。');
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
    if (finishForm || busy || applying) return null;
    if (adapter?.isComposing()) { toast('请先完成输入法选词'); return null; }
    const editor = adapter;
    const position = capture(false);
    const selection = position?.selection, scroll = position?.scroll;
    const focused = document.activeElement;
    editor?.blur();
    if (focused instanceof HTMLElement) focused.blur();
    clearHold();
    finishResize(true);

    const mask = document.createElement('div');
    mask.className = 'pro-form-mask';
    const wrapper = document.createElement('section');
    wrapper.className = 'pro-form';
    wrapper.tabIndex = -1;
    wrapper.setAttribute('role', 'dialog');
    wrapper.setAttribute('aria-modal', 'true');
    wrapper.setAttribute('aria-label', title);
    const heading = document.createElement('h2');
    heading.textContent = title;
    const form = document.createElement('form');
    form.className = 'pro-form-fields';
    const contents = document.createElement('div');
    contents.className = 'pro-form-scroll';
    make(contents, form);
    const actions = document.createElement('div');
    actions.className = 'pro-form-actions';
    actions.innerHTML = '<button type="button">取消</button><button type="submit">应用</button>';
    form.append(contents, actions);
    wrapper.append(heading, form);
    mask.append(wrapper);
    const background = Array.from(el.children).filter(node => !node.hasAttribute('inert'));
    for (const node of background) node.setAttribute('inert', '');
    el.append(mask);

    return new Promise(resolve => {
      const layer = Back.open(() => close(null));
      const modalEvents = new AbortController();
      const options = {capture:true, signal:modalEvents.signal};
      function close(value) {
        if (finishForm !== close) return;
        finishForm = null;
        Back.done(layer);
        modalEvents.abort();
        mask.remove();
        for (const node of background) node.removeAttribute('inert');
        if (!dead && editor && editor === adapter && position === active) {
          if (selection) editor.setSelection(selection.anchor, selection.head);
          if (scroll) editor.setScroll(scroll);
        }
        if (!dead && focused?.isConnected && el.contains(focused) && !host.contains(focused)
            && !focused.matches('input, textarea, select, [contenteditable]')) focused.focus({preventScroll:true});
        resolve(value);
      }
      finishForm = close;
      document.addEventListener('focusin', event => {
        if (!wrapper.contains(event.target) && Back.isTop(layer)) wrapper.focus({preventScroll:true});
      }, options);
      document.addEventListener('keydown', event => {
        if (!Back.isTop(layer)) return;
        if (!wrapper.contains(event.target)) {
          event.stopImmediatePropagation();
          event.preventDefault();
          wrapper.focus({preventScroll:true});
          return;
        }
        if (event.key === 'Escape' && !event.isComposing) {
          event.preventDefault();
          event.stopImmediatePropagation();
          close(null);
        } else if (event.key === 'Tab') {
          const controls = [...form.querySelectorAll('button, input, select, textarea')]
            .filter(node => !node.disabled && !node.hidden);
          const at = controls.indexOf(document.activeElement);
          if (at < 0 || (event.shiftKey ? at === 0 : at === controls.length - 1)) {
            event.preventDefault();
            controls[event.shiftKey ? controls.length - 1 : 0]?.focus();
          }
        }
      }, options);
      actions.firstElementChild.onclick = () => close(null);
      form.onsubmit = event => { event.preventDefault(); close(new FormData(form)); };
      wrapper.focus({preventScroll:true});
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
      field(form, 'Python／Java／C 与 C++ 参数（每行一个）', 'args', (config.args || []).join('\n'));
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
    const data = await form('工程编辑器设置', function (form, controlsForm) {
      const group = name => { const heading = document.createElement('h4'); heading.textContent = name; form.append(heading); };
      group('编辑显示');
      field(form, '字体', 'font', settings.font, [['mono','系统等宽'],['system','系统界面字体']]);
      field(form, '字号', 'fontSize', settings.fontSize);
      field(form, '行高', 'lineHeight', settings.lineHeight);
      for (const [key, label] of Object.entries({wrap:'自动换行',lineNumbers:'行号',activeLine:'当前行高亮',indentGuides:'缩进参考线'})) {
        form.append(settingButton(label,key));
      }
      group('输入辅助');
      field(form, 'Tab 宽度', 'tabSize', settings.tabSize);
      for (const [key, label] of Object.entries({useTabs:'用 Tab 缩进', indent:'自动缩进',
        symbols:'键盘上沿快捷符号', autosave:'自动保存', matchBrackets:'括号匹配',
        folding:'CM6 实验内核代码折叠', autocomplete:'关键词及片段补全',
        closeBrackets:'自动闭合括号和引号', gitLines:'CM6 Git 行级提示',
        diagnostics:'CM6 运行诊断'})) form.append(settingButton(label, key));
      group('运行设置');
      field(form, '终端字号', 'terminalSize', settings.terminalSize);
      field(form, '默认运行方式', 'runMode', settings.runMode, [['project','运行整个工程'],['file','运行当前文件']]);
      field(form, '面板默认高度', 'panelHeight', settings.panelHeight, [[24,'较小'],[40,'默认'],[60,'半屏以上'],[78,'接近全屏']]);
      group('编辑器内核');
      field(form, '编辑器内核', 'engine', settings.engine, [['light','轻量编辑器'],['cm6','CodeMirror 6（实验）']]);
      const reset = document.createElement('button');
      reset.type = 'button';
      reset.textContent = '恢复默认';
      reset.onclick = function () {
        for (const [key,value] of Object.entries(IDEState.defaults)) {
          const control = controlsForm.elements.namedItem(key);
          if (control) { if (control.type === 'checkbox') control.checked = value; else control.value = value; }
        }
      };
      form.append(reset);
    });
    if (!data || dead) return;
    if (adapter && adapter.isComposing()) return toast('请先完成输入');
    const previous = settings.engine;
    const bounded = (key, min, max, fallback) => Math.max(min, Math.min(max, Number(data.get(key)) || fallback));
    const previousHeight = settings.panelHeight, previousMode = settings.runMode;
    Object.assign(settings,{engine:data.get('engine'), font:data.get('font'), fontSize:fontSize(Number(data.get('fontSize')) || 15),
      terminalSize:bounded('terminalSize',10,26,14), panelHeight:bounded('panelHeight',24,78,40), runMode:data.get('runMode'),
      lineHeight:bounded('lineHeight',1.2,2.5,1.55), tabSize:Math.round(bounded('tabSize',1,8,4))});
    for (const key of Object.keys(settings)) if (typeof settings[key] === 'boolean') settings[key] = data.has(key);
    IDEState.savePreferences(settings);
    el.style.setProperty('--pro-terminal-size', settings.terminalSize + 'px');
    if (previousHeight !== settings.panelHeight) {
      currentHeight = settings.panelHeight;
      el.style.setProperty('--pro-panel-height', currentHeight + '%');
    }
    if (previousMode !== settings.runMode) config.mode = settings.runMode;
    layout();
    if (adapter && previous !== settings.engine) {
      await openFile(active.path, true);
      if (adapter && adapter.kind !== previous) toast('已保留当前内容和选区，撤销历史按内核保留');
    } else if (adapter) {
      adapter.configure(settings);
      problemsChanged();
      refreshGitLines();
    }
    keyboard();
  }

  async function searchSource() {
    if (!adapter) return;
    if (adapter.search) {
      if (!adapter.isComposing()) adapter.search();
      return;
    }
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
    if (adapter?.kind === 'cm6') actions.splice(3, 0,
      {label:'当前文件结构',value:'outline'},{label:'语言模式',value:'language'});
    if (active?.recovered && model.isDirty(active)) actions.splice(1, 0, {label:'查看磁盘版本',value:'draft-disk'});
    actions.unshift({ico:'git-branch',label:'源代码管理',value:'git'},
      {ico:'search',label:'工程全局搜索',value:'global-search'},
      {ico:'file-code',label:'快速打开文件',value:'quick-open'},
      {ico:'folder',label:'切换工程',value:'switch-project'});
    const action = await popover(actions, button);
    if (dead) return;
    if (action === 'save') return saveActive();
    if (action === 'draft-disk' && active) {
      const file = active;
      const text = await Projects.request('read', id, file.path);
      if (dead || file !== active) return;
      const layer = GitWorkspaceUI.dialog('磁盘版本 · ' + Projects.basename(file.path));
      const preview = document.createElement('pre');
      preview.className = 'git-readme';
      preview.textContent = text.length > 160000 ? text.slice(0,160000) + '\n…（预览已截断）' : text;
      layer.body.append(preview);
      return;
    }
    if (action === 'find') return searchSource();
    if (action === 'git') return openGit();
    if (action === 'switch-project') {
      const others = (await Projects.request('list')).filter(project => project.id !== id)
        .sort((a,b) => (b.opened || 0) - (a.opened || 0));
      if (!others.length) return toast('还没有其他工程');
      const picked = await sheet('切换工程', others.map(project => ({label:project.name,value:project.id,
        side:project.branch || ''})));
      const target = others.find(project => project.id === picked);
      if (target && !dead) return leave(target);
    }
    if (action === 'global-search') return GitWorkspaceUI.search(id, async result => {
      if (await openFile(result.path)) gotoLine(result.line, result.column);
    });
    if (action === 'quick-open') return GitWorkspaceUI.quickOpen(info.nodes, tabs, openFile);
    if (action === 'settings') return editorSettings();
    if (action === 'outline' && adapter?.outline) {
      const editor = adapter;
      const result = editor.outline();
      if (!result.items.length) return toast(result.partial ? '当前文件超出结构解析预算' : '当前文件没有可识别的结构');
      const offset = await sheet(result.partial ? '当前文件结构 · 部分' : '当前文件结构',
        result.items.map(item => ({label:item.line + ' · ' + item.label, value:String(item.offset)})));
      if (offset != null && editor === adapter && !editor.isComposing()) { editor.reveal(Number(offset)); refresh(active); }
      return;
    }
    if (action === 'language' && adapter?.languages) {
      const editor = adapter;
      const file = active;
      const mode = await sheet('语法语言', [{label:'按文件扩展名', value:'auto'},
        ...editor.languages.map(item => ({label:item.label, value:item.id}))]);
      if (!mode || editor !== adapter || editor.isComposing()) return;
      file.manualLanguage = mode === 'auto' ? undefined : mode;
      file.language = file.manualLanguage || file.extension;
      editor.setLanguage(file.language);
      renderSymbols();
      refresh(file);
      tabState(file);
      layout();
      return;
    }
    if (action === 'config') return runConfig();
    if (action === 'import') return createItem('import', '');
    if (action === 'export') {
      const mode = await Projects.archiveMode('导出工程 ZIP', Boolean(gitState?.initialized));
      if (!mode || dead || adapter?.isComposing()) return;
      capture(true);
      await model.saveAll();
      return Projects.request('export', id, mode);
    }
    if (action === 'line') {
      const line = Number(await inputBox('跳转到行', '', '行号'));
      if (line > 0) gotoLine(Math.floor(line), 1);
    }
    if (action === 'edit' && adapter && !adapter.isComposing()) {
      const advanced = adapter.kind === 'cm6' ? [
        {label:'上移代码行',value:'up'},{label:'下移代码行',value:'down'},
        {label:'折叠或展开当前块',value:'fold-toggle'},{label:'折叠全部',value:'fold-all'},{label:'展开全部',value:'unfold-all'},
        {label:'选择下一处相同文本',value:'select-next'},{label:'触发补全',value:'complete'}
      ] : [];
      const command = await sheet('编辑操作', [
        {label:'复制当前行',value:'duplicate'},{label:'删除当前行',value:'delete'},{label:'切换行注释',value:'comment'},
        {label:'缩进',value:'indent'},{label:'取消缩进',value:'unindent'},{label:'格式化',value:'format'},
        ...advanced, {label:'添加快捷符号',value:'symbol'}
      ].filter(item => item.value !== 'format' || EditorTools.canFormat(active.language)));
      if (!command || dead || !adapter || adapter.isComposing()) return;
      if (command === 'symbol') {
        const key = await inputBox('添加快捷符号', '', '符号');
        if (key) { EditorTools.changeKey(active.language, key, true); renderSymbols(); }
      } else if (command === 'format') adapter.setText(EditorTools.format(adapter.getText(), active.language));
      else if (adapter.supportsCommand?.(command)) {
        if (command === 'complete') adapter.focus();
        if (!adapter.command(command)) toast('当前位置不可执行这项操作');
      } else editLines(command);
    }
  }
  function editLines(command) {
    const value = adapter.getText();
    const range = adapter.getSelection();
    const head = Math.min(range.anchor, range.head);
    const start = head ? value.lastIndexOf('\n', head - 1) + 1 : 0;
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

  async function leave(destination) {
    if (busy || applying) return;
    if (adapter && adapter.isComposing()) return toast('请先完成输入');
    busy = true;
    try {
      capture(true);
      for (const file of model.files.values()) {
        if (settings.autosave && model.isDirty(file)) await model.save(file, false).catch(failSave);
        if (model.isDirty(file)) await model.preserve(file);
      }
      if (info?.autoBackup) {
        try { await Projects.request('backupAuto', id); }
        catch (error) { toast('自动备份未完成 · ' + error.message); }
      }
      ++pendingRun;
      Nav.back();
      if (destination) Nav.go('ide', {id:destination.id,name:destination.name});
    } catch (error) { failSave(error); toast('草稿保存失败，请留在当前工程重试'); }
    finally { busy = false; }
  }

  const reportError = error => toast(error && error.message || '工程操作失败');
  let hold, lastHold;
  function clearHold() {
    if (!hold) return;
    clearTimeout(hold.timer);
    hold = null;
  }
  el.addEventListener('click', function (event) {
    const button = event.target.closest('button');
    if (!button || finishForm) return;
    if (lastHold && lastHold.button === button && Date.now() - lastHold.time < 800) return;
    const action = async function () {
      if (button.dataset.tabOpen) return openFile(button.dataset.tabOpen);
      if (button.dataset.tabClose) return closeTab(button.dataset.tabClose);
      if (button.dataset.panel) return showPanel(button.dataset.panel);
      if (button.dataset.symbol || button.dataset.edit) return symbol(button);
      if (button.dataset.open && info) {
        const node = info.nodes.find(item => item.path === button.dataset.open);
        if (selecting && node && !node.directory) {
          if (selectedFiles.has(node.path)) selectedFiles.delete(node.path);
          else selectedFiles.add(node.path);
          return renderTree();
        }
        if (node && node.directory) {
          const wasClosed = collapsed.has(node.path);
          const descendants = () => [...fileRows.entries()].filter(([path]) =>
            path.startsWith(node.path + '/')).slice(0,32).map(([,row]) => row.parentElement);
          if (!wasClosed && Anim.enabled() && typeof button.animate === 'function') {
            button.disabled = true;
            await Promise.all(descendants().map(row => row.animate(
              [{opacity:1},{opacity:0,transform:'translateY(-4px)'}],
              {duration:140,easing:'ease-out',fill:'forwards'}).finished.catch(() => {})));
          }
          if (dead) return;
          if (wasClosed) collapsed.delete(node.path); else collapsed.add(node.path);
          renderTree();
          if (wasClosed && Anim.enabled() && typeof button.animate === 'function') {
            for (const row of descendants()) row.animate([{opacity:0,transform:'translateY(-5px)'},{opacity:1,transform:'none'}],
              {duration:225,easing:'cubic-bezier(.16,.78,.25,1)'});
          }
          layout(); return;
        }
        return openFile(button.dataset.open);
      }
      if (button.dataset.nodeMenu) return treeMenu(button.dataset.nodeMenu, button);
      switch (button.dataset.ide) {
        case 'back': return leave();
        case 'tree': return setExplorer(explorer.hidden);
        case 'tree-more': treeLimit += 160; return renderTree();
        case 'batch-open':
          if (selectedFiles.size > 12) return toast('一次最多打开 12 个文件');
          for (const path of selectedFiles) await openFile(path);
          selectedFiles.clear();
          selecting = false;
          get('.pro-batch').hidden = true;
          return renderTree();
        case 'batch-copy':
          if (!selectedFiles.size) return toast('请选择文件');
          await GitWorkspaceUI.copy([...selectedFiles].join('\n'));
          return toast('已复制文件相对路径');
        case 'stop': ++pendingRun; return runner.cancel();
        case 'undo':
          if (!applying) adapter?.undo();
          return refreshHistory();
        case 'run': return runIDE();
        case 'more': return info && more(button);
        case 'file': case 'folder': return info && createItem(button.dataset.ide, '');
        case 'settings': return editorSettings();
        case 'collapse': return setPanelOpen(panel.hidden);
        case 'problems':
          if (imeOpen()) adapter?.blur();
          runTab = 'issues';
          return setPanelOpen(true);
      }
    };
    action().catch(reportError);
  });
  el.addEventListener('contextmenu', function (event) {
    if (finishForm) return;
    if (event.target.closest('[data-ide=undo]')) {
      event.preventDefault();
      if (!lastHold || lastHold.button !== undoButton || Date.now() - lastHold.time >= 800) {
        clearHold();
        lastHold = {button:undoButton,time:Date.now()};
        historyMenu(undoButton).catch(reportError);
      }
      return;
    }
    const tab = event.target.closest('[data-tab-open]');
    const row = event.target.closest('.pro-file-row');
    if (tab || row) event.preventDefault();
    if (lastHold && Date.now() - lastHold.time < 800) return;
    clearHold();
    if (tab) {
      tabMenu(tab.dataset.tabOpen, tab).catch(reportError);
      return;
    }
    if (row) {
      const trigger = row.querySelector('[data-node-menu]');
      treeMenu(trigger.dataset.nodeMenu, trigger).catch(reportError);
    }
  });
  el.addEventListener('pointerdown', function (event) {
    if (finishForm) return;
    if (event.target.closest('[data-keep-focus] button, button[data-keep-focus]') ||
        (imeOpen() && host.contains(document.activeElement) && event.target.closest('.pro-panels button'))) {
      event.preventDefault();
    }
    const button = event.target.closest('[data-tab-open],[data-open],[data-ide=undo]');
    if (event.pointerType !== 'touch' && button !== undoButton) return;
    if (!button) return;
    clearHold();
    hold = {id:event.pointerId, x:event.clientX, y:event.clientY, timer:setTimeout(function () {
      hold = null;
      if (!button.isConnected || dead) return;
      lastHold = {button,time:Date.now()};
      const open = button === undoButton ? historyMenu(button) : button.dataset.tabOpen ?
        tabMenu(button.dataset.tabOpen, button) : treeMenu(button.dataset.open, button.parentElement.querySelector('[data-node-menu]'));
      open.catch(reportError);
    }, 480)};
  });
  el.addEventListener('pointermove', function (event) {
    if (hold && event.pointerId === hold.id && Math.hypot(event.clientX - hold.x, event.clientY - hold.y) > 9) clearHold();
  }, {passive:true});
  for (const type of ['pointerup','pointercancel']) el.addEventListener(type, clearHold, {passive:true});
  el.addEventListener('xj:editor-notice', event => toast(event.detail));
  let pinch, zoomFrame, zoomTimer;
  function touchCenter(touches) {
    const [left, right] = touches;
    return {x: (left.clientX + right.clientX) / 2, y: (left.clientY + right.clientY) / 2,
      distance: Math.hypot(left.clientX - right.clientX, left.clientY - right.clientY)};
  }
  function zoomAt(value, point) {
    if (!adapter || adapter.isComposing()) return;
    const previous = settings.fontSize;
    const size = fontSize(value);
    if (size === previous) return;
    settings.fontSize = size;
    adapter.zoom(size, size / previous, point);
    clearTimeout(zoomTimer);
    zoomTimer = setTimeout(() => IDEState.savePreferences(settings), 160);
    saveLayoutSoon();
  }
  host.addEventListener('touchstart', function (event) {
    if (event.touches.length !== 2 || !adapter || adapter.isComposing()) return;
    const center = touchCenter(event.touches);
    if (!center.distance) return;
    pinch = {distance:center.distance, size:settings.fontSize, adapter};
    if (event.cancelable) event.preventDefault();
  }, {passive:false});
  host.addEventListener('touchmove', function (event) {
    if (!pinch || pinch.adapter !== adapter || event.touches.length !== 2 || adapter.isComposing()) return;
    if (event.cancelable) event.preventDefault();
    const center = touchCenter(event.touches), size = pinch.size * center.distance / pinch.distance;
    cancelAnimationFrame(zoomFrame);
    zoomFrame = requestAnimationFrame(() => zoomAt(size, center));
  }, {passive:false});
  for (const type of ['touchend','touchcancel']) host.addEventListener(type, function (event) {
    if (event.touches.length !== 2) pinch = null;
    if (type === 'touchcancel') cancelAnimationFrame(zoomFrame);
  }, {passive:true});
  host.addEventListener('wheel', function (event) {
    if (!event.ctrlKey || !event.deltaY) return;
    event.preventDefault();
    zoomAt(settings.fontSize * (event.deltaY < 0 ? 1.1 : 1 / 1.1), {x:event.clientX,y:event.clientY});
  }, {passive:false});
  host.addEventListener('keyup', function () { refresh(active); saveLayoutSoon(); });
  host.addEventListener('pointerup', function () { setTimeout(() => refresh(active), 30); });
  host.addEventListener('scroll', saveLayoutSoon, true);
  get('.pro-search input').addEventListener('input', () => { treeLimit = 160; renderTree(); });
  get('.pro-import').addEventListener('change', async function (event) {
    const file = event.target.files[0];
    event.target.value = '';
    if (!file || dead) return;
    try {
      await Projects.importAsset(id, Projects.join(importFolder, file.name), file);
      if (!dead) { collapsed.delete(importFolder); await reload(); }
    } catch (error) { reportError(error); }
  });
  function finishResize(cancelled) {
    if (!resizeGesture) return;
    const {pointerId, height} = resizeGesture;
    resizeGesture = null;
    el.classList.remove('pro-resizing');
    if (resize.hasPointerCapture(pointerId)) resize.releasePointerCapture(pointerId);
    if (!cancelled && height !== null) {
      if (height < 17) setPanelOpen(false);
      currentHeight = [24, 42, 60, 78].reduce((nearest, value) =>
        Math.abs(value - height) < Math.abs(nearest - height) ? value : nearest);
      layout();
    }
    el.style.setProperty('--pro-panel-height', currentHeight + '%');
  }
  resize.addEventListener('pointerdown', event => {
    if (imeOpen() || finishForm || resizeGesture || event.button !== 0) return;
    resizeGesture = {pointerId:event.pointerId, height:null};
    el.classList.add('pro-resizing');
    if (panel.hidden) showPanel(runTab);
    resize.setPointerCapture(event.pointerId);
  });
  resize.addEventListener('pointermove', event => {
    if (!resizeGesture || resizeGesture.pointerId !== event.pointerId) return;
    if (imeOpen() || finishForm) return finishResize(true);
    const bounds = el.getBoundingClientRect();
    resizeGesture.height = (bounds.bottom - event.clientY) * 100 / bounds.height;
    el.style.setProperty('--pro-panel-height', Math.max(14, Math.min(78, resizeGesture.height)) + '%');
  });
  resize.addEventListener('lostpointercapture', () => finishResize(imeOpen() || !!finishForm));
  resize.addEventListener('pointercancel', () => finishResize(true));
  resize.addEventListener('keydown', function (event) {
    if (imeOpen() || finishForm || !['ArrowUp','ArrowDown','Home','End'].includes(event.key)) return;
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
  el.addEventListener('keydown', event => {
    if (finishForm || event.isComposing || adapter?.isComposing() || event.altKey ||
        !(event.ctrlKey || event.metaKey) || event.shiftKey) return;
    const key = event.key.toLowerCase();
    if (key === 'p' && info && !busy && !applying) {
      event.preventDefault();
      event.stopPropagation();
      if (!event.repeat) GitWorkspaceUI.quickOpen(info.nodes, tabs, openFile);
      return;
    }
    if (!adapter || !host.contains(event.target) || !['s','h','f'].includes(key)) return;
    event.preventDefault();
    event.stopPropagation();
    if (key === 's') saveActive().catch(reportError);
    else searchSource();
  }, {capture:true,signal:updates.signal});
  window.visualViewport?.addEventListener('resize', keyboard, {signal: updates.signal});
  el.addEventListener('focusin', keyboard, {signal: updates.signal});
  el.addEventListener('focusout', () => queueMicrotask(keyboard), {signal: updates.signal});
  const keyboardWatcher = new MutationObserver(keyboard);
  keyboardWatcher.observe(document.documentElement, {attributes: true, attributeFilter: ['class']});
  el.__onBack = function () {
    if (adapter?.closeSearch?.()) return true;
    if (!explorer.hidden && window.innerWidth < 850) setExplorer(false);
    else if (!panel.hidden) setPanelOpen(false);
    else queueMicrotask(leave);
    return true;
  };
  el.__cleanup = function () {
    clearHold();
    finishResize(true);
    finishForm?.(null);
    cancelAnimationFrame(zoomFrame);
    if (zoomTimer) { clearTimeout(zoomTimer); IDEState.savePreferences(settings); }
    checkpoint();
    dead = true;
    ++ticket;
    for (const file of jobs.keys()) clearJobs(file);
    clearTimeout(layoutTimer);
    clearTimeout(gitRefreshTimer);
    clearTimeout(gitLineTimer);
    updates.abort();
    keyboardWatcher.disconnect();
    liveDiagnostics.destroy();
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
    gitReady = await GitService.available();
    if (gitReady) refreshGitSoon(0);
  }).catch(function (error) { if (!dead) empty.textContent = error.message; });
};
