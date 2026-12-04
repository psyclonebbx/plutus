(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (el) => (el.textContent || '').trim();
  const clickBy = (re) => {
    const els = [...document.querySelectorAll('button,a,[role="button"],.pure-button,input[type=submit]')];
    const e = els.find(x => re.test(txt(x)));
    if (e) { e.click(); return true; }
    return false;
  };
  const inputsInfo = () => [...document.querySelectorAll('input')].map(i => ({t: i.type, n: i.name, id: i.id, p: i.placeholder}));
  const info0 = {url: location.href, inputs: inputsInfo(), body: document.body.innerText.slice(0, 150)};
  if (!clickBy(/^continue with email$/i)) {
    return {stage: 'landing-not-found', info0};
  }
  await sleep(2500);
  const inputs = [...document.querySelectorAll('input')];
  const email = inputs.find(i => i.type === 'email') || inputs.find(i => /email/i.test(i.name + i.id + i.placeholder));
  const pass = inputs.find(i => i.type === 'password') || inputs.find(i => /password/i.test(i.name + i.id + i.placeholder));
  if (!email || !pass) {
    return {stage: 'form-not-found', info0, inputs: inputsInfo(), body: document.body.innerText.slice(0, 250)};
  }
  const set = (el, v) => {
    const s = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    s.call(el, v);
    el.dispatchEvent(new Event('input', {bubbles: true}));
    el.dispatchEvent(new Event('change', {bubbles: true}));
  };
  set(email, 'orca.001@psyclone.biz.id');
  set(pass, 'Orca785f55a96a51Xy9!');
  const clicked = clickBy(/^login$/i);
  await sleep(5000);
  return {stage: 'submitted', clicked, token: !!(window.app && app.authToken), url: location.href, body: document.body.innerText.slice(0, 200)};
})()
