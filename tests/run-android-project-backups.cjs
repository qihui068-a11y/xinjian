'use strict';

const assert = require('node:assert/strict');
const {device, ready, seed, js} = require('./run-android-ide.cjs');

async function main() {
  device.restart();
  const c = await device.attach(ready);
  const request = (operation, ...params) => c.evalJS('Projects.request(' + [operation,...params].map(js).join(',') + ')');
  const git = (operation, id, options = {}) => c.evalJS('GitService.run(' + [operation,id,options].map(js).join(',') + ')');
  const created = [];
  const archives = [];
  const result = {};
  const pass = key => { result[key] = true; device.save('android-project-backups.json',result); console.log('PASS',key); };
  try {
    const stamp = Date.now().toString(36);
    const first = 'function say() {\n  return "从 Git 恢复";\n}\n';
    const source = await seed(c,'Backup-' + stamp,'main.js',{'main.js':first,'.gitignore':'tmp/\n','dir/child.txt':'原始字节\n'});
    created.push(source.id);
    await git('init', source.id, {branch:'main',author:'Android Fixture',email:'fixture@example.invalid'});
    const stage = await git('addAll', source.id);
    const commit = await git('commit', source.id, {message:'Initial fixture',signature:stage.signature});
    await git('createBranch', source.id, {branch:'review'});
    assert.equal((await git('show', source.id, {path:'main.js',commit:commit.commit})).text,first);
    pass('historical-file');

    const changed = first + '// worktree modification\n';
    await request('write',source.id,'main.js',changed);
    await request('make',source.id,'.env');
    await request('write',source.id,'.env','EXAMPLE=not-for-export');
    await request('make',source.id,'test-secret.txt');
    await request('write',source.id,'test-secret.txt','example=' + 'gh' + 'p_' + 'Q'.repeat(32));
    for (const mode of ['source','history']) {
      const backup = await request('backupCreate',source.id,mode);
      archives.push(backup.id);
      const inspected = await request('backupInspect',backup.id);
      assert.equal(inspected.fileCount,3);
      assert.equal(inspected.omitted,2);
      assert.equal(inspected.history,mode==='history');
      await assert.rejects(request('backupRestore',backup.id,source.name),/同名/);
      const restored = await request('backupRestore',backup.id,mode + '-' + stamp);
      created.push(restored.id);
      const tree = await request('tree',restored.id);
      assert.equal(tree.entry,'main.js');
      assert.ok(tree.nodes.some(item => item.path==='.gitignore'));
      assert.ok(tree.nodes.every(item => !['.env','test-secret.txt'].includes(item.path)));
      assert.equal(await request('read',restored.id,'main.js'),changed);
      assert.equal(await request('read',restored.id,'dir/child.txt'),'原始字节\n');
      const state = await git('status',restored.id);
      assert.equal(state.initialized,mode==='history');
      if (state.initialized) {
        assert.equal(state.branch,'main');
        assert.equal(state.remote || '', '');
        assert.deepEqual(state.modified,['main.js']);
        assert.equal((await git('log',restored.id))[0].id,commit.commit);
        assert.ok((await git('branches',restored.id)).some(item => item.name==='review'));
      }
      pass('verified-' + mode + '-restore');
    }
    assert.deepEqual(await request('backupAuto',source.id),{created:false});
    assert.equal((await request('backupPolicy',source.id,'','true')).autoBackup,true);
    assert.deepEqual(await request('backupAuto',source.id),{created:true});
    const automatic = (await request('backupList')).find(item => item.source===source.id && item.automatic);
    assert.ok(automatic);
    archives.push(automatic.id);
    assert.equal((await request('backupInspect',automatic.id)).history,false);
    assert.deepEqual(await request('backupAuto',source.id),{created:false});
    assert.equal((await request('backupPolicy',source.id,'','false')).autoBackup,false);
    assert.equal((await request('list')).find(item => item.id===source.id).location,
      'projects-v1/' + source.id + '/files');
    pass('opt-in-source-backup-rate-limit-and-project-location');
    assert.equal(await request('read',source.id,'main.js'),changed);
    assert.equal(await request('read',source.id,'.env'),'EXAMPLE=not-for-export');
    await assert.rejects(request('backupRestore','../invalid','Invalid'),/不存在/);
    pass('original-preserved-and-invalid-id-rejected');
  } finally {
    for (const id of archives) await request('backupDelete',id);
    for (const id of created) await request('deleteProject',id);
    c.close();
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
