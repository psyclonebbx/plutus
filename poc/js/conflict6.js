(() => {
  const ds = [...document.querySelectorAll('pure-dialog#alertDialog, #alertDialog, pure-dialog')];
  const d = ds.find(x => /Account Already In Use|Account already in use/i.test(x.textContent || ''));
  if (!d) return {none: true};
  let ok = false;
  try { ok = d.dispatchEvent(new CustomEvent('pure-dialog-button-clicked', {detail: 'Reconnect', bubbles: true, cancelable: true})); } catch (e) {}
  try { d.close(); } catch (e) {}
  return {dispatched: 'Reconnect', notPrevented: ok};
})()
