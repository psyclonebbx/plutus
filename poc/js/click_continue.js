(() => {
  const b = [...document.querySelectorAll('button')].find(x => /^continue with email$/i.test((x.textContent || '').trim()));
  if (!b) return {clicked: false};
  b.click();
  return {clicked: true};
})()
