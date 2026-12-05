(async () => {
  const out = {};
  try {
    const r = await fetch('https://relay.orcascan.com/connect', {method: 'GET', mode: 'no-cors'});
    out.relay_connect = 'ok:' + r.type;
  } catch (e) {
    out.relay_connect = 'err:' + String(e).slice(0, 120);
  }
  try {
    const r = await fetch('https://relay.orcascan.com/', {method: 'GET', mode: 'no-cors'});
    out.relay_root = 'ok:' + r.type;
  } catch (e) {
    out.relay_root = 'err:' + String(e).slice(0, 120);
  }
  try {
    const r = await fetch('https://api.orcascan.com/', {method: 'GET', mode: 'no-cors'});
    out.api_root = 'ok:' + r.type;
  } catch (e) {
    out.api_root = 'err:' + String(e).slice(0, 120);
  }
  return out;
})()
