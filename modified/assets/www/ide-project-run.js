/* Runs are prepared from a bounded, path-preserving snapshot. */
var IDEProjectRun = (function () {
  'use strict';
  const extByPath = path => (path.split('/').pop().split('.').pop() || '').toLowerCase();
  const isPython = ext => /^(py|pyw|python)$/.test(ext);
  const isWeb = ext => /^(html?|xhtml)$/.test(ext);
  const isModule = ext => /^(js|mjs|javascript)$/.test(ext);
  function parameters(config) {
    const args = Array.isArray(config.args) ? config.args : [];
    if (args.length > 32 || args.some(value => typeof value !== 'string' || value.length > 512)) {
      throw new Error('最多使用 32 个运行参数，每个参数不超过 512 字符。');
    }
    return args;
  }
  const codes = {
    js: /^(js|mjs|cjs|javascript)$/, mjs: /^(js|mjs|cjs|javascript)$/, cjs: /^(js|mjs|cjs|javascript)$/,
    java: /^java$/, c: /^(c|cpp|cc|cxx|h|hpp|hxx)$/, cpp: /^(c|cpp|cc|cxx|h|hpp|hxx)$/,
    cc: /^(c|cpp|cc|cxx|h|hpp|hxx)$/, cxx: /^(c|cpp|cc|cxx|h|hpp|hxx)$/, cs: /^cs$/
  };

  async function prepare(id, entry, nodes, files, config) {
    if (!IDEState.validPath(entry) || !nodes.some(node => node.path === entry && !node.directory)) {
      throw new Error('入口文件不存在于当前工程。');
    }
    const ext = extByPath(entry);
    if (isWeb(ext)) return {kind: 'preview'};
    const live = new Map([...files].map(([path, file]) => [
      path, file.eol && file.eol !== '\n' ? file.text.replace(/\n/g, file.eol) : file.text
    ]));
    const text = path => live.has(path) ? Promise.resolve(live.get(path)) : Projects.request('read', id, path);
    if (ext === 'java') {
      const args = parameters(config);
      const singleFile = config.mode === 'file';
      const syntax = await EditorDiagnostics.analyzer();
      const javaFiles = nodes.filter(node => (!singleFile || node.path === entry) && !node.directory && /\.java$/i.test(node.path) &&
        !/(?:^|\/)\.[^/]+|(?:key|secret|credential|signing)/i.test(node.path));
      if (!javaFiles.some(node => node.path === entry) || javaFiles.length > 64) throw new Error('Java 工程发送范围无效或超过 64 个文件。');
      const encoder = new TextEncoder();
      const units = [], issues = [], allTypes = new Map();
      let size = 0;
      for (const node of javaFiles) {
        if (!IDEState.validPath(node.path)) throw new Error('Java 文件路径无效。');
        const code = await text(node.path);
        if (/-----BEGIN [\w ]*PRIVATE KEY-----|(?:api[_-]?key|secret|token|password)\s*[:=]\s*['"][^'"\n]{8,}/i.test(code)) {
          throw new Error('发送范围疑似含有密钥。');
        }
        size += encoder.encode(code).length;
        if (size > 512 * 1024) throw new Error('Java 工程在线运行源码最大为 512 KiB。');
        const parsed = syntax.javaInfo(code,node.path);
        const add = issue => issues.push({...EditorDiagnostics.span(code,issue),path:node.path});
        for (const issue of parsed.diagnostics) add(issue);
        for (const type of parsed.entries) {
          const name = parsed.packageName + '.' + type.name;
          const existing = allTypes.get(name);
          if (existing && existing !== node.path) add({...type,message:'顶级类型 ' + type.name + ' 已声明于 ' + existing});
          if (!existing) allTypes.set(name,node.path);
        }
        units.push({path:node.path,code,parsed});
      }
      if (issues.length) throw Object.assign(new Error('Java 本地检查发现问题'),{issues});
      const main = units.find(unit => unit.path === entry);
      const payload = RunFormats.payload('java',main.code,RunIO.stdin(config.stdin || ''),main.parsed,args);
      const entryName = payload.codes?.[0].file || 'prog.java';
      const destinations = new Set([entryName,'prog.java']);
      const names = [[entryName,entry]];
      const files = payload.codes || [];
      for (const unit of units) {
        if (unit === main) continue;
        const pkg = unit.parsed.packageName;
        const dest = (pkg ? pkg.replace(/\./g,'/')+'/' : '') + Projects.basename(unit.path);
        if (destinations.has(dest)) throw new Error('Java 包路径冲突：' + dest);
        destinations.add(dest);
        names.push([dest,unit.path]);
        files.push({file:dest,code:unit.code});
      }
      payload.codes = files;
      return {kind:'remote-java',ext:'java',names,source:main.code,payload,singleFile,argCount:args.length};
    }
    if (config.mode !== 'file' && isModule(ext)) {
      const nodesForJS = nodes.filter(node => !node.directory && isModule(extByPath(node.path)));
      if (nodesForJS.length > 256) throw new Error('JavaScript 工程最多载入 256 个模块。');
      let size = 0;
      const files = [];
      for (const node of nodesForJS) {
        if (!IDEState.validPath(node.path)) throw new Error('JavaScript 模块路径无效。');
        const code = await text(node.path);
        size += new TextEncoder().encode(code).length;
        if (size > 2 * 1024 * 1024) throw new Error('JavaScript 模块快照最大为 2 MiB。');
        files.push({path:node.path, code});
      }
      return {kind:'javascript', name:entry, source:await text(entry), modules:files};
    }
    const compiler = config.mode === 'file' ? '' : /^(c)$/.test(ext) ? 'c' : /^(cpp|cc|cxx)$/.test(ext) ? 'cpp' : '';
    if (!isPython(ext) && !compiler) {
      if (config.mode !== 'file' && codes[ext] && nodes.filter(node =>
        !node.directory && codes[ext].test(extByPath(node.path))).length > 1) {
        throw new Error('当前安装包不支持此语言的多文件工程运行。可以选择运行当前文件。');
      }
      if (!codes[ext] && !RunFormats.compilers[ext] &&
          RunFormats.label(ext) === '运行' && !/^(js|mjs|cjs|javascript)$/.test(ext)) {
        throw new Error('当前文件格式没有可用的运行环境。');
      }
      return {kind: 'single', name: Projects.basename(entry), ext, source: await text(entry)};
    }
    if (compiler && !await PythonRun.nativeCompilerAvailable(compiler)) throw new Error('此安装包没有本地 ' + compiler + ' 工程编译器。');
    if (!compiler && !PythonRun.supported(ext)) throw new Error('当前设备不支持本地 Python Worker。');
    const cwd = compiler ? '' : config.cwd || '';
    if (cwd && (!IDEState.validPath(cwd) || !nodes.some(node => node.path === cwd && node.directory))) {
      throw new Error('工作目录已不存在于当前工程。');
    }
    const args = parameters(config);
    const included = nodes.filter(node => !node.directory && IDEState.validPath(node.path) &&
      (!compiler || codes[ext].test(extByPath(node.path))) &&
      !/(?:^|\/)(?:\.git|__pycache__)(?:\/|$)|\.pyc$/i.test(node.path));
    if (included.length > 512) throw new Error('单次 Python 工程运行最多读取 512 个文件。');
    let bytes = 0;
    const snapshot = [];
    const encoder = new TextEncoder();
    for (const node of included) {
      let data;
      if (live.has(node.path)) data = encoder.encode(live.get(node.path));
      else {
        const raw = atob(await Projects.request('bytes', id, node.path));
        data = Uint8Array.from(raw, char => char.charCodeAt(0));
      }
      bytes += data.byteLength;
      if (bytes > 16 * 1024 * 1024) throw new Error('Python 工程运行快照最大为 16 MiB。');
      snapshot.push({path: node.path, data: data.buffer});
    }
    const source = await text(entry);
    return {kind: compiler ? 'compiler' : 'python', language: compiler || undefined, name: '/project/' + entry, source, files: [],
      stdin: RunIO.stdin(config.stdin || ''), interactive: config.interactive !== false,
      project: {id, entry, cwd, args: args.slice(), files: snapshot}};
  }

  function issue(stderr, job) {
    if (job.modules) {
      for (const file of job.modules) {
        const match = EditorDiagnostics.runtimeIssue(stderr, file.path);
        if (match) return Object.assign({path:file.path}, match);
      }
      return null;
    }
    if (job.language && job.project) {
      for (const file of job.project.files) {
        const match = EditorDiagnostics.compilerIssue(stderr, ['project/' + file.path, '/project/' + file.path, file.path]);
        if (match) return Object.assign({path:file.path}, match);
      }
      return null;
    }
    if (!job.project) return EditorDiagnostics.runtimeIssue(stderr, job.name);
    const pattern = /File "\/project\/([^"\n]+)", line (\d+)/g;
    let match, last;
    const names = new Set(job.project.files.map(file => file.path));
    while ((match = pattern.exec(stderr))) if (names.has(match[1])) last = match;
    if (!last) return null;
    return {path: last[1], line: Number(last[2]), column: null, message: stderr.trim().split('\n').pop()};
  }
  return {prepare, issue};
})();
