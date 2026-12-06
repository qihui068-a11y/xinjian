"""Create original book fixtures and a working code project for Android QA."""
import base64
import io
import json
import struct
import sys
import zipfile
import zlib
from html import escape


PARAGRAPHS = (
    "清晨的雾沿着河堤慢慢往上爬，邮局门前的石阶还留着昨夜的水痕。叶舟把窗子推开一条缝，便听见对岸有人摇响了第一声铃。",
    "他把信封按街名排好。最上面那一封没有写寄信人，背面只画着一只灰色的鸟。笔尖停在纸边，留下了一个小小的墨点。",
    "渡船今日来得早。船夫把缆绳搭在木桩上，问他要不要捎一封信去山南。叶舟点点头，先把玻璃杯里的茶续满了。",
    "街口的杂货铺还没开门，窗里已有收音机的声音。有人把花放在墙边，几片花瓣落进门槛的小水洼，被风吹着转了半圈。",
    "沿河往东，桥下只有几只白鸟。它们见了远处的帆，也不飞开，只把脚从温凉的水里抬起来，换一块更干燥的石头站着。",
    "傍晚以后，云从山后散开。叶舟回到柜台边，将借来的地图合上。旧纸带着潮木的气味，折痕正好穿过那人早年住过的村子。",
)
TITLES = ("渡口来信", "旧地图", "雨停以前", "灯亮之后", "归途")


def archive(files):
    output = io.BytesIO()
    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as zip_file:
        for name, content in files.items():
            zip_file.writestr(name, content)
    return output.getvalue()


def tall_png():
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    width, height = 280, 1900
    rows = b"".join(b"\0" + bytes((145 + y % 90, 158 + y % 60, 174 + y % 60)) * width for y in range(height))
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))


def fixtures():
    headings = [f"第{index + 1}章 {title}" for index, title in enumerate(TITLES)]
    segments = [[PARAGRAPHS[(n + index) % len(PARAGRAPHS)] + f"〔{index + 1}·{n + 1:02}〕" for n in range(54)]
                for index in range(len(TITLES))]
    text = "\n\n".join("\n".join([heading] + paragraphs) for heading, paragraphs in zip(headings, segments))
    files = {"mimetype": "application/epub+zip",
             "META-INF/container.xml": '<container><rootfiles><rootfile full-path="OEBPS/book.opf"/></rootfiles></container>',
             "OEBPS/tall.png": tall_png()}
    manifest, spine = ['<item id="image" href="tall.png" media-type="image/png"/>'], []
    for index, (heading, paragraphs) in enumerate(zip(headings, segments)):
        href = f"chapter{index}.xhtml"
        manifest.append(f'<item id="ch{index}" href="{href}" media-type="application/xhtml+xml"/>')
        spine.append(f'<itemref idref="ch{index}"/>')
        content = "".join("<p>" + escape(item) + "</p>" for item in paragraphs)
        if index == 1:
            content += '<figure><img src="tall.png" alt="高幅插图"/><figcaption>河堤插图</figcaption></figure>'
        if index == 2:
            content += "<pre>" + escape("长预格式化段落 " * 45) + "</pre>"
        files["OEBPS/" + href] = f'<html xmlns="http://www.w3.org/1999/xhtml"><body><h1>{heading}</h1>{content}</body></html>'
    files["OEBPS/book.opf"] = ('<package><metadata><title>雾中邮局</title><creator>信笺阅读样例</creator></metadata><manifest>'
                              + "".join(manifest) + "</manifest><spine>" + "".join(spine) + "</spine></package>")
    return {"txt": text.encode(), "epub": archive(files), "project": archive({
        ".xinjian-project.json": '{"entry":"src/main.py"}',
        "README.md": "# Atlas\n",
        "src/main.py": 'print("atlas")\n',
        "src/utils/format.py": "def format_name(value):\n    return value.strip()\n",
        "tests/main.py": 'print("tests")\n',
        "assets/": "",
        "assets/sample.bin": b"\0\xff\x07",
    }), "invalid": archive({"../reserved.py": "bad"})}


def reader_matrix():
    books = {
        '编码-UTF8.txt': '第一章 样本\n信笺多编码验证。'.encode('utf-8'),
        '编码-UTF16.txt': '第一章 样本\n信笺多编码验证。'.encode('utf-16'),
        '编码-GBK.txt': '第一章 样本\n信笺多编码验证。'.encode('gbk'),
        '编码-GB18030.txt': '第一章 样本\n信笺多编码验证。𠀀'.encode('gb18030'),
        '损坏.epub': b'PK\x03\x04broken',
    }
    for count, toc in [(1245, 'ncx'), (2200, 'nav'), (3, None)]:
        manifest, spine, links = [], [], []
        files = {'mimetype': 'application/epub+zip', 'META-INF/container.xml':
                 '<container><rootfiles><rootfile full-path="book.opf"/></rootfiles></container>'}
        for chapter in range(1, count + 1):
            path, title = f'chapter{chapter}.xhtml', f'第{chapter}章 目录样本'
            manifest.append(f'<item id="ch{chapter}" href="{path}" media-type="application/xhtml+xml"/>')
            spine.append(f'<itemref idref="ch{chapter}"/>')
            links.append((title, f'{path}#target'))
            files[path] = ('<html xmlns="http://www.w3.org/1999/xhtml"><body>'
                           f'<h1 id="target">{title}</h1><p>正文验收标记 {chapter}</p></body></html>')
        if toc == 'ncx':
            manifest.append('<item id="toc" href="book.ncx" media-type="application/x-dtbncx+xml"/>')
            files['book.ncx'] = '<ncx><navMap>' + ''.join(
                f'<navPoint><navLabel><text>{title}</text></navLabel><content src="{path}"/></navPoint>'
                for title, path in links) + '</navMap></ncx>'
        elif toc == 'nav':
            manifest.append('<item id="toc" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>')
            files['nav.xhtml'] = ('<html xmlns="http://www.w3.org/1999/xhtml"><body><nav><ol>' + ''.join(
                f'<li><a href="{path}">{title}</a></li>' for title, path in links) + '</ol></nav></body></html>')
        else:
            images = []
            for image in range(12):
                path = f'illustration{image}.png'
                files[path] = tall_png()
                manifest.append(f'<item id="img{image}" href="{path}" media-type="image/png"/>')
                images.append(f'<img src="{path}" alt="插图 {image}"/>')
            files['chapter1.xhtml'] = files['chapter1.xhtml'].replace('</body>', ''.join(images) + '</body>')
        spine_attribute = ' toc="toc"' if toc == 'ncx' else ''
        files['book.opf'] = ('<package><metadata><title>目录验收</title></metadata><manifest>' + ''.join(manifest)
                             + f'</manifest><spine{spine_attribute}>' + ''.join(spine) + '</spine></package>')
        books[f'目录-{count}.epub'] = archive(files)
    return books


if __name__ == "__main__":
    samples = reader_matrix() if '--reader-matrix' in sys.argv else fixtures()
    print(json.dumps({name: base64.b64encode(data).decode() for name, data in samples.items()}))
