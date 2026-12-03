'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {device, ready, seed, openProject} = require('./run-android-ide.cjs');

async function main() {
  device.restart();
  const c=await device.attach(ready);
  const rotation=device.device('shell','wm','user-rotation');
  const lock=rotation.match(/lock\s+(\d+)/)?.[1];
  let nativeRotation=true;
  const tallToWide='innerWidth>innerHeight && matchMedia("(min-width: 850px)").matches';
  try {
    await c.evalJS('localStorage.removeItem("xj:ide:settings")');
    await openProject(c,await seed(c,'Layout-'+Date.now().toString(36),'main.py',{'main.py':'print("ready")\n'}));
    device.device('shell','wm','user-rotation','lock','1');
    try { await c.until(tallToWide,5000); }
    catch (_) {
      nativeRotation=false;
      device.device('shell','wm','user-rotation','lock','0');
      await c.call('Emulation.setDeviceMetricsOverride',{width:1100,height:620,deviceScaleFactor:1,mobile:true,
        screenOrientation:{type:'landscapePrimary',angle:90}});
      await c.until(tallToWide,12000);
    }
    await c.evalJS('document.querySelector(".pro-top [data-ide=tree]").click()');
    await c.until('!document.querySelector(".pro-explorer").hidden');
    await device.wait(340);
    const layout=await c.evalJS('({width:innerWidth,height:innerHeight,wideRules:matchMedia("(min-width: 850px)").matches,' +
      'position:getComputedStyle(document.querySelector(".pro-explorer")).position})');
    if (nativeRotation) device.screenshot('11-ide-wide-android.png');
    else {
      const capture=await c.call('Page.captureScreenshot',{format:'png'});
      fs.writeFileSync(path.join(device.output,'11-ide-wide-webview.png'),Buffer.from(capture.data,'base64'));
    }
    device.save('android-ide-layout.json',{nativeRotation,wideSize:layout.width>layout.height,fixedExplorer:layout.position==='static',...layout});
    console.log(JSON.stringify({nativeRotation,...layout}));
    assert.equal(layout.position,'static');
  } finally {
    if (!nativeRotation) await c.call('Emulation.clearDeviceMetricsOverride');
    if (lock) device.device('shell','wm','user-rotation','lock',lock);
    else device.device('shell','wm','user-rotation','free');
    c.close();
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
