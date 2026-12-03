'use strict';
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');
const {mkdtempSync, readFileSync, writeFileSync, rmSync} = require('node:fs');
const {tmpdir} = require('node:os');
const {join, relative, resolve} = require('node:path');
process.env.XJ_ANDROID_PACKAGE ||= 'tt.xinjian.cn.gitworktest';
const device = require('../experiments/codemirror-mobile/android.cjs');

async function bridge(c, name, id = '', path = '', value = '') {
  return c.evalJS(`JSON.parse(XinJianProjects.request(${[name,id,path,value].map(x => JSON.stringify(x)).join(',')}))`);
}
async function request(c, ...args) {
  const result = await bridge(c, ...args);
  if (result.error) throw new Error(result.error);
  return result.data;
}
async function task(c, command, id, options = {}) {
  const token = await request(c, 'gitStart', id, command, JSON.stringify(options));
  for (let step = 0; step < 420; step++) {
    const value = await request(c, 'gitPoll', token);
    if (value.done) {
      if (value.error) throw new Error(command + ': ' + value.error);
      return value.result;
    }
    await device.wait(150);
  }
  await request(c, 'gitCancel', token);
  assert.fail(command + ' timed out');
}

function makeBundle() {
  const parent = resolve(tmpdir());
  const dir = mkdtempSync(join(parent, 'xj-git-fixture-'));
  const git = (...command) => execFileSync('git', command, {cwd:dir, encoding:'utf8', windowsHide:true}).trim();
  try {
    git('init', '-b', 'main');
    writeFileSync(join(dir, 'main.py'), 'print("bundle fixture")\n');
    git('add', '--', 'main.py');
    git('-c','user.name=Fixture','-c','user.email=git@example.invalid','commit','-m','Portable fixture');
    const sha = git('rev-parse', 'HEAD');
    git('bundle', 'create', '--version=2', 'example.bundle', '--all');
    return {sha, bytes:readFileSync(join(dir, 'example.bundle'))};
  } finally {
    if (relative(parent, dir).startsWith('xj-git-fixture-')) rmSync(dir, {recursive:true,force:true});
  }
}

async function main() {
  if (process.argv.includes('--install')) device.install(); else device.restart();
  const c = await device.attach({ready:'window.Nav && window.XinJianProjects'});
  try {
    const stamp = Date.now().toString(36);
    assert.equal(await request(c, 'gitAvailable'), true);
    const project = await request(c, 'create', '', 'Git test ' + stamp);
    const id = project.id;
    const run = (name, options) => task(c, name, id, options);
    const record = {};
    assert.equal((await run('status')).initialized, false);
    assert.equal((await run('init', {branch:'main',author:'XinJian tests',email:'test@example.invalid'})).branch, 'main');
    assert.equal((await bridge(c, 'read', id, '.git/config')).error != null, true);
    assert.deepEqual((await request(c, 'tree', id)).nodes, []);
    await request(c, 'make', id, 'README.md');
    await request(c, 'write', id, 'README.md', '# Android Git\n中文\n');
    assert.deepEqual((await run('status')).untracked, ['README.md']);
    assert.deepEqual((await run('add', {path:'README.md'})).added, ['README.md']);
    assert.deepEqual((await run('unstage', {path:'README.md'})).untracked, ['README.md']);
    const stage = await run('add', {path:'README.md'});
    assert.match((await run('diff', {mode:'index',path:'README.md'})).patch, /\+中文/);
    const first = (await run('commit', {message:'First Android commit',signature:stage.signature})).commit;
    assert.match(first, /^[a-f0-9]{40}$/);
    assert.equal((await run('log'))[0].id, first);
    record.local = {init:true, index:true, unstage:true, utf8Diff:true, first};
    console.log('PASS real Android init, status, stage, unstage, diff and commit');
    device.save('android-git-results.json', record);
    if (process.argv.includes('--suite')) {
      const original = await request(c, 'read', id, 'README.md');
      await run('createBranch', {branch:'feature'});
      await request(c, 'write', id, 'README.md', original + 'dirty\n');
      await assert.rejects(run('checkout', {branch:'feature'}), /未提交/);
      assert.equal(await request(c,'read',id,'README.md'), original + 'dirty\n');
      await request(c, 'write', id, 'README.md', original);
      await run('checkout', {branch:'feature'});
      await request(c, 'write', id, 'README.md', '传入的 feature\n');
      const feature = await run('add', {path:'README.md'});
      await run('commit', {message:'Feature content',signature:feature.signature});
      await run('checkout', {branch:'main'});
      await request(c, 'write', id, 'README.md', '当前 main\n');
      const main = await run('add', {path:'README.md'});
      await run('commit', {message:'Main content',signature:main.signature});
      const merge = await run('merge', {ref:'refs/heads/feature'});
      assert.deepEqual(merge.conflicts, ['README.md']);
      const sides = await run('conflict', {path:'README.md'});
      assert.equal(sides['1'], original);
      assert.equal(sides['2'], '当前 main\n');
      assert.equal(sides['3'], '传入的 feature\n');
      await run('abortMerge', {confirmed:true});
      assert.equal(await request(c,'read',id,'README.md'), '当前 main\n');
      assert.equal((await run('status')).clean, true);
      await run('merge', {ref:'refs/heads/feature'});
      const resolved = await run('resolve', {path:'README.md',side:'theirs'});
      assert.deepEqual(resolved.conflicts, []);
      assert.equal(await request(c,'read',id,'README.md'), '传入的 feature\n');
      await run('commit', {message:'Resolve merge',signature:resolved.signature});
      await run('deleteBranch', {branch:'feature'});
      assert.equal((await run('branches')).some(branch => branch.name === 'feature'), false);
      await request(c,'make',id,'.env');
      await request(c,'write',id,'.env','EXAMPLE_KEY=never-stage\n');
      await assert.rejects(run('add', {path:'.env'}), /密钥/);
      const safe = await run('addAll');
      assert.ok(!safe.added.includes('.env'));
      await request(c,'delete',id,'.env');
      assert.equal((await run('search', {query:'feature',whole:true})).matches[0].path, 'README.md');
      await request(c, 'make', id, 'draft.txt');
      await request(c, 'write', id, 'draft.txt', 'Working tree change\n');
      assert.equal((await bridge(c, 'writeExpected', id, 'draft.txt', JSON.stringify({expected:'old',text:'discard actual'}))).error != null, true);
      assert.equal(await request(c,'read',id,'draft.txt'), 'Working tree change\n');
      record.workspace = {safeCheckout:true, conflictStages:true, abort:true, resolution:true,
        safeDelete:true,sensitiveSkip:true,search:true,staleWriteBlocked:true};
      device.save('android-git-results.json', record);
      console.log('PASS branches, dirty checkout guard, merge, conflict stages, abort, resolution, secret filter and search');

      const fixture = makeBundle();
      const token = await request(c, 'importBegin', '', String(fixture.bytes.length));
      await request(c, 'importChunk', token, '0', fixture.bytes.toString('base64'));
      const imported = await task(c,'bundle','',{token,name:'Bundle test ' + stamp,branch:'main'});
      assert.equal((await task(c,'log',imported.id))[0].id, fixture.sha);
      assert.equal(await request(c,'read',imported.id,'main.py'), 'print("bundle fixture")\n');
      assert.ok(!(await task(c,'status',imported.id)).remote);
      record.bundle = {standardGitCommit:fixture.sha, exactFile:true};
      device.save('android-git-results.json', record);
      console.log('PASS import a bundle produced by standard Git');
    }
    if (process.argv.includes('--probe')) {
      const cloned = await task(c, 'clone', '', {
        name:'Public probe ' + stamp, url:'https://github.com/octocat/Hello-World.git', shallow:process.argv.includes('--shallow')
      });
      assert.ok((await request(c, 'tree', cloned.id)).nodes.some(file => file.path === 'README'));
      assert.ok((await task(c, 'log', cloned.id)).length);
      record.clone = true;
      console.log('PASS anonymous HTTPS GitHub clone in APK');
      if (process.argv.includes('--suite')) {
        assert.equal((await task(c,'fetch',cloned.id)).initialized, true);
        assert.match((await task(c,'pull',cloned.id)).mergeResult, /ALREADY_UP_TO_DATE|FAST_FORWARD/);
        const found = await task(c,'githubSearch','@github',{query:'repo:octocat/Hello-World',page:1});
        assert.ok(found.repos.some(repo => repo.path === 'octocat/Hello-World'));
        assert.match(await task(c,'githubReadme','@github',{path:'octocat/Hello-World'}), /Hello World/);
        record.remote = {publicClone:true, fetch:true, pull:true, githubSearch:true, readme:true,
          shallow:process.argv.includes('--shallow')};
        device.save('android-git-results.json', record);
        console.log('PASS read-only public fetch, pull, GitHub search and README');
      }
    }
    if (process.argv.includes('--screen')) {
      await request(c, 'entry', id, 'README.md');
      await request(c, 'write', id, 'README.md', '# Git 工作区\n\n这是 MuMu 中的示例工程。\n');
      await request(c, 'make', id, 'main.py');
      await request(c, 'write', id, 'main.py', 'print("Git workspace")\n');
      await run('add',{path:'main.py'});
      await c.evalJS(`Nav.go('ide', ${JSON.stringify({id,name:project.name})})`);
      await c.until('!!document.querySelector(".pro-top [data-ide=more]") && !!document.querySelector(".pro-tab")');
      await c.click('.pro-top [data-ide=more]');
      await c.until('Array.from(document.querySelectorAll("button")).some(button => button.textContent.trim() === "源代码管理")');
      await c.evalJS('Array.from(document.querySelectorAll("button")).find(button => button.textContent.trim() === "源代码管理").click()');
      await c.until('document.querySelector(".git-sheet")?.textContent.includes("工作区") || !!document.querySelector(".git-file")');
      await device.wait(480);
      device.screenshot('git-workspace-light.png');
      await c.evalJS('document.documentElement.classList.toggle("dark", true); document.body.classList.toggle("dark", true)');
      await device.wait(260);
      device.screenshot('git-workspace-dark.png');
      record.screenshots = true;
    }
    device.save('android-git-results.json', record);
  } finally { c.close(); }
}

if (require.main === module) main().catch(error => { console.error(error); process.exitCode = 1; });
module.exports = {device, request, task};
