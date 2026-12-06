'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname,'../modified/assets/www');
const c = vm.createContext({URL,TextEncoder,setTimeout,clearTimeout,PythonRun:{supported:()=>false}});
c.window = c;
for (const name of ['ide-engine/source-syntax.js','editor-diagnostics.js','run-formats.js']) {
  vm.runInContext(fs.readFileSync(path.join(root,name),'utf8'),c);
}
const {SourceSyntax,EditorDiagnostics,RunFormats} = c;
const analyze = (file,text,paths) => SourceSyntax.analyze(file,text,paths).map(issue=>EditorDiagnostics.span(text,issue));
assert.equal(analyze('1101_14.py','a=')[0].column,2);
assert.match(analyze('1101_14.py','a=')[0].message,/SyntaxError/);
assert.equal(analyze('1101_14.py','a=1').length,0);
assert.equal(analyze('main.js','const answer = ;')[0].severity,'error');
assert.equal(analyze('main.js','const answer = 42;').length,0);
assert.equal(analyze('index.html','<div><b>x</div>').some(item=>item.severity==='error'),true);
assert.equal(analyze('index.html','<div>x')[0].column,2);
assert.equal(analyze('index.html','<ul><li>A<li>B</ul><img src=x.png>', ['x.png']).length,0);
assert.equal(analyze('pages/index.html','<script src="../src/site.js?v=2"></script>', ['src/site.js']).length,0);
assert.equal(analyze('index.html','<script src="./script.js"></script>', ['src/script.js'])[0].severity,'warning');
assert.equal(analyze('main.css','a { color: ; }')[0].severity,'error');
assert.equal(analyze('main.css','a { color: black; }').length,0);
assert.equal(analyze('main.cpp','int f( { return 1; }')[0].severity,'error');
for (const declaration of ['class C {}','interface C {}','enum C {}','record C(int value) {}','@interface C {}']) {
  assert.equal(SourceSyntax.javaInfo('public ' + declaration,'wrong.java').diagnostics.length,1);
  assert.equal(SourceSyntax.javaInfo('public ' + declaration,'src/C.java').diagnostics.length,0);
}
assert.equal(SourceSyntax.javaInfo('class Outer { public class Inner {} }','Any.java').diagnostics.length,0);
assert.equal(SourceSyntax.javaInfo('module test { requires java.base; }','module-info.java').diagnostics.length,0);
assert.equal(SourceSyntax.javaInfo('@Deprecated package test;','package-info.java').diagnostics.length,0);
assert.equal(SourceSyntax.javaInfo('class Foo {} class Foo {}','Foo.java').diagnostics.length,1);
assert.equal(SourceSyntax.javaInfo('package a.b; class Foo {}','Foo.java').packageName,'a.b');
assert.deepEqual(Array.from(EditorDiagnostics.compilerIssues('src/A.java:3: warning: old\nsrc/A.java:5:2: error: bad',
  ['src/A.java']), issue => [issue.line,issue.column,issue.severity]),[[3,null,'warning'],[5,2,'error']]);
assert.ok(RunFormats.containerFailure('Error: OCI runtime error: crun: clone: Resource temporarily unavailable'));
assert.equal(RunFormats.containerFailure('Main.java:3: error: cannot find symbol'),false);

(async () => {
  const changes = [];
  const workspace = EditorDiagnostics.workspace(file=>changes.push(file),() => []);
  try {
    const a={path:'A.py',text:'a=',epoch:0}, b={path:'B.js',text:'let = ;',epoch:0};
    workspace.schedule(a,false);
    workspace.schedule(b,false);
    a.text='a=1'; ++a.epoch;
    workspace.schedule(a,false);
    await new Promise(resolve=>setTimeout(resolve,580));
    assert.equal(workspace.items('A.py').length,0);
    assert.equal(workspace.items('B.js').length,1);
    assert.ok(changes.includes('A.py') && changes.includes('B.js'));
    workspace.clear('B.js');
    b.path='Renamed.js';
    workspace.schedule(b,false);
    await new Promise(resolve=>setTimeout(resolve,580));
    assert.equal(workspace.items('B.js').length,0);
    assert.equal(workspace.items('Renamed.js').length,1);
    workspace.reset();
    assert.deepEqual([...workspace.paths()],[]);
  } finally { workspace.destroy(); }
  console.log('PASS live syntax, Java types, resource paths, compiler locations and workspace invalidation');
})().catch(error=>{console.error(error);process.exitCode=1});
