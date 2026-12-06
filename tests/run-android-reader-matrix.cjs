'use strict';

const assert = require('node:assert/strict');
const { execFileSync } = require('node:child_process');
const { join } = require('node:path');
const { at, inspect, port, appId } = require('./run-android-093.cjs');

const books = JSON.parse(execFileSync(process.env.XJ_PYTHON || 'python',
  [join(__dirname, 'rectification-fixtures.py'), '--reader-matrix'], { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 }));
const js = JSON.stringify;
const expectedText = '信笺多编码验证。';

async function main() {
  at('shell', 'am', 'start', '-W', '-n', appId + '/tt.xinjian.cn.MainActivity');
  const { evaluate, until, close } = await inspect();
  const text = "document.querySelector('.reader-content')?.textContent";
  const open = name => evaluate(`Nav.tab('shelf'); Nav.go('reader', {name: ${js(name)}})`);
  const closeReader = async () => {
    at('shell', 'input', 'keyevent', '4');
    await until("Nav.stack.at(-1).name === 'shelf'");
  };
  try {
    await until('typeof Books !== "undefined"');
    await evaluate("Books.saveSettings({...Books.defaults, effect:'none', mode:'page'}); Anim.setEnabled(false); void 0");
    for (const [name, base64] of Object.entries(books)) {
      const imported = await evaluate(`(async () => {
        if (!await Bridge.exists(${js(name)})) {
          await Books.importFile(new File([Uint8Array.from(atob(${js(base64)}), c => c.charCodeAt(0))], ${js(name)}));
        }
        return Bridge.exists(${js(name)});
      })()`);
      assert.equal(imported, true, name);
    }
    for (const name of Object.keys(books).filter(name => name.endsWith('.txt'))) {
      if (name.includes('GB')) await evaluate(`Books.save(${js(name)}, {encoding:'gb18030'})`);
      await open(name);
      const expected = expectedText + (name.includes('18030') ? '𠀀' : '');
      await until(`${text}?.includes(${js(expected)})`);
      await closeReader();
    }
    console.log('PASS native TXT bridge: UTF-8, UTF-16, GBK and GB18030 including a four-byte character');

    for (const total of [1245, 2200, 3]) {
      const name = `目录-${total}.epub`;
      await evaluate(`Books.save(${js(name)}, {index:0, path:'', anchor:'', fraction:0, textOffset:0})`);
      await open(name);
      await until(`${text}?.includes('正文验收标记 1')`);
      if (total === 3) {
        await until("[...document.querySelectorAll('.reader-content img')].every(img => img.complete && img.naturalHeight > 0)");
        assert.equal(await evaluate("document.querySelectorAll('.reader-content img').length"), 8);
      }
      await evaluate(`(() => {
        const scroll = document.querySelector('.reader-scroll');
        scroll.focus();
        scroll.dispatchEvent(new KeyboardEvent('keydown', {key:'Enter', bubbles:true}));
        document.querySelector('[data-act=toc]').click();
      })()`);
      await until(`document.querySelector('.reader-toc-book')?.textContent.includes(' · ${total} 章')`);
      assert.ok(await evaluate("document.querySelectorAll('.reader-toc-item').length < 40"));
      await evaluate(`(() => {
        const search = document.querySelector('[aria-label="搜索章节"]');
        search.value = '${total}';
        search.dispatchEvent(new Event('input', {bubbles:true}));
      })()`);
      await until("document.querySelectorAll('.reader-toc-item').length === 1");
      await evaluate("document.querySelector('.reader-toc-item').click()");
      await until(`${text}?.includes('正文验收标记 ${total}')`);
      await closeReader();
      await open(name);
      await until(`${text}?.includes('正文验收标记 ${total}')`);
      if (total === 2200) {
        const anchor = `JSON.stringify([Books.record(${js(name)}).index, Books.record(${js(name)}).anchor,
          Books.record(${js(name)}).textOffset, document.querySelector('.reader-scroll').scrollLeft])`;
        const before = await evaluate(anchor);
        at('shell', 'input', 'keyevent', '3');
        await until('document.hidden');
        at('shell', 'am', 'start', '-W', '-n', appId + '/tt.xinjian.cn.MainActivity');
        await until('!document.hidden && ' + text + "?.includes('正文验收标记 2200')");
        assert.equal(await evaluate(anchor), before);
        console.log('PASS native Home/background and resume retain chapter, anchor, offset and visible chapter');
      }
      await closeReader();
      console.log(`PASS native EPUB: ${total} chapters, exact TOC search, jump and reopen`);
    }
    await open('损坏.epub');
    await until("document.querySelector('.reader-status:not([hidden])')?.textContent.includes('EPUB 已损坏')");
    await closeReader();
    console.log('PASS damaged EPUB rejection and illustrated EPUB image limit');
  } finally {
    close();
    at('forward', '--remove', 'tcp:' + port);
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
