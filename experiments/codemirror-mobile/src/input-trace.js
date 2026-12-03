import { Transaction } from '@codemirror/state';

const observed = ['compositionstart', 'compositionupdate', 'compositionend', 'beforeinput', 'input',
  'focus', 'blur', 'selectionchange', 'contextmenu', 'copy', 'cut', 'paste'];
const maxEntries = 512;

export function inputTrace(host, identify, snapshot) {
  let entries = [];
  let seen = new WeakMap();
  let sequence = 0;
  let controller;
  function push(record) {
    entries.push({ seq: ++sequence, ms: Math.round(performance.now() * 10) / 10, ...record });
    if (entries.length > maxEntries) entries.shift();
  }
  function observe(scope, event) {
    let stored = seen.get(event);
    if (stored) {
      stored.scopes.push(scope);
      return;
    }
    const selection = document.getSelection();
    const target = event.type === 'selectionchange' ? selection?.anchorNode || document.activeElement : event.target;
    const engine = identify(target);
    if (!engine && !['focus', 'blur', 'selectionchange'].includes(event.type)) return;
    stored = { type: event.type, scopes: [scope], target: engine || 'outside',
      trusted: event.isTrusted, connected: target?.isConnected ?? null, focus: identify(document.activeElement),
      inputType: typeof event.inputType === 'string' ? event.inputType : null,
      isComposing: typeof event.isComposing === 'boolean' ? event.isComposing : null,
      dataLength: typeof event.data === 'string' ? event.data.length : null,
      ...snapshot(engine)
    };
    seen.set(event, stored);
    push(stored);
    // push adds sequence and time without retaining the event or its text payload.
    seen.set(event, entries.at(-1));
  }
  return {
    enable(on) {
      if (!on) {
        controller?.abort();
        controller = undefined;
        entries = [];
        seen = new WeakMap();
        sequence = 0;
      } else if (!controller) {
        controller = new AbortController();
        for (const [target, scope] of [[window, 'window'], [document, 'document'], [host, 'editor']]) {
          for (const type of observed) {
            target.addEventListener(type, event => observe(scope, event), {capture: true, signal: controller.signal});
          }
        }
        document.addEventListener('visibilitychange', () => {
          push({type: 'visibilitychange', hidden: document.hidden, ...snapshot()});
        }, {signal: controller.signal});
      }
    },
    transaction(update) {
      if (!controller) return;
      for (const transaction of update.transactions) {
        if (!transaction.docChanged && !transaction.selection) continue;
        push({type: 'transaction', target: 'cm6', userEvent: transaction.annotation(Transaction.userEvent) || null,
          lengthBefore: transaction.startState.doc.length, length: transaction.state.doc.length,
          anchor: transaction.state.selection.main.anchor, head: transaction.state.selection.main.head,
          composing: update.view.composing, compositionStarted: update.view.compositionStarted});
      }
    },
    checkpoint(name) {
      if (controller) push({type: 'checkpoint', name, ...snapshot()});
    },
    read: () => entries.map(record => ({...record, scopes: record.scopes?.slice()})),
    clear() { entries = []; sequence = 0; seen = new WeakMap(); }
  };
}
