(() => {
  const dialogs = [...document.querySelectorAll('#alertDialog, pure-dialog')];
  const d = dialogs.find(x => /QR Login/i.test(x.textContent || ''));
  if (!d) return {found: false};
  const btns = [...d.querySelectorAll('input.pure-dialog-button, button.pure-dialog-button')];
  const c = btns.find(b => /^confirm$/i.test(b.value || b.textContent || ''));
  if (!c) return {found: true, clicked: false, btns: btns.map(b => b.value || b.textContent)};
  const r = c.getBoundingClientRect();
  return {found: true, clicked: 'coords', x: Math.round(r.left + r.width / 2), y: Math.round(r.top + r.height / 2), w: Math.round(r.width), h: Math.round(r.height), btns: btns.map(b => b.value || b.textContent)};
})()
