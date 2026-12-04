import { EditorView, lineNumbers } from '@codemirror/view';

// Android passes plain text to the system clipboard over Binder. Leave room
// for the UTF-16 string, parcel metadata and other work in the process.
const clipboardLimit = 400_000;

export function mobileClipboard(notice) {
  function protectClipboard(event, view) {
    const browser = view.dom.ownerDocument.defaultView;
    if (!event.isTrusted || !/\bAndroid\b/.test(browser.navigator.userAgent)) return false;
    let length = 0;
    for (const range of view.state.selection.ranges) {
      length += range.empty ? view.state.doc.lineAt(range.from).length : range.to - range.from;
    }
    if (length <= clipboardLimit) return false;
    event.preventDefault();
    notice(event.type === 'cut' ? '选区过大，请分段剪切。正文已保留。' : '选区过大，请分段复制。');
    return true;
  }

  return EditorView.domEventHandlers({copy: protectClipboard, cut: protectClipboard});
}

export function mobileLineNumbers() {
  return lineNumbers({
      domEventHandlers: {
        contextmenu(view, block, event) {
          // Chromium hit-tests the actual number on a long press. The initial
          // pointerdown can target the adjoining fold gutter via touch adjustment.
          const isTouch = event.pointerType === 'touch' || event.sourceCapabilities?.firesTouchEvents;
          if (!event.isTrusted || !isTouch || view.composing) return false;
          const { doc } = view.state;
          const line = doc.lineAt(block.from);
          view.dispatch({
            selection: {anchor: line.from, head: Math.min(line.to + 1, doc.length)},
            userEvent: 'select.pointer'
          });
          view.focus();
          return true;
        }
      }
    });
}
