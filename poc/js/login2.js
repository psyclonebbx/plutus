(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (e) => (e.textContent || '').trim();
  const clickContinue = () => {
    const b = [...document.querySelectorAll('button')].find(x => /^continue with email$/i.test(txt(x)));
    if (b) { b.click(); return true; }
    return false;
  };
  let form = document.getElementById('loginForm');
  let clickedContinue = false;
  if (!form) { clickedContinue = clickContinue(); await sleep(2500); }
  form = document.getElementById('loginForm');
  if (!form) return {err: 'no loginForm', clickedContinue, body: document.body.innerText.slice(0, 200)};
  const set = (el, v) => {
    const s = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    s.call(el, v);
    el.dispatchEvent(new Event('input', {bubbles: true}));
    el.dispatchEvent(new Event('change', {bubbles: true}));
  };
  const inputs = [...form.querySelectorAll('input')];
  const email = inputs.find(i => i.type === 'email');
  const pass = inputs.find(i => i.type === 'password');
  if (!email || !pass) return {err: 'fields not found', inputs: inputs.map(i => ({t: i.type, n: i.name, p: i.placeholder}))};
  set(email, 'orca.001@psyclone.biz.id');
  set(pass, 'Orca785f55a96a51Xy9!');
  await sleep(400);
  let how = [];
  try { if (typeof form.submit === 'function') { form.submit(); how.push('form.submit()'); } } catch (e) { how.push('submit-err:' + e); }
  if (!how.length) {
    form.dispatchEvent(new Event('submit', {bubbles: true, cancelable: true}));
    how.push('dispatch submit');
  }
  const btn = [...form.querySelectorAll('button')].find(x => /login/i.test(txt(x)) || x.type === 'submit');
  if (btn) { btn.click(); how.push('button.click'); }
  await sleep(9000);
  return {clickedContinue, how, token: !!(window.app && app.authToken), url: location.href, body: document.body.innerText.slice(0, 220)};
})()
