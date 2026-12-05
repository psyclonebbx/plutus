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
  if (!form) return {err: 'no loginForm', clickedContinue, body: document.body.innerText.slice(0, 200)};
  const fieldNames = [...form.querySelectorAll('input')].map(i => i.name);
  let setErr = null;
  try {
    form.value = {email: 'orca.001@psyclone.biz.id', password: 'Orca785f55a96a51Xy9!'};
  } catch (e) {
    setErr = String(e);
  }
  await sleep(600);
  let val = null;
  try { val = form.value; } catch (e) { val = 'ERR ' + e; }
  const btn = [...form.querySelectorAll('button')].find(b => /login/i.test(txt(b)) || b.type === 'submit');
  let clicked = false;
  if (btn) { btn.click(); clicked = true; }
  await sleep(9000);
  return {
    clickedContinue,
    fieldNames,
    setErr,
    val,
    clicked,
    token: !!(window.app && app.authToken),
    body: document.body.innerText.slice(0, 220),
    url: location.href
  };
})()
