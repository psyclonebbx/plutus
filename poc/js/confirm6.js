(() => {
  const ds = [...document.querySelectorAll('pure-dialog#alertDialog, #alertDialog, pure-dialog')];
  const d = ds.find(x => /QR Login/i.test(x.textContent || ''));
  if (!d) return {found: false};
  let ok = false;
  try { ok = d.dispatchEvent(new CustomEvent('pure-dialog-button-clicked', {detail: 'Confirm', bubbles: true, cancelable: true})); } catch (e) {}
  try { d.close(); } catch (e) {}
  return {found: true, dispatched: 'Confirm', notPrevented: ok};
})()
