function tick() {
  const now = new Date();
  document.getElementById('clock').textContent =
    String(now.getHours()).padStart(2,'0') + ':' +
    String(now.getMinutes()).padStart(2,'0');
  const days   = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  document.getElementById('date').textContent =
    days[now.getDay()] + ' ' + now.getDate() + ' ' +
    months[now.getMonth()] + ' ' + now.getFullYear();
}
tick();
setInterval(tick, 1000);

const engines = {
  'gh ':  'https://github.com/search?q=',
  'aw ':  'https://wiki.archlinux.org/index.php?search=',
  'yt ':  'https://youtube.com/results?search_query=',
  'ddg ': 'https://duckduckgo.com/?kae=d&q=',
  'sp ': 'https://startpage.com/search?query=',
};
const def = 'https://duckduckgo.com/?kae=d&q=';

document.getElementById('search').addEventListener('keydown', e => {
  if (e.key !== 'Enter') return;
  const val = e.target.value.trim();
  if (!val) return;
  let url = null;
  for (const [p, b] of Object.entries(engines)) {
    if (val.startsWith(p)) {
      const q = val.slice(p.length).trim();
      url = q ? b + encodeURIComponent(q) : b;
      break;
    }
  }
  if (!url) url = (val.includes('.') && !val.includes(' '))
    ? 'https://' + val
    : def + encodeURIComponent(val);
  window.location.href = url;
});
