'use strict';
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { resolve } = require('node:path');
const d = require('./android.cjs');
const delay = 600;
const lines = [1000, 10000, 50000];
const longEdit = process.env.XJ_LONG_EDIT === '1';
const durationMs = 10 * 60 * 1000;

async function editContinuously(c) {
  const before = await c.evalJS('cmLab.metrics().length');
  await c.click('.cm-line', .075);
  await c.until('cmLab.metrics().active');
  const key = {key: 'Backspace', code: 'Backspace', windowsVirtualKeyCode: 8, nativeVirtualKeyCode: 67};
  const start = Date.now();
  let edits = 0;
  let missedInputs = 0;
  do {
    await c.call('Input.insertText', {text: 'x'});
    try {
      await c.until('cmLab.metrics().length === ' + (before + 1), 700);
    } catch (error) {
      // Some injected inputs never reach the focused WebView. Never send a
      // compensating backspace unless the matching insert actually happened.
      assert.equal(await c.evalJS('cmLab.metrics().length'), before, error.message);
      missedInputs++;
      await d.wait(300);
      continue;
    }
    await c.call('Input.dispatchKeyEvent', {type: 'rawKeyDown', ...key});
    await c.call('Input.dispatchKeyEvent', {type: 'keyUp', ...key});
    await c.until('cmLab.metrics().length === ' + before, 2000);
    edits++;
    if (edits % 30 === 1) {
      console.log('Continuous editing: ' + edits + ' verified edit pairs.');
    }
    await d.wait(1000);
  } while (Date.now() - start < durationMs);
  assert.equal(await c.evalJS('cmLab.metrics().length'), before);
  assert.ok(edits >= 500, 'The ten-minute round must contain at least 500 verified edit pairs.');
  return {elapsedMs: Date.now() - start, pairs: edits, missedInputs, pss: d.memoryPss()};
}
async function run(number) {
  const started = d.restart();
  const c = await d.attach();
  try {
    const offline = await c.evalJS('!navigator.onLine');
    assert.ok(offline || process.env.XJ_ALLOW_CDP_OFFLINE, 'Use an offline device, or explicitly opt in to WebView emulation.');
    if (!offline) {
      await c.call('Network.emulateNetworkConditions', {
        offline: true, latency: 0, downloadThroughput: 0, uploadThroughput: 0
      });
    }
    await c.until('!navigator.onLine');
    const timeOrigin = await c.evalJS('performance.timeOrigin');
    const cold = await c.evalJS('cmLab.metrics().startup');
    await c.call('Page.reload', {ignoreCache: true});
    await c.until('performance.timeOrigin !== ' + timeOrigin + ' && window.cmLab?.metrics().startup >= 0');
    const warm = await c.evalJS('cmLab.metrics().startup');
    const endpoints = await c.evalJS('performance.getEntriesByType("resource").map(entry => entry.name)');
    assert.ok(endpoints.some(url => url.endsWith('/cm6-lab/editor.js')));
    assert.ok([...c.urls, ...endpoints].every(url => url.startsWith(d.origin)));
    const launchTime = started.match(/TotalTime:\s*(\d+)/)?.[1];
    const output = {number, cold, warm, launchTime: launchTime ? Number(launchTime) : null,
      offline: offline ? 'Android device' : 'DevTools emulation', endpoints, stages: []};
    output.startupPss = d.memoryPss();
    for (const count of lines) {
      const loaded = await c.evalJS('cmLab.load(' + count + ')');
      assert.ok(loaded.exact && loaded.lines === count);
      await d.wait(delay);
      output.stages.push({loaded, pss: d.memoryPss()});
    }
    if (longEdit) {
      const checkpoint = {number, firstLoad: output.stages.at(-1), status: 'editing'};
      d.save('android-memory-long-current.json', checkpoint);
      output.longEdit = await editContinuously(c);
    }
    output.ten = await c.evalJS('cmLab.cacheSamples()');
    await d.wait(delay);
    output.tenPss = d.memoryPss();
    output.leftAfterClosing = await c.evalJS('cmLab.closeSamples()');
    await d.wait(delay);
    output.afterClosePss = d.memoryPss();
    await c.evalJS('cmLab.destroy()');
    await d.wait(delay);
    output.afterDestroyPss = d.memoryPss();
    return output;
  } finally { c.close(); }
}
(async () => {
  const filename = longEdit ? 'android-memory-long.json' : 'android-memory.json';
  const resume = longEdit && process.env.XJ_RESUME_LONG_EDIT === '1';
  const evidence = resume ? JSON.parse(readFileSync(resolve(d.output, filename), 'utf8')) : [];
  assert.ok(evidence.length <= 3 && evidence.every((row, index) => row.number === index + 1 &&
    row.offline === 'Android device' && row.longEdit.elapsedMs >= durationMs));
  for (let i = evidence.length + 1; i <= 3; i++) {
    const item = await run(i);
    evidence.push(item);
    d.save(filename, evidence);
    console.log(JSON.stringify(item));
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
