(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (el) => (el.textContent || '').trim();
  const btns = [...document.querySelectorAll('button,a,[role="button"],.pure-button')];
  const list = btns.map(txt).filter(Boolean).slice(0, 60);
  const c = btns.find(b => /^confirm$/i.test(txt(b))) || btns.find(b => /confirm/i.test(txt(b)));
  if (c) {
    c.click();
    await sleep(3000);
    return {clicked: true, label: txt(c), list, body: document.body.innerText.slice(0, 200)};
  }
  return {clicked: false, list, dialogs: [...document.querySelectorAll('pure-dialog')].map(d => (d.innerText || '').slice(0, 300))};
})()
