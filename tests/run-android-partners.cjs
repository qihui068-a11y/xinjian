/* Verify the partner bridge and capture the catalog UI on the parallel Android build. */
'use strict';

const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { mkdirSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');
const { setTimeout: wait } = require('node:timers/promises');
const { adb, target, at, inspect, port, appId } = require('./run-android-093.cjs');

function screenshot(name) {
  const path = process.env.XJ_SCREENSHOTS;
  if (!path) return;
  mkdirSync(path, { recursive: true });
  writeFileSync(join(path, name), execFileSync(adb, target.concat('exec-out', 'screencap', '-p')));
}

async function main() {
  const installed = at('shell', 'pm', 'list', 'packages', 'com.worldbox.app').split(/\r?\n/)
    .includes('package:com.worldbox.app');
  const browser = at('shell', 'cmd', 'package', 'resolve-activity', '--brief',
    '-a', 'android.intent.action.MAIN', '-c', 'android.intent.category.APP_BROWSER').split(/\r?\n/).at(-1).split('/')[0];
  assert.ok(browser.includes('.'), 'Test device needs a default browser');
  at('shell', 'am', 'force-stop', appId);
  at('shell', 'am', 'start', '-W', '-n', appId + '/tt.xinjian.cn.MainActivity');
  const cdp = await inspect();
  const { evaluate: run, until } = cdp;
  const click = selector => run(`document.querySelector(${JSON.stringify(selector)}).click()`);
  function focus() {
    return at('shell', 'dumpsys', 'activity', 'activities').split(/\r?\n/).find(line => /topResumedActivity=/.test(line)) || '';
  }
  async function focusedOn(packageName) {
    for (let i = 0; i < 25; i++) {
      const current = focus();
      if (current.includes(' ' + packageName + '/')) return current;
      await wait(120);
    }
    throw new Error('Activity foreground expected ' + packageName + ', current ' + focus());
  }
  async function showApp() {
    for (let i = 0; i < 8; i++) {
      at('shell', 'am', 'start', '-W', '-a', 'android.intent.action.MAIN', '-n', appId + '/tt.xinjian.cn.MainActivity');
      await wait(250);
      if (focus().includes(' ' + appId + '/')) return;
    }
    await focusedOn(appId);
  }

  try {
    await until("typeof PartnerCatalog !== 'undefined' && !!window.XinJianPartners");
    assert.match(at('shell', 'dumpsys', 'package', appId), /versionCode=43\b/);
    assert.equal(await run("XinJianPartners.launch('com.android.settings', 10000)"), false);
    assert.equal(await run("XinJianPartners.website('https://example.com', 10000)"), false);
    await run("Anim.setEnabled(true); applyTheme(false); Nav.tab('me')");
    await until("document.querySelector('[data-act=partners]')");
    assert.ok(await run("document.querySelector('[data-act=partners]').previousElementSibling.dataset.act === 'officialQQ'"));
    await wait(350);
    screenshot('01-me.png');
    await click('[data-act=partners]');
    await until("document.querySelector('[data-partner-id=worldweave]')");
    assert.equal(await run("document.querySelectorAll('.partner-list [data-partner-action]').length"), 0);
    await wait(350);
    screenshot('02-partners.png');
    await click('[data-partner-id=worldweave]');
    await until("document.querySelector('.partner-hero h1')?.textContent === '世界织卷'");
    const item = await run("PartnerCatalog.load().then(list => list.find(entry => entry.id === 'worldweave'))");
    if (item.icon) await until("document.querySelector('.partner-hero img')?.naturalWidth > 0");
    assert.equal(await run("Boolean(document.querySelector('.partner-gallery'))"), item.screenshots.length > 0);
    await wait(350);
    screenshot('03-worldweave.png');
    await run('applyTheme(true)');
    assert.ok(await run("getComputedStyle(document.querySelector('.partner-primary')).backgroundColor === getComputedStyle(document.querySelector('.partner-detail')).color"));
    await wait(150);
    screenshot('04-worldweave-dark.png');
    await run('applyTheme(false)');
    await click('[data-partner-action=copy]');
    await until("document.querySelector('.toast')?.textContent.includes('已复制 QQ 号')");
    await until("Nav.stack.at(-1).name === 'partner'");
    await click('[data-partner-action=launch]');
    if (installed) {
      await focusedOn('com.worldbox.app');
      await wait(950);
      await showApp();
      console.log('PASS installed WorldWeave com.worldbox.app reached its launcher Activity');
    } else {
      await until("document.querySelector('[role=alertdialog]')?.textContent.includes('尚未安装世界织卷APP')");
      await run("Array.from(document.querySelectorAll('[role=alertdialog] button')).find(b => b.textContent.trim() === '取消').click()");
      console.log('PASS missing-package prompt and cancellation; actual WorldWeave package absent');
    }

    await click('.partner-buttons [data-partner-action=website]');
    await focusedOn(browser);
    const stack = at('shell', 'dumpsys', 'activity', 'activities');
    assert.ok(stack.includes('worldbox123.netlify.app'), 'Expected official site URL in the browser Intent');
    await showApp();
    console.log('PASS Android default browser received the HTTPS download-page URL');
    await until("Nav.stack.at(-1).name === 'partner'");
    const swipe = await run(`[30, innerHeight * .75, innerWidth * .64, innerHeight * .75].map(v => Math.round(v * devicePixelRatio))`);
    at('shell', 'input', 'swipe', ...swipe.map(String), '250');
    await until("Nav.stack.at(-1).name === 'partners'");
    console.log('PASS real Android Me → Partners → detail, light/dark, native clipboard confirmation, allowlisted targets and swipe back');
  } finally {
    cdp.close();
    at('forward', '--remove', 'tcp:' + port);
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
