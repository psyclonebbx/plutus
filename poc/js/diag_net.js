(async () => {
  const out = {};
  out.online = navigator.onLine;
  try {
    out.sw = navigator.serviceWorker && navigator.serviceWorker.controller ? 'controlled' : 'none';
    out.swRegs = await navigator.serviceWorker.getRegistrations().then(r => r.length).catch(() => -1);
  } catch (e) { out.sw = 'err:' + String(e).slice(0, 60); }
  out.img = await new Promise(res => {
    const i = new Image();
    i.onload = () => res('loaded');
    i.onerror = () => res('error');
    i.src = 'https://relay.orcascan.com/favicon.ico?t=' + Date.now();
    setTimeout(() => res('timeout'), 8000);
  });
  try {
    const r = await fetch('https://relay.orcascan.com/connect', {method: 'GET', mode: 'cors'});
    out.relay_cors = 'ok:' + r.status;
  } catch (e) {
    out.relay_cors = 'err:' + String(e).slice(0, 100);
  }
  try {
    const x = new XMLHttpRequest();
    const p = new Promise(res => {
      x.onload = () => res('load:' + x.status);
      x.onerror = () => res('error');
      x.ontimeout = () => res('timeout');
      setTimeout(() => res('timeout'), 8000);
    });
    x.open('GET', 'https://relay.orcascan.com/connect');
    x.send();
    out.xhr = await p;
  } catch (e) {
    out.xhr = 'err:' + String(e).slice(0, 100);
  }
  try {
    const r = await fetch('https://api.orcascan.com/', {method: 'GET', mode: 'no-cors'});
    out.api_root = 'ok:' + r.type;
  } catch (e) {
    out.api_root = 'err:' + String(e).slice(0, 100);
  }
  return out;
})()
