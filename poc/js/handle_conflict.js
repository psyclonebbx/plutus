(() => {
  const d = document.getElementById('alertDialog');
  if (!d) return {none: true};
  const btns = [...d.querySelectorAll('input.pure-dialog-button, input[type=button], button')].map(b => b.value || (b.textContent || '').trim());
  const r = [...d.querySelectorAll('input.pure-dialog-button, input[type=button]')].find(b => /^reconnect$/i.test(b.value || ''));
  if (r) { r.click(); return {clicked: 'Reconnect', btns}; }
  return {clicked: false, btns};
})()
