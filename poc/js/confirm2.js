(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const txt = (e) => (e.textContent || '').trim();
  const dlgs = [...document.querySelectorAll('pure-dialog')];
  const d = dlgs.find(x => /QR Login|new device/i.test(x.innerText || ''));
  if (!d) return {found: false, dlgs: dlgs.length, body: document.body.innerText.slice(0, 250)};
  const cands = [...d.querySelectorAll('*')].filter(e => /^(confirm|deny)$/i.test(txt(e)));
  const info = cands.map(e => ({tag: e.tagName, cls: e.className, text: txt(e)}));
  if (cands[0]) {
    cands[0].click();
    await sleep(4000);
    return {found: true, clicked: true, info, body: document.body.innerText.slice(0, 200)};
  }
  const parent = d.parentElement;
  const cands2 = [...parent.querySelectorAll('*')].filter(e => /^(confirm|deny)$/i.test(txt(e)));
  return {
    found: true,
    clicked: false,
    info,
    cands2: cands2.map(e => ({tag: e.tagName, cls: e.className, text: txt(e)})),
    dialogHTML: d.outerHTML.slice(0, 1200),
    parentHTML: parent.outerHTML.slice(0, 2000)
  };
})()
