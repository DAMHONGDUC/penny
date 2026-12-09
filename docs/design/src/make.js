// Builds one standalone HTML page from the canvas's .dc.html screens.
// Usage: node make.js <projectDir> <outFile>
const fs = require('fs');
const [src, out] = process.argv.slice(2);
const order = [['Lock', '01 · Mở khoá'], ['Main', '02 · Tổng quan'], ['AddTransaction', '03 · Thêm giao dịch'], ['QrConfirm', '04 · Thanh toán QR'],
  ['Receipt', '05 · Cần xác nhận'], ['BillScan', '06 · Chụp hoá đơn'], ['Stats', '07 · Thống kê'], ['Settings', '08 · Cài đặt'],
  ['StorageMode', '09 · Chọn nơi lưu (chỉ trên máy)'], ['SettingsLocal', '10 · Cài đặt (chỉ trên máy)'], ['AiConsent', '11 · Đồng ý gửi ảnh cho AI'],
  ['Budget', '12 · Ngân sách mỗi ngày'], ['BudgetNotif', '13 · Thông báo vượt ngân sách'], ['Export', '14 · Xuất dữ liệu (chỉ trên máy)'],
  ['Bills', '15 · Hoá đơn (tab Giao dịch)'], ['BillDetail', '16 · Chi tiết giao dịch + ảnh'], ['AlbumConsent', '17 · Lưu vào album “Penny”'], ['QrScan', '18 · Quét QR + hoá đơn cố định'], ['SavedQrEdit', '19 · Sửa hoá đơn cố định'], ['AddCategory', '20 · Thêm danh mục'], ['AddFixedBill', '21 · Thêm hoá đơn cố định']];

class DCLogic { constructor(p) { this.props = p || {}; this.state = {}; } setState() {} forceUpdate() {} }
const get = (scope, path) => path.trim().split('.').reduce((o, k) => (o == null ? o : o[k]), scope);

function fill(html, scope) {
  return html.replace(/\{\{\s*([\w.$]+)\s*\}\}/g, (_, p) => {
    if (p === 'true' || p === 'false') return p;
    const v = get(scope, p);
    return typeof v === 'function' ? '' : String(v ?? '');
  });
}

function render(name, dark) {
  const file = fs.readFileSync(`${src}/${name}.dc.html`, 'utf8');
  let body = file.split('<x-dc>')[1].split('</x-dc>')[0].replace(/<helmet>[\s\S]*?<\/helmet>/, '');
  const code = file.match(/<script type="text\/x-dc"[^>]*>([\s\S]*?)<\/script>/)[1];
  const Component = new Function('DCLogic', code + '\nreturn Component;')(DCLogic);
  const vals = new Component({ dark }).renderVals();

  // Handlers become data attributes the page script understands.
  body = body.replace(/onClick="\{\{\s*(set|show)(\w+)\s*\}\}"/g, (_, verb, what) => `data-seg="${what.toLowerCase()}"`)
             .replace(/onClick="\{\{\s*c\.pick\s*\}\}"/g, 'data-pick')
             .replace(/onClick="\{\{\s*pick(Local|Cloud)\s*\}\}"/g, (_, w) => `data-mode-card="${w.toLowerCase()}"`)
             .replace(/\s*onClick="\{\{\s*[\w.]+\s*\}\}"/g, '');
  body = body.replace(/<sc-for list="\{\{\s*([\w.]+)\s*\}\}" as="(\w+)"[^>]*>([\s\S]*?)<\/sc-for>/g,
    (_, list, as, inner) => (get(vals, list) || []).map((it, i) => fill(inner, { ...vals, [as]: it, $index: i })).join(''));
  body = body.replace(/<sc-if value="\{\{\s*([\w.]+)\s*\}\}"[^>]*>([\s\S]*?)<\/sc-if>/g,
    (_, cond, inner) => `<div data-if="${cond}"${get(vals, cond) ? '' : ' hidden'} style="display: contents">${inner}</div>`);
  body = fill(body, vals).replace(/href="(\w+)\.dc\.html"/g, 'href="#$1"');
  if (body.includes('{{')) throw new Error('unfilled hole in ' + name);
  return body.trim();
}

const cards = order.map(([n, t]) => `<section class="screen" id="${n}"><h2>${t}</h2><div class="phone"><div class="light">${render(n, false)}</div><div class="dark">${render(n, true).replace(/name="m"/g, 'name="m-dark"')}</div></div></section>`).join('\n');

const page = `<!doctype html>
<html lang="vi">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Penny – App design</title>
<link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;600&display=swap" rel="stylesheet">
<style>
body{margin:0;background:#ECEDE8;font-family:'Be Vietnam Pro',system-ui,sans-serif;color:#111418}
a{color:var(--accent,#C2410C)}a:hover{opacity:.8}
.num{font-variant-numeric:tabular-nums}
header{max-width:1760px;margin:0 auto;padding:48px 32px 8px}
header h1{margin:0;font-size:32px;font-weight:600;letter-spacing:-.5px}
header p{margin:8px 0 0;color:#646B76;font-size:15px;line-height:1.6;max-width:760px}
.grid{max-width:1760px;margin:0 auto;padding:32px 32px 80px;display:flex;flex-wrap:wrap;gap:56px 40px}
.screen h2{margin:0 0 16px;font-size:13px;font-weight:600;color:#646B76;letter-spacing:.3px}
.phone{width:390px;height:844px;border-radius:44px;overflow:hidden;background:#F7F7F4;box-shadow:0 0 0 1px rgba(17,20,24,.04),0 24px 60px rgba(17,20,24,.12)}
[data-if][hidden]{display:none!important}
.phone .dark{display:none}body.is-dark .phone .light{display:none}body.is-dark .phone .dark{display:block}
body.is-dark{background:#050608;color:#F2F3F0}body.is-dark header p,body.is-dark .screen h2{color:#9AA1AB}
body.is-dark .phone{background:#0E1013;box-shadow:0 0 0 1px rgba(255,255,255,.06),0 24px 60px rgba(0,0,0,.5)}
.mode{display:inline-flex;margin-top:20px;background:#DDDFD9;border-radius:999px;padding:4px}
.mode button{all:unset;cursor:pointer;padding:0 18px;min-height:36px;display:flex;align-items:center;border-radius:999px;font-size:15px;font-weight:600;color:#646B76}
.mode button[aria-pressed=true]{background:#FFFFFF;color:#111418;box-shadow:0 1px 3px rgba(17,20,24,.1)}
body.is-dark .mode{background:#1E2126}body.is-dark .mode button{color:#9AA1AB}body.is-dark .mode button[aria-pressed=true]{background:#33383F;color:#F2F3F0}
</style>
</head>
<body>
<header>
<h1>Penny · Sổ chi tiêu</h1>
<p>21 màn hình · Flutter cho iOS + Android · tối giản: nền #F7F7F4, chữ #111418, màu chính cam #C2410C, thu #12805C · có dark mode · Be Vietnam Pro 44/20/15/12. Liên kết giữa các màn bấm được; tab ở “Thêm giao dịch” và “Thống kê” chuyển được.</p>
<div class="mode" role="group" aria-label="Giao diện"><button aria-pressed="true" data-mode="light">Sáng</button><button aria-pressed="false" data-mode="dark">Tối</button></div>
</header>
<main class="grid">
${cards}
</main>
<script>
document.querySelectorAll('[data-mode]').forEach(function (b) {
  b.addEventListener('click', function () {
    document.body.classList.toggle('is-dark', b.dataset.mode === 'dark');
    document.querySelectorAll('[data-mode]').forEach(function (x) { x.setAttribute('aria-pressed', x === b); });
  });
});
document.querySelectorAll('.phone > div').forEach(function (ph) {
  ph.addEventListener('click', function (e) {
    var mc = e.target.closest('[data-mode-card]');
    if (mc) {
      ph.querySelectorAll('[data-mode-card]').forEach(function (c) {
        var on = c === mc;
        c.setAttribute('aria-checked', on);
        c.style.boxShadow = on ? 'inset 0 0 0 2px var(--accent), 0 12px 32px rgba(194,65,12,0.12)' : '0 1px 2px rgba(17,20,24,0.04), 0 8px 24px rgba(17,20,24,0.04)';
        var dot = c.firstElementChild.lastElementChild;
        dot.style.border = on ? '7px solid var(--accent)' : '2px solid var(--dash)';
      });
      ph.querySelectorAll('a[href="#Main"]').forEach(function (a) { if (/Bắt đầu|Đăng nhập để/.test(a.textContent)) a.textContent = mc.dataset.modeCard === 'local' ? 'Bắt đầu' : 'Đăng nhập để đồng bộ'; });
      return;
    }
    var ct = e.target.closest('[data-chart]');
    if (ct) {
      ct.parentElement.querySelectorAll('[data-chart]').forEach(function (x) {
        var on = x === ct;
        x.setAttribute('aria-selected', on);
        x.style.background = on ? 'var(--seg-on)' : 'transparent';
        x.style.color = on ? 'var(--ink)' : 'var(--muted)';
        x.style.fontWeight = on ? '600' : '400';
        x.style.boxShadow = on ? '0 1px 3px rgba(17,20,24,0.1)' : 'none';
      });
      var want = 'is' + ct.dataset.chart.charAt(0).toUpperCase() + ct.dataset.chart.slice(1);
      ph.querySelectorAll('[data-if]').forEach(function (d) { d.hidden = d.getAttribute('data-if') !== want; });
      return;
    }
    var b = e.target.closest('[data-seg], [data-pick]');
    if (!b) return;
    var seg = b.hasAttribute('data-seg');
    b.parentElement.querySelectorAll(seg ? '[data-seg]' : '[data-pick]').forEach(function (x) {
      var on = x === b;
      if (seg) {
        x.style.background = on ? 'var(--seg-on)' : 'transparent';
        x.style.color = on ? 'var(--ink)' : 'var(--muted)';
        x.style.boxShadow = on ? '0 1px 3px rgba(17,20,24,0.1)' : 'none';
      } else {
        x.setAttribute('aria-pressed', on);
        var ring = x.firstElementChild, label = x.lastElementChild;
        ring.style.background = on ? 'var(--accent)' : 'var(--surface)';
        ring.style.boxShadow = on ? '0 8px 20px rgba(194,65,12,0.28)' : '0 1px 2px rgba(17,20,24,0.06)';
        ring.querySelector('svg').style.color = on ? 'var(--on-accent)' : 'var(--ink)';
        label.style.color = on ? 'var(--ink)' : 'var(--muted)';
        label.style.fontWeight = on ? '600' : '400';
      }
    });
    var v = b.getAttribute('data-seg');
    if (v === 'cat' || v === 'day') ph.querySelectorAll('[data-if]').forEach(function (d) {
      d.hidden = d.getAttribute('data-if') !== (v === 'cat' ? 'isCat' : 'isDay');
    });
  });
});
</script>
</body>
</html>
`;
fs.writeFileSync(out, page);
console.log(page.length);
