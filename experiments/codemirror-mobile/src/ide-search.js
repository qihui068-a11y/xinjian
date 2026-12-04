import {
  closeSearchPanel, findNext, findPrevious, getSearchQuery, replaceAll, replaceNext, search, SearchQuery, setSearchQuery
} from '@codemirror/search';

export const projectSearch = search({top: true, createPanel: view => {
  const dom = document.createElement('form');
  dom.className = 'xj-cm-search';
  dom.innerHTML = '<div><input name="search" main-field aria-label="查找当前文件" placeholder="查找当前文件" maxlength="240">' +
    '<button type="button" data-cmd="prev">上一处</button><button type="submit">下一处</button>' +
    '<button type="button" data-cmd="close" aria-label="关闭查找">×</button></div>' +
    '<div><input name="replace" aria-label="替换为" placeholder="替换为">' +
    '<button type="button" data-cmd="replace">替换</button><button type="button" data-cmd="all">全部替换</button></div>' +
    '<div class="xj-cm-search-options"><label><input name="caseSensitive" type="checkbox">区分大小写</label>' +
    '<label><input name="wholeWord" type="checkbox">全词</label><label><input name="regexp" type="checkbox">正则</label>' +
    '<small role="status"></small></div>';
  const controls = dom.elements;
  const status = dom.querySelector('[role=status]');
  let timer, query;
  function read() {
    return new SearchQuery({search: controls.search.value, replace: controls.replace.value,
      caseSensitive: controls.caseSensitive.checked, wholeWord: controls.wholeWord.checked,
      regexp: controls.regexp.checked});
  }
  function renderCount() {
    clearTimeout(timer);
    const state = view.state;
    const current = query;
    timer = setTimeout(() => {
      if (!current.search) { status.textContent = ''; return; }
      if (!current.valid) { status.textContent = '无效的表达式'; return; }
      if (current.regexp && state.doc.length > 200_000) {
        status.textContent = '大文件不预统计正则匹配';
        return;
      }
      let count = 0;
      const deadline = performance.now() + 30;
      for (const _ of current.getCursor(state)) {
        count++;
        if (count >= 1000 || (count % 32 === 0 && performance.now() > deadline)) {
          status.textContent = '至少 ' + count + ' 处';
          return;
        }
      }
      status.textContent = count + ' 处';
    }, 110);
  }
  function sync() {
    query = getSearchQuery(view.state);
    for (const name of ['search', 'replace']) controls[name].value = query[name];
    for (const name of ['caseSensitive', 'wholeWord', 'regexp']) controls[name].checked = query[name];
    renderCount();
  }
  function commit() {
    const next = read();
    if (!query.eq(next)) view.dispatch({effects: setSearchQuery.of(next)});
    return next.valid;
  }
  dom.addEventListener('input', event => { if (!event.isComposing) commit(); });
  dom.addEventListener('compositionend', commit);
  dom.addEventListener('submit', event => {
    event.preventDefault();
    if (commit()) findNext(view);
  });
  dom.addEventListener('keydown', event => {
    if (event.key !== 'Enter' || !event.shiftKey || event.isComposing) return;
    event.preventDefault();
    if (commit()) findPrevious(view);
  });
  dom.addEventListener('click', async event => {
    const command = event.target.closest('button')?.dataset.cmd;
    if (command === 'close') { closeSearchPanel(view); return; }
    if (!command || !commit()) return;
    if (command === 'prev') findPrevious(view);
    if (command === 'replace') replaceNext(view);
    if (command === 'all') {
      const state = view.state;
      if (await window.confirmBox('替换当前文件中的全部匹配？', '全部替换') &&
          view.dom.isConnected && view.state.doc === state.doc && getSearchQuery(view.state).eq(getSearchQuery(state))) {
        replaceAll(view);
      }
    }
  });
  sync();
  return {
    dom,
    update(update) {
      if (!query.eq(getSearchQuery(update.state))) sync();
      else if (update.docChanged) renderCount();
    },
    destroy() { clearTimeout(timer); }
  };
}});
