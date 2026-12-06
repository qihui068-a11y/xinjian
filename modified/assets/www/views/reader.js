/* Bookshelf reader. Positions are relative to the chapter or TXT segment. */
'use strict';

VIEWS.reader = function (el, params) {
  var name = params.name, format = Books.format(name);
  var encoding = Books.record(name).encoding || 'auto';
  var preferences = Books.settings();
  var book, index = 0, loadId = 0, disposed = false, ready = false;
  var saveTimer, urls = [], gesture = null, layoutPosition = null;
  var chromeHidden = true, stablePosition = null, dimensions = '', pageCount = 1, pageWidth = 0;
  var chapters = [], chapterPreview = null;
  var activeSheet, searchId = 0, searchResults, activeResult = -1, activeHit, query = '';
  var fontName = '', readStart = 0, readTimer, autoFrame, autoLast, autoRemainder = 0;
  var selectionPin, selectionFrame, nativePreferences, nativeReaderDark, settingsTimer, autoPaused = false;
  var turnState = null, chapterMotion = null;
  el.classList.add('reader-view');
  el.innerHTML =
    '<header class="topbar reader-bar reader-chrome"><button type="button" class="icon-btn" data-act="back" aria-label="返回">' +
      svg('back') + '</button><div class="reader-book-title"><div class="reader-book-line">' +
      '<strong class="reader-book-name"></strong><span class="reader-author"></span></div><small></small></div></header>' +
    '<div class="scroll reader-scroll" tabindex="0" aria-label="正文" aria-keyshortcuts="Enter">' +
      '<div class="reader-frame"><p class="reader-status" role="status"></p><article class="reader-content"></article></div>' +
      '<div class="reader-page-end" aria-hidden="true"></div></div>' +
    '<div class="reader-selection" hidden role="toolbar" aria-label="所选文字">' +
      '<button type="button" data-act="copyText">复制</button><button type="button" data-act="underline">划线</button>' +
      '<button type="button" data-act="addNote">添加笔记</button><button type="button" data-act="excerpt">摘录</button></div>' +
    '<footer class="reader-controls reader-chrome"><div class="reader-chapter-name"></div>' +
      '<div class="reader-chapter-progress"><button type="button" data-act="chapterPrev" disabled>上一章</button>' +
      '<div class="reader-progress"><input type="range" min="0" value="0" aria-label="章节进度" disabled>' +
      '<span aria-live="polite"></span><progress max="100" value="0" hidden aria-label="全书阅读进度"></progress></div>' +
      '<button type="button" data-act="chapterNext" disabled>下一章</button></div>' +
      '<div class="reader-tool-row">' +
      '<button type="button" data-act="toc">' + svg('list') + '<span>目录</span></button>' +
      '<button type="button" data-act="type">' + svg('font') + '<span>字号</span></button>' +
      '<button type="button" data-act="settings">' + svg('gear') + '<span>设置</span></button></div>' +
    '<div class="reader-find-nav" hidden><button type="button" data-act="findPrev" aria-label="上一个搜索结果">上一处</button>' +
      '<span aria-live="polite"></span><button type="button" data-act="findNext" aria-label="下一个搜索结果">下一处</button>' +
      '<button type="button" data-act="clearFind" aria-label="关闭搜索结果">×</button></div></footer>';

  var bar = el.querySelector('.reader-bar');
  var title = el.querySelector('.reader-book-name'), author = el.querySelector('.reader-author');
  var chapterTitle = el.querySelector('.reader-book-title small'), chapterName = el.querySelector('.reader-chapter-name');
  var scroll = el.querySelector('.reader-scroll'), frame = el.querySelector('.reader-frame');
  var pageEnd = el.querySelector('.reader-page-end');
  var status = el.querySelector('.reader-status'), content = el.querySelector('.reader-content');
  var controls = el.querySelector('.reader-controls'), progress = controls.querySelector('progress');
  var positionLabel = controls.querySelector('.reader-progress span'), chapterSlider = controls.querySelector('input');
  var selectionMenu = el.querySelector('.reader-selection'), findNav = el.querySelector('.reader-find-nav');
  var previous = controls.querySelector('[data-act=chapterPrev]'), next = controls.querySelector('[data-act=chapterNext]');
  renderChrome();
  var observer = typeof ResizeObserver === 'function' ? new ResizeObserver(updateLayout) : null;
  if (observer) { observer.observe(scroll); observer.observe(frame); }
  content.addEventListener('load', function (event) {
    if (event.target.tagName !== 'IMG' || !ready) return;
    if (!layoutPosition && stablePosition) layoutPosition = stablePosition;
    updateLayout();
  }, true);

  function applyPreferences() {
    el.dataset.readerTheme = preferences.theme;
    el.dataset.readerMode = preferences.mode;
    el.dataset.readerFont = preferences.font;
    el.dataset.readerIndent = preferences.indent ? 'true' : 'false';
    el.style.setProperty('--reader-size', preferences.size + 'px');
    el.style.setProperty('--reader-line', preferences.line);
    el.style.setProperty('--reader-tracking', preferences.tracking + 'px');
    el.style.setProperty('--reader-paragraph', preferences.paragraph + 'em');
    el.style.setProperty('--reader-margin', preferences.margin + 'px');
    var theme = preferences.theme;
    var dark = theme === 'dark' || theme === 'system' && document.documentElement.classList.contains('dark');
    if (nativeReaderDark !== dark) {
      nativeReaderDark = dark;
      Bridge.theme(dark);
    }
    if (activeSheet && activeSheet.panel) activeSheet.panel.dataset.readerTheme = theme;
    var nativeKey = preferences.brightness + ':' + preferences.volume;
    if (nativePreferences !== nativeKey) {
      nativePreferences = nativeKey;
      NativeActions.call('reading', preferences.brightness, preferences.volume);
    }
  }

  function maxScroll() { return Math.max(0, scroll.scrollHeight - scroll.clientHeight); }
  function paged() { return preferences.mode === 'page'; }
  function currentPage() { return Math.max(0, Math.min(pageCount - 1, Math.round(scroll.scrollLeft / (pageWidth || 1)))); }
  function showPage(page) { scroll.scrollLeft = Math.max(0, Math.min(pageCount - 1, page)) * pageWidth; }
  function ratio() {
    if (paged()) return pageCount > 1 ? currentPage() / (pageCount - 1) : 0;
    return maxScroll() ? Math.max(0, Math.min(1, scroll.scrollTop / maxScroll())) : 0;
  }
  function position() {
    return layoutPosition || stablePosition || currentPosition();
  }

  function currentPosition() {
    var pin = { index: index, fraction: ratio(), textOffset: ReaderTools.visible(content, scroll, pageWidth) };
    if (format === 'epub' && paged()) {
      var viewport = scroll.getBoundingClientRect();
      var imageIndex = Array.from(content.querySelectorAll('img')).findIndex(function (image) {
        var rect = image.getBoundingClientRect();
        return rect.left < viewport.right && rect.right > viewport.left && rect.height > viewport.height * .65;
      });
      if (imageIndex >= 0) pin.imageIndex = imageIndex;
    }
    return pin;
  }

  var chapterRows = new Map(), anchorOffsets = new Map();

  function indexAnchors() {
    anchorOffsets.clear();
    if (format !== 'epub') return;
    var walker = document.createTreeWalker(content, NodeFilter.SHOW_ELEMENT | NodeFilter.SHOW_TEXT);
    var node, offset = 0;
    while ((node = walker.nextNode())) {
      if (node.nodeType === 3) offset += node.length;
      else if (node.dataset.bookAnchor && !anchorOffsets.has(node.dataset.bookAnchor)) {
        anchorOffsets.set(node.dataset.bookAnchor, offset);
      }
    }
  }

  function updateControls() {
    if (!book || !ready) return;
    var pages = paged(), count = book.sections.length;
    var fraction = ratio();
    var fits = pages ? pageCount === 1 : !maxScroll();
    var overall = Math.round((index + (index === count - 1 && fits ? 1 : fraction)) / count * 100);
    var chapter = currentChapter(), target = chapterPreview == null ? chapter : chapterPreview;
    if (chapter < 0 || !chapters[target]) return;
    var chapterLabel = chapters[target].title;
    if (chapterTitle.textContent !== chapters[chapter].title) chapterTitle.textContent = chapters[chapter].title;
    if (chapterName.textContent !== chapterLabel) chapterName.textContent = chapterLabel;
    var label = (target + 1) + ' / ' + chapters.length + ' 章';
    if (pages) label += ' · ' + (currentPage() + 1) + ' / ' + pageCount + ' 页';
    if (chapterPreview != null) label = '第 ' + (target + 1) + ' 章 · 约 ' + Math.round(chapters[target].index / count * 100) + '%';
    else label += ' · ' + overall + '%';
    if (positionLabel.textContent !== label) positionLabel.textContent = label;
    progress.value = overall;
    chapterSlider.max = chapters.length - 1;
    if (chapterPreview == null) chapterSlider.value = chapter;
    chapterSlider.setAttribute('aria-valuetext', chapterLabel);
    chapterSlider.disabled = chapters.length <= 1;
    previous.disabled = chapter === 0;
    next.disabled = chapter === chapters.length - 1;
  }

  function currentChapter() {
    if (format === 'epub') {
      var rows = chapterRows.get(index);
      if (!rows || !rows.length) return -1;
      if (rows.length === 1) return rows[0];
      var pin = position();
      if (pin.anchor) {
        var exact = rows.find(function (row) { return chapters[row].anchor === pin.anchor; });
        if (exact !== undefined) return exact;
      }
      var offset = Number.isFinite(pin.textOffset) ? pin.textOffset : 0;
      var best = rows[0], bestOffset = -1;
      for (var row of rows) {
        var id = chapters[row].anchor;
        var at = id ? anchorOffsets.get(id) : 0;
        if (at !== undefined && at <= offset && at > bestOffset) {
          best = row;
          bestOffset = at;
        }
      }
      return best;
    }
    var low = 0, high = chapters.length;
    while (low + 1 < high) {
      var middle = (low + high) >> 1;
      if (chapters[middle].index <= index) low = middle;
      else high = middle;
    }
    return low;
  }

  function goChapter(target) {
    if (!ready || !chapters[target]) return;
    flushTurn();
    var item = chapters[target];
    activate({ index: item.index, anchor: item.anchor, fraction: 0 }, Math.sign(target - currentChapter()));
  }

  function persist() {
    clearTimeout(saveTimer);
    if (!book || !ready) return;
    var pin = position();
    var section = book.sections[index];
    var fits = paged() ? pageCount === 1 : !maxScroll();
    var percent = (index + (index === book.sections.length - 1 && fits ? 1 : pin.fraction)) / book.sections.length;
    Books.save(name, {
      index: index, fraction: pin.fraction, anchor: pin.anchor || '', path: section.path || '',
      mode: preferences.mode, percent: Math.round(percent * 100), openedAt: Date.now(),
      textOffset: pin.textOffset, imageIndex: pin.imageIndex, encoding: encoding
    });
  }

  function moveTo(pin) {
    var fraction = Math.max(0, Math.min(Number(pin.fraction) || 0, 1));
    var rect;
    if (pin.anchor) {
      var marker = Array.from(content.querySelectorAll('[data-book-anchor]')).find(function (node) {
        return node.dataset.bookAnchor === pin.anchor;
      });
      if (marker) rect = marker.getBoundingClientRect();
    }
    if (Number.isFinite(pin.textOffset) && pin.textOffset >= 0) {
      var location = ReaderTools.range(content, pin.textOffset, pin.textOffset + 1);
      var located = location && location.getClientRects()[0];
      if (located && located.height) rect = located;
    }
    if (Number.isInteger(pin.imageIndex)) {
      var image = content.querySelectorAll('img')[pin.imageIndex];
      if (image && image.naturalHeight) rect = image.getBoundingClientRect();
    }
    var area = scroll.getBoundingClientRect();
    if (paged()) {
      scroll.scrollTop = 0;
      showPage(rect ? Math.floor((scroll.scrollLeft + rect.left - area.left + .5) / pageWidth) :
        Math.round((pageCount - 1) * fraction));
      return;
    }
    scroll.scrollLeft = 0;
    var value = rect ? (pin.textOffset === 0 ? 0 : scroll.scrollTop + rect.top - area.top - 1) : maxScroll() * fraction;
    scroll.scrollTop = Math.max(0, Math.min(value, maxScroll()));
  }

  // The browser fragments the chapter at line boxes. Each horizontal offset selects one
  // full column, including the last column when it is narrower than the viewport.
  function paginate() {
    if (!paged()) { pageWidth = 0; pageCount = 1; return; }
    pageWidth = scroll.clientWidth || 1;
    var gap = Math.max(0, pageWidth - content.clientWidth);
    var padding = getComputedStyle(frame);
    var innerHeight = scroll.clientHeight - parseFloat(padding.paddingTop) - parseFloat(padding.paddingBottom);
    var height = Math.max(1, Math.floor(innerHeight));
    content.style.setProperty('--reader-column-gap', gap + 'px');
    content.style.setProperty('--reader-column-height', height + 'px');
    pageCount = Math.max(1, Math.ceil((content.scrollWidth + gap - 1) / pageWidth));
    pageEnd.style.left = pageCount * pageWidth - 1 + 'px';
  }

  function updateLayout() {
    if (!ready || disposed) return;
    var size = scroll.clientWidth + ':' + scroll.clientHeight;
    if (dimensions && dimensions !== size) {
      gesture = null;
      clearMotion();
      if (!layoutPosition && stablePosition) layoutPosition = stablePosition;
    }
    dimensions = size;
    paginate();
    if (layoutPosition) moveTo(layoutPosition);
    updateControls();
  }

  function releaseImages() {
    urls.forEach(function (url) { URL.revokeObjectURL(url); });
    urls = [];
  }

  function activate(pin, direction) {
    if (!book || disposed) return;
    clearMotion();
    var target = Math.min(book.sections.length - 1, Math.max(0, Number(pin.index) | 0));
    var same = ready && target === index;
    index = target;
    var section = book.sections[index];
    if (!same) {
      var oldUrls = urls, chapter;
      urls = [];
      status.hidden = true;
      try {
        if (format === 'txt') {
          content.classList.add('reader-text');
          var text = book.text(index);
          chapter = ReaderTools.txtChapter(text);
          if (!text) { status.textContent = '这本书没有正文。'; status.hidden = false; }
        } else {
          chapter = book.chapter(index, function (url) { urls.push(url); }, function (target, anchor) {
            activate({ index: target, anchor: anchor, fraction: 0 }, target < index ? -1 : 1);
          });
        }
      } catch (error) {
        releaseImages();
        status.textContent = error.message || '无法显示这一章。';
        status.hidden = false;
      }
      content.replaceChildren();
      if (chapter) content.appendChild(chapter);
      indexAnchors();
      oldUrls.forEach(function (url) { URL.revokeObjectURL(url); });
    }
    ready = true;
    selectionMenu.hidden = true;
    selectionPin = null;
    layoutPosition = { index: index, fraction: Number(pin.fraction) || 0, anchor: pin.anchor || '',
      textOffset: pin.textOffset, imageIndex: pin.imageIndex };
    if (!same) { scroll.scrollTop = 0; scroll.scrollLeft = 0; }
    paintMarks();
    updateLayout();
    if (layoutPosition.textOffset == null && !layoutPosition.anchor && !layoutPosition.fraction) layoutPosition.textOffset = 0;
    stablePosition = layoutPosition;
    if (!same && direction && animated()) {
      chapterMotion = content.animate([{ opacity: .72 }, { opacity: 1 }],
        { duration: 220, easing: 'cubic-bezier(.16,.78,.27,1)' });
    }
    syncReading();
    persist();
  }

  function animated() { return preferences.effect !== 'none' && Anim.enabled() && typeof content.animate === 'function'; }

  async function open() {
    var token = ++loadId;
    gesture = null;
    clearMotion();
    ready = false;
    syncReading();
    searchId++;
    searchResults = activeHit = null;
    activeResult = -1;
    query = '';
    updateFind();
    book = null;
    releaseImages();
    content.textContent = '';
    status.hidden = false;
    status.textContent = '正在打开…';
    title.textContent = name;
    author.textContent = '';
    chapterTitle.textContent = chapterName.textContent = '';
    chapterSlider.disabled = previous.disabled = next.disabled = true;
    var current = function () { return !disposed && token === loadId; };
    try {
      // Let the loading state paint before opening a local archive or reading several chunks.
      await new Promise(function (resolve) { setTimeout(resolve, 0); });
      if (!current()) return;
      var active = format === 'epub' ? EpubReader.open(name) : await Books.textBook(name, encoding, current);
      if (!active || !current()) return;
      book = active;
      chapters = book.toc;
      chapterRows.clear();
      chapters.forEach(function (item, row) {
        var rows = chapterRows.get(item.index);
        if (!rows) chapterRows.set(item.index, [row]);
        else rows.push(row);
      });
      chapterPreview = null;
      title.textContent = format === 'txt' ? book.title.replace(/\.txt$/i, '') : book.title;
      author.textContent = book.author || '';
      var old = Books.record(name), start = old.index || 0;
      if (old.path) {
        var matching = book.sections.findIndex(function (section) { return section.path === old.path; });
        if (matching >= 0) start = matching;
      }
      activate({ index: start, fraction: old.fraction || 0, anchor: old.anchor, textOffset: old.textOffset, imageIndex: old.imageIndex });
    } catch (error) {
      if (current()) status.textContent = error.message || '无法打开书籍。';
    }
  }

  function userPosition() { layoutPosition = null; stablePosition = null; }

  function toggleChrome() {
    chromeHidden = !chromeHidden;
    if (chromeHidden && controls.contains(document.activeElement)) scroll.focus({ preventScroll: true });
    renderChrome();
  }

  function renderChrome() {
    el.dataset.chrome = chromeHidden ? 'closed' : 'open';
    [bar, controls].forEach(function (toolbar) {
      toolbar.inert = chromeHidden;
      toolbar.setAttribute('aria-hidden', String(chromeHidden));
    });
  }

  function turn(direction) {
    flushTurn();
    if (!ready) return;
    userPosition();
    if (paged()) {
      var targetPage = currentPage() + direction;
      if (targetPage >= 0 && targetPage < pageCount) {
        pageTurn(direction, targetPage);
        return;
      }
    }
    var target = index + direction;
    if (target >= 0 && target < book.sections.length) {
      activate({ index: target, fraction: paged() && direction < 0 ? 1 : 0 }, direction);
    }
  }

  function canTurn(direction) {
    if (!ready) return false;
    return direction < 0 ? index > 0 || currentPage() > 0 :
      index + 1 < book.sections.length || currentPage() < pageCount - 1;
  }

  function pageSnapshot(page) {
    var frameRect = frame.getBoundingClientRect();
    var scrollRect = scroll.getBoundingClientRect();
    var baseLeft = frameRect.left - scrollRect.left + scroll.scrollLeft;
    var baseTop = frameRect.top - scrollRect.top + scroll.scrollTop;
    var clone = frame.cloneNode(true);
    clone.classList.add('reader-turn-page');
    clone.style.position = 'absolute';
    clone.style.margin = '0';
    clone.style.left = baseLeft + 'px';
    clone.style.top = baseTop + 'px';
    clone.style.width = frameRect.width + 'px';
    clone.style.height = frameRect.height + 'px';
    var body = clone.querySelector('.reader-content');
    if (body) {
      body.style.position = 'relative';
      body.style.left = (-page * pageWidth) + 'px';
    }
    clone.querySelectorAll('.reader-status').forEach(function (node) { node.hidden = true; });
    clone.querySelectorAll('[id]').forEach(function (node) { node.removeAttribute('id'); });
    return clone;
  }

  function startPageTurn(direction, targetPage) {
    if (!ready || !paged() || targetPage < 0 || targetPage >= pageCount || targetPage === currentPage()) return null;
    // The two animated copies repeat the whole chapter's layout. Bound both
    // the number of columns and the DOM/image workload before cloning it.
    if (pageCount > 48 || content.getElementsByTagName('*').length > 1200 ||
      content.getElementsByTagName('img').length > 8) return null;
    clearTurn(turnState);
    var viewRect = el.getBoundingClientRect(), rect = scroll.getBoundingClientRect();
    var overlay = document.createElement('div');
    overlay.className = 'reader-turn ' + (direction > 0 ? 'next' : 'prev');
    overlay.setAttribute('aria-hidden', 'true');
    overlay.inert = true;
    overlay.style.left = (rect.left - viewRect.left) + 'px';
    overlay.style.top = (rect.top - viewRect.top) + 'px';
    overlay.style.width = rect.width + 'px';
    overlay.style.height = rect.height + 'px';
    var under = pageSnapshot(targetPage);
    under.classList.add('reader-turn-under');
    var sheet = pageSnapshot(currentPage());
    sheet.classList.add('reader-turn-sheet');
    var fold = document.createElement('div');
    fold.className = 'reader-turn-fold';
    overlay.appendChild(under);
    overlay.appendChild(sheet);
    overlay.appendChild(fold);
    el.appendChild(overlay);
    frame.style.visibility = 'hidden';
    var state = { direction: direction, targetPage: targetPage,
      overlay: overlay, sheet: sheet, fold: fold, progress: 0, raf: 0, commit: false };
    turnState = state;
    setPageTurn(state, 0);
    return state;
  }

  function setPageTurn(state, progress) {
    if (!state || !state.sheet) return;
    var value = Math.max(0, Math.min(1, progress));
    state.progress = value;
    state.sheet.style.setProperty('--turn-t', value);
    state.overlay.style.setProperty('--turn-t', value);
    if (preferences.effect === 'curl') {
      var turn = Math.pow(value, 1.28);
      var angle = state.direction > 0 ? -turn * 178 : turn * 178;
      state.sheet.style.transformOrigin = state.direction > 0 ? 'left center' : 'right center';
      state.sheet.style.transform = 'perspective(1500px) rotateY(' + angle + 'deg) translateZ(' + (value * 1.5) + 'px)';
      state.sheet.style.boxShadow = '0 0 ' + (14 + value * 42) + 'px rgba(0,0,0,' + (.08 + value * .35) + ')';
      state.sheet.style.opacity = value > .92 ? String(Math.max(0, (1 - value) / .08)) : '1';
      var cut = 4 + value * Math.max(28, pageWidth * .34);
      var origin = state.direction > 0 ? '100% 100%' : '0% 100%';
      var mask = 'radial-gradient(circle at ' + origin + ', transparent 0 ' + cut + 'px, #000 ' + (cut + 22) + 'px)';
      state.sheet.style.maskImage = mask;
      state.sheet.style.webkitMaskImage = mask;
      state.sheet.style.clipPath = 'none';
      state.fold.style.opacity = String(Math.min(.9, value * 1.1));
    } else {
      state.sheet.style.transformOrigin = 'center';
      state.sheet.style.transform = 'translateX(' + (-state.direction * value * pageWidth) + 'px)';
      state.sheet.style.boxShadow = '0 0 ' + (value * 24) + 'px rgba(0,0,0,' + (value * .22) + ')';
      state.sheet.style.opacity = String(1 - value * .18);
      state.sheet.style.clipPath = 'none';
      state.sheet.style.maskImage = 'none';
      state.sheet.style.webkitMaskImage = 'none';
      state.fold.style.opacity = '0';
    }
  }

  function runTurn(state, target, duration, done) {
    if (!state) return;
    var from = state.progress;
    var started = performance.now();
    function step(now) {
      if (turnState !== state) return;
      var part = Math.min(1, (now - started) / duration);
      var eased = 1 - Math.pow(1 - part, 3);
      setPageTurn(state, from + (target - from) * eased);
      if (part < 1) state.raf = requestAnimationFrame(step);
      else {
        state.raf = 0;
        if (done) done();
      }
    }
    if (!animated() || duration <= 0) {
      setPageTurn(state, target);
      if (done) done();
      return;
    }
    state.raf = requestAnimationFrame(step);
  }

  function clearTurn(state) {
    if (!state) state = turnState;
    if (!state || state !== turnState) return;
    if (state.raf) cancelAnimationFrame(state.raf);
    state.overlay.remove();
    turnState = null;
    frame.style.visibility = '';
    content.removeAttribute('data-dragging');
  }

  function clearMotion() {
    if (turnState) clearTurn(turnState);
    if (chapterMotion) chapterMotion.cancel();
    chapterMotion = null;
    content.removeAttribute('data-dragging');
  }

  function goPage(target) {
    userPosition();
    showPage(target);
    stablePosition = currentPosition();
    updateControls();
    persist();
  }

  function commitPageTurn(state) {
    if (!state || turnState !== state) return;
    clearTurn(state);
    goPage(state.targetPage);
  }

  function finishPageTurn(state, commit) {
    if (!state || turnState !== state) return;
    state.commit = commit;
    runTurn(state, commit ? 1 : 0, commit ? (preferences.effect === 'curl' ? 300 : 240) : 200, function () {
      if (!state || turnState !== state) return;
      if (commit) commitPageTurn(state);
      else clearTurn(state);
    });
  }

  function pageTurn(direction, targetPage) {
    var state = animated() && startPageTurn(direction, targetPage);
    if (state) finishPageTurn(state, true);
    else goPage(targetPage);
  }

  function flushTurn() {
    if (!turnState) return;
    if (turnState.commit) commitPageTurn(turnState);
    else clearTurn(turnState);
  }

  function feature(trigger, title, html, variant, onClose) {
    if (activeSheet) activeSheet.dispose();
    // A modal intercepts hit testing against the current text. Capture that position first.
    if (ready && !layoutPosition && !stablePosition) stablePosition = currentPosition();
    activeSheet = FeatureSheet.open(el, trigger, title, html, 'reader-sheet ' + variant, onClose,
      { staticBackground: true, openDuration: 320 });
    activeSheet.panel.dataset.readerTheme = preferences.theme;
    return activeSheet;
  }

  function savePreferences() {
    clearTimeout(settingsTimer);
    settingsTimer = null;
    Books.saveSettings(preferences);
  }

  var typography = ['size', 'font', 'tracking', 'line', 'paragraph', 'margin', 'indent'];

  function keepPosition() {
    if (!ready) return;
    var pin = position();
    if (!Number.isFinite(pin.textOffset) && !pin.anchor) pin = Object.assign({}, pin,
      { textOffset: ReaderTools.visible(content, scroll, pageWidth) });
    layoutPosition = pin;
  }

  function adjust(values, reset) {
    if (values.auto) values.mode = 'scroll';
    if (values.mode === 'page') values.auto = false;
    var updated = Object.assign({}, reset ? Books.defaults : preferences, values);
    var reflow = typography.concat('mode').some(function (key) { return preferences[key] !== updated[key]; });
    if (reflow || preferences.effect !== updated.effect) {
      gesture = null;
      flushTurn();
      if (reflow) keepPosition();
      clearMotion();
    }
    if (preferences.auto !== updated.auto) autoPaused = false;
    preferences = updated;
    clearTimeout(settingsTimer);
    settingsTimer = setTimeout(savePreferences, 200);
    applyPreferences();
    if (reflow) updateLayout();
    syncReading();
    if (reflow) {
      clearTimeout(saveTimer);
      saveTimer = setTimeout(persist, 350);
    }
  }

  function settings(trigger, typeOnly) {
    // Once the sheet opens, the reader is inert and cannot be hit-tested for a text coordinate.
    keepPosition();
    function range(label, key, min, max, step, unit) {
      return '<label class="reader-setting" for="reader-' + key + '">' + label +
        '<output data-unit="' + unit + '"></output><input id="reader-' + key + '" data-pref="' + key +
        '" aria-label="' + label + '" type="range" min="' + min + '" max="' + max + '" step="' + step + '"></label>';
    }
    function choices(label, key, pairs) {
      var theme = key === 'theme';
      return '<div class="reader-choice-group" role="group" aria-label="' + label + '"><div>' + label +
        '</div><div class="' + (theme ? 'reader-theme-options' : 'reader-option-row') + '">' +
        pairs.map(function (pair) {
          return '<button type="button" data-choice="' + key + '" data-value="' + esc(pair[0]) +
            '" aria-pressed="false">' + (theme ? '<span class="reader-theme-sample" aria-hidden="true">Aa' +
            '<span class="reader-theme-check">' + svg('check') + '</span></span>' : '') +
            '<span class="reader-choice-label">' + esc(pair[1]) + '</span></button>';
        }).join('') + '</div></div>';
    }
    function check(label, key) {
      return '<label class="reader-setting">' + label + '<input type="checkbox" data-pref="' + key + '"></label>';
    }
    var typeControls = '<div class="reader-size-row"><button type="button" data-size-step="-1" aria-label="减小字号">A−</button>' +
      range('字号', 'size', 12, 42, 1, ' px') + '<button type="button" data-size-step="1" aria-label="增大字号">A+</button></div>' +
      choices('字体', 'font', [['system', '系统默认'], ['serif', '衬线'], ['sans', '无衬线'], ['local', '本地字体']]) +
      '<button class="reader-setting-action" type="button" data-import-font>导入本地字体</button><input type="file" data-font-file hidden ' +
      'accept=".ttf,.otf,.ttc,.woff,.woff2">' +
      range('字间距', 'tracking', -.5, 4, .25, ' px') +
      range('行距', 'line', 1.15, 2.6, .05, ' 倍') +
      range('段间距', 'paragraph', 0, 2.5, .05, ' em') +
      range('左右页边距', 'margin', 8, 48, 1, ' px') + check('首行缩进', 'indent') +
      '<button class="reader-setting-action" type="button" data-reader-reset>恢复默认排版</button>';
    var generalControls = choices('阅读主题', 'theme', [['system', '跟随应用'], ['light', '纯白'], ['dark', '纯黑'], ['eye', '护眼'], ['warm', '暖纸']]) +
      check('亮度跟随系统', 'systemBrightness') + range('阅读亮度', 'brightness', 1, 100, 1, '%') +
      choices('阅读模式', 'mode', [['page', '分页阅读'], ['scroll', '滚动阅读']]) +
      choices('翻页效果', 'effect', [['curl', '仿真翻页'], ['slide', '平滑滑动'], ['none', '无动画']]) +
      check('音量键翻页', 'volume') + check('自动滚动', 'auto') +
      range('自动滚动速度', 'speed', 12, 160, 1, ' px/s') +
      '<button class="reader-setting-action" type="button" data-reader-auto>暂停自动阅读</button>' +
      (format === 'txt' ? choices('文件编码', 'encoding', Books.encodings) : '') +
      '<div class="reader-utilities" role="group" aria-label="阅读工具">' + readerTools().map(function (action) {
        return '<button type="button" data-reader-operation="' + action.value + '">' + svg(action.ico) + esc(action.label) + '</button>';
      }).join('') + '</div><button class="reader-setting-action" type="button" data-reader-reset>恢复默认设置</button>';
    var change, timer;
    function flushChange() {
      clearTimeout(timer);
      timer = null;
      if (change && !disposed) {
        adjust(change);
        change = null;
        update();
      }
    }
    var panel = feature(trigger, typeOnly ? '字号' : '阅读设置',
      '<div class="reader-settings">' + (typeOnly ? typeControls : generalControls) + '</div>',
      typeOnly ? 'reader-type-sheet' : 'reader-settings-sheet', function () {
        flushChange();
        if (!disposed) persist();
      });
    var body = panel.body, file = body.querySelector('[data-font-file]');
    var controls = Array.from(body.querySelectorAll('[data-pref]'));
    function update() {
      controls.forEach(function (control) {
        var key = control.dataset.pref;
        if (key === 'systemBrightness') control.checked = preferences.brightness < 0;
        else if (control.type === 'checkbox') control.checked = preferences[key];
        else if (key === 'brightness') { control.value = preferences.brightness < 0 ? 60 : preferences.brightness; }
        else control.value = preferences[key];
        if (control.type === 'range') {
          var output = control.previousElementSibling;
          output.textContent = control.value + output.dataset.unit;
        }
      });
      var brightness = body.querySelector('[data-pref=brightness]');
      if (brightness) brightness.disabled = preferences.brightness < 0;
      if (typeOnly) {
        body.querySelector('[data-size-step="-1"]').disabled = preferences.size <= 12;
        body.querySelector('[data-size-step="1"]').disabled = preferences.size >= 42;
      }
      body.querySelectorAll('[data-choice]').forEach(function (button) {
        var key = button.dataset.choice;
        button.setAttribute('aria-pressed', button.dataset.value === (key === 'encoding' ? encoding : preferences[key]));
      });
      var local = body.querySelector('[data-choice=font][data-value=local]');
      if (local) {
        local.hidden = !fontName;
        local.title = fontName;
        if (fontName) local.setAttribute('aria-label', '本地字体 ' + fontName);
      }
      var automatic = body.querySelector('[data-reader-auto]');
      if (automatic) {
        automatic.disabled = !preferences.auto;
        automatic.textContent = autoPaused ? '恢复自动阅读' : '暂停自动阅读';
      }
    }
    body.addEventListener('click', function (event) {
      var button = event.target.closest('[data-choice], [data-size-step]');
      if (!button || button.disabled) return;
      flushChange();
      var key = button.dataset.choice, value = button.dataset.value;
      if (button.dataset.sizeStep) adjust({ size: preferences.size + Number(button.dataset.sizeStep) });
      else if (key === 'encoding') {
        if (value !== encoding) {
          persist();
          encoding = value;
          Books.save(name, { encoding: encoding });
          open();
        }
      } else adjust({ [key]: value });
      update();
    });
    body.addEventListener('input', function (event) {
      var input = event.target, key = input.dataset.pref;
      if (!key) return;
      var value = input.type === 'checkbox' ? input.checked : input.type === 'range' ? Number(input.value) : input.value;
      if (input.type === 'range' && typography.includes(key)) {
        input.previousElementSibling.textContent = input.value + input.previousElementSibling.dataset.unit;
        change = Object.assign(change || {}, { [key]: value });
        if (!timer) timer = setTimeout(flushChange, 48);
        return;
      }
      flushChange();
      if (key === 'systemBrightness') adjust({ brightness: value ? -1 : 60 });
      else adjust({ [key]: value });
      update();
    });
    body.addEventListener('change', flushChange);
    if (file) {
      body.querySelector('[data-import-font]').onclick = function () { file.click(); };
      file.addEventListener('change', async function () {
        if (!file.files.length) return;
        try {
          var before = position();
          fontName = await ReaderTools.loadFont(file.files[0]);
          if (!disposed) { layoutPosition = before; adjust({ font: 'local' }); update(); }
        } catch (error) { toast(error.message || '导入字体失败'); }
        finally { file.value = ''; }
      });
    }
    var automatic = body.querySelector('[data-reader-auto]');
    if (automatic) automatic.onclick = function () { autoPaused = !autoPaused; syncReading(); update(); };
    body.querySelectorAll('[data-reader-operation]').forEach(function (button) {
      button.onclick = function () { panel.close(function () { runTool(button.dataset.readerOperation, trigger); }); };
    });
    body.querySelector('[data-reader-reset]').onclick = function () {
      flushChange();
      if (typeOnly) {
        var defaults = {};
        typography.forEach(function (key) { defaults[key] = Books.defaults[key]; });
        adjust(defaults);
      } else adjust({}, true);
      update();
    };
    update();
  }

  function chapterNumber(text) {
    var number = '0-9零〇一二两三四五六七八九十百千万';
    var title = new RegExp('^第\\s*([' + number + ']+)\\s*[章节回话卷]').exec(text);
    var raw = title ? title[1] : new RegExp('^(?:第\\s*)?([' + number + ']+)(?:\\s*[章节回话卷])?$').exec(text)?.[1];
    if (!raw) return null;
    if (/^\d+$/.test(raw)) return Number(raw);
    var digits = '零一二三四五六七八九', units = {十:10, 百:100, 千:1000};
    raw = raw.replace(/〇/g, '零').replace(/两/g, '二');
    if (!/[十百千万]/.test(raw)) return Number(Array.from(raw, function (char) { return digits.indexOf(char); }).join(''));
    var total = 0, part = 0, digit = 0;
    for (var char of raw) {
      if (char === '万') { total += (part + digit) * 10000; part = digit = 0; }
      else if (units[char]) { part += (digit || 1) * units[char]; digit = 0; }
      else digit = digits.indexOf(char);
    }
    return total + part + digit;
  }

  function tableOfContents(trigger) {
    if (!book) return;
    var height = 54, frameId = 0, list = book.toc, filtered = list;
    var current = currentChapter();
    var searchable = list.map(function (item) {
      var title = item.title.normalize('NFKC').toLowerCase();
      return {item: item, title: title, number: chapterNumber(title)};
    });
    var panel = feature(trigger, '目录',
      '<p class="reader-toc-book">' + esc(book.title) + ' · ' + list.length + ' 章</p>' +
      '<label class="reader-toc-search">' + svg('search') +
      '<input type="search" aria-label="搜索章节" placeholder="搜索章节名称或编号"></label>' +
      '<div class="reader-toc-list" role="group" aria-label="章节列表"><div class="reader-toc-track"></div></div>',
      'reader-toc-sheet', function () { cancelAnimationFrame(frameId); });
    var input = panel.body.querySelector('input'), viewport = panel.body.querySelector('.reader-toc-list');
    var track = viewport.firstElementChild;
    function centerCurrent() {
      viewport.scrollTop = Math.max(0, current * height - viewport.clientHeight / 2 + height / 2);
    }
    function render() {
      var first = Math.max(0, Math.floor(viewport.scrollTop / height) - 4);
      var last = Math.min(filtered.length, first + Math.ceil(viewport.clientHeight / height) + 9);
      track.style.height = filtered.length ? filtered.length * height + 'px' : 'auto';
      track.innerHTML = filtered.length ? filtered.slice(first, last).map(function (item, slot) {
        var selected = item === list[current];
        return '<button type="button" class="reader-toc-item" style="top:' + ((first + slot) * height) +
          'px" data-chapter-row="' + (first + slot) + '"' + (selected ? ' aria-current="true"' : '') +
          '><span>' + esc(item.title) + '</span>' + (selected ? '<small>正在阅读</small>' : '') + '</button>';
      }).join('') : '<p class="reader-toc-empty">没有匹配章节</p>';
    }
    input.addEventListener('input', function () {
      var query = input.value.trim().normalize('NFKC').toLowerCase();
      var number = /^(?:第\s*)?[\d零〇一二两三四五六七八九十百千万]+(?:\s*[章节回话卷])?$/.test(query) ? chapterNumber(query) : null;
      filtered = query ? searchable.filter(function (entry) {
        return number === null ? entry.title.includes(query) : entry.number === number;
      }).map(function (entry) { return entry.item; }) : list;
      viewport.scrollTop = 0;
      render();
      if (!query) { centerCurrent(); render(); }
    });
    viewport.addEventListener('scroll', function () {
      cancelAnimationFrame(frameId);
      frameId = requestAnimationFrame(render);
    }, { passive: true });
    viewport.addEventListener('click', function (event) {
      var row = event.target.closest('[data-chapter-row]');
      if (!row) return;
      var item = filtered[Number(row.dataset.chapterRow)];
      panel.close(function () {
        if (!disposed) goChapter(list.indexOf(item));
      });
    });
    render();
    centerCurrent();
    render();
  }

  function notes() { return Books.record(name).annotations || []; }
  function inSection(item) {
    var section = book.sections[index];
    return item.path ? item.path === section.path : item.index === index;
  }
  function paintMarks() {
    var source = content.textContent;
    var related = notes().filter(function (item) {
      return inSection(item) && source.slice(item.start, item.end) === item.quote;
    });
    ReaderTools.marks(content, related, activeHit && inSection(activeHit) ? activeHit : null);
  }

  function updateFind() {
    var shown = activeResult >= 0;
    findNav.hidden = !shown;
    if (shown) {
      findNav.querySelector('span').textContent = (activeResult + 1) + ' / ' + searchResults.total;
      findNav.querySelector('[data-act=findPrev]').disabled = activeResult === 0;
      findNav.querySelector('[data-act=findNext]').disabled = activeResult === searchResults.total - 1;
    }
  }

  function findResult(target) {
    if (!ready || !searchResults || target < 0 || target >= searchResults.total) return;
    var hit;
    try { hit = searchResults.list(target, 1)[0]; } catch (error) { return toast('书籍内容已变化，请重新搜索'); }
    if (!hit) return;
    activeResult = target;
    activeHit = hit;
    updateFind();
    activate({ index: hit.index, textOffset: hit.start, fraction: 0 });
  }

  function clearFind() {
    var pin = position();
    activeResult = -1;
    activeHit = null;
    updateFind();
    if (ready) {
      paintMarks();
      layoutPosition = pin;
      updateLayout();
    }
  }

  function search(trigger) {
    if (!book) return;
    var panel = feature(trigger, '全书搜索',
      '<form class="reader-search-form"><input aria-label="搜索关键词" type="search" maxlength="100" placeholder="搜索全书">' +
      '<button type="submit">搜索</button><button type="button" data-search-cancel disabled>取消</button></form>' +
      '<p class="reader-search-status" role="status"></p><div class="reader-results"></div>', 'reader-search-sheet',
      function () { searchId++; });
    var form = panel.body.querySelector('form'), input = form.querySelector('input');
    var results = panel.body.querySelector('.reader-results'), message = panel.body.querySelector('[role=status]');
    var cancel = form.querySelector('[data-search-cancel]'), pageSize = 72;
    input.value = query;
    if (searchResults) showResults(Math.max(0, Math.floor(activeResult / pageSize)) * pageSize);

    function showResults(first) {
      var hits;
      try { hits = searchResults.list(first, pageSize); } catch (error) {
        message.textContent = '书籍内容已变化，请重新搜索';
        return;
      }
      var batch = document.createDocumentFragment();
      hits.forEach(function (hit, i) {
        var row = document.createElement('button'), name = document.createElement('strong');
        var excerpt = document.createElement('span'), mark = document.createElement('mark');
        row.type = 'button';
        row.dataset.hit = first + i;
        name.textContent = book.sections[hit.index].title;
        mark.textContent = hit.value;
        excerpt.append(hit.before, mark, hit.after);
        row.append(name, excerpt);
        batch.appendChild(row);
      });
      if (first > 0) batch.appendChild(pageButton('上一组结果', first - pageSize));
      if (first + hits.length < searchResults.total) batch.appendChild(pageButton('下一组结果', first + pageSize));
      results.replaceChildren(batch);
      panel.body.scrollTop = 0;

      function pageButton(label, offset) {
        var button = document.createElement('button');
        button.type = 'button';
        button.textContent = label;
        button.dataset.resultsOffset = offset;
        return button;
      }
    }

    results.addEventListener('click', function (event) {
      var more = event.target.closest('[data-results-offset]');
      if (more) return showResults(Number(more.dataset.resultsOffset));
      var row = event.target.closest('[data-hit]');
      if (row) panel.close(function () { findResult(Number(row.dataset.hit)); });
    });
    cancel.onclick = function () {
      searchId++;
      cancel.disabled = true;
      message.textContent = '已取消搜索';
    };
    form.addEventListener('submit', async function (event) {
      event.preventDefault();
      var term = input.value.trim();
      if (!term) { cancel.click(); message.textContent = '请输入搜索关键词'; return; }
      var token = ++searchId, searched = book;
      function current() { return token === searchId && !disposed && searched === book; }
      clearFind();
      query = term;
      searchResults = null;
      results.replaceChildren();
      cancel.disabled = false;
      message.textContent = '正在搜索…';
      var result = await ReaderTools.search(searched, term, current, function (section, found) {
        if (current()) message.textContent = '已搜索 ' + section + ' / ' + book.sections.length + '，找到 ' + found + ' 处';
      });
      if (!current()) return;
      cancel.disabled = true;
      searchResults = result;
      message.textContent = (result.total ? '找到 ' + result.total + ' 处' : '未找到匹配') +
        (result.unreadable ? ' · ' + result.unreadable + ' 节无法读取' : '');
      showResults(0);
    });
  }

  function updateSelection() {
    cancelAnimationFrame(selectionFrame);
    selectionFrame = requestAnimationFrame(function () {
      if (disposed || !ready || $app.inert) return;
      selectionPin = ReaderTools.selection(content);
      selectionMenu.hidden = !selectionPin;
    });
  }

  async function annotate(action) {
    if (!selectionPin || !ready) return;
    var selected = selectionPin, section = book.sections[index], savedIndex = index, savedName = name;
    window.getSelection().removeAllRanges();
    selectionMenu.hidden = true;
    if (action === 'copyText') {
      toast(await NativeActions.copy(selected.quote) ? '已复制文字' : '复制失败');
      return;
    }
    if (selected.quote.length > 4096) return toast('请选择不超过 4096 字的正文');
    var annotation = Object.assign({}, selected, { index: savedIndex, path: section.path || '',
      kind: action === 'addNote' ? 'note' : action === 'excerpt' ? 'excerpt' : 'line',
      id: String(Date.now()) + '-' + Math.random().toString(36).slice(2, 8), note: '' });
    if (action === 'addNote') {
      var value = await inputBox('添加阅读笔记', '', '写下你的想法');
      if (value == null || disposed || !value.trim()) return;
      annotation.note = value.slice(0, 3000);
    }
    if (disposed || savedName !== name) return;
    var existing = notes();
    if (existing.some(function (item) { return item.index === savedIndex && item.start === annotation.start &&
        item.end === annotation.end && item.kind === annotation.kind && item.note === annotation.note; })) {
      return toast('已保存这段文字');
    }
    if (!saveNotes([annotation].concat(existing))) return;
    toast(action === 'underline' ? '已划线' : action === 'excerpt' ? '已保存摘录' : '已添加笔记');
  }

  function saveNotes(records) {
    var pin = position();
    if (!Books.save(name, { annotations: records })) {
      toast('阅读记录保存失败，存储空间可能不足');
      return false;
    }
    if (ready) { paintMarks(); layoutPosition = pin; updateLayout(); }
    return true;
  }

  function showNotes(trigger) {
    if (!book) return;
    var list = notes();
    var panel = feature(trigger, '阅读笔记', '<div class="reader-results reader-notes">' +
      (list.length ? list.map(function (item, i) {
        var section = book.sections[item.index], kind = { line: '划线', excerpt: '摘录', note: '笔记' };
        return '<div class="reader-note"><button type="button" data-note-jump="' + i + '"><strong>' +
          esc((kind[item.kind] || '笔记') + (section ? ' · ' + section.title : '')) + '</strong><span>' +
          esc(item.quote.slice(0, 220)) + '</span>' + (item.note ? '<small>' + esc(item.note) + '</small>' : '') +
          '</button><div class="reader-note-actions"><button type="button" data-note-edit="' + i + '">编辑</button>' +
          '<button type="button" data-note-delete="' + i + '">删除</button></div></div>';
      }).join('') : '<p>长按正文选择文字后，可保存划线、笔记或摘录。</p>') + '</div>', 'reader-notes-sheet');
    panel.body.addEventListener('click', function (event) {
      var button = event.target.closest('button');
      if (!button) return;
      if ('noteJump' in button.dataset) {
        var item = list[Number(button.dataset.noteJump)];
        panel.close(function () {
          var where = item.path ? book.sections.findIndex(function (section) { return section.path === item.path; }) : item.index;
          if (where < 0 || where >= book.sections.length) return toast('无法找到原文位置');
          activate({ index: where, textOffset: item.start, fraction: 0 });
        });
      } else if ('noteEdit' in button.dataset || 'noteDelete' in button.dataset) {
        var editing = 'noteEdit' in button.dataset, selected = list[Number(editing ? button.dataset.noteEdit : button.dataset.noteDelete)];
        panel.close(async function () {
          var answer = editing ? await inputBox('编辑阅读笔记', selected.note, '笔记') :
            await confirmBox('删除这条阅读记录？', '删除');
          if (disposed) return;
          if (editing && answer != null) saveNotes(notes().map(function (entry) {
            return entry.id === selected.id ? Object.assign({}, entry, { note: answer.slice(0, 3000) }) : entry;
          }));
          if (!editing && answer) saveNotes(notes().filter(function (entry) { return entry.id !== selected.id; }));
          showNotes(trigger);
        });
      }
    });
  }

  function flushTime() {
    if (!readStart) return;
    var now = Date.now();
    Books.addTime(name, Math.max(readStart, now - 20000), now);
    readStart = now;
  }

  function syncReading() {
    if (disposed || document.hidden || !ready) {
      flushTime();
      clearInterval(readTimer);
      readStart = 0;
      cancelAnimationFrame(autoFrame);
      autoFrame = autoLast = 0;
      return;
    }
    if (!readStart) {
      readStart = Date.now();
      readTimer = setInterval(flushTime, 10000);
    }
    if (preferences.auto && !autoPaused && !autoFrame) autoFrame = requestAnimationFrame(autoScroll);
    if (!preferences.auto || autoPaused) {
      cancelAnimationFrame(autoFrame);
      autoFrame = autoLast = 0;
    }
  }
  function autoScroll(now) {
    if (!disposed && !document.hidden && ready && preferences.auto && !autoPaused) {
      var elapsed = autoLast ? Math.min(60, now - autoLast) : 0;
      autoLast = now;
      if (!$app.inert && !gesture && (!selectionPin || selectionMenu.hidden)) {
        autoRemainder += elapsed * preferences.speed / 1000;
        var distance = Math.floor(autoRemainder);
        autoRemainder -= distance;
        if (distance) {
          if (scroll.scrollTop >= maxScroll() - 1) {
            if (index + 1 < book.sections.length) activate({ index: index + 1, fraction: 0 });
            else return stopAuto();
          } else {
            userPosition();
            scroll.scrollTop += distance;
          }
        }
      }
      autoFrame = requestAnimationFrame(autoScroll);
    } else { autoFrame = autoLast = 0; }
  }
  function stopAuto() {
    autoFrame = autoLast = 0;
    adjust({ auto: false });
  }

  function readingTime() {
    flushTime();
    function time(ms) {
      var min = Math.floor(ms / 60000);
      return min >= 60 ? Math.floor(min / 60) + ' 小时 ' + min % 60 + ' 分钟' :
        min ? min + ' 分钟' : Math.floor(ms / 1000) + ' 秒';
    }
    var all = Books.stats(), current = Books.stats(name);
    sheet('阅读时长', [
      { label: '今日阅读', side: time(all.today) }, { label: '累计阅读', side: time(all.total) },
      { label: '本书累计', side: time(current.total) }
    ]);
  }

  function addBookmark() {
    if (!ready) return;
    var list = (Books.record(name).bookmarks || []).slice();
    var pin = Object.assign({ title: book.sections[index].title, savedAt: Date.now() }, position());
    if (list.some(function (item) { return item.index === index && Math.abs(item.fraction - pin.fraction) < .002 &&
        (item.anchor || '') === (pin.anchor || ''); })) return toast('此位置已有书签');
    list.unshift(pin);
    Books.save(name, { bookmarks: list.slice(0, 100) });
    toast('已添加书签');
  }

  async function bookmarks() {
    if (!ready) return;
    var list = Books.record(name).bookmarks || [];
    if (!list.length) return toast('还没有书签');
    var selection = await sheet('书签', list.map(function (pin, i) {
      return { label: pin.title, value: i, side: Math.round(pin.fraction * 100) + '%' };
    }));
    if (disposed || selection == null) return;
    var action = await sheet('书签操作', [{ label: '跳转到书签', value: 'open' }, { label: '删除书签', value: 'remove' }]);
    if (disposed || !action) return;
    if (action === 'open') activate(list[selection]);
    else Books.save(name, { bookmarks: list.filter(function (_, i) { return i !== selection; }) });
  }

  async function rename() {
    var extension = '.' + name.split('.').pop();
    var value = await inputBox('重命名书籍', name.slice(0, -extension.length), '书名');
    if (disposed || value == null) return;
    value = value.trim();
    if (!value || /[/\\\u0000-\u001f]/.test(value) || value.length + extension.length > 200) return toast('书名无效');
    var destination = value + extension;
    if (destination === name) return;
    persist();
    if (!await Bridge.rename(name, destination)) return toast('重命名失败，可能已有同名文件');
    Books.rename(name, destination);
    ShelfRecent.rename(name, destination);
    name = params.name = destination;
    if (!disposed) { open(); toast('已重命名'); }
  }

  function readerTools() {
    var actions = [
      { ico: 'search', label: '全书搜索', value: 'search' }, { ico: 'pencil', label: '阅读笔记', value: 'notes' },
      { ico: 'plus', label: '添加书签', value: 'add' }, { ico: 'book', label: '书签', value: 'bookmarks' },
      { ico: 'info', label: '阅读时长', value: 'time' },
      { ico: 'share', label: '导出原文件', value: 'export' }, { ico: 'pencil', label: '重命名', value: 'rename' }
    ];
    if (format === 'txt' && book && book.encoding === 'utf-8') {
      actions.push({ ico: 'file-code', label: '编辑纯文本', value: 'edit' });
    }
    return actions;
  }

  async function runTool(action, anchor) {
    if (disposed) return;
    if (action === 'search') return search(anchor);
    if (action === 'notes') return showNotes(anchor);
    if (action === 'time') return readingTime();
    if (action === 'add') return addBookmark();
    if (action === 'bookmarks') return bookmarks();
    if (action === 'rename') return rename().catch(function () { toast('重命名失败'); });
    if (action === 'export') {
      try { toast(await Books.exportFile(name) ? '已导出' : '导出失败'); }
      catch (error) { toast('导出失败'); }
    }
    if (action === 'edit') Nav.go('editor', { name: name, mode: 'read' });
  }

  el.addEventListener('click', function (event) {
    var button = event.target.closest('[data-act]');
    if (!button) return;
    switch (button.dataset.act) {
      case 'back': Nav.back(false); break;
      case 'toc': tableOfContents(button); break;
      case 'type': settings(button, true); break;
      case 'settings': settings(button); break;
      case 'chapterPrev': goChapter(currentChapter() - 1); break;
      case 'chapterNext': goChapter(currentChapter() + 1); break;
      case 'findPrev': findResult(activeResult - 1); break;
      case 'findNext': findResult(activeResult + 1); break;
      case 'clearFind': clearFind(); break;
      case 'copyText': case 'underline': case 'addNote': case 'excerpt': annotate(button.dataset.act); break;
    }
  });
  chapterSlider.addEventListener('input', function () {
    if (!ready) return;
    chapterPreview = Number(chapterSlider.value);
    updateControls();
  });
  chapterSlider.addEventListener('change', function () {
    if (!ready) return;
    var target = Number(chapterSlider.value);
    chapterPreview = null;
    if (target === currentChapter()) updateControls();
    else goChapter(target);
  });
  chapterSlider.addEventListener('pointercancel', function () {
    chapterPreview = null;
    updateControls();
  });
  scroll.addEventListener('scroll', function () {
    clearTimeout(saveTimer);
    if (ready) {
      if (!layoutPosition && dimensions === scroll.clientWidth + ':' + scroll.clientHeight) {
        var pin = currentPosition();
        if (!stablePosition || pin.textOffset != null || pin.imageIndex != null) stablePosition = pin;
      }
      saveTimer = setTimeout(persist, 650);
    }
    updateControls();
  }, { passive: true });
  scroll.addEventListener('wheel', userPosition, { passive: true });
  scroll.addEventListener('keydown', function (event) {
    if (event.target !== scroll) return;
    if (event.key === 'Enter') {
      event.preventDefault();
      if (!event.repeat) toggleChrome();
      return;
    }
    userPosition();
    if (preferences.mode !== 'page') return;
    if (['ArrowLeft', 'PageUp', 'ArrowRight', 'PageDown', ' '].indexOf(event.key) < 0) return;
    event.preventDefault();
    turn(event.key === 'ArrowLeft' || event.key === 'PageUp' || event.shiftKey ? -1 : 1);
  });
  scroll.addEventListener('pointerdown', function (event) {
    if (!event.isPrimary || event.button !== 0 || event.target.closest('button, a')) return;
    flushTurn();
    clearMotion();
    var area = scroll.getBoundingClientRect();
    gesture = { id: event.pointerId, x: event.clientX, y: event.clientY, time: event.timeStamp, axis: '',
      lastX: event.clientX, lastTime: event.timeStamp, speed: 0, direction: 0, pageTurn: null,
      canTurn: preferences.mode === 'page' && event.clientX - area.left > 24 && area.right - event.clientX > 24 };
  });
  scroll.addEventListener('pointermove', function (event) {
    if (!gesture || gesture.id !== event.pointerId) return;
    var dx = event.clientX - gesture.x, dy = event.clientY - gesture.y;
    if (!gesture.axis) {
      if (Math.max(Math.abs(dx), Math.abs(dy)) <= 9) return;
      var selected = window.getSelection();
      gesture.axis = gesture.canTurn && Math.abs(dx) > Math.abs(dy) * 1.25 &&
        event.timeStamp - gesture.time < 450 && (!selected || selected.isCollapsed) ? 'x' : 'y';
      if (gesture.axis === 'y') userPosition();
      else {
        try { scroll.setPointerCapture(event.pointerId); } catch (error) {}
        content.dataset.dragging = '';
      }
    }
    if (gesture.axis !== 'x') return;
    if (event.cancelable) event.preventDefault();
    if (event.timeStamp > gesture.lastTime) {
      gesture.speed = (event.clientX - gesture.lastX) / (event.timeStamp - gesture.lastTime);
    }
    gesture.lastX = event.clientX;
    gesture.lastTime = event.timeStamp;
    var direction = dx < 0 ? 1 : -1;
    if (direction !== gesture.direction) {
      if (gesture.pageTurn) clearTurn(gesture.pageTurn);
      gesture.direction = direction;
      gesture.pageTurn = animated() ? startPageTurn(direction, currentPage() + direction) : null;
    }
    if (gesture.pageTurn && pageWidth) {
      setPageTurn(gesture.pageTurn, Math.abs(dx) / pageWidth);
    }
  });
  scroll.addEventListener('pointerup', function (event) {
    var start = gesture;
    if (!start || start.id !== event.pointerId) return;
    gesture = null;
    var dx = event.clientX - start.x, dy = event.clientY - start.y;
    var selection = window.getSelection();
    if (start.axis === 'x') {
      var velocity = event.timeStamp - start.lastTime < 100 && Math.sign(start.speed) === Math.sign(dx) ? Math.abs(start.speed) : 0;
      var distance = Math.max(44, Math.min(105, scroll.clientWidth * .2));
      var commit = (!selection || selection.isCollapsed) && (Math.abs(dx) >= distance || Math.abs(dx) >= 25 && velocity >= .38);
      content.removeAttribute('data-dragging');
      var direction = dx < 0 ? 1 : -1;
      if (start.pageTurn && direction === start.direction) return finishPageTurn(start.pageTurn, commit);
      if (start.pageTurn) clearTurn(start.pageTurn);
      if (commit && canTurn(direction)) turn(direction);
      return;
    }
    if (event.target.closest('button, a') || start.axis || Math.abs(dx) > 9 || Math.abs(dy) > 9 || event.timeStamp - start.time > 450 ||
        selection && !selection.isCollapsed) return;
    var area = scroll.getBoundingClientRect(), point = event.clientX - area.left;
    if (point < area.width * .28) { if (start.canTurn && canTurn(-1)) turn(-1); }
    else if (point > area.width * .72) { if (start.canTurn && canTurn(1)) turn(1); }
    else if (event.clientY > area.top + area.height * .25 && event.clientY < area.bottom - area.height * .25) toggleChrome();
  });
  scroll.addEventListener('pointercancel', function (event) {
    if (!gesture || gesture.id !== event.pointerId) return;
    var state = gesture.pageTurn;
    gesture = null;
    content.removeAttribute('data-dragging');
    if (state) finishPageTurn(state, false);
  });

  function background() {
    if (document.hidden) { gesture = null; flushTurn(); clearMotion(); persist(); }
    syncReading();
  }
  function motionChanged() { if (!animated()) { gesture = null; flushTurn(); clearMotion(); } }
  function appearanceChanged() {
    setTimeout(function () {
      if (disposed) return;
      nativeReaderDark = null;
      applyPreferences();
    }, 32);
  }
  selectionMenu.addEventListener('pointerdown', function (event) { event.preventDefault(); });
  document.addEventListener('selectionchange', updateSelection);
  document.addEventListener('visibilitychange', background);
  document.addEventListener('xj:appearance', appearanceChanged);
  window.addEventListener('pagehide', background);
  window.addEventListener('xj:motionchange', motionChanged);
  el.__readerVolume = function (direction) {
    if (preferences.volume && (direction === -1 || direction === 1)) turn(direction);
  };
  el.__cleanup = function () {
    flushTurn();
    if (activeSheet) activeSheet.dispose();
    persist();
    if (settingsTimer) savePreferences();
    disposed = true;
    syncReading();
    if (observer) observer.disconnect();
    clearMotion();
    cancelAnimationFrame(selectionFrame);
    releaseImages();
    NativeActions.call('endReader');
    Bridge.theme(document.documentElement.classList.contains('dark'));
    document.removeEventListener('visibilitychange', background);
    document.removeEventListener('selectionchange', updateSelection);
    document.removeEventListener('xj:appearance', appearanceChanged);
    window.removeEventListener('pagehide', background);
    window.removeEventListener('xj:motionchange', motionChanged);
  };
  applyPreferences();
  ReaderTools.loadFont().then(function (loaded) {
    fontName = loaded;
    if (!disposed && ready && preferences.font === 'local') updateLayout();
  }).catch(function () {});
  open();
};
