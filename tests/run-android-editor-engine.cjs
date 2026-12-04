'use strict';

const assert = require('node:assert/strict');
const {device, ready, seed, openProject, openFile, js} = require('./run-android-ide.cjs');
const view = 'document.querySelector(".pro-editor .cm-content").cmTile.root.view';
const get = selector => 'document.querySelector(' + js(selector) + ')';
const fixture = 'function greet() {\n    const word = "Hello";\n    const other = "HELLO";\n    return word + other;\n}\n';

async function main() {
  device.restart();
  const c = await device.attach(ready);
  const report = {};
  const pass = (name, data = true) => {
    report[name] = data;
    device.save('android-editor-engine.json', report);
    console.log('PASS', name, JSON.stringify(data));
  };
  const click = async selector => {
    await c.until('!!' + get(selector));
    await c.evalJS(get(selector) + '.click()');
  };
  async function label(text) {
    const button = '[...document.querySelectorAll("button")].reverse().find(b => b.offsetWidth && b.textContent.trim() === ' + js(text) + ')';
    await c.until('!!(' + button + ')');
    await c.evalJS('(' + button + ').click()');
  }
  async function more(text) {
    await click('[data-ide=more]');
    await label(text);
  }
  try {
    await c.evalJS('localStorage.removeItem("xj:ide:settings");localStorage.setItem("xj:anim","off")');
    const project = await seed(c, 'Engine-' + Date.now().toString(36), 'main.js', {
      'main.js':fixture, 'src/other.py':'def today():\n    return 42\n'
    });
    const git = (command, args = {}) => c.evalJS('GitService.run(' + js(command) + ',' + js(project.id) + ',' + js(args) + ')');
    await git('init', {branch:'main',author:'XinJian tests',email:'test@example.invalid'});
    const stage = await git('addAll');
    await git('commit', {message:'Initial editor fixture',signature:stage.signature});
    const disk = fixture.replace('Hello','Goodbye') + '// new line\n';
    await c.evalJS('Projects.request("write",' + js(project.id) + ',"main.js",' + js(disk) + ')');
    const linked = await git('diff',{path:'main.js',mode:'head'});
    assert.match(linked.patch, /\+.*Goodbye/);
    await openProject(c,project);
    await click('[data-ide=settings]');
    await c.until('!!document.querySelector(".pro-form-fields")');
    await c.evalJS('(() => {const form=document.querySelector(".pro-form-fields");form.elements.engine.value="cm6";' +
      'form.elements.autosave.checked=false;form.requestSubmit()})()');
    await c.until('!!document.querySelector(".pro-editor .cm-content")');
    assert.equal(await c.evalJS(view + '.state.doc.toString()'),disk);
    await c.until('!!document.querySelector(".xj-cm-git-modify") && !!document.querySelector(".xj-cm-git-add")');
    pass('jgit-gutter');
    device.screenshot('cm6-git-gutter.png');

    await more('源代码管理');
    await click('[data-git-action=head]');
    await click('.git-diff .git-add[data-line="2"]');
    await c.until(view + '.state.doc.lineAt(' + view + '.state.selection.main.head).number===2');
    pass('diff-source-navigation');

    await more('当前文件结构');
    await label('1 · greet');
    await c.until(view + '.state.selection.main.head===0');
    pass('outline');

    await more('查找与替换');
    await c.until('!!document.querySelector(".xj-cm-search")');
    await c.evalJS('(() => {const form=document.querySelector(".xj-cm-search");' +
      'form.elements.search.value="goodbye|hello";form.elements.regexp.checked=true;form.elements.wholeWord.checked=true;' +
      'form.elements.replace.value="hi";form.elements.search.dispatchEvent(new Event("input",{bubbles:true}));})()');
    await c.until(get('.xj-cm-search small') + '.textContent==="2 处"');
    await click('.xj-cm-search [type=submit]');
    assert.ok(await c.evalJS(view + '.state.selection.main.to > ' + view + '.state.selection.main.from'));
    await click('.xj-cm-search [data-cmd=prev]');
    await click('.xj-cm-search [data-cmd=all]');
    await click('.sheet[aria-label="替换当前文件中的全部匹配？"] .sheet-item');
    await c.until(view + '.state.doc.toString().includes(\'const word = "hi";\')');
    assert.match(await c.evalJS(view + '.state.doc.toString()'), /const other = "hi";/);
    await click('.xj-cm-search [data-cmd=close]');
    pass('file-search-and-regex-replace');

    await more('编辑操作');
    await label('折叠全部');
    await c.until('!!document.querySelector(".cm-foldPlaceholder")');
    await more('编辑操作');
    await label('展开全部');
    await c.until('!document.querySelector(".cm-foldPlaceholder")');
    pass('fold-and-unfold');

    await more('语言模式');
    await label('Python');
    await c.until(get('[data-ide-language]') + '.textContent.startsWith("Python")');
    await more('语言模式');
    await label('按文件扩展名');
    await c.until(get('[data-ide-language]') + '.textContent.startsWith("JavaScript")');
    pass('language-override');

    const parsers = await c.evalJS(`(() => {
      const hosts = {py:'def name():\\n    return 42',java:'class Test { int id; }',js:'let a = 1;',
        cpp:'int main() {return 0;}',html:'<style>body{color:red}</style><script>const a=1</script>',
        css:'body { color: blue; }',json:'{"a": 1}',xml:'<tag x="v"/>',md:'# Heading',sql:'SELECT name FROM t;'};
      return Object.entries(hosts).map(([language,text]) => {
        const host = document.createElement('div');
        document.body.append(host);
        const editor = window.XJCodeMirror.mount(host,{language,text},()=>{},IDEState.preferences());
        try {
          return {language,styled:!!host.querySelector('.cm-line span[class]'),exact:editor.getText()===text};
        } finally { editor.destroy(); host.remove(); }
      });
    })()`);
    assert.equal(parsers.length,10);
    for (const parser of parsers) assert.ok(parser.styled && parser.exact, JSON.stringify(parser));
    pass('ten-official-language-parsers',parsers.map(item=>item.language));

    const zoom = await c.evalJS(`(() => {
      const editor = ${view}, rect = editor.contentDOM.getBoundingClientRect();
      window.xjZoomTestView = editor;
      return {x:Math.max(105,rect.left + 110),y:rect.top + 100,
        font:parseFloat(getComputedStyle(editor.contentDOM).fontSize), text:editor.state.doc.toString()};
    })()`);
    const points = gap => [{x:zoom.x-gap,y:zoom.y,id:0},{x:zoom.x+gap,y:zoom.y,id:1}];
    await c.call('Input.dispatchTouchEvent', {type:'touchStart',touchPoints:points(30)});
    await c.call('Input.dispatchTouchEvent', {type:'touchMove',touchPoints:points(44)});
    await c.until('parseFloat(getComputedStyle(' + view + '.contentDOM).fontSize)>' + zoom.font);
    await c.call('Input.dispatchTouchEvent', {type:'touchEnd',touchPoints:[]});
    assert.ok(await c.evalJS('window.xjZoomTestView===' + view));
    assert.equal(await c.evalJS(view + '.state.doc.toString()'),zoom.text);
    pass('pinch-keeps-editor-and-text');

    await c.evalJS('applyTheme(true)');
    await c.until('getComputedStyle(' + view + '.dom).backgroundColor==="rgb(0, 0, 0)"');
    device.screenshot('cm6-dark.png');
    await c.evalJS('applyTheme(false)');
    await c.until('getComputedStyle(' + view + '.dom).backgroundColor==="rgb(255, 255, 255)"');
    assert.equal(await c.evalJS(view + '.state.doc.toString()'),zoom.text);
    pass('black-and-white-theme');

    await openFile(c,'src/other.py');
    assert.match(await c.evalJS(view + '.state.doc.toString()'),/def today/);
    await click('[data-tab-open="main.js"]');
    await c.until(view + '.state.doc.toString()===' + js(zoom.text));
    await c.evalJS(view + '.dispatch({selection:{anchor:2,head:5}})');
    await device.wait(400);
    pass('tab-draft-round-trip');

    await c.evalJS(view + '.dispatch({changes:{from:0,to:' + view + '.state.doc.length,insert:"const v = ;\\n"}})');
    await click('[data-ide=run]');
    await c.until('!!document.querySelector(".cm-lintRange-error,.cm-lint-marker-error")', 45000);
    pass('runner-diagnostics-in-editor');
  } finally { c.close(); }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
