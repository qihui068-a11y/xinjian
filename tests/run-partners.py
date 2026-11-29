"""Partners user flows. Gallery assets and native action responses are test fixtures."""
import json
import os
from pathlib import Path
import shutil
import struct
import zlib

from playwright.sync_api import expect, sync_playwright


ROOT = Path(__file__).resolve().parents[1] / 'modified/assets/www'
DATA = json.loads((ROOT / 'partners.json').read_text(encoding='utf-8'))


def png(width, height, rgb):
    def chunk(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress((b'\0' + bytes(rgb) * width) * height)) + chunk(b'IEND', b''))


def main():
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=os.environ.get('XJ_CHROMIUM') or shutil.which('chromium'))
        context = browser.new_context(viewport={'width': 390, 'height': 844}, is_mobile=True, has_touch=True)
        context.grant_permissions(['clipboard-read', 'clipboard-write'], origin='https://xj.test')
        page = context.new_page()
        errors = []
        page.on('pageerror', lambda error: errors.append(str(error)))
        config = DATA + [{'id': 'fixture', 'name': '独立测试应用', 'author': '测试作者', 'description': '并行配置',
                          'version': '1.2.3', 'size': 5242880, 'screenshots': [
                              {'src': 'partners/fixture/one.png', 'alt': '测试界面一'},
                              {'src': 'partners/fixture/two.png', 'alt': '测试界面二'}]}]
        site = {
            'partners/fixture/one.png': png(160, 310, (24, 94, 138)),
            'partners/fixture/two.png': png(240, 360, (142, 71, 109))
        }

        def route(request):
            url = request.request.url
            assert url.startswith('https://xj.test/'), url
            path = url.removeprefix('https://xj.test/')
            if path == 'partners.json':
                request.fulfill(json=config)
            elif path in site:
                request.fulfill(body=site[path], content_type='image/png')
            else:
                request.fulfill(path=ROOT / path)

        page.route('**/*', route)
        page.add_init_script('''(() => {
          window.partnerLog = [];
          window.partnerStatus = { launch: 'missing', contact: 'failed' };
          window.mockPartnerActions = {
            launch(id, task) { return go('launch', id, task, partnerStatus.launch); },
            website(id, task) { return go('website', id, task, 'opened'); },
            contact(id, task) { return go('contact', id, task, partnerStatus.contact); },
          };
          function go(action, id, task, result) {
            partnerLog.push([action, id]);
            setTimeout(() => window.__xjPartnerResult(task, result), 0);
            return true;
          }
          window.XinJianPartners = mockPartnerActions;
        })()''')
        page.goto('https://xj.test/index.html')
        page.get_by_role('button', name='小家', exact=True).click()
        assert page.locator('[data-act=partners]').evaluate(
            "el => el.previousElementSibling.dataset.act === 'officialQQ' && el.nextElementSibling.dataset.act === 'sponsor'")
        page.locator('[data-act=partners]').click()
        expect(page.locator('.partner-subtitle')).to_have_text('与信笺一同前行的伙伴')
        expect(page.locator('.partner-list .partner-row')).to_have_count(2)
        expect(page.locator('.partner-list [data-partner-action]')).to_have_count(0)
        page.locator('[data-partner-id=worldweave]').click()
        expect(page.locator('.partner-hero h1')).to_have_text('世界织卷')
        expect(page.locator('.partner-detail')).to_contain_text('早安')
        expect(page.locator('.partner-detail')).to_contain_text('多功能MC工具箱')
        expect(page.locator('.partner-section').last).to_contain_text('com.worldbox.app')
        expect(page.locator('.partner-metadata')).to_contain_text('2.3.5')
        expect(page.locator('.partner-metadata')).to_contain_text('24.41 MiB')
        page.wait_for_function("document.querySelector('.partner-hero img')?.naturalWidth > 0")
        assert bool(page.locator('.partner-gallery').count()) == bool(DATA[0]['screenshots'])
        page.get_by_role('button', name='复制作者 QQ 号 3335750182').click()
        expect(page.locator('.toast')).to_contain_text('已复制 QQ 号')
        assert page.evaluate('navigator.clipboard.readText()') == '3335750182'

        launch = page.get_by_role('button', name='打开应用', exact=True)
        launch.click()
        dialog = page.get_by_role('alertdialog')
        expect(dialog).to_contain_text('尚未安装世界织卷APP，是否前往官方下载页面？')
        dialog.get_by_role('button', name='取消', exact=True).click()
        assert page.evaluate('partnerLog.at(-1)') == ['launch', 'worldweave']
        launch.click()
        dialog.get_by_role('button', name='前往下载', exact=True).click()
        page.wait_for_function("partnerLog.at(-1)[0] === 'website'")
        page.get_by_role('button', name='下载', exact=True).click()
        page.wait_for_function("partnerLog.filter(item => item[0] === 'website').length === 2")
        page.evaluate("partnerStatus.launch = 'failed'")
        launch.click()
        expect(page.locator('.toast')).to_contain_text('无法启动世界织卷')
        page.evaluate("partnerStatus.launch = 'opened'")
        launch.click()
        expect(dialog).to_have_count(0)
        page.get_by_role('button', name='前往 QQ', exact=True).click()
        dialog.get_by_role('button', name='取消', exact=True).click()
        assert page.evaluate("partnerLog.filter(item => item[0] === 'contact').length") == 0
        page.get_by_role('button', name='前往 QQ', exact=True).click()
        dialog.get_by_role('button', name='前往 QQ', exact=True).click()
        expect(page.locator('.toast')).to_contain_text('无法打开 QQ')
        for dark in (False, True):
            page.evaluate('dark => applyTheme(dark)', dark)
            assert page.locator('.partner-detail').evaluate(
                "el => getComputedStyle(el).color !== getComputedStyle(el).backgroundColor")
            assert page.locator('.partner-primary').evaluate(
                "el => getComputedStyle(el).backgroundColor === getComputedStyle(el.closest('.partner-detail')).color")
        page.evaluate('__xjBack()')
        page.locator('[data-partner-id=fixture]').click()
        expect(page.locator('.partner-hero h1')).to_have_text('独立测试应用')
        expect(page.locator('.partner-metadata')).to_contain_text('5.00 MiB')
        expect(page.locator('.partner-metadata')).to_contain_text('1.2.3')
        page.get_by_role('button', name='预览测试界面一').click()
        preview = page.get_by_role('dialog', name='应用截图预览')
        expect(preview.locator('[role=status]')).to_have_text('1 / 2')
        page.wait_for_function("document.querySelector('.partner-stage img')?.naturalWidth === 160")
        cdp = context.new_cdp_session(page)

        def touch(kind, points):
            cdp.send('Input.dispatchTouchEvent', {'type': kind, 'touchPoints': [
                {'x': x, 'y': y, 'id': i} for i, (x, y) in enumerate(points)]})

        touch('touchStart', [(302, 350)])
        touch('touchMove', [(110, 350)])
        touch('touchEnd', [])
        expect(preview.locator('[role=status]')).to_have_text('2 / 2')
        touch('touchStart', [(150, 350), (230, 350)])
        touch('touchMove', [(89, 350), (295, 350)])
        page.wait_for_function("new DOMMatrix(getComputedStyle(document.querySelector('.partner-stage img')).transform).a > 1.5")
        touch('touchEnd', [])
        page.evaluate('__xjBack()')
        expect(preview).to_have_count(0)
        expect(page.locator('.partner-hero h1')).to_have_text('独立测试应用')
        page.emulate_media(reduced_motion='reduce')
        page.wait_for_function('!Anim.enabled()')
        page.get_by_role('button', name='返回', exact=True).click()
        expect(page.locator('.partner-list .partner-row')).to_have_count(2)
        assert not errors, errors
        browser.close()
        print('PASS partners row, multiple entries, detail/metadata, clipboard, launch states, official browser action, QQ confirmation, light/dark, gallery swipe and pinch, reduced motion')


if __name__ == '__main__':
    main()
