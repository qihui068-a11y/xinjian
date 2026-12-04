'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {JSDOM} = require('jsdom');

async function main() {
  const dom = new JSDOM('<body></body>',{runScripts:'outside-only'});
  const w = dom.window, seen = [], errors = [];
  let round = 0, poll = 0, loggedIn = false;
  const account = {signedIn:true,login:'fixture-account',permissions:'安装范围'};
  w.Back = {open: callback => callback, done() {}};
  w.GestureMotion = {sheet() {}};
  w.dismiss = el => el.remove();
  w.esc = value => String(value ?? '').replace(/[&<>"']/g, token =>
    ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[token]);
  w.toast = () => {};
  w.confirmBox = async () => true;
  const realTimer = w.setTimeout.bind(w);
  w.setTimeout = (callback, ms) => realTimer(callback, Math.min(ms,25));
  w.Projects = {
    label(error) { errors.push(error.message); },
    async request(command, ...args) { seen.push([command,...args]); return true; }
  };
  w.GitService = {async run(command, id, options) {
    assert.equal(id,'@github');
    seen.push([command,JSON.parse(JSON.stringify(options || {}))]);
    if (command === 'githubAccount') return loggedIn ? account : {signedIn:false};
    if (command === 'githubBegin') return {flow:'fixture-' + ++round,code:'DEMO-0000',url:'https://github.com/login/device',interval:5000};
    if (command === 'githubPoll') {
      assert.equal(options.flow,'fixture-' + round);
      if (round > 1) return {pending:true,state:'waiting',message:'等待授权',remaining:50000,interval:5000};
      if (++poll === 1) return {pending:true,state:'limited',message:'GitHub 请求过快',remaining:59000,interval:10000};
      if (poll === 2) return {pending:true,state:'network',message:'连接中断，稍后重试',remaining:48000,interval:10000};
      loggedIn = true;
      return {pending:false,state:'authorized',account,message:'授权完成'};
    }
    if (command === 'githubInstallations') return {installations:[{id:'12345',owner:'fixture-org',contents:'write'}],more:false};
    if (command === 'githubRepositories') {
      assert.equal(options.installation,'12345');
      return {repos:[{path:'fixture-org/private-' + options.page, name:'private', branch:'main',private:true,
        language:'JavaScript',updated:'2026-12-04',description:'fixture'}],more:options.page===1};
    }
    if (command === 'githubReadme') {
      assert.equal(options.private,true);
      return 'Mock private README';
    }
    if (command === 'githubLogout') { loggedIn = false; return true; }
    throw new Error(command);
  }};
  const read = fs.readFileSync(path.join(__dirname,'../modified/assets/www/git-workspace-ui.js'),'utf8');
  w.eval(read + '; window.fixture = GitWorkspaceUI;');
  const find = selector => w.document.querySelector(selector);
  const click = selector => { const node=find(selector); assert.ok(node,selector); node.click(); };
  const until = async (test, description) => {
    for(let i=0;i<150;i++) {
      if (test()) return;
      await new Promise(resolve => setTimeout(resolve,5));
    }
    assert.fail(description);
  };
  async function login() {
    click('[data-git-action=login]');
    await until(() => Boolean(find('input[name=clientId]')), 'Client ID form');
    const field = find('input[name=clientId]');
    assert.ok(field);
    field.value='fixture-client-id';
    field.form.requestSubmit();
    await until(() => Boolean(find('.git-device-code')), 'device authorization');
  }
  try {
    await w.fixture.github();
    await login();
    click('[data-git-action=browser]');
    await until(() => seen.some(call=>call[0]==='githubOpenUrl'),'browser handoff');
    assert.deepEqual(seen.find(call=>call[0]==='githubOpenUrl'),['githubOpenUrl','','https://github.com/login/device']);
    await until(() => Boolean(find('[data-git-action=mine]')), 'authorization recovered after throttling and network failure');
    assert.equal(poll,3);
    click('[data-git-action=mine]');
    await until(() => Boolean(find('[data-path="fixture-org/private-1"]')), 'authorized installation repository');
    click('[data-git-action=next]');
    await until(() => Boolean(find('[data-path="fixture-org/private-2"]')), 'second page');
    click('[data-path="fixture-org/private-2"]');
    await until(() => Boolean(find('[data-git-action=readme]')),'repository details');
    click('[data-git-action=readme]');
    await until(() => find('.git-readme')?.textContent==='Mock private README', 'authenticated README');
    click('[aria-label="fixture-org/private-2"] [data-git-close]');
    await login();
    click('[data-git-action=cancel]');
    await until(() => seen.some(call=>call[0]==='githubCancelFlow' && call[1]==='fixture-2'),'cancel the current flow');
    click('[data-git-action=logout]');
    await until(() => !find('[data-git-action=mine]'),'logout');
    assert.deepEqual(errors,[]);
    console.log('PASS mocked Device Flow, HTTP retry states, browser handoff, installation pagination, README, cancellation and logout');
  } finally { w.close(); }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
