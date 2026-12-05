/* Project overview and native directory tree. */
'use strict';

function projectHeading(title, subtitle) {
  return '<header class="workspace-heading project-heading"><button type="button" class="icon-btn" ' +
    'data-project-action="back" aria-label="返回">' + svg('back') + '</button><div><h1>' + esc(title) +
    '</h1><p>' + esc(subtitle) + '</p></div></header>';
}

function projectShortcut(action, icon, label, detail) {
  return '<button type="button" data-project-action="' + action + '">' + svg(icon) +
    '<span><strong>' + label + '</strong><small>' + detail + '</small></span></button>';
}

VIEWS.projects = function (el, params) {
  params = params || {};
  el.classList.add('shelf-view', 'projects-view');
  el.innerHTML = projectHeading('工程管理', '代码工程') +
    '<div class="scroll workspace-content projects-content">' +
    '<label class="workspace-search">' + svg('search') +
    '<input type="search" aria-label="搜索工程" placeholder="搜索工程"></label>' +
    '<label class="git-project-filter">筛选 <select aria-label="筛选工程"><option value="">全部</option>' +
    '<option value="git">Git 仓库</option><option value="local">普通工程</option><option value="favorite">收藏</option></select></label>' +
    '<div class="workspace-shortcuts">' +
    projectShortcut('create', 'folder-plus', '新建工程', '创建代码目录') +
    projectShortcut('import', 'download', '导入 ZIP 工程', '保留原始目录') +
    projectShortcut('bundle', 'download', '导入已有 Git 工程', '标准 Git Bundle') +
    projectShortcut('clone', 'git-branch', '克隆远程仓库', 'HTTPS Git 仓库') +
    projectShortcut('github', 'search', 'GitHub', '公开仓库和已授权仓库') +
    projectShortcut('backups', 'folder', '工程备份', '查看和恢复本机快照') + '</div>' +
    '<input type="file" hidden accept=".zip,application/zip,application/x-zip-compressed">' +
    '<p class="project-message" role="status" hidden></p>' +
    '<section class="project-section" data-project-recent hidden><h2>最近打开的工程</h2><div class="project-list"></div></section>' +
    '<section class="project-section"><h2>全部工程</h2><div class="project-list" data-project-list></div></section></div>';
  var input = el.querySelector('[type=search]'), picker = el.querySelector('[type=file]');
  var filter = el.querySelector('select');
  var message = el.querySelector('[role=status]'), recent = el.querySelector('[data-project-recent]');
  var list = el.querySelector('[data-project-list]');
  var scroller = el.querySelector('.projects-content');
  var all = [], disposed = false, busy = false;
  var importGit = false;
  let draftProjects = new Set(), statusGeneration = 0, statusQueue = Promise.resolve();
  const gitStatus = new Map(), queued = new Set();
  const visibleGit = typeof IntersectionObserver === 'function' && new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      visibleGit.unobserve(entry.target);
      const id = entry.target.dataset.projectGit;
      const generation = statusGeneration;
      if (gitStatus.has(id) || queued.has(id)) continue;
      queued.add(id);
      statusQueue = statusQueue.then(async () => {
        try {
          if (disposed || generation !== statusGeneration || !await GitService.available()) return;
          const result = await GitService.run('status', id);
          if (disposed || generation !== statusGeneration) return;
          const value = !result.clean ? '有未提交修改' : result.ahead ? '有待推送提交' : 'Git 工作区干净';
          gitStatus.set(id, value);
          for (const label of el.querySelectorAll('[data-project-git]')) {
            if (label.dataset.projectGit === id) label.textContent = value;
          }
        } catch (_) {
          if (!disposed && generation === statusGeneration) entry.target.textContent = '在源代码管理中核对状态';
        } finally { if (generation === statusGeneration) queued.delete(id); }
      });
    }
  }, {root:scroller});

  function rows(items) {
    return items.map(function (item) {
      return '<div class="pro-project-card"><button type="button" class="project-card" data-project-id="' + esc(item.id) + '">' + svg('folder-code') +
        '<span><strong>' + esc(item.name) + (item.favorite ? ' ★' : '') + '</strong><small>' +
        esc([item.entry || '入口未设置', item.git ? item.branch || 'Git' : '', item.remoteConfigured ? '已关联远程' : '',
          item.modifiedAt ? new Date(item.modifiedAt).toLocaleDateString() : ''].filter(Boolean).join(' · ')) +
        '</small>' + (item.location ? '<small title="' + esc(item.location) + '">' + esc(item.location) + '</small>' : '') +
        (draftProjects.has(item.id) ? '<small>有未保存草稿</small>' : '') +
        (item.git ? '<small data-project-git="' + esc(item.id) + '">' + esc(gitStatus.get(item.id) || '查看 Git 状态中…') + '</small>' : '') +
        '</span>' + svg('chevron') + '</button><button type="button" class="icon-btn" data-project-menu="' +
        esc(item.id) + '" aria-label="' + esc(item.name) + '的工程操作">' + svg('more') + '</button></div>';
    }).join('');
  }
  function render() {
    var query = input.value.trim().toLowerCase();
    var filtered = all.filter(function (item) {
      return item.name.toLowerCase().includes(query) && (!filter.value || (filter.value === 'favorite' ? item.favorite :
        filter.value === 'git' ? item.git : !item.git));
    });
    var recentItems = all.filter(function (item) { return item.opened; }).sort(function (a, b) { return b.opened - a.opened; }).slice(0, 4);
    recent.hidden = !!query || !!filter.value || !recentItems.length;
    recent.querySelector('.project-list').innerHTML = recent.hidden ? '' : rows(recentItems);
    list.innerHTML = rows(filtered) || '<p class="project-message">' + (query ? '没有匹配的工程' : '还没有工程') + '</p>';
    if (visibleGit) {
      visibleGit.disconnect();
      for (const label of el.querySelectorAll('[data-project-git]')) {
        if (!gitStatus.has(label.dataset.projectGit)) visibleGit.observe(label);
      }
    }
  }
  function working(text) {
    busy = !!text;
    message.hidden = !busy;
    message.textContent = text || '';
  }
  function open(item) {
    if (!disposed && item) Nav.go('ide', { id: item.id, name: item.name });
  }
  async function showBackups() {
    const panel = GitWorkspaceUI.dialog('工程备份');
    const refreshBackups = async () => {
      const records = (await Projects.request('backupList')).sort((a,b) => b.created - a.created);
      if (panel.closed) return;
      panel.body.innerHTML = '<p>在工程操作中创建备份。恢复会创建新工程。</p><div class="git-list">' +
        (records.map(item => '<button data-git-action="inspect" data-backup="' + esc(item.id) + '"><b>' +
          esc(item.name) + '</b><small>' + esc(new Date(item.created).toLocaleString() + ' · ' +
            item.fileCount + ' 个文件' + (item.history ? ' · 含 Git 历史' : '') +
            (item.automatic ? ' · 自动' : '')) + '</small></button>').join('') ||
          '<p>暂无备份。</p>') + '</div>';
    };
    GitWorkspaceUI.actions(panel.body, async button => {
      const id = button.dataset.backup;
      const items = await Projects.request('backupList');
      const info = items.find(item => item.id === id);
      if (!info || panel.closed) return;
      const action = await sheet('备份 ' + info.name, [
        {label:'预览并恢复为新工程',value:'restore'}, {label:'删除备份',value:'delete',danger:true}
      ]);
      if (action === 'delete' && await confirmBox('删除「' + info.name + '」的备份？','删除备份')) {
        await Projects.request('backupDelete', id);
        return refreshBackups();
      }
      if (action !== 'restore') return;
      const checked = await Projects.request('backupInspect', id);
      if (!await confirmBox('备份校验通过。将恢复 ' + checked.fileCount + ' 个文件' +
          (checked.history ? '和 Git 历史' : '') + '，已排除 ' + checked.omitted + ' 个凭据或缓存项。', '选择新工程名称')) return;
      const name = await inputBox('恢复为新工程', checked.name + ' 恢复', '新工程名称');
      if (!name) return;
      const restored = await Projects.request('backupRestore', id, name);
      panel.close();
      await refresh();
      open(restored);
    });
    try { await refreshBackups(); }
    catch (error) { if (!panel.closed) panel.body.textContent = error.message; }
  }
  input.addEventListener('input', render);
  filter.addEventListener('change', render);
  el.addEventListener('click', async function (event) {
    var item = event.target.closest('[data-project-id]'), button = event.target.closest('[data-project-action]');
    var menu = event.target.closest('[data-project-menu]');
    if (menu && !busy) {
      var project = all.find(candidate => candidate.id === menu.dataset.projectMenu);
      try {
        var choice = await popover([
          {ico:'profile', label:project.favorite ? '取消收藏' : '收藏工程',value:'favorite'},
          {ico:'pencil', label:'重命名工程',value:'rename'}, {ico:'share', label:'导出 ZIP',value:'export'},
          {ico:'folder',label:'创建本机备份',value:'backup'},
          {ico:'folder',label:project.autoBackup ? '关闭自动备份' : '开启自动备份',value:'auto-backup'},
          {ico:'copy',label:'复制工程路径',value:'copy-location'},
          {ico:'trash', label:'删除工程',value:'delete'}
        ], menu);
        if (!choice || disposed || !project) return;
        if (choice === 'export' || choice === 'backup') {
          const mode = await Projects.archiveMode(choice === 'export' ? '导出 ZIP' : '创建工程备份', project.git);
          if (!mode || disposed) return;
          if (choice === 'backup' && !await confirmBox('备份保存磁盘上的文件。请确认要备份的草稿已保存。', '创建备份')) return;
          const result = await Projects.request(choice === 'export' ? 'export' : 'backupCreate', project.id, mode);
          if (choice === 'backup') toast('备份已创建 · ' + result.fileCount + ' 个文件');
          return;
        }
        if (choice === 'copy-location') {
          if (project.location) { await GitWorkspaceUI.copy(project.location); toast('已复制应用内工程路径'); }
          return;
        }
        if (choice === 'auto-backup') {
          if (!project.autoBackup && !await confirmBox(
            '正常离开工程时自动保存磁盘源码快照，每个工程一天最多检查一次。备份保留在本机。',
            '开启自动备份')) return;
          await Projects.request('backupPolicy', project.id, '', String(!project.autoBackup));
          return refresh();
        }
        if (choice === 'favorite') {
          await Projects.request('favorite', project.id, '', String(!project.favorite));
          return await refresh();
        }
        if (choice === 'rename') {
          var title = await inputBox('重命名工程', project.name, '工程名称');
          if (!title || disposed) return;
          await Projects.request('renameProject', project.id, title);
        } else {
          const drafts = await IDEState.projectsWithDrafts().catch(() => null);
          if ((!drafts || drafts.has(project.id)) && !await confirmBox(drafts ?
              '此工程还有未保存的草稿。删除工程时也会删除草稿。' :
              '暂时无法检查此工程的草稿。删除工程时也会删除现有草稿。', '继续检查删除')) return;
          if (project.git) {
            const git = await GitService.run('status', project.id);
            if ((!git.clean || git.ahead > 0 || git.mode !== 'SAFE') &&
                !await confirmBox('该仓库有未提交、更领先或合并中的修改。删除会同时移除本地 Git 历史。', '继续检查删除')) return;
          }
          if (!await confirmBox('从此设备移除「' + project.name + '」？', '继续')) return;
          if (!await confirmBox('永久删除工程「' + project.name + '」及其文件？', '删除') || disposed) return;
          await Projects.request('deleteProject', project.id);
          await IDEState.clearProject(project.id).catch(() => toast('工程已删除，浏览器草稿清理失败'));
        }
        return await refresh();
      } catch (error) { return Projects.label(error); }
    }
    if (item && !busy) return open(all.find(function (candidate) { return candidate.id === item.dataset.projectId; }));
    if (!button) return;
    var action = button.dataset.projectAction;
    if (action === 'back') return Nav.back();
    if (busy) return;
    if (!Projects.available()) return Projects.label(new Error('请在 Android 应用中使用工程管理。'));
    try {
      if (action === 'backups') return showBackups();
      if (action === 'import' || action === 'bundle') {
        importGit = action === 'bundle';
        if (importGit && !await GitService.available()) return toast('工程 Git 需要受支持的 Android 版本。');
        picker.accept = importGit ? '.bundle,application/octet-stream' : '.zip,application/zip,application/x-zip-compressed';
        picker.click();
      }
      if (action === 'clone' || action === 'github') {
        if (!await GitService.available()) return toast('工程 Git 需要受支持的 Android 版本。');
        if (action === 'github') return GitWorkspaceUI.github(open);
        working('准备克隆远程仓库…');
        try { open(await GitWorkspaceUI.clone()); } finally { working(''); }
      }
      if (action === 'create') {
        var mode = await sheet('新建工程', [
          {label:'普通工程',value:'local'}, {label:'Git 工程',value:'git'}
        ]);
        if (!mode || disposed) return;
        if (mode === 'git' && !await GitService.available()) return toast('工程 Git 需要受支持的 Android 版本。');
        var name = await inputBox('新建工程', '', '工程名称');
        if (!name || disposed) return;
        var template = await sheet('选择工程模板', [
          {label:'Python · 多文件', value:'python'}, {label:'Web · HTML、CSS、JavaScript',value:'web'},
          {label:'JavaScript · 单文件',value:'javascript'}, {label:'Java · 单文件运行示例',value:'java'},
          {label:'C · 单文件运行示例',value:'c'}, {label:'C++ · 单文件运行示例',value:'cpp'},
          {label:'空白工程',value:'empty'}
        ]);
        if (template && !disposed) {
          var gitOptions = mode === 'git' ? await GitWorkspaceUI.fields('初始化 Git 仓库', GitWorkspaceUI.initFields(name)) : null;
          if (mode === 'git' && !gitOptions || disposed) return;
          var created = await Projects.create(name, template);
          if (gitOptions) {
            try { await GitService.run('init', created.id, {...gitOptions,title:name}); }
            catch (error) { Projects.label(error); return refresh(); }
          }
          open(created);
        }
      }
    } catch (error) { Projects.label(error); }
  });
  picker.addEventListener('change', async function () {
    var selected = picker.files[0];
    picker.value = '';
    if (!selected || busy) return;
    var isBundle = importGit;
    var suffix = isBundle ? /\.bundle$/i : /\.zip$/i;
    if (!suffix.test(selected.name)) return toast(isBundle ? '请选择 .bundle 文件' : '请选择 .zip 工程文件');
    var name = await inputBox(isBundle ? '导入 Git Bundle' : '导入 ZIP 工程', selected.name.replace(suffix, ''), '工程名称');
    if (!name || disposed) return;
    working('正在读取工程文件…');
    try {
      var item = await Projects.importFile(selected, name, function (progress) {
        working(progress === 100 ? '正在导入…' : '正在读取 · ' + progress + '%');
      }, isBundle ? token => GitWorkspaceUI.task('导入 Git Bundle', 'bundle', '', {name, token}) : null);
      open(item);
    } catch (error) { Projects.label(error); }
    finally { working(''); }
  });
  el.__cleanup = function () {
    disposed = true; params.scrollTop = scroller.scrollTop; if (visibleGit) visibleGit.disconnect();
  };
  function refresh() { return Promise.all([Projects.request('list'), IDEState.projectsWithDrafts().catch(() => new Set())])
    .then(function ([projects, drafts]) {
    if (!disposed) {
      ++statusGeneration;
      gitStatus.clear();
      queued.clear();
      draftProjects = drafts;
      all = projects.slice().sort(function (a, b) { return a.name.localeCompare(b.name, 'zh-CN', { numeric: true }); });
      render();
      scroller.scrollTop = params.scrollTop || 0;
    }
  }, function (error) { if (!disposed) list.textContent = error.message; }); }
  refresh();
};

VIEWS.project = function (el, params) {
  el.classList.add('shelf-view', 'projects-view');
  el.innerHTML = projectHeading(params.name, '工程文件') + '<div class="scroll workspace-content projects-content">' +
    '<div class="workspace-shortcuts">' + projectShortcut('file', 'file-plus', '新建文件', '添加工程文件') +
    projectShortcut('folder', 'folder-plus', '新建文件夹', '整理目录') +
    projectShortcut('entry', 'file-code', '入口文件', '当前未设置') +
    projectShortcut('export', 'share', '导出 ZIP', '保存完整工程') + '</div>' +
    '<section class="project-section"><h2>工程目录</h2><div class="project-tree" aria-label="工程目录"></div></section></div>';
  var tree = el.querySelector('.project-tree'), heading = el.querySelector('h1');
  var entryLabel = el.querySelector('[data-project-action=entry] small');
  var project, disposed = false, busy = false, collapsed = new Set(params.collapsed || []);

  function render() {
    if (!project.nodes.length) {
      tree.innerHTML = '<p class="project-message">工程目录为空</p>';
      return;
    }
    var byParent = new Map();
    project.nodes.forEach(function (node) {
      var path = Projects.parent(node.path), children = byParent.get(path) || [];
      children.push(node);
      byParent.set(path, children);
    });
    function branch(path, depth) {
      return (byParent.get(path) || []).slice().sort(function (a, b) {
        return Number(b.directory) - Number(a.directory) || a.path.localeCompare(b.path, 'zh-CN', { numeric: true });
      }).map(function (item) {
        var label = Projects.basename(item.path), attr = esc(item.path), open = !collapsed.has(item.path);
        var indent = Math.min(5, depth);
        return '<div class="project-tree-row" style="--directory-indent:' + indent + '">' +
          '<button type="button" class="project-node" data-path="' + attr + '"' + (item.directory ? ' aria-expanded="' + open + '"' : '') +
          ' title="' + attr + '"><span class="project-caret" aria-hidden="true">' + (item.directory ? svg('chevron') : '') + '</span>' +
          svg(item.directory ? 'folder' : 'file-code') + '<span>' + esc(label) + '</span>' +
          (project.entry === item.path ? '<small>入口</small>' : '') + '</button>' +
          '<button type="button" class="icon-btn" data-node-menu="' + attr + '" aria-label="' + esc(label) + ' 的操作">' +
          svg('more') + '</button></div>' + (item.directory && open ? branch(item.path, depth + 1) : '');
      }).join('');
    }
    tree.innerHTML = branch('', 0);
  }
  async function reload() {
    var latest = await Projects.request('tree', params.id);
    if (disposed) return;
    project = latest;
    heading.textContent = latest.name;
    entryLabel.textContent = latest.entry || '当前未设置';
    entryLabel.title = latest.entry;
    render();
  }
  async function destination(current, copy) {
    var options = [{ label: '工程根目录', value: '' }].concat(project.nodes.filter(function (node) {
      return node.directory && node.path !== current && !node.path.startsWith(current + '/');
    }).map(function (node) { return { label: node.path, value: node.path }; }));
    var folder = await sheet(copy ? '复制到文件夹' : '移动到文件夹', options);
    if (folder == null || disposed) return null;
    var name = Projects.basename(current);
    if (copy && folder === Projects.parent(current)) {
      name = await inputBox('副本名称', '副本-' + name, '文件或目录名');
      if (!name || disposed) return null;
      if (name.includes('/')) throw new Error('请填写单个名称。');
    }
    return Projects.join(folder, name);
  }
  function openFile(path) { Nav.go('editor', { name: path, mode: 'edit', project: params.id }); }
  async function makeFolder(folder) {
    var name = await inputBox('新建文件夹', '', '文件夹名称');
    if (!name || disposed) return;
    if (name.includes('/')) throw new Error('请填写单个文件夹名称。');
    await Projects.request('mkdir', params.id, Projects.join(folder, name));
    collapsed.delete(folder);
  }
  async function nodeMenu(path, trigger) {
    var node = project.nodes.find(function (item) { return item.path === path; });
    if (!node) return;
    var options = node.directory ? [
      { ico: 'file-plus', label: '新建文件', value: 'file' }, { ico: 'folder-plus', label: '新建文件夹', value: 'folder' }
    ] : [{ ico: 'file-code', label: '设为入口文件', value: 'entry' }];
    var action = await popover(options.concat([
      { ico: 'pencil', label: '重命名', value: 'rename' }, { ico: 'folder', label: '移动', value: 'move' },
      { ico: 'copy', label: '复制', value: 'copy' }, { ico: 'trash', label: '删除', value: 'delete' }
    ]), trigger);
    if (!action || disposed) return;
    if (action === 'file') {
      if (await Projects.newFile(params.id, path)) collapsed.delete(path);
      return;
    }
    if (action === 'folder') return makeFolder(path);
    if (action === 'delete') {
      if (await confirmBox('删除「' + Projects.basename(path) + '」及其内容？', '删除') && !disposed) {
        await Projects.request('delete', params.id, path);
      }
      return;
    }
    if (action === 'entry') return Projects.request('entry', params.id, path);
    var target;
    if (action === 'rename') {
      var name = await inputBox('重命名', Projects.basename(path), '新名称');
      if (!name || disposed) return;
      if (name.includes('/')) throw new Error('请填写单个名称。');
      target = Projects.join(Projects.parent(path), name);
    } else target = await destination(path, action === 'copy');
    if (target && target !== path && !disposed) {
      await Projects.request(action === 'copy' ? 'copy' : 'move', params.id, path, target);
      collapsed.delete(Projects.parent(target));
    }
  }
  el.addEventListener('click', async function (event) {
    var button = event.target.closest('button');
    if (!button) return;
    var action = button.dataset.projectAction;
    if (action === 'back') return Nav.back();
    if (!project || busy) return;
    var path = button.dataset.path, menu = button.dataset.nodeMenu;
    if (path) {
      if (!button.hasAttribute('aria-expanded')) return openFile(path);
      if (collapsed.has(path)) collapsed.delete(path); else collapsed.add(path);
      params.collapsed = Array.from(collapsed);
      render();
      return;
    }
    busy = true;
    try {
      if (menu) await nodeMenu(menu, button);
      else if (action === 'file') await Projects.newFile(params.id, '');
      else if (action === 'folder') await makeFolder('');
      else if (action === 'entry') {
        var files = project.nodes.filter(function (node) { return !node.directory; });
        if (!files.length) return toast('请先添加工程文件');
        var entry = await sheet('设置工程入口', files.map(function (node) {
          return { label: node.path, value: node.path, current: node.path === project.entry };
        }));
        if (entry && !disposed) await Projects.request('entry', params.id, entry);
      } else if (action === 'export') {
        await Projects.request('export', params.id);
        return;
      }
      if (!disposed) await reload();
    } catch (error) { Projects.label(error); }
    finally { busy = false; }
  });
  el.__cleanup = function () { disposed = true; };
  Projects.request('open', params.id).then(reload).catch(function (error) {
    if (!disposed) tree.textContent = error.message;
  });
};
