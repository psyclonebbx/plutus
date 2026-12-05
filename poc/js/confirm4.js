(() => {
  const dialogs = [...document.querySelectorAll('#alertDialog, pure-dialog')];
  const d = dialogs.find(x => /QR Login/i.test(x.textContent || ''));
  if (!d) return {found: false};
  const btns = [...d.querySelectorAll('input.pure-dialog-button, button.pure-dialog-button')];
  const c = btns.find(b => /^confirm$/i.test(b.value || b.textContent || ''));
  if (!c) return {found: true, clicked: false, btns: btns.map(b => b.value || b.textContent)};
  const fire = (type) => c.dispatchEvent(new Event(type, {bubbles: true, cancelable: true}));
  fire('touchstart');
  fire('touchend');
  return {found: true, clicked: true, btns: btns.map(b => b.value || b.textContent)};
})()
