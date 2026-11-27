/* Install helper (ported from the original web app).
 * Opened with #install from apps.riverma.com, it offers to install this app,
 * or explains how on iOS and other browsers. Styled with Ink: bordered,
 * no shadow, no animation. */
(function () {
  if (location.hash !== '#install') return;
  if ((window.matchMedia && window.matchMedia('(display-mode: standalone)').matches) || window.navigator.standalone) return;
  var deferred = null, bar = null;
  var dark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
  var fg = dark ? '#eeeeee' : '#111111', bg = dark ? '#222222' : '#dddddd';
  function isIOS() {
    return /iphone|ipad|ipod/i.test(navigator.userAgent) ||
      (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  }
  function button(text, label) {
    var b = document.createElement('button');
    b.textContent = text;
    if (label) b.setAttribute('aria-label', label);
    b.style.cssText = 'min-width:48px;min-height:48px;padding:0 16px;font:700 17px system-ui,sans-serif;' +
      'background:transparent;color:' + fg + ';border:2px solid ' + fg + ';border-radius:6px;cursor:pointer';
    return b;
  }
  function render() {
    if (bar) bar.remove();
    bar = document.createElement('div');
    bar.setAttribute('role', 'dialog');
    bar.setAttribute('aria-label', 'Install this app');
    bar.style.cssText = 'position:fixed;left:12px;right:12px;bottom:12px;z-index:2147483647;' +
      'background:' + bg + ';color:' + fg + ';border:2px solid ' + fg + ';border-radius:10px;padding:12px;' +
      'font:500 17px/1.45 system-ui,sans-serif;display:flex;gap:12px;align-items:center';
    var msg = document.createElement('span');
    msg.style.flex = '1';
    if (deferred) {
      msg.textContent = 'Add this app to your device.';
      var ib = button('Install');
      ib.onclick = function () {
        deferred.prompt();
        deferred.userChoice.then(function () { if (bar) bar.remove(); });
      };
      bar.appendChild(msg); bar.appendChild(ib);
    } else if (isIOS()) {
      msg.innerHTML = 'To install: tap <b>Share</b>, then <b>Add to Home Screen</b>.';
      bar.appendChild(msg);
    } else {
      msg.innerHTML = 'To install: open your browser menu, then <b>Install</b> or <b>Add to Home screen</b>.';
      bar.appendChild(msg);
    }
    var x = button('Close', 'Dismiss');
    x.onclick = function () { if (bar) bar.remove(); };
    bar.appendChild(x);
    document.body.appendChild(bar);
  }
  window.addEventListener('beforeinstallprompt', function (e) { e.preventDefault(); deferred = e; render(); });
  window.addEventListener('load', function () { setTimeout(function () { if (!bar) render(); }, 500); });
})();
