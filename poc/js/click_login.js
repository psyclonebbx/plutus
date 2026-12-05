(() => {
  const f = document.getElementById('loginForm');
  if (!f) return {clicked: false, err: 'no form'};
  const b = [...f.querySelectorAll('button')].find(x => /login/i.test((x.textContent || '').trim()) || x.type === 'submit');
  if (!b) return {clicked: false, err: 'no button', buttons: [...f.querySelectorAll('button')].map(x => x.textContent.trim())};
  b.click();
  return {clicked: true, label: (b.textContent || '').trim(), type: b.type};
})()
