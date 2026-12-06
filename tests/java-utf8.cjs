'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawnSync} = require('node:child_process');
const vm = require('node:vm');
const root = path.join(__dirname, '../modified/assets/www');
const context = vm.createContext({TextEncoder, IDEState:{validPath:()=>true},
  RunIO:{stdin:String}, Projects:{basename:value=>value.split('/').pop()}});
context.window = context;
for (const file of ['ide-engine/source-syntax.js','run-formats.js','editor-diagnostics.js','ide-project-run.js']) {
  vm.runInContext(fs.readFileSync(path.join(root,file),'utf8'),context);
}
const {RunFormats, IDEProjectRun} = context;
const stdin = '输入：信笺🙂\n';
const stdout = '你好，XinJian！🙂\n' + stdin;
const stderr = '标准错误：中文。\n';
const body = 'System.out.println("你好，XinJian！🙂");' +
  'System.out.println(new java.util.Scanner(System.in).nextLine());' +
  'System.err.println("标准错误：中文。");';
const src = name => 'public class ' + name + ' {\npublic static void main(String[] args) { ' + body + '\n}\n}';

function checkLocal(payload, main) {
  const target = fs.mkdtempSync(path.join(os.tmpdir(),'xj-java-utf8-'));
  const files = [{file:'prog.java',code:payload.code},...(payload.codes || [])];
  try {
    for (const file of files) {
      const name = path.join(target,file.file);
      fs.mkdirSync(path.dirname(name),{recursive:true});
      fs.writeFileSync(name,file.code);
    }
    const bin = process.env.XJ_JAVA_BIN;
    const command = name => bin ? path.join(bin,name + '.exe') : name;
    const compile = spawnSync(command('javac'), ['-encoding','UTF-8','-d','.',...files.map(file=>file.file)],{cwd:target,encoding:'utf8'});
    assert.equal(compile.status,0,compile.stderr);
    const run = spawnSync(command('java'), ['-Dstdout.encoding=US-ASCII','-Dstderr.encoding=US-ASCII',
      '-Dfile.encoding=UTF-8','-cp','.',main],{cwd:target,encoding:'utf8',input:stdin});
    assert.equal(run.status,0,run.stderr);
    assert.equal(run.stdout.replace(/\r\n/g,'\n'),stdout);
    assert.equal(run.stderr.replace(/\r\n/g,'\n'),stderr);
  } finally {
    // Only the dedicated directory returned by mkdtemp contains generated sources.
    fs.rmSync(target,{recursive:true,force:true});
  }
}

async function main() {
  const standalone = RunFormats.payload('java',src('Main'),stdin);
  const special = RunFormats.payload('java',src('prog'),stdin);
  const nonPublic = RunFormats.payload('java',src('Plain').replace('public class','class'),stdin);
  const entry = 'package app;\npublic class Main { public static void main(String[] args) { util.Text.emit(); } }';
  const files = new Map([['src/app/Main.java',{text:entry}],['src/util/Text.java',
    {text:'package util; public class Text { public static void emit() { ' + body + ' } }'}]]);
  const project = await IDEProjectRun.prepare('example','src/app/Main.java',
    Array.from(files.keys(),path=>({path})),files,{mode:'project',stdin});
  assert.equal(project.payload.codes[0].code,entry);
  assert.equal(project.payload.codes[0].file,'app/Main.java');
  assert.equal(project.payload.codes[1].file,'util/Text.java');
  await assert.rejects(IDEProjectRun.prepare('example','Wrong.java',[{path:'Wrong.java'}],
    new Map([['Wrong.java',{text:src('Main')}]]),{mode:'file',stdin}),
  error => error.issues[0].path === 'Wrong.java' && /Main.java/.test(error.issues[0].message));
  assert.equal(special.code.split('\n').length,src('prog').split('\n').length);
  for (const [payload, type] of [[standalone,'XjLauncher'],[special,'prog'],[nonPublic,'Plain'],[project.payload,'XjLauncher']]) {
    checkLocal(payload,type);
  }
  for (const name of ['Main','prog']) {
    const argsSource = src(name).replace(body, 'if (!args[0].equals("中文 空格") || !args[1].equals("引号\\\"")) throw new Error();' + body);
    const parsed = context.SourceSyntax.javaInfo(argsSource,name + '.java');
    checkLocal(RunFormats.payload('java',argsSource,stdin,parsed,['中文 空格','引号"']),name === 'prog' ? 'prog' : 'XjLauncher');
  }
  if (process.argv[2]) fs.writeFileSync(process.argv[2],JSON.stringify({standalone,special,nonPublic,project:project.payload}));
  console.log('PASS Java launcher, prog.java, package-private class and multi-source. Exact Chinese, emoji, stdin, stdout and stderr.');
}
main().catch(error=>{console.error(error);process.exitCode=1;});
