(() => {
  const dialogs = [...document.querySelectorAll('#alertDialog, pure-dialog')];
  const d = dialogs.find(x => /Account Already In Use|Account already in use/i.test(x.textContent || ''));
  if (!d) return {none: true};
  const btns = [...d.querySelectorAll('input.pure-dialog-button, button.pure-dialog-button')];
  const r = btns.find(b => /^reconnect$/i.test(b.value || b.textContent || ''));
  if (!r) return {clicked: false, btns: btns.map(b => b.value || b.textContent)};
  const fire = (type) => r.dispatchEvent(new Event(type, {bubbles: true, cancelable: true}));
  fire('touchstart');
  fire('touchend');
  return {clicked: 'Reconnect', btns: btns.map(b => b.value || b.textContent)};
})()
