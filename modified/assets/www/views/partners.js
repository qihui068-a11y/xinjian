/* Partner catalog and its app-store-style detail page. */
'use strict';

var PartnerCatalog = (function () {
  var catalog, requests = new Map(), sequence = 0;

  function media(path) {
    return typeof path === 'string' && /^partners\/(?:[\w-]+\/)*[\w-]+\.(?:png|jpe?g|webp)$/i.test(path) ? path : '';
  }

  function website(url) {
    try {
      var address = new URL(url);
      return address.protocol === 'https:' && !address.username && !address.password ? address.href : '';
    } catch (error) { return ''; }
  }

  function normalize(records) {
    if (!Array.isArray(records)) throw new Error('合作者资料格式有误');
    var ids = new Set();
    return records.filter(function (item) {
      if (!item || typeof item.id !== 'string' || !/^[a-z0-9][a-z0-9-]{0,39}$/.test(item.id) ||
          typeof item.name !== 'string' || !item.name.trim() || ids.has(item.id)) return false;
      ids.add(item.id);
      return true;
    }).map(function (item) {
      var screenshots = Array.isArray(item.screenshots) ? item.screenshots : [];
      return Object.assign({}, item, { icon: media(item.icon), downloadUrl: website(item.downloadUrl),
        qq: typeof item.qq === 'string' && /^[0-9]{5,15}$/.test(item.qq) ? item.qq : '',
        screenshots: screenshots.map(function (shot) {
          var path = media(typeof shot === 'string' ? shot : shot && shot.src);
          return path ? { src: path, alt: shot && typeof shot.alt === 'string' ? shot.alt : '' } : null;
        }).filter(Boolean) });
    });
  }

  function load() {
    if (!catalog) {
      catalog = Promise.resolve().then(function () { return fetch('partners.json'); }).then(function (response) {
        if (!response.ok) throw new Error('无法读取合作者资料');
        return response.json();
      }).then(normalize).catch(function (error) { catalog = null; throw error; });
    }
    return catalog;
  }

  function action(method, partner) {
    var bridge = window.XinJianPartners;
    if (!bridge || typeof bridge[method] !== 'function') {
      if (method === 'copy') return NativeActions.copy(partner.qq).then(function (ok) { return ok ? 'copied' : 'failed'; });
      if (method === 'website' && partner.downloadUrl) {
        try { window.open(partner.downloadUrl, '_blank', 'noopener,noreferrer'); return Promise.resolve('opened'); } catch (error) {}
      }
      return Promise.resolve('unavailable');
    }
    return new Promise(function (resolve) {
      var id = ++sequence;
      var timer = setTimeout(function () { finish('failed'); }, 4000);
      function finish(status) {
        clearTimeout(timer);
        requests.delete(id);
        resolve(status);
      }
      requests.set(id, finish);
      try {
        if (!bridge[method](partner.id, id)) finish('failed');
      } catch (error) { finish('failed'); }
    });
  }

  window.__xjPartnerResult = function (id, status) {
    var done = requests.get(id);
    if (done) done(['opened', 'missing', 'copied', 'failed'].includes(status) ? status : 'failed');
  };
  return { load: load, action: action };
})();

function partnerHeader(title) {
  return '<header class="topbar partner-header"><button type="button" class="icon-btn" data-act="back" aria-label="返回">' +
    svg('back') + '</button><div class="t-title">' + esc(title) + '</div><div class="t-gap"></div></header>';
}

function partnerIcon(item) {
  return '<span class="partner-icon" aria-hidden="true">' + (item.icon ?
    '<img src="' + esc(item.icon) + '" alt="" decoding="async">' : svg('handshake')) + '</span>';
}

VIEWS.partners = function (el) {
  el.classList.add('partner-page');
  el.innerHTML = partnerHeader('合作者') + '<div class="scroll partner-content">' +
    '<p class="partner-subtitle">与信笺一同前行的伙伴</p>' +
    '<div class="partner-list"><p class="partner-status" role="status">正在读取合作者…</p></div></div>';
  var list = el.querySelector('.partner-list'), disposed = false;
  el.__cleanup = function () { disposed = true; };
  PartnerCatalog.load().then(function (partners) {
    if (disposed) return;
    list.innerHTML = partners.map(function (item) {
      return '<button type="button" class="partner-row" data-partner-id="' + esc(item.id) + '">' +
        partnerIcon(item) + '<span class="partner-row-text"><strong>' + esc(item.name) + '</strong>' +
        (item.author ? '<span class="partner-row-author">' + esc(item.author) + '</span>' : '') +
        (item.description ? '<small>' + esc(item.description) + '</small>' : '') + '</span>' + svg('chevron') + '</button>';
    }).join('') || '<p class="partner-status">暂无合作者</p>';
  }).catch(function () { if (!disposed) list.querySelector('[role=status]').textContent = '暂时无法读取合作者资料'; });
  el.addEventListener('click', function (event) {
    if (event.target.closest('[data-act=back]')) return Nav.back();
    var row = event.target.closest('[data-partner-id]');
    if (row) Nav.go('partner', { id: row.dataset.partnerId });
  });
};

VIEWS.partner = function (el, params) {
  el.classList.add('partner-page', 'partner-detail');
  el.innerHTML = partnerHeader('合作者详情') +
    '<div class="scroll partner-content"><p class="partner-status" role="status">正在读取应用资料…</p></div>';
  var body = el.querySelector('.partner-content'), item, disposed = false, busy = false, preview;

  function information() {
    var data = [
      ['应用包名', item.packageName], ['版本号', item.version],
      ['安装包大小', Number.isSafeInteger(item.size) && item.size > 0 ? (item.size / 1048576).toFixed(2) + ' MiB' : ''],
      ['官方网站', item.downloadUrl]
    ].filter(function (field) { return typeof field[1] === 'string' && field[1].trim(); });
    if (!data.length) return '';
    return '<section class="partner-section"><h2>应用信息</h2><dl class="partner-metadata">' + data.map(function (field) {
      return '<div><dt>' + field[0] + '</dt><dd>' + (field[0] === '官方网站' ?
        '<button type="button" data-partner-action="website">' + esc(field[1].replace(/\/$/, '')) + '</button>' :
        esc(field[1])) + '</dd></div>';
    }).join('') + '</dl></section>';
  }

  function paint() {
    body.innerHTML = '<div class="partner-hero">' + partnerIcon(item) + '<div class="partner-hero-copy">' +
      '<h1>' + esc(item.name) + '</h1>' + (item.englishName ? '<p class="partner-english">' + esc(item.englishName) + '</p>' : '') +
      (item.author ? '<p>' + esc(item.author) + '</p>' : '') +
      (item.description ? '<p>' + esc(item.description) + '</p>' : '') + '</div></div>' +
      '<div class="partner-buttons">' +
      '<button type="button" data-partner-action="website"' + (item.downloadUrl ? '' : ' disabled') + '>' + svg('download') + '下载</button>' +
      '<button type="button" class="partner-primary" data-partner-action="launch"' + (item.packageName ? '' : ' disabled') +
      '>' + svg('arrow-up-right') + '打开应用</button></div>' +
      (item.description ? '<section class="partner-section"><h2>应用简介</h2><p>' + esc(item.description) + '</p></section>' : '') +
      (item.qq ? '<section class="partner-section"><h2>联系作者</h2><div class="partner-contact">' +
      '<button type="button" class="partner-copy" data-partner-action="copy" aria-label="复制作者 QQ 号 ' + esc(item.qq) + '">' +
      '<span>QQ 号</span><strong>' + esc(item.qq) + '</strong>' + svg('copy') + '</button>' +
      '<button type="button" class="partner-qq" data-partner-action="contact">前往 QQ</button></div></section>' : '') +
      (item.screenshots.length ? '<section class="partner-section partner-gallery"><h2>应用截图</h2>' +
      '<div class="partner-thumbs">' + item.screenshots.map(function (shot, index) {
        var label = shot.alt || (item.name + '截图 ' + (index + 1));
        return '<button type="button" data-shot="' + index + '" aria-label="预览' + esc(label) + '">' +
          '<img src="' + esc(shot.src) + '" alt="' + esc(label) + '" loading="lazy" decoding="async"></button>';
      }).join('') + '</div></section>' : '') + information();
  }

  async function act(kind) {
    if (busy || disposed) return;
    busy = true;
    try {
      if (kind === 'contact' && !await confirmBox('前往 QQ 联系「' + (item.author || '作者') + '」？', '前往 QQ')) return;
      if (disposed) return;
      var status = await PartnerCatalog.action(kind, item);
      if (disposed) return;
      if (kind === 'launch' && status === 'missing') {
        if (item.downloadUrl && await confirmBox('尚未安装' + item.name + 'APP，是否前往官方下载页面？', '前往下载') && !disposed) {
          if (await PartnerCatalog.action('website', item) !== 'opened' && !disposed) toast('无法打开官方下载页面');
        }
      } else if (kind === 'launch' && status !== 'opened') {
        toast(status === 'unavailable' ? '请在 Android 应用中打开' + item.name : '无法启动' + item.name + '，请确认应用已启用');
      } else if (kind === 'copy') toast(status === 'copied' ? '已复制 QQ 号' : '无法复制 QQ 号');
      else if (kind === 'website' && status !== 'opened') toast('无法打开官方下载页面');
      else if (kind === 'contact' && status !== 'opened') toast('无法打开 QQ，可复制作者 QQ 号后搜索');
    } finally { busy = false; }
  }

  PartnerCatalog.load().then(function (list) {
    if (disposed) return;
    item = list.find(function (entry) { return entry.id === params.id; });
    if (item) paint();
    else body.querySelector('[role=status]').textContent = '这条合作应用资料已不可用';
  }).catch(function () { if (!disposed) body.querySelector('[role=status]').textContent = '暂时无法读取应用资料'; });

  el.__cleanup = function () {
    disposed = true;
    if (preview) preview();
  };
  el.addEventListener('click', function (event) {
    if (event.target.closest('[data-act=back]')) return Nav.back();
    if (!item) return;
    var button = event.target.closest('[data-partner-action], [data-shot]');
    if (!button || button.disabled) return;
    if ('shot' in button.dataset) preview = partnerGallery(item, Number(button.dataset.shot), button);
    else act(button.dataset.partnerAction);
  });
};

function partnerGallery(item, index, trigger) {
  var shots = item.screenshots, pointers = new Map(), gesture, scale = 1, x = 0, y = 0;
  var overlay = document.createElement('div');
  overlay.className = 'partner-preview';
  overlay.setAttribute('role', 'dialog');
  overlay.setAttribute('aria-modal', 'true');
  overlay.setAttribute('aria-label', '应用截图预览');
  overlay.innerHTML = '<header><button type="button" class="icon-btn" data-preview="close" aria-label="返回详情">' +
    svg('back') + '</button><span role="status"></span></header><div class="partner-stage"><img draggable="false"></div>' +
    '<footer><button type="button" data-preview="previous">上一张</button><button type="button" data-preview="next">下一张</button></footer>';
  var stage = overlay.querySelector('.partner-stage'), img = stage.firstElementChild;
  var focused = overlay.querySelector('[data-preview=close]');
  var inactive = $app.inert;
  var layer = Back.open(close);
  document.body.appendChild(overlay);
  $app.inert = true;

  function close() {
    if (!overlay.isConnected) return;
    Back.done(layer);
    overlay.remove();
    $app.inert = inactive;
    if (trigger.isConnected) trigger.focus({ preventScroll: true });
  }

  function draw() {
    var boundX = Math.max(0, (img.offsetWidth * scale - stage.clientWidth) / 2);
    var boundY = Math.max(0, (img.offsetHeight * scale - stage.clientHeight) / 2);
    x = Math.max(-boundX, Math.min(boundX, x));
    y = Math.max(-boundY, Math.min(boundY, y));
    img.style.transform = 'translate(' + x + 'px,' + y + 'px) scale(' + scale + ')';
  }

  function show(next) {
    index = Math.max(0, Math.min(shots.length - 1, next));
    scale = 1;
    x = y = 0;
    img.src = shots[index].src;
    img.alt = shots[index].alt || item.name + '截图 ' + (index + 1);
    overlay.querySelector('[role=status]').textContent = (index + 1) + ' / ' + shots.length;
    overlay.querySelector('[data-preview=previous]').disabled = index === 0;
    overlay.querySelector('[data-preview=next]').disabled = index === shots.length - 1;
    overlay.querySelector('footer').hidden = shots.length < 2;
    draw();
  }

  function midpoint(a, b) { return { x: (a.x + b.x) / 2, y: (a.y + b.y) / 2 }; }
  function distance(a, b) { return Math.max(1, Math.hypot(a.x - b.x, a.y - b.y)); }
  function point(event) { return { x: event.clientX, y: event.clientY }; }

  stage.onpointerdown = function (event) {
    if (event.button !== 0 || pointers.size === 2) return;
    stage.setPointerCapture(event.pointerId);
    pointers.set(event.pointerId, point(event));
    var began = Array.from(pointers.values());
    gesture = { start: began[0], x: x, y: y, scale: scale };
    if (began.length === 2) {
      gesture.distance = distance(began[0], began[1]);
      gesture.centre = midpoint(began[0], began[1]);
    }
  };
  stage.onpointermove = function (event) {
    if (!gesture || !pointers.has(event.pointerId)) return;
    pointers.set(event.pointerId, point(event));
    var active = Array.from(pointers.values());
    if (active.length === 2 && gesture.distance) {
      var centre = midpoint(active[0], active[1]);
      var newScale = Math.max(1, Math.min(4, gesture.scale * distance(active[0], active[1]) / gesture.distance));
      var rect = stage.getBoundingClientRect(), ratio = newScale / gesture.scale;
      x = centre.x - rect.left - rect.width / 2 - (gesture.centre.x - rect.left - rect.width / 2 - gesture.x) * ratio;
      y = centre.y - rect.top - rect.height / 2 - (gesture.centre.y - rect.top - rect.height / 2 - gesture.y) * ratio;
      scale = newScale;
    } else if (scale > 1) {
      x = gesture.x + event.clientX - gesture.start.x;
      y = gesture.y + event.clientY - gesture.start.y;
    }
    draw();
  };
  function end(event) {
    if (!pointers.delete(event.pointerId) || !gesture) return;
    if (gesture.distance && pointers.size) {
      gesture = { start: pointers.values().next().value, x: x, y: y, scale: scale, pinched: true };
      return;
    }
    if (event.type === 'pointerup' && !gesture.distance && !gesture.pinched && scale <= 1) {
      var dx = event.clientX - gesture.start.x, dy = event.clientY - gesture.start.y;
      if (Math.abs(dx) >= 48 && Math.abs(dx) > Math.abs(dy) * 1.3) show(index + (dx < 0 ? 1 : -1));
    }
    gesture = null;
  }
  stage.onpointerup = stage.onpointercancel = end;
  img.onload = draw;
  overlay.onclick = function (event) {
    var button = event.target.closest('[data-preview]');
    if (!button) return;
    if (button.dataset.preview === 'close') close();
    else show(index + (button.dataset.preview === 'next' ? 1 : -1));
  };
  overlay.onkeydown = function (event) {
    if (event.key === 'Escape') close();
    if (event.key === 'ArrowLeft') show(index - 1);
    if (event.key === 'ArrowRight') show(index + 1);
    if (event.key === 'Tab') {
      var buttons = Array.from(overlay.querySelectorAll('button:not(:disabled)')).filter(function (button) {
        return button.getClientRects().length;
      });
      var first = buttons[0], last = buttons[buttons.length - 1];
      if ((event.shiftKey && document.activeElement === first) || (!event.shiftKey && document.activeElement === last)) {
        event.preventDefault();
        (event.shiftKey ? last : first).focus();
      }
    }
  };
  show(index);
  focused.focus({ preventScroll: true });
  return close;
}
