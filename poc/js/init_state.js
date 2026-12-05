(() => ({
  url: location.href,
  token: (window.app && app.authToken) || null,
  body: document.body.innerText.slice(0, 160),
  hasContinue: [...document.querySelectorAll('button')].some(b => /^continue with email$/i.test((b.textContent || '').trim())),
  hasForm: !!document.getElementById('loginForm'),
  inputs: [...document.querySelectorAll('#loginForm input')].map(i => ({n: i.name, t: i.type, v: i.value}))
}))()
