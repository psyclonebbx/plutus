(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const f = document.getElementById('loginForm');
  if (!f) return {err: 'no loginForm', body: document.body.innerText.slice(0, 250)};
  const info = {
    schemaId: f.schemaId,
    hasSubmitMethod: typeof f.submit,
    buttons: [...f.querySelectorAll('button')].map(b => ({txt: (b.textContent || '').trim(), type: b.type}))
  };
  const set = (el, v) => {
    const s = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    s.call(el, v);
    el.dispatchEvent(new Event('input', {bubbles: true}));
    el.dispatchEvent(new Event('change', {bubbles: true}));
  };
  const inputs = [...f.querySelectorAll('input')];
  const email = inputs.find(i => i.type === 'email');
  const pass = inputs.find(i => i.type === 'password');
  if (email) set(email, 'orca.001@psyclone.biz.id');
  if (pass) set(pass, 'Orca785f55a96a51Xy9!');
  await sleep(300);
  let val = null;
  try { val = f.value; } catch (e) { val = 'ERR ' + e; }
  let how = null;
  try { if (typeof f.submit === 'function') { f.submit(); how = 'form.submit()'; } } catch (e) { how = 'submit-err ' + e; }
  if (!how) {
    const b = [...f.querySelectorAll('button')].find(x => x.type === 'submit' || /login/i.test(x.textContent || ''));
    if (b) { b.click(); how = 'button.click'; }
  }
  await sleep(7000);
  return {info, val, how, token: !!(window.app && app.authToken), url: location.href, body: document.body.innerText.slice(0, 250)};
})()
