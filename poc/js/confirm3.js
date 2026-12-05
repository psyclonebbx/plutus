(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (e) => (e.textContent || '').trim();
  const d = document.getElementById('alertDialog') || [...document.querySelectorAll('pure-dialog')].find(x => /QR Login|new device/i.test(x.innerText || ''));
  if (!d) return {found: false, body: document.body.innerText.slice(0, 180)};
  const buttons = [...d.querySelectorAll('input.pure-dialog-button, input[type=button], button')].map(b => ({tag: b.tagName, val: b.value || txt(b)}));
  const c = [...d.querySelectorAll('input.pure-dialog-button, input[type=button]')].find(b => /^confirm$/i.test(b.value || ''));
  if (c) {
    c.click();
    await sleep(4000);
    return {found: true, clicked: true, buttons, body: document.body.innerText.slice(0, 180)};
  }
  return {found: true, clicked: false, buttons, html: d.outerHTML.slice(0, 600)};
})()
