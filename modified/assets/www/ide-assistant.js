/* FUO uses the existing configured provider and only user-approved source scope. */
var IDEAssistant = (function () {
  'use strict';
  const allowed = path => IDEState.validPath(path) && !/(^|\/)(?:\.[^/]+|node_modules|vendor)(\/|$)|(?:password|secret|credential|keystore|signing|api[-_]?key)|\.(?:pem|p12|pfx|jks|key)$/i.test(path);
  const containsSecret = text => /-----BEGIN [\w ]*PRIVATE KEY-----|(?:api[_-]?key|secret|token|password)\s*[:=]\s*['"][^'"\n]{8,}|\b(?:github_pat_[\w]{20,}|gh[pousr]_[A-Za-z0-9]{24,})/i.test(text);

  function attach(section, context) {
    section.innerHTML = '<label>任务 <select><option value="explain">解释代码</option><option value="error">分析运行错误</option>' +
      '<option value="fix">提出修改</option><option value="comments">添加注释</option><option value="generate">生成代码或新文件建议</option></select></label>' +
      '<label>需求 <textarea placeholder="补充你希望 FUO 处理的内容"></textarea></label>' +
      '<fieldset><legend>发送范围</legend><div class="pro-ai-scopes"></div><button type="button" class="pro-ai-refresh">刷新可选文件</button></fieldset>' +
      '<div class="pro-ai-actions"><button type="button" class="pro-ai-send">确认范围并发送</button>' +
      '<button type="button" class="pro-ai-undo" disabled>撤销已应用修改</button></div><p role="status"></p><div class="pro-ai-result"></div>';
    const select = section.querySelector('select'), result = section.querySelector('.pro-ai-result');
    const status = section.querySelector('[role=status]');
    const undo = section.querySelector('.pro-ai-undo'), send = section.querySelector('.pro-ai-send');
    const scope = section.querySelector('.pro-ai-scopes');
    let dead = false, previous;
    function scopes() {
      scope.replaceChildren();
      const selection = document.createElement('label');
      const check = document.createElement('input');
      check.type = 'checkbox';
      check.value = '@selection';
      selection.append(check, ' 当前选中的文字');
      scope.append(selection);
      const nodes = context.files().filter(node => !node.directory && allowed(node.path));
      for (const node of nodes.slice(0, 100)) {
        const row = document.createElement('label');
        const input = document.createElement('input');
        input.type = 'checkbox';
        input.value = node.path;
        row.append(input, ' ' + node.path);
        scope.append(row);
      }
    }
    section.querySelector('.pro-ai-refresh').onclick = scopes;
    section.addEventListener('pointerdown', function () {
      if (scope.childElementCount <= 1 && context.files().length) scopes();
    });

    function output(text) {
      const pre = document.createElement('pre');
      pre.textContent = text;
      result.append(pre);
    }
    function parse(text) {
      const stripped = text.trim().replace(/^\x60\x60\x60(?:json)?\s*/i, '').replace(/\s*\x60\x60\x60$/, '');
      try { return JSON.parse(stripped); } catch (_) { return null; }
    }
    function differences(before, after) {
      const left = before.split('\n'), right = after.split('\n');
      let first = 0, endLeft = left.length, endRight = right.length;
      while (first < endLeft && first < endRight && left[first] === right[first]) first++;
      while (endLeft > first && endRight > first && left[endLeft-1] === right[endRight-1]) { endLeft--; endRight--; }
      return ['第 ' + (first+1) + ' 行起', ...left.slice(first,endLeft).map(line => '− ' + line),
        ...right.slice(first,endRight).map(line => '+ ' + line)].join('\n');
    }

    async function request() {
      const provider = Object.assign({}, AI.active());
      if (!AI.configure(provider)) throw new Error('请先在 FUO 的原有设置中配置模型。');
      const wanted = Array.from(scope.querySelectorAll('input:checked'), input => input.value);
      const task = select.value, selectedText = context.selection();
      const current = context.capture(false) || context.current();
      if (!wanted.length && task !== 'error') throw new Error('请明确勾选要发送的代码或文件。');
      if (wanted.length > 8) throw new Error('一次最多发送 8 项。');
      const chosen = new Map();
      for (const path of wanted) {
        if (path === '@selection') {
          if (!current || !selectedText || selectedText.anchor === selectedText.head) throw new Error('目前没有选中文字。');
          if (!allowed(current.path)) throw new Error('所选文件可能含有私密配置。');
          if (chosen.has(current.path)) throw new Error('请在选中文字和整个文件之间选择一项。');
          const from = Math.min(selectedText.anchor, selectedText.head), to = Math.max(selectedText.anchor, selectedText.head);
          chosen.set(current.path, {path:current.path, file:current, before:current.text, from, to,
            text:current.text.slice(from,to), label:current.path + '（选区）'});
        } else {
          if (!allowed(path) || chosen.has(path)) throw new Error('此范围含不允许发送的文件。');
          const file = await context.model.open(path);
          chosen.set(path, {path, file, before:file.text, text:file.text, label:path});
        }
      }
      const issue = task === 'error' ? context.issue() : null;
      if (task === 'error' && !issue) throw new Error('暂无可发送的运行错误。');
      const prompt = section.querySelector('textarea').value.trim();
      const payload = JSON.stringify({task, prompt, issue: issue ? {path:issue.path, line:issue.line, message:issue.message} : null,
        files:[...chosen.values()].map(file => ({path:file.path, text:file.text, selection:file.from != null}))});
      if (payload.length > 100000 || containsSecret(payload) || (issue && containsSecret(issue.message)) ||
          [...chosen.values()].some(file => containsSecret(file.text)) || containsSecret(prompt)) {
        throw new Error('范围过大或疑似含密钥。请缩小范围并移除私密值。');
      }
      const labels = [...chosen.values()].map(item => item.label);
      if (issue) labels.push('当前运行错误');
      if (prompt) labels.push('补充需求');
      const endpoint = new URL(provider.endpoint).host;
      const confirmed = await confirmBox('将发送至 ' + endpoint + '：' + labels.join('、'), '发送');
      if (!confirmed || dead) return;
      status.textContent = 'FUO 正在处理…';
      result.replaceChildren();
      const instruction = ['你是信笺的代码助手。需要修改时只返回 JSON，结构为',
        '{"summary":"说明","edits":[{"path":"相对路径","text":"完整替换内容"}]}。',
        '对于选区只返回该选区的替换内容。已有文件仅可修改请求里列出的路径。未发送的新文件只作为建议。'].join(' ');
      const answer = await AI.chat([{role:'system',content:instruction},{role:'user',content:payload}], provider);
      if (dead) return;
      status.textContent = '已收到建议';
      const response = parse(answer);
      if (!response || !Array.isArray(response.edits)) { output(answer); return; }
      if (response.summary) output(String(response.summary));
      const seen = new Set(), options = [];
      for (const proposal of response.edits.slice(0, 8)) {
        if (!proposal || !allowed(proposal.path) || seen.has(proposal.path) || typeof proposal.text !== 'string' || proposal.text.length > 150000) continue;
        seen.add(proposal.path);
        const origin = chosen.get(proposal.path);
        if (!origin) {
          if (!context.files().some(node => node.path === proposal.path)) output('新文件建议 · ' + proposal.path + '\n' + proposal.text);
          continue;
        }
        const newText = proposal.text.replace(/\r\n?/g,'\n');
        const after = origin.from == null ? newText : origin.before.slice(0,origin.from) + newText + origin.before.slice(origin.to);
        if (after === origin.before) continue;
        const row = document.createElement('details'), label = document.createElement('summary');
        const checkbox = document.createElement('input');
        checkbox.type = 'checkbox';
        label.append(checkbox, ' ' + proposal.path);
        const difference = document.createElement('pre');
        difference.textContent = differences(origin.before, after);
        row.append(label, difference);
        result.append(row);
        options.push({checkbox, edit:Object.assign({}, origin, {after})});
      }
      if (!options.length) return;
      const apply = document.createElement('button');
      apply.type = 'button';
      apply.textContent = '应用勾选的修改';
      apply.onclick = async function () {
        const changes = options.filter(item => item.checkbox.checked).map(item => item.edit);
        if (!changes.length) return;
        apply.disabled = true;
        try {
          if (!await confirmBox('应用 ' + changes.length + ' 个文件的修改？', '应用') || dead) return;
          await context.applyBatch(changes);
          previous = changes;
          undo.disabled = false;
          status.textContent = '修改已应用并保留草稿，可撤销';
        } catch (error) { if (!dead) status.textContent = error.message; }
        finally { if (!dead) apply.disabled = false; }
      };
      result.append(apply);
    }
    send.onclick = function () {
      send.disabled = true;
      request().catch(error => { if (!dead) status.textContent = error.message; }).finally(() => { if (!dead) send.disabled = false; });
    };
    undo.onclick = async function () {
      if (!previous || dead) return;
      undo.disabled = true;
      try {
        await context.applyBatch(previous.map(edit => Object.assign({}, edit, {before:edit.after, after:edit.before})));
        previous = null;
        status.textContent = '已撤销 FUO 修改';
      } catch (error) { if (!dead) { status.textContent = error.message; undo.disabled = false; } }
    };
    async function reviewDiff(path, patch) {
      if (!allowed(path) || !patch || patch.length > 45000 || containsSecret(patch)) {
        throw new Error('差异过大或疑似含私密信息，请缩小范围。');
      }
      const provider = Object.assign({}, AI.active());
      if (!AI.configure(provider)) throw new Error('请先在 FUO 的原有设置中配置模型。');
      if (!await confirmBox('向 ' + new URL(provider.endpoint).host + ' 发送 ' + path + ' 的差异？','发送差异') || dead) return;
      status.textContent = 'FUO 正在分析差异…';
      result.replaceChildren();
      try {
        const reply = await AI.chat([
          {role:'system',content:'概括用户给出的 Git 差异，指出可确认的问题，并建议一条提交说明。只讨论此差异。'},
          {role:'user',content:JSON.stringify({path, patch})}
        ], provider);
        if (!dead) { output(reply); status.textContent = '已收到差异分析'; }
      } catch (error) {
        if (!dead) status.textContent = error.message;
      }
    }
    scopes();
    return {reviewDiff, destroy() { dead = true; }};
  }
  return {attach};
})();
