(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (e) => (e.textContent || '').trim();
  let form = document.getElementById('loginForm');
  const clickedContinue = (() => {
    if (form) return false;
    const b = [...document.querySelectorAll('button')].find(x => /^continue with email$/i.test(txt(x)));
    if (b) { b.click(); return true; }
    return false;
  })();
  if (clickedContinue) await sleep(2500);
  form = document.getElementById('loginForm');
  let formAttempt = 'no-form';
  if (form) {
    try { form.value = {email: 'orca.001@psyclone.biz.id', password: 'Orca785f55a96a51Xy9!'}; } catch (e) {}
    await sleep(400);
    const btn = [...form.querySelectorAll('button')].find(b => /login/i.test(txt(b)) || b.type === 'submit');
    if (btn) { btn.click(); formAttempt = 'clicked'; }
    await sleep(8000);
  }
  let token = !!(window.app && app.authToken);
  let via = 'form:' + formAttempt;
  if (!token) {
    try {
      const r = await fetch('https://api.orcascan.com/authentication/login', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({email: 'orca.001@psyclone.biz.id', password: 'Orca785f55a96a51Xy9!'})
      });
      const j = await r.json();
      if (j && j.token) {
        window.app.pureFormAuthChanged({detail: {new: j.token}});
        await sleep(1000);
        try { await window.app.init(); } catch (e) {}
        await sleep(5000);
        token = !!(window.app && app.authToken);
        via = 'api-fallback';
      } else {
        via = 'api-fallback-failed:' + JSON.stringify(j).slice(0, 120);
      }
    } catch (e) {
      via = 'api-fallback-error:' + String(e).slice(0, 120);
    }
  }
  return {clickedContinue, via, token, body: document.body.innerText.slice(0, 220), url: location.href};
})()
