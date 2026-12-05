(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (e) => (e.textContent || '').trim();
  let f = document.getElementById('loginForm');
  const clickedContinue = (() => {
    if (f) return false;
    const b = [...document.querySelectorAll('button')].find(x => /^continue with email$/i.test(txt(x)));
    if (b) { b.click(); return true; }
    return false;
  })();
  if (clickedContinue) await sleep(2500);
  f = document.getElementById('loginForm');
  if (!f) return {err: 'no form', clickedContinue, body: document.body.innerText.slice(0, 150)};
  try { f.value = {email: 'orca.001@psyclone.biz.id', password: 'Orca785f55a96a51Xy9!'}; } catch (e) {}
  await sleep(600);
  let valid = null;
  try { valid = f.isValid(); } catch (e) { valid = 'err:' + e; }
  const links = (f.schema && f.schema.links) || [];
  const submitLink = links.find(l => /submit/i.test(l.rel || '')) || links.find(l => (l.method || '').toUpperCase() === 'POST') || null;
  let how = [];
  try { if (submitLink) { f.submit(submitLink); how.push('submit(link:' + (submitLink.rel || '') + ')'); } } catch (e) { how.push('submit-err:' + e); }
  if (!how.length) {
    const btn = [...f.querySelectorAll('button')].find(b => /login/i.test(txt(b)));
    if (btn) { btn.click(); how.push('button-click'); }
  }
  await sleep(9000);
  let token = !!(window.app && app.authToken);
  if (!token) {
    try {
      const r = await fetch('https://api.orcascan.com/authentication/login', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({email: 'orca.001@psyclone.biz.id', password: 'Orca785f55a96a51Xy9!'})
      });
      const j = await r.json();
      if (j && j.token) {
        window.actions.pureFormAuthChanged({detail: {new: j.token}});
        await sleep(1000);
        try { await window.app.init(); } catch (e) {}
        await sleep(5000);
        token = !!(window.app && app.authToken);
        how.push('api-fallback');
      } else {
        how.push('api-fallback-failed');
      }
    } catch (e) {
      how.push('api-fallback-error:' + String(e).slice(0, 80));
    }
  }
  return {clickedContinue, valid, links: links.map(l => ({rel: l.rel, method: l.method})), how, token, body: document.body.innerText.slice(0, 180), url: location.href};
})()
