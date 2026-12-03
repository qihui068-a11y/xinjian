"""Check the bundled lab in desktop Chromium. Android IME is covered separately."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import os
from threading import Thread
from urllib.parse import urlsplit
from playwright.sync_api import expect, sync_playwright

dist = Path(__file__).resolve().parent / 'dist'
paths = {
    '/': ('index.html', 'text/html; charset=utf-8'),
    '/cm6-lab/editor.js': ('editor.js', 'text/javascript; charset=utf-8'),
    '/cm6-lab/lab.css': ('lab.css', 'text/css; charset=utf-8'),
}


class Serve(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        asset = paths.get(urlsplit(self.path).path)
        if not asset:
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header('Content-Type', asset[1])
        self.end_headers()
        self.wfile.write((dist / asset[0]).read_bytes())


server = ThreadingHTTPServer(('127.0.0.1', 0), Serve)
Thread(target=server.serve_forever, daemon=True).start()
url = 'http://127.0.0.1:' + str(server.server_port)
try:
    with sync_playwright() as runtime:
        browser = runtime.chromium.launch(executable_path=os.environ.get('XJ_CHROMIUM'))
        page = browser.new_page(viewport={'width': 410, 'height': 900})
        page.route('**/*', lambda route: route.continue_() if route.request.url.startswith(url + '/') else route.abort())
        page.goto(url + '/')
        page.wait_for_function('() => window.cmLab?.metrics().startup >= 0')
        for lines in (1000, 10000, 50000):
            assert page.evaluate('n => cmLab.load(n)', lines)['exact']
        page.evaluate('cmLab.fixture("empty")')
        editor = page.get_by_role('textbox', name='CodeMirror 实验编辑区')
        editor.click()
        page.keyboard.insert_text('hello')
        assert page.evaluate('cmLab.trace()') == []
        page.get_by_role('checkbox', name='输入诊断').check()
        editor.click()
        page.keyboard.insert_text(' world')
        assert page.evaluate('cmLab.equals("hello world")')
        assert any(item['type'] == 'input' for item in page.evaluate('cmLab.trace()'))
        page.get_by_role('button', name='tests/main.js').click()
        assert page.evaluate('cmLab.metrics().file') == 1
        page.get_by_role('button', name='src/main.js').click()
        assert page.evaluate('cmLab.equals("hello world")')
        assert page.evaluate('cmLab.metrics().head') == 11
        before = page.evaluate('cmLab.metrics()')
        page.get_by_role('button', name='黑色').click()
        assert page.evaluate('cmLab.equals("hello world")')
        after = page.evaluate('cmLab.metrics()')
        assert before['head'] == after['head'] and before['undo'] == after['undo']
        expect(page.locator('body')).to_have_css('background-color', 'rgb(0, 0, 0)')
        page.get_by_role('button', name='撤销').click()
        assert page.evaluate('cmLab.metrics().redo') > 0
        page.get_by_role('button', name='重做').click()
        assert page.evaluate('cmLab.equals("hello world")')
        page.get_by_role('checkbox', name='输入诊断').uncheck()
        assert page.evaluate('cmLab.trace()') == []
        page.evaluate('cmLab.fixture("empty")')
        editor.click()
        fold_sample = 'function foldMe() {\n  const value = 42;\n  return value;\n}'
        page.keyboard.insert_text(fold_sample)
        opener = page.locator('.cm-foldGutter span[title="Fold line"]')
        expect(opener).to_be_visible()
        opener.click()
        expect(page.locator('.cm-foldPlaceholder')).to_be_visible()
        assert page.evaluate('text => cmLab.equals(text)', fold_sample)
        page.locator('.cm-foldPlaceholder').click()
        expect(page.locator('.cm-line').filter(has_text='return value;')).to_be_visible()
        page.evaluate('cmLab.destroy()')
        assert page.locator('.cm-editor').count() == 0
        print('PASS local loads 1k/10k/50k, trace opt-in/redaction, saved editor states, theme, undo/redo, folding and teardown')
finally:
    server.shutdown()
