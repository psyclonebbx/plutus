(() => {
  const f = document.getElementById('loginForm');
  if (!f) return {focused: false, err: 'no form'};
  const e = f.querySelector('input[name=email]') || [...f.querySelectorAll('input')].find(i => i.type === 'email');
  if (!e) return {focused: false, err: 'no email'};
  e.focus();
  return {focused: document.activeElement === e, name: e.name};
})()
