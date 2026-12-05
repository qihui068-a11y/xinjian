'use strict';

const GitWorkspaceUI = (() => {
  const write = (label, action, extra = '') =>
    '<button type="button" class="git-button" data-git-action="' + esc(action) + '" ' + extra + '>' + esc(label) + '</button>';
  function dialog(title) {
    const mask = document.createElement('div');
    const trigger = document.activeElement;
    mask.className = 'mask';
    mask.innerHTML = '<section class="sheet git-sheet" role="dialog" aria-modal="true" aria-label="' + esc(title) +
      '"><header><h2>' + esc(title) + '</h2><button type="button" class="icon-btn git-close" data-git-close aria-label="关闭">' +
      '×</button></header><div class="git-body scroll"></div></section>';
    document.body.append(mask);
    const body = mask.querySelector('.git-body');
    let closed = false, onClose = null;
    const layer = Back.open(() => close(true));
    function close(fromBack) {
      if (closed) return;
      closed = true;
      if (!fromBack) Back.done(layer);
      dismiss(mask);
      onClose?.();
      if (trigger?.isConnected && !trigger.matches('input,textarea')) trigger.focus({preventScroll:true});
    }
    mask.onclick = event => {
      if (event.target === mask || event.target.closest('[data-git-close]')) close();
    };
    mask.onkeydown = event => { if (event.key === 'Escape') close(); };
    GestureMotion.sheet(mask, () => close());
    return {body, mask, close, get closed() { return closed; }, onClose: callback => { onClose = callback; }};
  }

  function fields(title, plan, submit = '确定') {
    const layer = dialog(title);
    const form = document.createElement('form');
    form.className = 'git-form';
    for (const [name, label, value, type = 'text'] of plan) {
      const control = document.createElement(type === 'textarea' ? 'textarea' : 'input');
      if (type !== 'textarea') control.type = type;
      control.name = name;
      control.autocomplete = 'off';
      if (type === 'checkbox') control.checked = !!value;
      else control.value = value || '';
      const field = document.createElement('label');
      field.classList.toggle('git-check', type === 'checkbox');
      field.append(label, control);
      form.append(field);
    }
    const action = document.createElement('button');
    action.textContent = submit;
    action.type = 'submit';
    action.className = 'git-button';
    form.append(action);
    layer.body.append(form);
    return new Promise(resolve => {
      layer.onClose(() => resolve(null));
      form.onsubmit = event => {
        event.preventDefault();
        const data = Object.fromEntries(new FormData(form));
        for (const [name,,,type] of plan) if (type === 'checkbox') data[name] = form.elements[name].checked;
        resolve(data);
        layer.close();
      };
    });
  }

  async function task(title, operation, id, payload) {
    const layer = dialog(title);
    const controller = new AbortController();
    layer.body.innerHTML = '<p role="status">正在准备…</p><progress></progress>' + write('取消', 'cancel');
    const message = layer.body.querySelector('p'), bar = layer.body.querySelector('progress');
    const cancel = layer.body.querySelector('button');
    cancel.onclick = () => { controller.abort(); cancel.disabled = true; message.textContent = '正在取消…'; };
    layer.onClose(() => controller.abort());
    try {
      return await GitService.run(operation, id, payload, status => {
        if (layer.closed) return;
        cancel.disabled = !status.cancellable || controller.signal.aborted;
        if (controller.signal.aborted) return;
        message.textContent = status.phase + (status.completed ? ' · ' + status.completed +
          (status.total ? ' / ' + status.total : '') : '');
        if (status.total > 0) { bar.max = status.total; bar.value = status.completed; }
        else bar.removeAttribute('value');
      }, controller.signal);
    } finally { layer.onClose(null); layer.close(); }
  }

  const authorFields = [['author','提交姓名',''],['email','提交邮箱','','email']];
  const initFields = title => [
    ['branch','初始分支','main'], ...authorFields,
    ['readme','创建 README',false,'checkbox'], ['ignore','创建 .gitignore',true,'checkbox']
  ];
  async function clone(defaults = {}) {
    const values = await fields('克隆远程仓库', [
      ['url','HTTPS 仓库地址',defaults.url || '', 'url'],
      ['name','工程名称',defaults.name || ''], ['branch','分支（留空使用默认分支）',''],
      ['shallow','仅取分支最近一次提交',false,'checkbox'],
      ['authenticated','使用 GitHub 登录授权',!!defaults.private,'checkbox']
    ], '克隆');
    if (!values) return null;
    values.name = values.name.trim() || values.url.replace(/\.git$/, '').split('/').filter(Boolean).pop();
    if (!values.name) throw new Error('请填写工程名称。');
    return task('克隆仓库', 'clone', '', values);
  }

  const groups = [
    ['已暂存', [['added','A'], ['changed','M'], ['removed','D']], 'index'],
    ['未暂存', [['modified','M'], ['missing','D']], 'work'],
    ['未跟踪', [['untracked','?']], 'work'],
    ['冲突', [['conflicts','U']], 'conflict']
  ];
  function markers(state) {
    const map = new Map();
    if (!state?.initialized) return map;
    for (const [,entries] of groups) for (const [key, mark] of entries) {
      for (const path of state[key] || []) map.set(path, mark);
    }
    for (const path of state.ignored || []) if (!map.has(path)) map.set(path, '·');
    return map;
  }

  function actions(container, apply) {
    container.addEventListener('click', event => {
      const button = event.target.closest('[data-git-action]');
      if (!button || button.disabled) return;
      Promise.resolve().then(() => apply(button)).catch(Projects.label);
    });
  }

  async function copy(text) {
    if (navigator.clipboard?.writeText) {
      try { await navigator.clipboard.writeText(text); return; } catch (_) { /* Use the WebView selection below. */ }
    }
    const fallback = document.createElement('textarea');
    fallback.value = text;
    fallback.style.cssText = 'position:fixed;left:-200vw;top:0';
    document.body.append(fallback);
    try {
      fallback.select();
      if (!document.execCommand('copy')) throw new Error('无法复制到剪贴板。');
    } finally { fallback.remove(); }
  }

  function diffRows(patch) {
    let oldLine = 0, newLine = 0, oldRemaining = 0, newRemaining = 0;
    return patch.split('\n').map(text => {
      const hunk = /^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/.exec(text);
      if (hunk) {
        oldLine = +hunk[1]; oldRemaining = +(hunk[2] ?? 1);
        newLine = +hunk[3]; newRemaining = +(hunk[4] ?? 1);
        return {text, kind: 'hunk', anchor: Math.max(1, newLine + (newRemaining === 0 ? 1 : 0))};
      }
      if (oldRemaining || newRemaining) {
        if (text[0] === '-' && oldRemaining > 0) {
          oldRemaining--;
          return {text, kind: 'remove', oldLine: oldLine++, anchor: Math.max(1, newLine)};
        }
        if (text[0] === '+' && newRemaining > 0) {
          newRemaining--;
          return {text, kind: 'add', newLine: newLine++};
        }
        if (text[0] === ' ' && oldRemaining > 0 && newRemaining > 0) {
          oldRemaining--; newRemaining--;
          return {text, kind: 'context', oldLine: oldLine++, newLine: newLine++};
        }
      }
      return {text};
    });
  }

  function lineChanges(patch, lineCount) {
    const marks = new Map();
    let removed = 0, added = 0, anchor = 1;
    function endBlock() {
      if (removed > added) {
        const line = Math.min(lineCount, anchor + added);
        if (!marks.has(line)) marks.set(line, 'delete');
      }
      removed = added = 0;
    }
    for (const row of diffRows(patch)) {
      if (row.kind === 'remove') {
        if (!removed) anchor = row.anchor;
        removed++;
      } else if (row.kind === 'add') {
        marks.set(row.newLine, added++ < removed ? 'modify' : 'add');
      } else if (row.text[0] !== '\\') endBlock();
    }
    endBlock();
    return [...marks].map(([line,kind]) => ({line,kind}));
  }

  async function diff(repo, settings, openFile, review) {
    const layer = dialog('代码差异');
    let patch = '', focused = -1;
    actions(layer.body, async button => {
      const action = button.dataset.gitAction;
      if (action === 'show') {
        layer.close();
        return openFile?.(settings.path);
      }
      if (action === 'source-line') {
        layer.close();
        return openFile?.(settings.path, Number(button.dataset.line));
      }
      if (action === 'file-version') {
        const data = await GitService.run('show', repo, {path:settings.path,commit:settings.commit});
        if (layer.closed) return;
        const snapshot = dialog(data.path + ' · ' + data.commit.slice(0,8));
        const source = document.createElement('pre');
        source.className = 'git-readme';
        source.textContent = data.text;
        snapshot.body.append(source);
        return;
      }
      if (action === 'copy') { await copy(patch); return toast('已复制差异'); }
      if (action === 'review') { layer.close(); return review(settings.path, patch); }
      if (action === 'expand') return render(!settings.expanded);
      if (action === 'file') return render(false, button.dataset.path);
      const blocks = [...layer.body.querySelectorAll('.git-diff-hunk')];
      if (!blocks.length) return;
      focused = Math.max(0, Math.min(blocks.length - 1, focused + (action === 'next' ? 1 : -1)));
      blocks[focused].scrollIntoView({block:'center'});
    });
    async function render(expanded, path = settings.path) {
      settings = {...settings, expanded, path};
      layer.body.textContent = '正在读取差异…';
      const result = await GitService.run('diff', repo, settings);
      if (layer.closed) return;
      patch = result.patch || '';
      focused = -1;
      if (!path) {
        layer.body.innerHTML = (result.message ? '<p class="git-commit-message">' + esc(result.message) + '</p>' : '') +
          '<h3>修改文件 · ' + result.files.length + '</h3><div class="git-list">' +
          result.files.map(file => write(file.kind + '  ' + file.path, 'file', 'data-path="' + esc(file.path) + '"')).join('') + '</div>';
        return;
      }
      layer.body.innerHTML = '<p class="git-path">' + esc(path) + '</p><div class="git-actions">' +
        write('上一处','previous') + write('下一处','next') + write(expanded ? '收起上下文' : '展开上下文','expand') +
        (patch ? write('复制差异','copy') : '') + (openFile ? write('打开文件','show') : '') +
        (settings.mode === 'commit' && result.files.some(file => file.path === path && file.kind !== 'DELETE') ?
          write('查看该版本文件','file-version') : '') +
        (patch && review && !result.truncated ? write('交给 FUO 分析','review') : '') + '</div>';
      const pre = document.createElement('pre');
      pre.className = 'git-diff';
      const canJump = openFile && ['work', 'head'].includes(settings.mode) &&
        result.files.some(file => file.path === path && file.kind !== 'DELETE');
      for (const entry of diffRows(patch)) {
        const line = entry.newLine || entry.anchor;
        const jump = canJump && line;
        const row = document.createElement(jump ? 'button' : 'span');
        if (entry.kind === 'hunk') row.className = 'git-diff-hunk';
        if (entry.kind === 'add' || entry.kind === 'remove') row.className = 'git-' + entry.kind;
        if (jump) {
          row.type = 'button';
          row.dataset.gitAction = 'source-line';
          row.dataset.line = line;
          row.title = '跳到工作区第 ' + line + ' 行';
        }
        const numbers = entry.oldLine || entry.newLine ? (entry.oldLine || '') + '\t' + (entry.newLine || '') + '\t' : '';
        row.textContent = numbers + entry.text + '\n';
        pre.append(row);
      }
      if (!patch) pre.textContent = '这个比较范围内没有可显示的差异。';
      layer.body.append(pre);
      if (result.truncated) layer.body.insertAdjacentHTML('beforeend', '<p>差异过长，已显示前 160 KiB。</p>');
    }
    try { await render(false); } catch (error) { if (!layer.closed) layer.body.textContent = error.message; }
  }

  async function workspace(id, context) {
    const layer = dialog('源代码管理');
    let state, running = false;
    const draw = value => {
      state = value;
      context.status?.(value);
      if (layer.closed) return;
      if (!state.initialized) {
        layer.body.innerHTML = '<p>当前工程可初始化 Git。</p>' + write('初始化仓库','init');
        return;
      }
      const section = ([title, entries, mode]) => {
        const rows = entries.flatMap(([key, mark]) => (state[key] || []).map(file => {
          const data = 'data-path="' + esc(file) + '" data-mode="' + mode + '"';
          const side = mode === 'conflict' ? '' : write(mode === 'index' ? '取消暂存' : '暂存',
            mode === 'index' ? 'unstage' : 'add', data);
          return '<div class="git-file"><button type="button" data-git-action="diff" ' + data + '><b>' + mark +
            '</b><span>' + esc(file) + '</span></button>' + side + '</div>';
        }));
        return rows.length ? '<section><h3>' + esc(title) + ' · ' + rows.length + '</h3>' + rows.join('') + '</section>' : '';
      };
      layer.body.innerHTML = '<div class="git-meta"><b>' + esc(state.branch) + '</b><span>' +
        (state.tracking ? '↑' + state.ahead + ' ↓' + state.behind + ' · ' + esc(state.tracking) : '尚未跟踪远程分支') +
        '</span><span>' + esc(state.remote || '') + '</span>' +
        (state.fetchedAt ? '<small>最近 Fetch ' + esc(new Date(state.fetchedAt).toLocaleString()) +
          ' · ' + state.fetchedRefs + ' 个引用变更</small>' : '') + '</div>' +
        '<div class="git-actions">' + write('全部暂存','addAll') + write('提交','commit') + write('历史','history') +
        write('分支','branches') + write('提交身份','identity') +
        (context.active?.() ? write('当前文件与 HEAD','head') : '') + '</div>' +
        '<div class="git-actions">' + write('Fetch','fetch') + write('Pull','pull') + write('Push','push') + write('远程地址','remote') +
        (state.mode?.startsWith('MERGING') ? write('中止合并','abortMerge') : '') + '</div>' +
        (state.lastPush ? '<div class="git-notice"><p>' + esc(pushSummary(state.lastPush)) + '</p>' +
          (state.lastPush.state !== 'confirmed' ? write('核对远程提交','pushVerify') : '') + '</div>' : '') +
        (context.drafts?.() ? '<p class="git-notice">还有未保存草稿。以下状态以磁盘文件为准。</p>' : '') +
        (state.sensitive.length ? '<p class="git-notice">已跟踪的文件可能包含敏感数据：' + esc(state.sensitive.join('、')) +
          '。忽略规则不会将其移出版本历史。</p>' : '') +
        groups.map(section).join('') + (state.clean ? '<p class="git-notice">工作区干净。</p>' : '');
    };
    function pushSummary(receipt) {
      const label = receipt.target + ' · ' + receipt.commit.slice(0, 8);
      if (receipt.state === 'confirmed') return '上次推送已确认 · ' + label;
      if (receipt.state === 'checked') return '上次推送 · ' + label + '。当前远程 ' +
        (receipt.remoteCommit ? '位于 ' + receipt.remoteCommit.slice(0, 8) : '没有该分支') + '。';
      return '上次推送结果待确认 · ' + label + '。请先核对远程提交。';
    }
    async function run(operation, options = {}, rewrites = false, long = false) {
      if (running) return;
      running = true;
      layer.body.setAttribute('aria-busy','true');
      try {
        await context.before?.(operation, options, rewrites);
        const result = long ? await task(operation, operation, id, options) : await GitService.run(operation, id, options);
        if (rewrites) await context.reload?.();
        if (result.mergeResult === 'ABORTED') toast('分支已分叉。已保留工作区，可在确认后选择合并。');
        else if (result.mergeResult === 'CONFLICTING') toast('存在合并冲突。请打开冲突文件处理。');
        else if (result.mergeResult) toast('合并状态：' + result.mergeResult);
        if (result.commit) toast('已提交 ' + result.commit.slice(0, 8));
        if (result.pushedCommit) toast('已推送 ' + result.pushedCommit.slice(0, 8) + ' 到 ' + result.pushedRef.slice(11));
        if (operation === 'pushVerify' && result.lastPush) toast(pushSummary(result.lastPush));
        draw(result);
      } catch (error) {
        if (operation === 'push' && !layer.closed) {
          const current = await GitService.run('status', id).catch(() => null);
          if (current) draw(current);
        }
        throw error;
      } finally {
        context.after?.();
        running = false;
        layer.body.removeAttribute('aria-busy');
      }
    }
    async function history() {
      const log = dialog('提交历史');
      let offset = 0, loading = false;
      log.body.innerHTML = write('比较两个提交','compare') + '<div class="git-list"></div>' + write('加载下一页','next');
      async function page() {
        if (loading) return;
        const next = log.body.querySelector('[data-git-action=next]');
        loading = next.disabled = true;
        try {
          const commits = await GitService.run('log', id, {offset});
          if (log.closed) return;
          offset += commits.length;
          const rows = commits.map(commit => '<button type="button" data-git-action="commit" data-sha="' + esc(commit.id) +
            '"><b>' + esc(commit.subject) + '</b><small>' + esc(commit.id.slice(0,8) + ' · ' + commit.author + ' · ' +
              new Date(commit.date).toLocaleString()) + '</small></button>').join('');
          log.body.querySelector('.git-list').insertAdjacentHTML('beforeend', rows || (!offset ? '<p>暂无提交。</p>' : ''));
          next.hidden = commits.length < 20;
        } finally { loading = next.disabled = false; }
      }
      actions(log.body, async button => {
        if (button.dataset.gitAction === 'next') return page();
        if (button.dataset.gitAction === 'compare') {
          const refs = await fields('比较两个提交', [['base','基准完整 SHA',''], ['commit','目标完整 SHA','']]);
          if (refs) return diff(id, {...refs,mode:'commit'});
        } else return diff(id, {mode:'commit', commit:button.dataset.sha});
      });
      try { await page(); } catch (error) { if (!log.closed) log.body.textContent = error.message; }
    }
    async function branchList() {
      const refs = await GitService.run('branches', id);
      const ref = await sheet('分支', [{label:'创建本地分支', value:'new'}, ...refs.map(item =>
        ({label:item.name, value:item.ref, side:item.current ? '当前' : item.remote ? '远程' : '本地'}))]);
      if (!ref || layer.closed) return;
      if (ref === 'new') {
        const options = await fields('创建分支', [['branch','新分支名称',''], ['start','起始引用或完整 SHA（可选）','']]);
        if (options?.branch) return run('createBranch', options);
        return;
      }
      const item = refs.find(branch => branch.ref === ref);
      const action = await sheet(item.name, [
        ...(item.remote || item.current ? [] : [
          {label:'切换分支',value:'checkout'},{label:'重命名',value:'renameBranch'},{label:'删除已合并分支',value:'deleteBranch'}]),
        ...(item.remote && item.ref.startsWith('refs/remotes/origin/') ? [
          {label:'设为当前分支的上游',value:'upstream'},{label:'从此分支快进拉取',value:'pull'}] : []),
        ...(!item.current ? [{label:'合并到当前分支',value:'merge'}] : [])
      ]);
      if (action === 'checkout') return run(action, {branch:item.name}, true);
      if (action === 'upstream') return run(action, {target:item.ref.slice('refs/remotes/origin/'.length)});
      if (action === 'pull' && await confirmBox('拉取 ' + item.name + ' 并快进当前分支？','拉取')) {
        return run(action, {target:item.ref.slice('refs/remotes/origin/'.length)}, true, true);
      }
      if (action === 'merge' && await confirmBox('将 ' + item.name + ' 合并到 ' + state.branch + '？','合并')) {
        return run(action, {ref}, true);
      }
      if (action === 'renameBranch') {
        const target = await inputBox('分支新名称', item.name, '分支名称');
        if (target) return run(action, {branch:item.name,target});
      }
      if (action === 'deleteBranch' && await confirmBox('删除本地分支 ' + item.name + '？', '删除分支')) {
        return run(action, {branch:item.name});
      }
    }
    async function conflict(path) {
      const values = await GitService.run('conflict', id, {path});
      const details = dialog('合并冲突');
      details.body.innerHTML = '<p class="git-path">' + esc(path) + '</p>' +
        [['2','当前分支'],['3','传入分支'],['1','共同祖先']].filter(([key]) => Object.hasOwn(values,key))
          .map(([key,label]) => '<details><summary>' + label + '</summary><pre class="git-diff">' + esc(values[key]) + '</pre></details>').join('') +
        '<div class="git-actions">' + write('接受当前','ours') + write('接受传入','theirs') +
        write('手动编辑','edit') + write('标为已解决','manual') + '</div>';
      actions(details.body, async button => {
        const action = button.dataset.gitAction;
        if (action === 'edit') {
          const text = await Projects.request('read', id, path);
          const marker = typeof text === 'string' && /^<<<<<<< .*$/m.exec(text);
          const line = marker ? text.slice(0,marker.index).split('\n').length : 1;
          details.close(); layer.close();
          return context.openFile?.(path, line);
        }
        if (action !== 'manual' && !await confirmBox('用所选版本解决冲突？当前该文件的编辑将被覆盖。','使用所选版本')) return;
        details.close();
        await run('resolve', {path,side:action}, action !== 'manual');
      });
    }
    actions(layer.body, async button => {
      if (running) return;
      const action = button.dataset.gitAction, path = button.dataset.path;
      const show = (file, mode) => diff(id, {path:file,mode},
        (name, line) => { layer.close(); return context.openFile?.(name, line); },
        context.review ? (name, patch) => { layer.close(); return context.review(name, patch); } : null);
      if (action === 'diff') return button.dataset.mode === 'conflict' ? conflict(path) : show(path, button.dataset.mode);
      if (action === 'head') return show(context.active?.(), 'head');
      if (action === 'history') return history();
      if (action === 'branches') return branchList();
      if (action === 'init') {
        const options = await fields('初始化 Git 仓库', initFields(context.title));
        if (options) return run(action, {...options,title:context.title}, true);
        return;
      }
      if (action === 'identity') {
        const options = await fields('提交身份', authorFields);
        if (options) return run(action, options);
        return;
      }
      if (action === 'commit') {
        const staged = [...state.added, ...state.changed, ...state.removed];
        if (!staged.length && state.mode !== 'MERGING_RESOLVED') return toast('请先暂存文件');
        const options = await fields('提交 · ' + staged.length + ' 个文件', [['message','提交说明','','textarea']]);
        if (options?.message && await confirmBox('提交：' + (staged.join('、') || '合并结果'), '创建提交')) {
          return run(action, {...options,signature:state.signature});
        }
        return;
      }
      if (action === 'remote') {
        const options = await fields('设置 origin', [
          ['url','HTTPS 仓库地址',state.remote || '', 'url'],
          ['authenticated','拉取时使用 GitHub 授权',Boolean(state.githubAuth),'checkbox']
        ]);
        if (options?.url) return run(action, options);
        return;
      }
      if (action === 'pushVerify') return run(action, {}, false, true);
      if (action === 'push') {
        const prior = state.lastPush;
        if (prior?.state === 'pending') return run('pushVerify', {}, false, true);
        if (!state.remote) return toast('请先设置 origin');
        const options = await fields('推送到 origin', [
          ['target','目标远程分支',state.upstream?.replace(/^refs\/heads\//,'') || state.branch],
          ['upstream','设为本地分支的上游',true,'checkbox']
        ], '核对推送');
        const message = (prior?.state === 'checked' ? pushSummary(prior) + '\n' : '') +
          '推送 ' + (state.head || '').slice(0, 8) + ' 到 ' + state.remote + ' · ' + (options?.target || '') + '？';
        if (options?.target && await confirmBox(message, '推送')) {
          return run(action, {...options,url:state.remote,branch:state.branch,head:state.head,
            verifiedAttempt:prior?.state === 'checked' ? prior.attempt : ''}, false, true);
        }
        return;
      }
      if (action === 'pull') {
        const options = await fields('拉取 origin', [
          ['target','远程分支（留空使用上游）',''],
          ['mergeDiverged','已分叉时合并，可能产生冲突',false,'checkbox']
        ], '核对拉取');
        if (options && await confirmBox(options.mergeDiverged ? '从 origin 拉取并合并当前分支？' :
            '从 origin 拉取并快进当前分支？', '拉取')) return run(action, options, true, true);
        return;
      }
      if (action === 'fetch') {
        const options = await fields('获取 origin 更新', [['target','远程分支（留空获取全部）','']], 'Fetch');
        if (options) return run(action, options, false, true);
        return;
      }
      if (action === 'abortMerge') {
        if (await confirmBox('中止合并并丢弃这次合并以来对已跟踪文件的改动？', '中止合并')) {
          return run(action, {confirmed:true}, true);
        }
        return;
      }
      if (action === 'addAll') {
        if (await confirmBox('暂存磁盘上所有符合条件的未暂存文件？', '暂存')) return run(action);
        return;
      }
      if (action === 'add' || action === 'unstage') return run(action, {path});
    });
    try { draw(await GitService.run('status', id)); }
    catch (error) { if (!layer.closed) layer.body.textContent = error.message; }
  }
  async function search(id, go) {
    const options = await fields('工程全局搜索', [
      ['query','搜索内容',''], ['folder','相对目录（留空搜索整个工程）',''], ['file','文件名筛选',''],
      ['caseSensitive','区分大小写',false,'checkbox'], ['whole','全词匹配',false,'checkbox']
    ], '搜索');
    if (!options?.query) return;
    const result = await task('正在搜索', 'search', id, options);
    const layer = dialog('搜索结果');
    const groups = new Map();
    result.matches.forEach(result => {
      if (!groups.has(result.path)) groups.set(result.path, []);
      groups.get(result.path).push(result);
    });
    layer.body.innerHTML = '<p>' + result.matches.length + ' 个匹配' + (result.truncated ? ' · 已达到搜索上限' : '') + '</p>' +
      [...groups.entries()].map(([path, matches]) => '<section><h3 class="git-path">' + esc(path) +
        '</h3><div class="git-list">' + matches.map(match => '<button type="button" data-git-action="location" data-path="' +
          esc(path) + '" data-line="' + match.line + '" data-col="' + match.column + '"><small>' +
          match.line + ':' + match.column + '</small><span>' + esc(match.text) + '</span></button>').join('') + '</div></section>').join('');
    actions(layer.body, button => {
      layer.close();
      return go({path:button.dataset.path, line:+button.dataset.line, column:+button.dataset.col});
    });
  }

  function quickOpen(nodes, recent, go) {
    const layer = dialog('快速打开文件');
    layer.body.innerHTML = '<input type="search" class="git-query" aria-label="相对路径搜索" placeholder="输入文件名或相对路径">' +
      '<h3>最近打开</h3><div class="git-list"></div>';
    const input = layer.body.querySelector('input'), list = layer.body.querySelector('.git-list');
    function draw() {
      const text = input.value.trim().toLowerCase();
      layer.body.querySelector('h3').textContent = text ? '文件' : recent.length ? '最近打开' : '文件';
      const result = text || !recent.length ? nodes.filter(node => !node.directory && node.path.toLowerCase().includes(text))
        .map(node => node.path) : recent.slice().reverse();
      list.innerHTML = result.slice(0, 80).map(path => write(path, 'open', 'data-path="' + esc(path) + '"')).join('') ||
        '<p>没有匹配的文件。</p>';
    }
    input.addEventListener('input', draw);
    actions(layer.body, button => { layer.close(); return go(button.dataset.path); });
    draw();
  }

  const hubTask = (operation, options) => GitService.run(operation, '@github', options);
  async function github(openProject) {
    const panel = dialog('GitHub');
    let account, query = '', page = 0, kind = 'githubSearch', working = false, installation = '', authorized = '';
    panel.body.innerHTML = '<div class="git-account"></div><form class="git-form">' +
      '<input name="query" aria-label="搜索公开仓库" placeholder="搜索公开仓库" required>' +
      '<button class="git-button" type="submit">搜索公开仓库</button></form>' +
      '<div class="git-github-tools" hidden><label>筛选已加载仓库<input type="search" aria-label="筛选已加载仓库"></label>' +
      '<label>排序<select aria-label="仓库排序"><option value="updated">最近更新</option><option value="name">名称</option></select></label>' +
      '<button class="git-button" type="button" data-git-action="refresh">刷新仓库</button></div>' +
      '<p class="git-github-message" role="status"></p><div class="git-list git-repository-list"></div>' +
      write('下一页','next','hidden');
    const list = panel.body.querySelector('.git-list'), status = panel.body.querySelector('[role=status]');
    const next = panel.body.querySelector('[data-git-action=next]');
    const tools = panel.body.querySelector('.git-github-tools'), filter = tools.querySelector('input'), sort = tools.querySelector('select');
    let repos = new Map();
    async function drawAccount(value) {
      account = value;
      if (panel.closed) return;
      panel.body.querySelector('.git-account').innerHTML = '<div class="git-meta">' +
        (account.signedIn ? (account.avatar ? '<img class="git-avatar" alt="" src="' + esc(account.avatar) + '">' : '') +
          '<b>' + esc(account.login) + '</b><span>' + esc(account.permissions) + '</span>' : '<b>未授权 GitHub</b>') + '</div>' +
        '<div class="git-actions">' + (account.signedIn ? write('我的仓库','mine') + write('退出登录','logout') : '') +
        write(account.signedIn ? '重新授权' : '登录 GitHub','login') + write('刷新账号','account') +
        write('管理远程授权','manage') + '</div>';
    }
    function drawRepos() {
      const needle = filter.value.trim().toLowerCase();
      const rows = [...repos.values()].filter(repo =>
        !needle || [repo.path, repo.description, repo.language].some(value => value?.toLowerCase().includes(needle)));
      rows.sort((a,b) => sort.value === 'name' ? a.path.localeCompare(b.path) : b.updated.localeCompare(a.updated));
      list.innerHTML = rows.map(repo => '<button data-git-action="details" data-path="' + esc(repo.path) + '" type="button"><b>' +
        esc(repo.path) + '</b><small>' + esc([repo.private ? '私有' : '公开', repo.branch,
          repo.language,repo.updated.slice(0,10)].filter(Boolean).join(' · ')) + '</small>' +
        (repo.description ? '<span>' + esc(repo.description) + '</span>' : '') + '</button>').join('');
      if (needle && !rows.length && repos.size) list.innerHTML = '<p>当前已加载仓库中没有匹配项。</p>';
    }
    async function load(kindToLoad, reset) {
      if (working) return;
      working = next.disabled = true;
      status.textContent = '正在读取仓库…';
      try {
        if (reset) { page = 0; kind = kindToLoad; repos = new Map(); filter.value = ''; list.replaceChildren(); }
        tools.hidden = false;
        const result = await hubTask(kind, {query,installation,page:page + 1});
        if (panel.closed) return;
        page++;
        status.textContent = result.repos.length || page > 1 ? (kind === 'githubRepositories' ? authorized : '') : '没有找到仓库。';
        next.hidden = !result.more;
        for (const repo of result.repos) repos.set(repo.path, repo);
        drawRepos();
      } catch (error) {
        if (!panel.closed) status.textContent = error.message;
      } finally { working = next.disabled = false; }
    }
    let pull;
    panel.body.addEventListener('touchstart', event => {
      const touch = event.touches[0];
      pull = kind === 'githubRepositories' && !working && panel.body.scrollTop <= 0 &&
        event.touches.length === 1 && !event.target.closest('input,select,textarea') ?
        {x:touch.clientX, y:touch.clientY} : null;
    }, {passive:true});
    panel.body.addEventListener('touchmove', event => {
      if (!pull) return;
      const touch = event.touches[0];
      const distance = touch.clientY - pull.y;
      if (event.touches.length !== 1 || panel.body.scrollTop > 0 || distance < -8 ||
          Math.abs(touch.clientX - pull.x) > Math.max(12, distance)) pull = null;
      else if (distance >= 12 && event.cancelable) {
        event.preventDefault();
        pull.ready = distance >= 85;
        status.textContent = pull.ready ? '松手刷新仓库' : '下拉刷新仓库';
      }
    }, {passive:false});
    function endPull(refresh) {
      if (!pull) return;
      const ready = pull.ready;
      const changed = /^下拉刷新|^松手刷新/.test(status.textContent);
      pull = null;
      if (refresh && ready) load(kind, true);
      else if (changed && !working) status.textContent = authorized;
    }
    panel.body.addEventListener('touchend', () => endPull(true), {passive:true});
    panel.body.addEventListener('touchcancel', () => endPull(false), {passive:true});
    async function login() {
      const options = await fields('GitHub 授权', [['clientId','GitHub App 的公开 Client ID',account?.clientId || '']], '获取授权码');
      if (!options || panel.closed) return;
      status.textContent = '正在获取 GitHub 授权码…';
      let session;
      try { session = await hubTask('githubBegin', options); }
      catch (error) { status.textContent = error.message; return; }
      if (panel.closed) return Projects.request('githubCancelFlow', session.flow);
      const device = dialog('在 GitHub 确认授权');
      device.body.innerHTML = '<p>在系统浏览器输入以下授权码。</p><p class="git-device-code">' + esc(session.code) +
        '</p><div class="git-actions">' + write('打开 GitHub','browser') + write('复制授权码','copy') +
        write('取消授权','cancel') + '</div><p role="status">等待授权</p>';
      const flowStatus = device.body.querySelector('[role=status]');
      let completed = false;
      let expires = performance.now() + session.remaining;
      let message = '等待在 GitHub 确认授权。';
      const countdown = () => {
        flowStatus.textContent = message + ' 剩余约 ' +
          Math.max(0, Math.ceil((expires - performance.now()) / 1000)) + ' 秒。';
      };
      countdown();
      const ticker = setInterval(countdown, 1000);
      status.textContent = '';
      device.onClose(() => {
        clearInterval(ticker);
        if (!completed) Projects.request('githubCancelFlow', session.flow).catch(() => {});
      });
      actions(device.body, async button => {
        if (button.dataset.gitAction === 'browser') return Projects.request('githubOpenUrl','',session.url);
        if (button.dataset.gitAction === 'cancel') {
          if (!completed) status.textContent = '已取消授权。';
          return device.close();
        }
        await copy(session.code);
        toast('已复制授权码');
      });
      let delay = session.interval;
      while (!device.closed) {
        await new Promise(resolve => setTimeout(resolve, Math.max(1000, delay)));
        if (device.closed) return;
        try {
          const result = await hubTask('githubPoll', {flow:session.flow});
          if (device.closed) return;
          if (result.pending) {
            expires = performance.now() + result.remaining;
            message = result.message;
            countdown();
            delay = result.interval;
            continue;
          }
          completed = true;
          if (result.state !== 'authorized') {
            clearInterval(ticker);
            flowStatus.textContent = result.message;
            device.body.querySelector('[data-git-action=browser]').hidden = true;
            device.body.querySelector('[data-git-action=copy]').hidden = true;
            device.body.querySelector('[data-git-action=cancel]').textContent = '关闭';
            status.textContent = result.message;
            return;
          }
          device.close();
          status.textContent = result.message;
          if (result.account) return drawAccount(result.account);
          return refreshAccount();
        } catch (error) {
          message = error.message;
          countdown();
          delay = Math.min(10000, Math.max(1000, expires - performance.now()));
          if (performance.now() >= expires) {
            clearInterval(ticker);
            flowStatus.textContent = '授权码已过期，请重新获取。';
            Projects.request('githubCancelFlow', session.flow).catch(() => {});
            return;
          }
        }
      }
    }
    async function myRepositories() {
      let installPage = 1;
      while (!panel.closed) {
        const result = await hubTask('githubInstallations', {page:installPage});
        if (!result.installations.length) {
          status.textContent = '没有可访问的 App 安装。请先在 GitHub 将 App 安装到选定仓库。';
          return;
        }
        const chosen = result.installations.length === 1 && !result.more && installPage === 1 ? result.installations[0].id :
          await sheet('GitHub App 安装范围', [
            ...result.installations.map(item => ({label:item.owner, value:item.id, side:permissionsText(item.contents)})),
            ...(result.more ? [{label:'更多安装', value:'next'}] : [])
          ]);
        if (!chosen) return;
        if (chosen === 'next') { installPage++; continue; }
        const choice = result.installations.find(item => item.id === chosen);
        installation = choice.id;
        authorized = choice.owner + ' · ' + permissionsText(choice.contents);
        return load('githubRepositories', true);
      }
    }
    function permissionsText(value) {
      return value === 'write' ? 'App 内容权限可读写' : value === 'read' ? 'App 内容权限只读' : 'App 未声明内容权限';
    }
    async function detail(repo) {
      const layer = dialog(repo.path);
      layer.body.innerHTML = '<p>' + esc(repo.description || '暂无简介。') + '</p><p>' +
        esc([repo.private ? '私有' : '公开', '默认分支 ' + repo.branch, '更新 ' + repo.updated.slice(0,10),
          repo.language].filter(Boolean).join(' · ')) +
        '</p><div class="git-actions">' + write('克隆','clone') + write('查看 README','readme') +
        write('复制克隆地址','copyUrl') + write('在浏览器打开','open') + '</div><pre class="git-readme" hidden></pre>';
      const url = 'https://github.com/' + repo.path;
      actions(layer.body, async button => {
        const action = button.dataset.gitAction;
        if (action === 'open') return Projects.request('githubOpenUrl','',url);
        if (action === 'copyUrl') { await copy(url + '.git'); return toast('已复制克隆地址'); }
        if (action === 'clone') {
          const created = await clone({url:url + '.git', name:repo.name, private:repo.private});
          if (created) { layer.close(); panel.close(); openProject?.(created); }
          return;
        }
        const reader = layer.body.querySelector('.git-readme');
        reader.hidden = false;
        reader.textContent = '正在读取 README…';
        try { reader.textContent = await hubTask('githubReadme', {path:repo.path,private:repo.private}); }
        catch (error) { reader.textContent = error.message; }
      });
    }
    panel.body.querySelector('form').onsubmit = event => {
      event.preventDefault();
      query = event.currentTarget.elements.query.value.trim();
      if (query) load('githubSearch', true);
    };
    filter.oninput = drawRepos;
    sort.onchange = drawRepos;
    async function refreshAccount() {
      try { await drawAccount(await hubTask('githubAccount')); }
      catch (error) { status.textContent = error.message; await drawAccount({signedIn:false,clientId:account?.clientId}); }
    }
    actions(panel.body, async button => {
      const action = button.dataset.gitAction;
      if (action === 'login') return login();
      if (action === 'next') return load(kind, false);
      if (action === 'mine') return myRepositories();
      if (action === 'refresh') return load(kind, true);
      if (action === 'account') return refreshAccount();
      if (action === 'details') return detail(repos.get(button.dataset.path));
      if (action === 'manage') return Projects.request('githubOpenUrl','','https://github.com/settings/apps/authorizations');
      if (action === 'logout' && await confirmBox('清除本机保存的 GitHub 授权？','退出登录')) {
        if (working) return toast('仓库读取完成后可退出登录');
        await hubTask('githubLogout');
        page = 0; kind = 'githubSearch'; installation = ''; authorized = '';
        repos.clear(); list.replaceChildren(); next.hidden = true;
        tools.hidden = true;
        await drawAccount({signedIn:false,clientId:account?.clientId});
      }
    });
    await refreshAccount();
  }
  return {clone, fields, initFields, workspace, markers, lineChanges, dialog, write, actions, task, search, quickOpen, github, copy};
})();
