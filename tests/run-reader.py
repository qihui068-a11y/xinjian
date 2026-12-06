"""Exercise the Android reader UI with a local page and a controlled native bridge."""
import base64
import json
import os
from pathlib import Path
import re
import shutil
from io import BytesIO
from zipfile import ZIP_DEFLATED, ZipFile

from playwright.sync_api import expect, sync_playwright

ROOT = Path(__file__).resolve().parents[1] / 'modified/assets/www'


def encoded(data):
    return base64.b64encode(data).decode('ascii')


def mobile_page(browser):
    page = browser.new_page(viewport={'width': 390, 'height': 844},
                            is_mobile=True, has_touch=True, reduced_motion='reduce')
    text = '第一章 开始\n' + '信笺阅读 正文段落，包含足够的文字用于分页和恢复。\n' * 290 + \
           '第二章 归来\n把位置记在这里。\n'
    png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jgxsAAAAASUVORK5CYII='
    files = {
        '长篇.TXT': encoded(text.encode('utf-8-sig')),
        'UTF16LE.txt': encoded('第一章 夜色\n小行星。'.encode('utf-16')),
        'UTF16BE.TXT': encoded(b'\xfe\xff' + '新内容。'.encode('utf-16-be')),
        '古书.txt': encoded('第一章 出发\n编码选择。'.encode('gb18030')),
        '空.txt': '',
        '损坏.txt': encoded(b'\xff\xff\xff'),
        '惊喜.EPUB': 'UEs=',
        '旧目录.epub': 'UEs=',
        '缺目录.epub': 'UEs=',
        '损坏.epub': 'QkFE',
        'sample.py': encoded(b'print("preserved")'),
        'paper.pdf': 'UEs=',
    }
    chapter1 = '''<html xmlns="http://www.w3.org/1999/xhtml"><body>
    <h1 id="one">第一章</h1><p>第一章正文</p><script>window.readerInjected = true</script>
    <style>body{display:none}</style><p onclick="window.readerInjected=true">安全正文</p>
    <img src="local.png" alt="本地图"/><img src="https://remote.invalid/image" alt="外部图"/>
    <img src="../../../forbidden.png" alt="离开压缩包"/><iframe src="https://remote.invalid/iframe"/>
    <a href="chapter2.xhtml#two">去第二章</a></body></html>'''
    chapter2 = '<html xmlns="http://www.w3.org/1999/xhtml"><body><h1 id="two">第二章正文</h1></body></html>'
    package = '''<package xmlns="http://www.idpf.org/2007/opf" xmlns:dc="http://purl.org/dc/elements/1.1/">
    <metadata><dc:title>信笺故事</dc:title><dc:creator>原创示例</dc:creator></metadata><manifest>
    <item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
    <item id="first" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
    <item id="second" href="chapter2.xhtml" media-type="application/xhtml+xml"/>
    <item id="pic" href="local.png" media-type="image/png"/>
    <item id="ncx" href="old.ncx" media-type="application/x-dtbncx+xml"/>
    </manifest><spine toc="ncx"><itemref idref="first"/><itemref idref="second"/></spine></package>'''
    archive = {
        'META-INF/container.xml': '<container><rootfiles><rootfile full-path="OPS/book.opf"/></rootfiles></container>',
        'OPS/book.opf': package,
        'OPS/nav.xhtml': '''<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
        <body><nav epub:type="toc"><ol><li><a href="chapter1.xhtml#one">故事开头</a></li>
        <li><a href="chapter2.xhtml#two">故事尾声</a></li></ol></nav></body></html>''',
        'OPS/old.ncx': '''<ncx><navMap><navPoint><navLabel><text>旧版目录项</text></navLabel>
        <content src="chapter2.xhtml#two"/></navPoint></navMap></ncx>''',
        'OPS/chapter1.xhtml': '<?xml-stylesheet href="https://remote.invalid/style"?>' + chapter1,
        'OPS/chapter2.xhtml': chapter2,
    }
    archive = {name: encoded(source.encode('utf-8')) for name, source in archive.items()}
    archive['OPS/local.png'] = png

    page.add_init_script('''(() => {
      const files = new Map(Object.entries(''' + json.dumps(files) + '''));
      files.set('超长.txt', btoa('x'.repeat(262143) + String.fromCharCode(228, 184, 173) + 'y'.repeat(300000)));
      const archive = ''' + json.dumps(archive) + ''';
      const pending = new Map();
      localStorage.setItem('xj:anim', 'off');
      window.readerExports = [];
      window.readerChunks = [];
      window.readerCancelled = [];
      window.readerActions = [];
      window.XinJianActions = {
        ready() { readerActions.push(['ready']); },
        reading(brightness, volume) { readerActions.push(['reading', brightness, volume]); },
        endReader() { readerActions.push(['endReader']); },
        openQQ() { readerActions.push(['qq']); __xjQQOpened(false); },
        saveQQImage() { readerActions.push(['qr']); __xjQQSaved(true); }
      };
      window.XinJianBridge = {
        list: () => JSON.stringify([...files].map(([name, bytes]) => ({
          name, size: atob(bytes).length, mtime: 0
        }))),
        exists: name => files.has(name),
        read: name => new TextDecoder().decode(Uint8Array.from(atob(files.get(name)), c => c.charCodeAt(0))),
        create(name, text) {
          if (files.has(name)) return false;
          files.set(name, btoa(String.fromCharCode(...new TextEncoder().encode(text))));
          return true;
        },
        rename(from, to) {
          if (files.has(to) || !files.has(from)) return false;
          files.set(to, files.get(from));
          files.delete(from);
          return true;
        },
        remove: name => files.delete(name),
        bookSize: name => files.has(name) ? atob(files.get(name)).length : -1,
        bookChunk(name, start, size) {
          readerChunks.push([name, start, size]);
          return btoa(atob(files.get(name)).slice(start, start + size));
        },
        bookArchive: name => !name.startsWith('损坏'),
        bookEntry(name, path) {
          if (name.startsWith('旧目录') && path.endsWith('nav.xhtml')) return null;
          if (name.startsWith('缺目录') && (path.endsWith('nav.xhtml') || path.endsWith('old.ncx'))) return null;
          return archive[path] || null;
        },
        bookBegin(name) {
          if (files.has(name)) return null;
          pending.set(name, '');
          return name;
        },
        bookAppend(name, token, offset, value) {
          if (name === '失败.EPUB' || pending.get(token).length !== offset) return false;
          pending.set(token, pending.get(token) + atob(value));
          return true;
        },
        bookFinish(name, token, size) {
          if (pending.get(token).length !== size) return false;
          files.set(name, btoa(pending.get(token)));
          pending.delete(token);
          return true;
        },
        bookCancel(name, token) {
          pending.delete(token);
          readerCancelled.push(name);
        },
        bookExport(name) {
          readerExports.push([name, files.get(name)]);
          return true;
        },
        theme() {}, insets() { return ''; }
      };
    })()''')
    fetches = []

    def route(request):
        url = request.request.url
        if url.startswith('https://xj.test/'):
            request.fulfill(path=ROOT / url.removeprefix('https://xj.test/'))
        else:
            fetches.append(url)
            request.abort()

    page.route('**/*', route)
    page.goto('https://xj.test/index.html')
    page.get_by_role('button', name='书架', exact=True).click()
    return page, fetches


def show_chrome(page):
    reader = page.locator('.reader-view')
    if reader.get_attribute('data-chrome') == 'closed':
        reader.locator('.reader-scroll').press('Enter')
    expect(reader).to_have_attribute('data-chrome', 'open')


def choose(page, topic, value):
    show_chrome(page)
    typography = topic in ('字号', '行距', '字体')
    name = '字号' if typography else '阅读设置'
    page.get_by_role('button', name='字号' if typography else '设置', exact=True).click()
    panel = page.get_by_role('dialog', name=name, exact=True)
    if topic in ('字号', '行距'):
        field = panel.locator('[data-pref=' + ('size' if topic == '字号' else 'line') + ']')
        field.evaluate("(el, value) => { el.value = value; el.dispatchEvent(new Event('input', {bubbles: true})); }",
                       value)
    else:
        if topic == '阅读模式':
            value += '阅读'
        panel.get_by_role('group', name=topic, exact=True).get_by_role('button', name=value, exact=True).click()
    panel.get_by_role('button', name='关闭', exact=True).click()
    page.locator('.reader-type-sheet' if typography else '.reader-settings-sheet').wait_for(state='detached')


def options(page, label):
    show_chrome(page)
    page.get_by_role('button', name='设置', exact=True).click()
    page.get_by_role('dialog', name='阅读设置').get_by_role('button', name=label, exact=True).click()


def open_file(page, name):
    page.locator('#grid').locator('[data-name=' + json.dumps(name, ensure_ascii=False) + ']').click()


def close_reader(page):
    show_chrome(page)
    page.get_by_role('button', name='返回', exact=True).click()
    expect(page.locator('#shelfSearch')).to_be_visible()


def test_text(page):
    body = page.locator('.reader-content')
    open_file(page, '长篇.TXT')
    expect(body).to_contain_text('第一章 开始')
    expect(page.locator('.reader-view')).to_have_attribute('data-chrome', 'closed')
    show_chrome(page)
    centers = page.locator('.reader-bar > button').evaluate_all(
        'buttons => buttons.map(button => { const box = button.getBoundingClientRect(); return box.y + box.height / 2; })'
    )
    assert max(centers) - min(centers) <= 1
    assert len(body.text_content()) <= 12000
    expect(page.locator('.reader-progress')).to_contain_text('章')
    scroll = page.locator('.reader-scroll')
    bar = page.locator('.reader-bar')
    footer = page.locator('.reader-controls')
    visible_height = scroll.evaluate('(el) => el.clientHeight')
    scroll.evaluate('''el => {
      el.dispatchEvent(new WheelEvent('wheel'));
      el.scrollTop = el.scrollHeight;
    }''')
    end = scroll.evaluate('(el) => el.scrollTop')
    scroll.tap()
    expect(bar).to_be_hidden()
    expect(footer).to_be_hidden()
    assert scroll.evaluate('(el) => el.clientHeight') == visible_height
    assert scroll.evaluate('(el) => el.scrollTop') == end
    scroll.tap()
    expect(bar).to_be_visible()
    expect(footer).to_be_visible()
    assert scroll.evaluate('(el) => el.clientHeight') == visible_height
    assert scroll.evaluate('(el) => el.scrollTop') == end
    scroll.evaluate("(el) => { el.dispatchEvent(new WheelEvent('wheel')); el.scrollTop = 0; }")
    choose(page, '字号', '24')
    expect(body).to_have_css('font-size', '24px')
    choose(page, '行距', '2.05')
    expect(body).to_have_css('line-height', '49.2px')
    choose(page, '阅读主题', '暖纸')
    expect(page.locator('.reader-view')).to_have_css('background-color', 'rgb(246, 237, 220)')
    choose(page, '阅读主题', '纯黑')
    expect(page.locator('.reader-view')).to_have_css('background-color', 'rgb(0, 0, 0)')
    choose(page, '阅读模式', '分页')
    scroll.press('ArrowRight')
    page.wait_for_function("document.querySelector('.reader-scroll').scrollLeft > 0")
    before = scroll.evaluate('(el) => el.scrollLeft')
    scroll.tap()
    expect(bar).to_be_hidden()
    expect(footer).to_be_hidden()
    assert scroll.evaluate('(el) => el.scrollTop') == 0
    assert scroll.evaluate('(el) => el.scrollLeft') == before
    before = scroll.evaluate('(el) => el.scrollLeft')
    scroll.tap(position={'x': 350, 'y': 245})
    assert scroll.evaluate('(el) => el.scrollLeft') > before
    expect(bar).to_be_hidden()
    before = scroll.evaluate('(el) => el.scrollLeft')
    cdp = page.context.new_cdp_session(page)
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchStart', 'touchPoints': [{'x': 290, 'y': 260}]})
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchMove', 'touchPoints': [{'x': 125, 'y': 260}]})
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchEnd', 'touchPoints': []})
    assert scroll.evaluate('(el) => el.scrollLeft') > before
    expect(footer).to_be_hidden()
    scroll.press('Enter')
    expect(bar).to_be_visible()
    expect(footer).to_be_visible()
    options(page, '添加书签')
    expect(page.locator('.toast')).to_contain_text('已添加书签')
    page.get_by_role('button', name='目录', exact=True).click()
    page.get_by_role('dialog', name='目录').get_by_role('button', name='第二章 归来').click()
    expect(body).to_contain_text('把位置记在这里')
    options(page, '书签')
    page.get_by_role('dialog', name='书签').get_by_role('button', name=re.compile('第一章')).click()
    page.get_by_role('button', name='跳转到书签', exact=True).click()
    expect(body).to_contain_text('第一章')
    assert scroll.evaluate('(el) => el.scrollLeft') > 0
    saved = scroll.evaluate('(el) => el.scrollLeft')
    close_reader(page)
    expect(page.locator('.shelf-reading')).to_contain_text('长篇.TXT')
    page.locator('.shelf-reading').get_by_role('button', name=re.compile('长篇')).click()
    expect(body).to_contain_text('第一章')
    assert abs(scroll.evaluate('(el) => el.scrollLeft') - saved) < 4
    options(page, '书签')
    page.get_by_role('dialog', name='书签').get_by_role('button', name=re.compile('第一章')).click()
    page.get_by_role('button', name='删除书签', exact=True).click()
    assert page.evaluate("Books.record('长篇.TXT').bookmarks.length") == 0
    close_reader(page)
    page.locator('.shelf-reading').get_by_role('button', name='清理', exact=True).click()
    expect(page.locator('.shelf-reading')).to_be_hidden()
    print('PASS TXT, center taps/keyboard, hidden controls, paging, bookmarks and restore')

    for name, content in [('UTF16LE.txt', '小行星'), ('UTF16BE.TXT', '新内容。')]:
        open_file(page, name)
        expect(body).to_contain_text(content)
        close_reader(page)
    open_file(page, '古书.txt')
    expect(page.locator('.reader-status')).to_contain_text('更换编码')
    choose(page, '文件编码', 'GBK / GB18030')
    expect(body).to_contain_text('编码选择')
    close_reader(page)
    open_file(page, '空.txt')
    expect(page.locator('.reader-status')).to_contain_text('没有正文')
    close_reader(page)
    open_file(page, '损坏.txt')
    expect(page.locator('.reader-status')).to_contain_text('更换编码')
    close_reader(page)
    long = page.evaluate("""async () => {
      const book = await Books.textBook('超长.txt', 'auto', () => true);
      const indexed = readerChunks.filter(chunk => chunk[0] === '超长.txt').length;
      const middle = book.sections.findIndex(section => section.offset <= 262143 && section.offset + section.length > 262143);
      const section = book.sections[middle];
      return {
        clean: book.text(middle).includes('中'),
        indexed,
        chunks: readerChunks.filter(chunk => chunk[0] === '超长.txt').length,
        lengths: book.sections.map(section => section.length),
        compact: !Object.keys(section).includes('text')
      };
    }""")
    assert long['clean'] and long['compact'] and long['indexed'] == 3 and long['chunks'] <= 5
    assert max(long['lengths']) <= 12000
    print('PASS UTF-8 BOM, UTF-16 LE/BE, manual GB18030, empty, invalid and multi-chunk TXT')


def test_epub(page, fetches):
    body = page.locator('.reader-content')
    open_file(page, '惊喜.EPUB')
    expect(page.locator('.reader-book-title')).to_contain_text('信笺故事')
    expect(page.locator('.reader-book-title')).to_contain_text('原创示例')
    show_chrome(page)
    expect(body).to_contain_text('第一章正文')
    expect(body.locator('img')).to_have_count(1)
    expect(body.locator('img')).to_have_attribute('src', re.compile('^blob:'))
    page.wait_for_function("document.querySelector('.reader-content img').naturalWidth === 1")
    expect(body.locator('script,style,iframe,[onclick]')).to_have_count(0)
    assert not fetches and not page.evaluate('Boolean(window.readerInjected)')
    page.get_by_role('button', name='目录', exact=True).click()
    page.get_by_role('dialog', name='目录').get_by_role('button', name='故事尾声').click()
    expect(body).to_contain_text('第二章正文')
    close_reader(page)
    open_file(page, '惊喜.EPUB')
    expect(body).to_contain_text('第二章正文')
    close_reader(page)
    open_file(page, '旧目录.epub')
    expect(body).to_contain_text('第一章正文')
    show_chrome(page)
    page.get_by_role('button', name='目录', exact=True).click()
    page.get_by_role('dialog', name='目录').get_by_role('button', name='旧版目录项').click()
    expect(body).to_contain_text('第二章正文')
    close_reader(page)
    open_file(page, '缺目录.epub')
    expect(body).to_contain_text('第一章正文')
    show_chrome(page)
    page.get_by_role('button', name='目录', exact=True).click()
    page.get_by_role('dialog', name='目录').get_by_role('button', name='第 2 章').click()
    expect(body).to_contain_text('第二章正文')
    close_reader(page)
    open_file(page, '损坏.epub')
    expect(page.locator('.reader-status')).to_contain_text('EPUB 已损坏')
    close_reader(page)
    assert not fetches
    print('PASS EPUB metadata, chapters, nav/NCX fallback, local image and inert markup')


def long_epub(use_nav):
    parts = {'META-INF/container.xml': '<container><rootfiles><rootfile full-path="book.opf"/></rootfiles></container>'}
    paths = {'cover': 'cover.xhtml'}
    points = [('封面', 'cover.xhtml')]
    def html(body):
        return '<html xmlns="http://www.w3.org/1999/xhtml"><body>' + body + '</body></html>'
    parts['cover.xhtml'] = html('<h1>封面</h1>')
    for number in range(1, 1501):
        key = 'chapter' + str(number)
        path = key + '.xhtml'
        title = f'第{number}章 长篇样本'
        if number == 1245:
            parts['chapter1244.xhtml'] = parts['chapter1244.xhtml'].replace(
                '</body>', '<h1 id="chapter1245">第1245章</h1><p>第二个锚点正文</p></body>')
            points.append(('第一千二百四十五章 多锚点', 'chapter1244.xhtml#chapter1245'))
        else:
            paths[key] = path
            extra = '<p>正文段落</p>' * 160 if number == 1244 else ''
            parts[path] = html(f'<h1 id="{key}">{title}</h1>' + extra)
            if number != 1246:
                points.append((title, path + '#' + key))
    points.append(points[-1])
    manifest = ''.join(f'<item id="{key}" href="{path}" media-type="application/xhtml+xml"/>' for key,path in paths.items())
    toc = '<item id="toc" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>' if use_nav else \
        '<item id="toc" href="index.ncx" media-type="application/x-dtbncx+xml"/>'
    spine = ''.join(f'<itemref idref="{key}"/>' for key in paths)
    parts['book.opf'] = '<package><metadata><title>千五目录</title></metadata><manifest>' + manifest + toc + \
        '</manifest><spine toc="toc">' + spine + '</spine></package>'
    if use_nav:
        parts['nav.xhtml'] = html('<nav><ol>' + ''.join(f'<li><a href="{href}">{title}</a></li>' for title,href in points) + '</ol></nav>')
    else:
        parts['index.ncx'] = '<ncx><navMap>' + ''.join(
            f'<navPoint><navLabel><text>{title}</text></navLabel><content src="{href}"/></navPoint>' for title,href in points) + '</navMap></ncx>'
    output = BytesIO()
    with ZipFile(output, 'w', ZIP_DEFLATED) as archive:
        for path, value in parts.items():
            archive.writestr(path,value.encode())
    return output.getvalue()


def test_large_toc(page):
    for use_nav in (True, False):
        name = '长目录-NAV.epub' if use_nav else '长目录-NCX.epub'
        data = long_epub(use_nav)
        with ZipFile(BytesIO(data)) as archive:
            entries = {path: encoded(archive.read(path)) for path in archive.namelist()}
        page.evaluate('''([name, entries, size]) => {
          const oldEntry = XinJianBridge.bookEntry, oldSize = XinJianBridge.bookSize;
          XinJianBridge.bookEntry = (book, path, mime) => book === name ? entries[path] || null : oldEntry(book, path, mime);
          XinJianBridge.bookSize = book => book === name ? size : oldSize(book);
          Books.save(name, {index:1243,path:"chapter1243.xhtml",fraction:0});
          Nav.go('reader', {name});
        }''', [name, entries, len(data)])
        body = page.locator('.reader-content')
        expect(body).to_contain_text('第1243章')
        show_chrome(page)
        page.get_by_role('button', name='目录', exact=True).click()
        panel = page.get_by_role('dialog', name='目录')
        expect(panel.locator('.reader-toc-book')).to_contain_text('1501')
        expect(panel.locator('[aria-current=true]')).to_contain_text('第1243章')
        assert panel.locator('.reader-toc-item').count() < 50
        search = panel.get_by_role('searchbox')
        search.fill('1245')
        expect(panel.locator('.reader-toc-item')).to_have_count(1)
        expect(panel.locator('.reader-toc-item')).to_contain_text('第一千二百四十五章')
        search.fill('一千二百四十五')
        panel.locator('.reader-toc-item').click()
        expect(body).to_contain_text('第二个锚点正文')
        expect(page.locator('.reader-chapter-name')).to_contain_text('第一千二百四十五章')
        page.locator('[data-act=chapterPrev]').click()
        expect(page.locator('.reader-chapter-name')).to_contain_text('第1244章')
        page.locator('[data-act=chapterNext]').click()
        expect(page.locator('.reader-chapter-name')).to_contain_text('第一千二百四十五章')
        page.get_by_role('button', name='目录', exact=True).click()
        expect(panel.locator('[aria-current=true]')).to_contain_text('第一千二百四十五章')
        search.fill('封面')
        expect(panel.locator('[aria-current=true]')).to_have_count(0)
        search.fill('')
        expect(panel.locator('[aria-current=true]')).to_contain_text('第一千二百四十五章')
        search.fill('1246')
        expect(panel.locator('.reader-toc-item')).to_contain_text('第 1246 章')
        panel.locator('.reader-toc-item').click()
        expect(body).to_contain_text('第1246章')
        close_reader(page)
        print('PASS 1500 EPUB chapters with', 'NAV' if use_nav else 'NCX', 'search, multiple anchors, spine fallback and legacy location')


def test_reader_093(page):
    text = page.locator('.reader-content')
    scroll = page.locator('.reader-scroll')
    page.evaluate("""() => {
      Books.saveSettings(Object.assign(Books.settings(), { mode: 'scroll' }));
      Books.save('长篇.TXT', { index: 0, fraction: .24, textOffset: null,
        bookmarks: [{ index: 0, fraction: .12, title: '旧版书签' }] });
    }""")
    open_file(page, '长篇.TXT')
    expect(text).to_contain_text('信笺阅读')
    assert scroll.evaluate('el => el.scrollTop > 0')
    assert page.evaluate("Books.record('长篇.TXT').bookmarks[0].title") == '旧版书签'
    offset = page.evaluate("ReaderTools.visible(document.querySelector('.reader-content'), document.querySelector('.reader-scroll'))")
    assert offset > 0
    choose(page, '字号', '29')
    saved_offset = page.evaluate("Books.record('长篇.TXT').textOffset")
    assert abs(saved_offset - offset) <= 32, (saved_offset, offset)
    offset = saved_offset
    shown = """offset => {
      const text = document.querySelector('.reader-content'), scroll = document.querySelector('.reader-scroll');
      const range = ReaderTools.range(text, offset, offset + 1), box = scroll.getBoundingClientRect();
      return range.getBoundingClientRect().top >= box.top - 1 && range.getBoundingClientRect().top < box.top + 150;
    }"""
    assert page.evaluate(shown, offset)
    page.set_viewport_size({'width': 700, 'height': 420})
    page.wait_for_function(shown, arg=offset)
    page.set_viewport_size({'width': 390, 'height': 844})
    page.wait_for_function(shown, arg=offset)

    show_chrome(page)
    page.get_by_role('button', name='设置', exact=True).click()
    settings = page.get_by_role('dialog', name='阅读设置')
    settings.get_by_label('亮度跟随系统').uncheck()
    settings.locator('[data-pref=brightness]').evaluate("""el => {
      el.value = 37; el.dispatchEvent(new Event('input', { bubbles: true }));
    }""")
    assert page.evaluate("readerActions.some(action => action[0] === 'reading' && action[1] === 37)")
    settings.get_by_role('button', name='恢复默认设置').click()
    assert page.evaluate("readerActions.filter(action => action[0] === 'reading').at(-1)[1]") == -1
    expect(text).to_have_css('font-size', '18px')
    settings.get_by_role('button', name='关闭', exact=True).click()

    options(page, '全书搜索')
    search = page.get_by_role('dialog', name='全书搜索')
    search.get_by_label('搜索关键词').fill('把位置记在这里')
    search.get_by_role('button', name='搜索', exact=True).click()
    result = search.locator('[data-hit]')
    expect(result.locator('mark')).to_have_text('把位置记在这里')
    result.click()
    expect(text.locator('[data-reader-mark=search]')).to_have_text('把位置记在这里')
    expect(text).to_contain_text('第二章 归来')
    page.get_by_role('button', name='关闭搜索结果').click()
    expect(text.locator('[data-reader-mark=search]')).to_have_count(0)

    def select_quote():
        text.evaluate("""node => {
          const start = node.textContent.indexOf('把位置记在这里');
          getSelection().removeAllRanges();
          getSelection().addRange(ReaderTools.range(node, start, start + 7));
        }""")

    select_quote()
    page.get_by_role('button', name='划线', exact=True).click()
    expect(text.locator('[data-reader-mark=note]')).to_have_text('把位置记在这里')
    select_quote()
    page.get_by_role('button', name='添加笔记', exact=True).click()
    note = page.get_by_role('dialog', name='添加阅读笔记')
    note.get_by_role('textbox').fill('继续记录')
    note.get_by_role('button', name='确定', exact=True).click()
    select_quote()
    page.get_by_role('button', name='摘录', exact=True).click()
    assert page.evaluate("Books.record('长篇.TXT').annotations.length") == 3
    choose(page, '字号', '32')
    expect(text.locator('[data-reader-mark=note]')).to_have_text('把位置记在这里')
    close_reader(page)
    assert page.evaluate("readerActions.at(-1)[0]") == 'endReader'
    open_file(page, '长篇.TXT')
    expect(text.locator('[data-reader-mark=note]')).to_have_text('把位置记在这里')
    options(page, '阅读笔记')
    notes = page.get_by_role('dialog', name='阅读笔记')
    expect(notes).to_contain_text('继续记录')
    notes.locator('[data-note-edit="1"]').click()
    edit = page.get_by_role('dialog', name='编辑阅读笔记')
    edit.get_by_role('textbox').fill('已修订')
    edit.get_by_role('button', name='确定', exact=True).click()
    expect(notes).to_contain_text('已修订')
    notes.locator('[data-note-delete="0"]').click()
    page.get_by_role('alertdialog').get_by_role('button', name='删除', exact=True).click()
    expect(notes.locator('[data-note-jump]')).to_have_count(2)
    notes.locator('[data-note-jump]').first.click()
    expect(text).to_contain_text('把位置记在这里')
    assert page.evaluate("Books.stats('长篇.TXT').total") > 0
    close_reader(page)

    open_file(page, '惊喜.EPUB')
    expect(text).to_contain_text('第二章正文')
    choose(page, '阅读模式', '分页')
    choose(page, '翻页效果', '无动画')
    for _ in range(3):
        page.get_by_role('button', name='上一章').click()
        expect(text).to_contain_text('安全正文')
        page.get_by_role('button', name='下一章').click()
        expect(text).to_contain_text('第二章正文')
    options(page, '全书搜索')
    search.get_by_label('搜索关键词').fill('正文')
    search.get_by_role('button', name='搜索', exact=True).click()
    expect(search.locator('[data-hit]')).to_have_count(3)
    search.locator('[data-hit]').first.click()
    expect(text).to_contain_text('安全正文')
    page.get_by_role('button', name='下一个搜索结果').click()
    expect(text.locator('[data-reader-mark=search]')).to_have_text('正文')
    page.get_by_role('button', name='下一个搜索结果').click()
    expect(text).to_contain_text('第二章正文')
    page.get_by_role('button', name='上一个搜索结果').click()
    expect(text).to_contain_text('安全正文')
    close_reader(page)
    search_cancelled = page.evaluate("""async () => {
      let calls = 0, active = true;
      const book = { sections: new Array(1000), text: () => { calls++; return 'needle here'; } };
      const task = ReaderTools.search(book, 'needle', () => active);
      setTimeout(() => { active = false; }, 0);
      const found = await task;
      return calls > 0 && calls < 1000 && found.total === calls;
    }""")
    assert search_cancelled
    print('PASS legacy progress, font reflow, orientation, brightness bridge, search/navigation/cancellation, annotations and reading time')


def test_community(page):
    page.context.grant_permissions(['clipboard-read', 'clipboard-write'], origin='https://xj.test')
    page.get_by_role('button', name='小家', exact=True).click()
    assert page.locator('[data-act=officialQQ]').evaluate(
        "row => row.previousElementSibling.dataset.act === 'about' && row.nextElementSibling.dataset.act === 'partners'")
    page.locator('[data-act=officialQQ]').click()
    panel = page.get_by_role('dialog', name='官方QQ群')
    expect(panel).to_contain_text('1104441634')
    expect(panel).to_contain_text('信笺 官方直营旗舰群')
    page.wait_for_function("document.querySelector('.qq-qr img').naturalWidth === 720")
    for dark in (False, True):
        page.evaluate("dark => applyTheme(dark)", dark)
        expect(panel.locator('.qq-qr')).to_have_css('background-color', 'rgb(250, 250, 250)')
    panel.get_by_role('button', name='复制群号').click()
    expect(page.locator('.toast')).to_contain_text('已复制群号')
    assert page.evaluate('navigator.clipboard.readText()') == '1104441634'
    panel.get_by_role('button', name='保存二维码').click()
    expect(page.locator('.toast')).to_contain_text('二维码已保存')
    panel.get_by_role('button', name='前往 QQ').click()
    expect(page.locator('.toast')).to_contain_text('无法打开 QQ')
    page.evaluate('__xjBack()')
    expect(panel).to_have_count(0)
    page.get_by_role('button', name='书架', exact=True).click()
    page.evaluate('__xjExternalHome()')
    assert page.evaluate("Nav.stack.at(-1).name") == 'home'
    page.get_by_role('button', name='书架', exact=True).click()
    print('PASS community placement, both themes, copying, saving, QQ fallback and external route')


def test_live_settings(page):
    page.evaluate("""() => {
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', theme: 'warm' }));
      Books.save('长篇.TXT', { index:0, fraction:0, textOffset:0, anchor:'' });
    }""")
    open_file(page, '长篇.TXT')
    text = page.locator('.reader-content')
    expect(text).to_contain_text('信笺阅读')
    show_chrome(page)
    page.get_by_role('button', name='字号', exact=True).click()
    typography = page.get_by_role('dialog', name='字号', exact=True)
    typography.get_by_role('group', name='字体', exact=True).get_by_role('button', name='衬线', exact=True).click()
    expect(text).to_have_css('font-family', 'serif')
    controls = {'tracking': '.75', 'line': '1.9', 'paragraph': '1.1', 'margin': '31'}
    for key, value in controls.items():
        typography.locator('[data-pref=' + key + ']').evaluate(
            "(el,value)=>{el.value=value;el.dispatchEvent(new Event('input',{bubbles:true}));}", value)
    typography.get_by_label('首行缩进', exact=True).check()
    expect(text).to_have_css('letter-spacing', '0.75px')
    expect(text).to_have_css('line-height', '34.2px')
    expect(text.locator('p').nth(1)).to_have_css('text-indent', '36px')
    expect(text.locator('p').nth(1)).to_have_css('margin-bottom', '19.8px')
    expect(page.locator('.reader-frame')).to_have_css('padding-left', '31px')
    font = os.environ.get('XJ_TEST_FONT')
    if font:
        typography.locator('[data-font-file]').set_input_files(font)
        expect(text).to_have_css('font-family', 'XjReaderLocal, sans-serif')
    typography.get_by_role('button', name='恢复默认排版', exact=True).click()
    expect(text).to_have_css('font-size', '18px')
    expect(text).to_have_css('letter-spacing', re.compile(r'^(?:normal|0px)$'))
    expect(page.locator('.reader-frame')).to_have_css('padding-left', '20px')
    typography.get_by_role('button', name='关闭', exact=True).click()

    def general():
        page.get_by_role('button', name='设置', exact=True).click()
        return page.get_by_role('dialog', name='阅读设置')

    panel = general()
    panel.get_by_label('音量键翻页', exact=True).check()
    panel.get_by_label('自动滚动', exact=True).check()
    panel.locator('[data-pref=speed]').evaluate(
        "(el)=>{el.value=80;el.dispatchEvent(new Event('input',{bubbles:true}));}")
    panel.get_by_role('button', name='关闭', exact=True).click()
    page.wait_for_function("document.querySelector('.reader-scroll').scrollTop > 8")
    panel = general()
    panel.get_by_role('button', name='暂停自动阅读', exact=True).click()
    panel.get_by_role('button', name='关闭', exact=True).click()
    offset = page.locator('.reader-scroll').evaluate('el => el.scrollTop')
    page.wait_for_timeout(350)
    assert page.locator('.reader-scroll').evaluate('el => el.scrollTop') == offset
    panel = general()
    panel.get_by_role('button', name='恢复自动阅读', exact=True).click()
    panel.get_by_role('button', name='关闭', exact=True).click()
    page.wait_for_function("offset => document.querySelector('.reader-scroll').scrollTop > offset", arg=offset)
    assert page.evaluate("readerActions.some(action => action[0] === 'reading' && action[2] === true)")
    close_reader(page)
    print('PASS live typography, font, indentation, isolated reset, auto-read speed/pause/resume and volume opt-in')


def test_gestures_and_large_text(page):
    page.emulate_media(reduced_motion='no-preference')
    page.evaluate("""() => {
      Anim.setEnabled(true);
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', effect: 'curl' }));
      Books.save('长篇.TXT', { index: 0, fraction: 0, anchor: '', textOffset: 0 });
    }""")
    open_file(page, '长篇.TXT')
    expect(page.locator('.reader-content')).to_contain_text('信笺阅读')
    cdp = page.context.new_cdp_session(page)

    def touch(kind, x=None):
        cdp.send('Input.dispatchTouchEvent', {
            'type': kind,
            'touchPoints': [] if x is None else [{'x': x, 'y': 275}],
        })

    touch('touchStart', 290)
    touch('touchMove', 270)
    page.wait_for_function("document.querySelector('.reader-turn-sheet')?.style.transform.includes('rotateY')")
    touch('touchEnd')
    page.wait_for_function("!document.querySelector('.reader-turn')")
    assert page.locator('.reader-scroll').evaluate('el => el.scrollLeft') == 0

    touch('touchStart', 290)
    touch('touchMove', 125)
    page.wait_for_function("document.querySelector('.reader-turn-sheet')?.style.transform.includes('rotateY')")
    if os.environ.get('XJ_READER_SHOT'):
        page.screenshot(path=os.environ['XJ_READER_SHOT'])
    touch('touchEnd')
    page.wait_for_function("!document.querySelector('.reader-turn')")
    page.wait_for_function("document.querySelector('.reader-scroll').scrollLeft > 0")

    touch('touchStart', 120)
    touch('touchMove', 310)
    page.wait_for_function("document.querySelector('.reader-turn-sheet')?.style.transform.includes('rotateY')")
    touch('touchEnd')
    page.wait_for_function("!document.querySelector('.reader-turn')")
    page.wait_for_function("document.querySelector('.reader-scroll').scrollLeft === 0")

    touch('touchStart', 120)
    touch('touchMove', 310)
    assert page.locator('.reader-turn').count() == 0
    touch('touchEnd')
    assert page.locator('.reader-scroll').evaluate('el => el.scrollLeft') == 0

    choose(page, '翻页效果', '平滑滑动')
    touch('touchStart', 290)
    touch('touchMove', 235)
    page.wait_for_function("document.querySelector('.reader-turn-sheet')?.style.transform.startsWith('translateX')")
    touch('touchEnd')
    page.wait_for_function("!document.querySelector('.reader-turn')")
    page.emulate_media(reduced_motion='reduce')
    page.wait_for_function("!Anim.enabled()")
    touch('touchStart', 290)
    touch('touchMove', 125)
    assert page.locator('.reader-turn').count() == 0
    touch('touchEnd')
    page.evaluate("""() => {
      Object.defineProperty(document, 'hidden', { configurable: true, value: true });
      document.dispatchEvent(new Event('visibilitychange'));
    }""")
    paused = page.evaluate("Books.stats('长篇.TXT').total")
    page.wait_for_timeout(350)
    assert page.evaluate("Books.stats('长篇.TXT').total") == paused
    page.evaluate("""() => {
      delete document.hidden;
      document.dispatchEvent(new Event('visibilitychange'));
    }""")

    pages = page.evaluate("""() => {
      const label = document.querySelector('.reader-progress span').textContent;
      const match = /(\\d+) \\/ (\\d+) 页/.exec(label);
      const count = match ? Number(match[2]) : 1;
      const scroll = document.querySelector('.reader-scroll');
      scroll.scrollLeft = Math.max(0, count - 1) * scroll.clientWidth;
      return count;
    }""")
    assert pages > 1
    page.wait_for_function("document.querySelector('.reader-scroll').scrollLeft > 0")
    touch('touchStart', 290)
    touch('touchMove', 125)
    assert page.locator('.reader-turn').count() == 0
    touch('touchEnd')
    page.wait_for_function("document.querySelector('.reader-content').textContent.includes('第二章 归来')")
    page.wait_for_function("getComputedStyle(document.querySelector('.reader-frame')).opacity === '1'")
    close_reader(page)

    benchmark = page.evaluate("""async () => {
      const original = window.XinJianBridge, size = 20 * 1024 * 1024;
      const bytes = btoa('x'.repeat(256 * 1024));
      let reads = 0, ticks = 0, largest = 0;
      window.XinJianBridge = { bookSize: () => size, bookChunk(name, start, count) {
        reads++;
        largest = Math.max(largest, count);
        return count === 256 * 1024 ? bytes : btoa('x'.repeat(count));
      }};
      const clock = setInterval(() => ticks++, 0), started = performance.now();
      try {
        const book = await Books.textBook('20MB.txt', 'auto', () => true);
        const scanned = reads, last = book.sections.length - 1;
        const lazy = book.sections.every(section => !Object.keys(section).includes('text'));
        const lastText = book.text(last);
        return { scanned, reads, largest, ticks, lazy, lastLength: lastText.length, elapsed: performance.now() - started };
      } finally { clearInterval(clock); window.XinJianBridge = original; }
    }""")
    assert benchmark['scanned'] == 80 and benchmark['reads'] <= 82 and benchmark['largest'] == 256 * 1024
    assert benchmark['ticks'] >= 10 and benchmark['lazy'] and benchmark['lastLength'] > 0
    assert benchmark['elapsed'] < 20000, benchmark
    print('PASS finger-follow curl and slide, return, reduced motion, background timing, and 20 MiB bounded TXT')


def test_turn_boundaries(page):
    page.evaluate("""() => {
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', effect: 'none' }));
      Books.save('长篇.TXT', { index: 1, fraction: 0, anchor: '', textOffset: 0 });
    }""")
    open_file(page, '长篇.TXT')
    scroll = page.locator('.reader-scroll')
    expect(page.locator('.reader-content')).to_contain_text('第二章 归来')
    scroll.press('PageUp')
    page.wait_for_function("Books.record('长篇.TXT').index === 0")
    assert scroll.evaluate('node => node.scrollLeft === node.scrollWidth - node.clientWidth'), \
        'going back from the first page of a chapter should restore the preceding chapter’s last page'
    close_reader(page)

    page.emulate_media(reduced_motion='no-preference')
    page.evaluate("""() => {
      Anim.setEnabled(true);
      Books.saveSettings(Object.assign({}, Books.defaults, { mode: 'page', effect: 'curl' }));
      Books.save('长篇.TXT', { index: 0, fraction: 0, anchor: '', textOffset: 0 });
    }""")
    open_file(page, '长篇.TXT')
    cdp = page.context.new_cdp_session(page)
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchStart', 'touchPoints': [{'x': 290, 'y': 275}]})
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchMove', 'touchPoints': [{'x': 220, 'y': 275}]})
    page.wait_for_function("document.querySelector('.reader-turn-sheet')")
    page.evaluate("""() => {
      Object.defineProperty(document, 'hidden', { configurable: true, value: true });
      document.dispatchEvent(new Event('visibilitychange'));
    }""")
    page.wait_for_function("!document.querySelector('.reader-turn')")
    assert scroll.evaluate('node => node.scrollLeft') == 0, 'backgrounding must cancel an unreleased drag'
    cdp.send('Input.dispatchTouchEvent', {'type': 'touchEnd', 'touchPoints': []})
    page.evaluate("""() => {
      delete document.hidden;
      document.dispatchEvent(new Event('visibilitychange'));
    }""")
    assert page.evaluate("Books.record('长篇.TXT').fraction") == 0
    print('PASS previous chapter last page and no phantom turn when an unreleased drag enters background')


def test_shelf(page):
    uploaded = b'\x00\xff\x01\x02\xff\xfe\x00'
    importer = page.locator('#importer')
    importer.set_input_files({'name': '导入.EPUB', 'mimeType': 'application/epub+zip', 'buffer': uploaded})
    expect(page.locator('#grid')).to_contain_text('导入.EPUB')
    importer.set_input_files({'name': '失败.EPUB', 'mimeType': 'application/epub+zip', 'buffer': uploaded})
    expect(page.locator('.toast')).to_contain_text('写入所选文件失败')
    assert page.evaluate("readerCancelled.includes('失败.EPUB')")
    assert not page.evaluate("XinJianBridge.exists('失败.EPUB')")
    page.locator('#shelfSearch').fill('导入')
    expect(page.locator('#grid .book')).to_have_count(1)
    page.locator('#shelfSearch').clear()
    open_file(page, '导入.EPUB')
    expect(page.locator('.reader-content')).to_contain_text('第一章正文')
    options(page, '导出原文件')
    page.wait_for_function("readerExports.some(item => item[0] === '导入.EPUB')")
    assert page.evaluate('readerExports.at(-1)[1]') == encoded(uploaded)
    options(page, '重命名')
    dialog = page.get_by_role('dialog', name='重命名书籍')
    dialog.get_by_role('textbox').fill('改名')
    dialog.get_by_role('button', name='确定', exact=True).click()
    expect(page.locator('.toast')).to_contain_text('已重命名')
    close_reader(page)
    expect(page.locator('#grid')).to_contain_text('改名.EPUB')
    assert page.evaluate("Boolean(Books.record('改名.EPUB').openedAt)")
    assert not page.evaluate("Boolean(Books.record('导入.EPUB').openedAt)")
    target = page.locator('#grid [data-name="改名.EPUB"]')
    target.scroll_into_view_if_needed()
    bounds = target.bounding_box()
    page.mouse.move(bounds['x'] + 30, bounds['y'] + 20)
    page.mouse.down()
    page.get_by_role('button', name='删除选中的文件').wait_for()
    page.mouse.up()
    page.get_by_role('button', name='删除选中的文件').click()
    page.get_by_role('alertdialog').get_by_role('button', name='确定', exact=True).click()
    expect(target).to_have_count(0)
    assert not page.evaluate("Boolean(Books.record('改名.EPUB').openedAt)")
    open_file(page, 'paper.pdf')
    expect(page.locator('.toast')).to_contain_text('支持 TXT 和 EPUB')
    open_file(page, 'sample.py')
    expect(page.locator('#ta')).to_have_value('print("preserved")')
    print('PASS import, cancelled import, exact byte export, rename, delete, search and code routing')


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(executable_path=os.environ.get('XJ_CHROMIUM') or shutil.which('chromium'))
    page, external_fetches = mobile_page(browser)
    try:
        if os.environ.get('XJ_READER_CASE') == 'long-toc':
            test_large_toc(page)
        elif os.environ.get('XJ_READER_CASE') == 'turn-boundaries':
            test_turn_boundaries(page)
        else:
            test_text(page)
            test_epub(page, external_fetches)
            test_reader_093(page)
            test_community(page)
            test_live_settings(page)
            test_gestures_and_large_text(page)
            test_shelf(page)
    finally:
        browser.close()
