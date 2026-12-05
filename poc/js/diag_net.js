(async () => {
  const out = {};
  const test = async (label, url, init) => {
    try { const r = await fetch(url, init); out[label] = 'ok:' + r.type; }
    catch (e) { out[label] = 'err:' + String(e).slice(0, 80); }
  };
  await test('relay_post', 'https://relay.orcascan.com/send/PROBESID', {method: 'POST', mode: 'no-cors', body: 'x'});
  await test('httpbin_post', 'https://httpbin.org/post', {method: 'POST', mode: 'no-cors', body: 'x'});
  await test('api_post', 'https://api.orcascan.com/', {method: 'POST', mode: 'no-cors', body: 'x'});
  return out;
})()
