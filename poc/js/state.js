(() => ({
  url: location.href,
  token: (window.app && app.authToken) || null,
  loggedIn: !!(window.app && app.authToken),
  body: document.body.innerText.slice(0, 220),
  inputs: [...document.querySelectorAll('input')].map(i => ({t: i.type, n: i.name, p: i.placeholder})),
  dialogs: [...document.querySelectorAll('pure-dialog')].map(d => ({
    text: (d.innerText || '').slice(0, 300),
    buttons: [...d.querySelectorAll('button')].map(b => (b.textContent || '').trim())
  })),
  allButtons: [...document.querySelectorAll('button')].map(b => (b.textContent || '').trim()).filter(Boolean).slice(0, 40)
}))()
