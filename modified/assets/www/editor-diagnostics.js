/* Source diagnostics stay local while editing, and may include compiler locations after a run. */
var EditorDiagnostics = (function () {
  'use strict';

  var limit = 128 * 1024;
  var syntaxExt = /^(?:py|pyw|python)$/;
  var analyzerLoading;

  function analyzer() {
    if (window.SourceSyntax) return Promise.resolve(window.SourceSyntax);
    if (!analyzerLoading) analyzerLoading = new Promise(function (resolve, reject) {
      var script = document.createElement('script');
      script.src = 'ide-engine/source-syntax.js';
      script.onload = function () { script.remove(); resolve(window.SourceSyntax); };
      script.onerror = function () { script.remove(); reject(new Error('离线语法检查器不可用')); };
      document.head.append(script);
    }).catch(function (error) { analyzerLoading = null; throw error; });
    return analyzerLoading;
  }

  async function checkJava(filename, source) {
    var syntax = await analyzer();
    var layout = syntax.javaInfo(source,filename);
    if (layout.diagnostics.length) {
      var issue = span(source,layout.diagnostics[0]);
      throw Object.assign(new Error(issue.message),{issue:issue});
    }
    return layout;
  }

  function span(source, issue) {
    var from = issue.from;
    var line = 1, start = 0, end = source.indexOf('\n');
    if (Number.isInteger(from)) {
      from = Math.max(0, Math.min(source.length,from));
      while (end !== -1 && end < from) { line++; start = end + 1; end = source.indexOf('\n',start); }
    } else {
      while (end !== -1 && line < issue.line) { line++; start = end + 1; end = source.indexOf('\n',start); }
      end = end < 0 ? source.length : end;
      var column = Math.max(0,(issue.column || 1) - 1);
      if (issue.codePoints) column = Array.from(source.slice(start,end)).slice(0,column).join('').length;
      from = Math.min(end,start+column);
      if (from === end && end > start) from--;
    }
    var to = Math.max(from+1,Math.min(source.length,issue.to ?? from+1));
    return Object.assign({},issue,{from:from,to:Math.min(to,source.length), line:line,column:from-start+1,
      severity:issue.severity || 'error'});
  }

  function workspace(report, projectPaths) {
    var records = new Map(), python, pythonRequest, idle, serial = 0, dead = false;
    function stopPython() {
      clearTimeout(idle);
      if (python) python.close();
      python = pythonRequest = null;
    }
    function clear(path) {
      clearTimeout(records.get(path)?.timer);
      records.delete(path);
    }
    function reset() {
      for (var path of records.keys()) clear(path);
      stopPython();
    }
    function schedule(file, exactPython) {
      var path = file.path, source = file.text, epoch = file.epoch;
      var old = records.get(path);
      if (old && old.file === file && old.epoch === epoch && (!exactPython || old.exactPython)) return;
      clear(path);
      var current = {file:file,epoch:epoch,exactPython:exactPython,issues:[]};
      records.set(path,current);
      if (!source.trim() || source.length > limit) return;
      var valid = function () { return !dead && records.get(path) === current && file.path === path && file.epoch === epoch; };
      current.timer = setTimeout(async function () {
        try {
          var engine = await analyzer();
          if (!valid()) return;
          current.issues = engine.analyze(path,source,projectPaths()).map(function (issue) { return span(source,issue); });
          report(path);
          if (!exactPython || !syntaxExt.test(path.split('.').pop().toLowerCase()) || !PythonRun.supported('py')) return;
          if (!python) python = PythonRun.syntaxSession(function (id, issue) {
            if (!pythonRequest || pythonRequest.id !== id) return;
            var finish = pythonRequest.finish;
            pythonRequest = null;
            finish(issue);
          });
          pythonRequest = {id:++serial,finish:function (issue) {
            if (!valid()) return;
            current.issues = issue ? [span(source,Object.assign({},issue,{codePoints:true,message:'SyntaxError: ' + issue.message}))] : [];
            report(path);
          }};
          python.check(serial,source);
          clearTimeout(idle);
          idle = setTimeout(stopPython,45000);
        } catch (_) { /* Editor and runner remain usable if the local parser cannot load. */ }
      },450);
    }
    return {schedule:schedule,clear:clear,reset:reset,
      items:function (path) {
        var entry = records.get(path);
        return entry && entry.epoch === entry.file.epoch ? entry.issues : [];
      },
      paths:function () { return records.keys(); },
      destroy:function () { dead=true; reset(); }};
  }

  function position(text, source) {
    var coordinate = /\bline\s+(\d+)\s*(?:at\s+)?column\s+(\d+)/i.exec(text);
    if (coordinate) return { line: +coordinate[1], column: +coordinate[2] };
    var offset = /\bposition\s+(\d+)/i.exec(text);
    if (!offset && !/unexpected end|end of (?:json|input)/i.test(text)) return null;
    var before = source.slice(0, offset ? +offset[1] : source.length);
    var lines = before.split('\n');
    return { line: lines.length, column: lines[lines.length - 1].length + 1 };
  }

  // Some WebViews omit the position on JSON.parse errors. Find it with a bounded token scan.
  function jsonOffset(source) {
    var at = 0, todo = ['value'];
    var space = /[ \r\n\t]*/y;
    var string = /"(?:[^"\\\x00-\x1f]|\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4}))*"/y;
    var scalar = /(?:null|true|false|-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?)/y;
    function skip() { space.lastIndex = at; space.exec(source); at = space.lastIndex; }
    function read(token) {
      token.lastIndex = at;
      if (!token.test(source)) return false;
      at = token.lastIndex;
      return true;
    }
    while (todo.length) {
      skip();
      var state = todo.pop(), c = source[at];
      if (state === 'value') {
        if (c === '{' || c === '[') { at++; todo.push(c === '{' ? 'first-key' : 'first-item'); }
        else if (!read(c === '"' ? string : scalar)) return at;
      } else if (state === 'first-key' || state === 'key') {
        if (state === 'first-key' && c === '}') at++;
        else {
          if (!read(string)) return at;
          todo.push('object-tail', 'value', ':');
        }
      } else if (state === 'first-item') {
        if (c === ']') at++;
        else todo.push('array-tail', 'value');
      } else if (state === 'object-tail' || state === 'array-tail') {
        var object = state === 'object-tail';
        if (c === (object ? '}' : ']')) at++;
        else if (c === ',') {
          at++;
          if (object) todo.push('key');
          else todo.push('array-tail', 'value');
        } else return at;
      } else {
        if (c !== ':') return at;
        at++;
      }
    }
    skip();
    return at;
  }

  function validationIssue(error, source, ext) {
    var point = position(error.message, source);
    if (!point && (ext === 'json' || ext === 'jsonc') && source.length <= limit) {
      var offset = jsonOffset(RunFormats.jsonSource(ext, source));
      point = position('position ' + offset, source);
    }
    return point ? { line: point.line, column: point.column, message: error.message } : null;
  }

  function localIssue(ext, source) {
    if (RunFormats.label(ext) !== '校验') return null;
    try { RunFormats.validate(ext, source); }
    catch (error) { return validationIssue(error, source, ext); }
    return null;
  }

  function attach(report) {
    var timer, python, ticket = 0;
    function pause() {
      clearTimeout(timer);
      ticket++;
      if (python) python.close();
      python = null;
    }
    function schedule(ext, source) {
      var current = ++ticket;
      clearTimeout(timer);
      if (!source.trim() || source.length > limit) { pause(); return; }
      if (syntaxExt.test(ext) && PythonRun.supported(ext)) {
        timer = setTimeout(function () {
          if (!python) python = PythonRun.syntaxSession(function (id, issue) {
            if (id === ticket) report(issue);
          });
          python.check(current, source);
        }, 550);
        return;
      }
      if (python) { python.close(); python = null; }
      if (RunFormats.label(ext) === '校验') {
        timer = setTimeout(function () {
          if (current === ticket) report(localIssue(ext, source));
        }, 400);
      }
    }
    return { schedule: schedule, pause: pause };
  }

  function compilerIssues(text, filenames) {
    if (typeof text !== 'string') return [];
    var rows = text.split('\n');
    var issues = [];
    for (var i = 0; i < rows.length; i++) {
      var m = /^(.+?):(\d+)(?::(\d+))?:\s*(?:fatal\s+)?(error|warning)\s*:\s*(.+)/i.exec(rows[i]) ||
        /^(.+?)\((\d+)(?:,(\d+))?\):\s*(error|warning)\s+(.+)/i.exec(rows[i]);
      if (m && filenames.indexOf(m[1].replace(/\\/g, '/').replace(/^\.\//, '')) !== -1) {
        var caret = rows[i + 2] && /^\s*\^/.exec(rows[i + 2]);
        issues.push({line:+m[2],column:m[3] ? +m[3] : caret ? caret[0].length : null,
          message:m[5],severity:m[4].toLowerCase()});
        if (issues.length >= 24) break;
      }
    }
    return issues;
  }

  function compilerIssue(text, filenames) {
    return compilerIssues(text,filenames).find(function (issue) { return issue.severity === 'error'; }) || null;
  }

  function runtimeIssue(text, filename) {
    if (!text || !filename) return null;
    var safe = filename.replace(/[.*+?^$\{\}()|[\]\\]/g, '\\$&');
    var pythonFrame = new RegExp('File "' + safe + '", line (\\d+)', 'g');
    var m, last;
    while ((m = pythonFrame.exec(text))) last = m;
    if (last) {
      var message = text.trim().split('\n').pop();
      return { line: +last[1], column: 1, message: message };
    }
    var jsFrame = new RegExp('(?:^|[\\s(])' + safe + ':(\\d+)(?::(\\d+))?(?=[\\s)]|$)');
    m = jsFrame.exec(text);
    return m ? { line: +m[1], column: +m[2] || 1, message: text.trim().split('\n')[0] } : null;
  }

  return {attach:attach,analyzer:analyzer,checkJava:checkJava,workspace:workspace,span:span,validationIssue:validationIssue,
    compilerIssue:compilerIssue,compilerIssues:compilerIssues,runtimeIssue:runtimeIssue};
})();
