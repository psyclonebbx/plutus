(() => {
  const f = document.getElementById('loginForm');
  if (!f) return {focused: false, err: 'no form'};
  const p = f.querySelector('input[name=password]') || [...f.querySelectorAll('input')].find(i => i.type === 'password');
  if (!p) return {focused: false, err: 'no password'};
  p.focus();
  return {focused: document.activeElement === p, name: p.name};
})()
