'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {device, ready, js} = require('./run-android-ide.cjs');
const names = ['python-project-fixture.zip','case-conflict.zip','parent-reference.zip','link.zip'];
async function main() {
  device.restart();
  const c = await device.attach(ready);
  const stamp = Date.now().toString(36);
  const report = {};
  try {
    for (const [index,name] of names.entries()) {
      const base64 = fs.readFileSync(path.join(device.output,name)).toString('base64');
      const project = 'zip-' + index + '-' + stamp;
      const result = await c.evalJS('((base64,name,project)=>{const array=Uint8Array.from(atob(base64),x=>x.charCodeAt(0));' +
        'const file=new File([array],name);return Projects.importFile(file,project).then(data=>({data}),error=>({error:error.message}));})(' +
        [base64,name,project].map(js).join(',') + ')');
      if (index===0) {
        assert.equal(result.data.entry,'main.py');
        report.imported=result.data.id;
      } else {
        assert.ok(result.error, name + ' unexpectedly imported');
        report[name]=result.error;
        assert.ok(await c.evalJS('Projects.request("list").then(items=>!items.some(item=>item.name===' + js(project) + '))'));
      }
    }
    const id=report.imported;
    await c.evalJS('Projects.request("mkdir",' + js(id) + ',"backup")');
    await c.evalJS('Projects.request("copy",' + js(id) + ',"utilities/words.py","backup/words.py")');
    await c.evalJS('Projects.request("move",' + js(id) + ',"backup/words.py","backup/renamed.py")');
    const still = await c.evalJS('Projects.request("read",' + js(id) + ',"utilities/words.py")');
    assert.equal(still,await c.evalJS('Projects.request("read",' + js(id) + ',"backup/renamed.py")'));
    const conflict = await c.evalJS('Projects.request("writeExpected",' + js(id) + ',"utilities/words.py",' +
      js(JSON.stringify({expected:'wrong baseline',text:'bad'})) + ').then(()=>false,error=>error.message)');
    assert.equal(conflict,'磁盘文件已变化。');
    assert.equal(still,await c.evalJS('Projects.request("read",' + js(id) + ',"utilities/words.py")'));
    report.paths=true;
    report.savedConflictRejected=true;
    const request = await c.evalJS('Projects.request("export",' + js(id) + ')');
    assert.equal(request,true);
    await device.wait(850);
    const dump='/sdcard/xj-ide-saf-test.xml';
    function node(pattern) {
      device.device('shell','uiautomator','dump',dump);
      return device.device('shell','cat',dump).match(/<node [^>]+>/g)?.find(item=>pattern.test(item));
    }
    function tap(item) {
      assert.ok(item, 'Could not find a control in the Android document picker');
      const [left,top,right,bottom] = item.match(/bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"/).slice(1).map(Number);
      device.tap((left+right)/2,(top+bottom)/2);
    }
    try {
      if (!node(/text="(?:下载|下載|Downloads)" resource-id="[^"]+:id\/breadcrumb_text"/)) {
        tap(node(/content-desc="(?:显示根目录|顯示根目錄|Show roots|Open navigation drawer)"/));
        tap(node(/text="(?:下载|下載|Downloads)" resource-id="android:id\/title"/));
      }
      if (node(/text="(?:保存文档|儲存文件|Save document)" resource-id=""/)) device.key(4);
      tap(node(/text="(?:保存|檔案儲存|儲存|存储|Save|SAVE)" resource-id="(?:android:id\/button1|[^"]+:id\/(?:action_menu_save|button_save|save))"/));
      await c.until('document.querySelector(".toast")?.textContent.includes("ZIP 已保存")');
      const exportName='zip-0-'+stamp+'.zip';
      const target = device.device('shell',"find /sdcard/Download /sdcard/Documents -type f -name '" + exportName +
        "' 2>/dev/null | head -n 1");
      assert.ok(target, 'Could not find the exported ZIP');
      device.device('pull',target,path.join(device.output,'android-exported-project.zip'));
      report.exportPicker=true;
      report.exportSaved=true;
    } finally { device.device('shell','rm','-f',dump); }
    console.log(JSON.stringify(report));
    device.save('android-storage.json',report);
  } finally { c.close(); }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
