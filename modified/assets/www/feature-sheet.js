/* Shared bottom sheet for reader tools and community information. */
'use strict';

var FeatureSheet = (function () {
  function open(owner, trigger, title, body, variant, onClose, options) {
    options = options || {};
    var mask = document.createElement('div');
    mask.className = 'mask workspace-sheet-mask';
    mask.innerHTML = '<section class="sheet workspace-sheet feature-sheet ' + (variant || '') +
      '" role="dialog" aria-modal="true" aria-label="' + esc(title) + '">' +
      '<header class="workspace-sheet-header"><div class="sheet-grab" aria-hidden="true"></div>' +
      '<div class="read-sheet-bar"><h1>' + esc(title) + '</h1>' +
      '<button type="button" class="workspace-sheet-close" aria-label="关闭">' +
      '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg></button></div></header>' +
      '<div class="feature-sheet-body">' + body + '</div></section>';
    var closeButton = mask.querySelector('.workspace-sheet-close');
    var panel = mask.querySelector('.feature-sheet');
    var previousInert = $app.inert, closing = false, after, layer;
    document.body.appendChild(mask);
    $app.inert = true;
    layer = Back.open(function () { close(); });

    function close(done, immediately) {
      if (closing) {
        if (immediately) { after = null; mask.__dismiss(null, true); }
        return;
      }
      closing = true;
      after = done;
      if (onClose) onClose();
      mask.__dismiss(function () {
        Back.done(layer);
        $app.inert = previousInert;
        if (after) after();
        else if (!immediately && trigger && trigger.isConnected) trigger.focus({ preventScroll: true });
      }, immediately);
    }

    GestureMotion.workspaceSheet(mask, function () { close(); }, options.staticBackground ? null : owner,
      function () { return Back.isTop(layer); }, options.openDuration);
    closeButton.onclick = function () { close(); };
    mask.onclick = function (event) { if (event.target === mask) close(); };
    mask.addEventListener('keydown', function (event) {
      if (!Back.isTop(layer)) return;
      if (event.key === 'Escape') { event.preventDefault(); close(); }
      if (event.key !== 'Tab') return;
      var controls = Array.from(mask.querySelectorAll('button, input, select, textarea, a[href]')).filter(function (control) {
        return !control.disabled && control.tabIndex >= 0 && control.getClientRects().length;
      });
      var first = controls[0], last = controls[controls.length - 1];
      if ((event.shiftKey && document.activeElement === first) || (!event.shiftKey && document.activeElement === last)) {
        event.preventDefault();
        (event.shiftKey ? last : first).focus();
      }
    });
    closeButton.focus({ preventScroll: true });
    return { panel: panel, body: mask.querySelector('.feature-sheet-body'), close: close, dispose: function () { close(null, true); } };
  }
  return { open: open };
})();

var NativeActions = {
  call: function (method) {
    var bridge = window.XinJianActions;
    if (bridge && typeof bridge[method] === 'function') {
      return bridge[method].apply(bridge, Array.prototype.slice.call(arguments, 1));
    }
  },
  available: function (method) { return !!window.XinJianActions && typeof window.XinJianActions[method] === 'function'; },
  copy: async function (value) {
    try { await navigator.clipboard.writeText(value); return true; } catch (error) {}
    var old = document.activeElement, field = document.createElement('textarea');
    field.value = value;
    field.readOnly = true;
    field.style.cssText = 'position:fixed;opacity:0;top:0;left:0';
    document.body.appendChild(field);
    field.select();
    var success = false;
    try { success = document.execCommand('copy'); } catch (error) {}
    field.remove();
    if (old && old.isConnected) old.focus({ preventScroll: true });
    return success;
  }
};
