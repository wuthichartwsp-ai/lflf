<!DOCTYPE html>
<html lang="th">
<head>
<base target="_blank">
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Prompt:wght@400;600;700&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box}
body{font-family:'Prompt',sans-serif;margin:0 auto;max-width:720px;padding:0 14px 160px;background:#faf3e3;color:#2b1d20;line-height:1.55}
header{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:0 -14px;padding:18px 16px;background:linear-gradient(135deg,#7d1029,#b82a48);color:#fff;border-radius:0 0 22px 22px}
h1{font-size:21px;margin:0;flex:1 1 100%}#days{flex:1;font-size:13px}header button{font-size:13px;padding:6px 12px;border:0;border-radius:99px}
h2{font-size:17px;color:#a91d3a;margin:22px 0 6px}h3{font-size:14px;margin:14px 0 4px}
input,select,textarea,button{font:inherit;padding:10px 12px;border:1px solid #e2cfae;border-radius:12px;background:#fffdf8;color:#2b1d20;min-width:0}
input,select,textarea{width:100%;margin:4px 0}input[type=checkbox]{width:auto}:focus-visible{outline:3px solid #d46a7e}
button{cursor:pointer}.main{background:#a91d3a;color:#fff;border:0;width:100%;margin:8px 0;font-weight:600}
.row{display:flex;gap:8px;align-items:center}
.card{display:block;background:#fffdf8;border:1px solid #ecdcbc;border-radius:16px;padding:14px;margin:10px 0;box-shadow:0 2px 8px #7d102914}.cancel{opacity:.55}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:10px}.grid .card{margin:0}.big{font-size:24px;font-weight:700}
.badge{display:inline-block;padding:1px 10px;border-radius:99px;font-size:12px;background:#eee}
.s0{background:#ffefbd}.s1{background:#fbdde2}.s2{background:#fbe0c8}.s3{background:#e9ddf5}.s4{background:#dbe8f7}.s5{background:#d9efd9}.s6{background:#e8e4dc}
.top{display:flex;justify-content:space-between;gap:8px;align-items:center}.price{font-size:20px;font-weight:700;color:#a91d3a}
.name{font-size:17px;font-weight:600}.box{background:#faf3e3;border-radius:10px;padding:8px 10px;margin:8px 0}
.chips{display:flex;gap:6px;overflow-x:auto;padding:6px 0}.chips button{flex:none;border-radius:99px}.chips .on{background:#a91d3a;color:#fff}
.line{display:flex;justify-content:space-between;gap:10px;padding:3px 0;border-bottom:1px dashed #ecdcbc}
.bar{height:9px;border-radius:9px;background:#a91d3a;margin:2px 0 8px}
.dot{display:inline-block;width:12px;height:12px;border-radius:50%;border:1px solid #999;margin-right:6px}
.stock{display:grid;grid-template-columns:1fr 44px 68px 44px auto;gap:6px;align-items:center}.stock input{text-align:center}.stock button{padding:10px 8px}
img.slip{display:block;max-width:100%;margin:8px 0;border-radius:10px}
p{margin:4px 0;white-space:pre-line;overflow-wrap:anywhere}a{color:#a91d3a}
nav{position:fixed;bottom:0;left:0;right:0;display:grid;grid-template-columns:repeat(3,1fr);gap:4px;padding:6px 8px calc(6px + env(safe-area-inset-bottom));background:#fffdf8;border-top:1px solid #ecdcbc}
nav button{border:0;padding:8px 2px;font-size:13px}nav .on{background:#a91d3a;color:#fff}
#msg{position:sticky;top:0;background:#ffefbd;border-radius:10px;text-align:center}#msg:empty,#toast:empty{display:none}
#toast{position:fixed;left:50%;transform:translateX(-50%);bottom:135px;background:#2e7d46;color:#fff;padding:8px 18px;border-radius:99px;white-space:nowrap}
</style>
</head>
<body>
<header><h1>💊 RxSWU Marketing</h1><span id="days"></span><button id="sound">🔕 เสียง</button><button id="reload">โหลดใหม่</button></header>
<p id="msg"></p><div id="toast" role="status"></div>
<main id="view">กำลังโหลด…</main>
<nav id="nav"></nav>
<script>
const CATS = ['เสื้อ', 'กางเกง', 'หมวก', 'ของสะสม', 'chill&pill', 'อื่น ๆ'];
// รหัส: [ชื่อสินค้า, หมวด] (เพิ่มสินค้าใหม่ให้เพิ่มที่นี่)
const PRODUCTS = {
  jersey: ['Pharmacy Core Jersey', 'เสื้อ'], crew: ['เสื้อ Pharma Crew', 'เสื้อ'], quote: ['เสื้อ Pharma quote', 'เสื้อ'], zoo: ['เสื้อ Pharma Zoo', 'เสื้อ'],
  elephant: ['กางเกงช้าง RxSWU', 'กางเกง'], legacy: ['กางเกง Legacy', 'กางเกง'],
  bucket: ['หมวก Pharmie Bucket', 'หมวก'], vibez: ['หมวก Pharma Vibez', 'หมวก'],
  hidamari: ['พวงกุญแจ Hidamari', 'ของสะสม'], sticker: ['สติ๊กเกอร์', 'ของสะสม'],
  tumbler: ['แก้วเก็บความเย็น chill&pill', 'chill&pill'], umbrella: ['ร่ม chill&pill', 'chill&pill'], bag: ['กระเป๋า chill&pill', 'chill&pill']
};
const nameOf = id => (PRODUCTS[id] || [id])[0];
const catOf = id => (PRODUCTS[id] || [0, 'อื่น ๆ'])[1];
const variant = s => [s['สี/ลาย'], s['ไซส์']].filter(x => x && x !== '-').join(' / ') || 'แบบเดียว';
let cat = 'เสื้อ';
const ICONS = { Dashboard: '📊', Order: '🧾', Stock: '📦', Code: '🎟️', 'นัดรับ': '🤝', 'ประวัติ': '🕘' };
const COLORS = { black: ['ดำ', '#222'], white: ['ขาว', '#fff'], cream: ['ครีม', '#f1e2bd'], blue: ['น้ำเงิน', '#2b57a5'], brown: ['น้ำตาล', '#7a5230'],
  pink: ['ชมพู', '#f3a6c0'], red: ['แดง', '#c0253b'], navy: ['กรมท่า', '#1c2a55'] };
const daysLeft = Math.ceil((new Date('2027-01-20T23:59:59+07:00') - Date.now()) / 864e5);
const PAGES = ['Dashboard', 'Order', 'Stock', 'Code', 'นัดรับ', 'ประวัติ'];
let D, page = 'Dashboard', seen, audio, dirty = false, filter = 'ทั้งหมด', word = '', paidOnly = false;
const $ = id => document.getElementById(id);
function el(tag, parent, text, cls) {
  const e = document.createElement(tag);
  if (text !== undefined) e.textContent = text;
  if (cls) e.className = cls;
  parent.appendChild(e);
  return e;
}
const btn = (parent, text, fn, cls) => { const b = el('button', parent, text, cls); b.onclick = fn; return b; };
function select(parent, options, value) {
  const s = el('select', parent);
  options.forEach(o => el('option', s, o));
  s.value = value;
  return s;
}
function run(name, args, ok) {
  $('msg').textContent = 'กำลังบันทึก…';
  document.body.style.pointerEvents = 'none'; // กันกดซ้ำ
  const done = () => document.body.style.pointerEvents = '';
  google.script.run
    .withSuccessHandler(r => { done(); $('msg').textContent = ''; $('toast').textContent = 'บันทึกแล้ว ✓'; setTimeout(() => $('toast').textContent = '', 2500); if (ok) ok(r); load(true); })
    .withFailureHandler(e => { done(); alert(e.message); load(true); })[name](...args);
}
function load(force) {
  google.script.run.withSuccessHandler(d => {
    const fresh = seen ? d.orders.filter(o => !seen.has(o['เลขออเดอร์'])) : [];
    seen = new Set(d.orders.map(o => o['เลขออเดอร์']));
    D = d;
    if (fresh.length) beep();
    if (force || !dirty) render();
    $('msg').textContent = fresh.length ? '🔔 ออเดอร์ใหม่ ' + fresh.length + ' รายการ' : '';
  }).withFailureHandler(e => $('msg').textContent = 'โหลดไม่สำเร็จ: ' + e.message).getData();
}
function beep() {
  if (!audio) return;
  const o = audio.createOscillator();
  o.connect(audio.destination); o.frequency.value = 880; o.start(); o.stop(audio.currentTime + .4);
}
function render() {
  dirty = false;
  $('view').textContent = '';
  $('nav').textContent = '';
  const waiting = D.orders.filter(o => o['สถานะ'] === 'รอตรวจสอบ').length;
  PAGES.forEach(p => btn($('nav'), ICONS[p] + ' ' + p + (p === 'Order' && waiting ? ' (' + waiting + ')' : ''),
    () => { page = p; word = ''; render(); }, p === page ? 'on' : ''));
  ({ Dashboard, Order, Stock, Code, 'นัดรับ': Pickup, 'ประวัติ': History })[page]($('view'));
}
// ราคา: [ต่อชิ้น, จำนวนโปร, ราคาโปร] ต้องตรงกับเว็บร้าน
const PRICES = { jersey: [319, 2, 600], crew: [219], quote: [159], zoo: [159], elephant: [249], legacy: [249],
  bucket: [169], vibez: [179], hidamari: [79, 4, 299], sticker: [7, 3, 20], tumbler: [299], umbrella: [139], bag: [389] };
const num = x => Number(String(x || 0).replace(/,/g, '')) || 0;
const baht = n => n.toLocaleString() + ' ฿';

function money(v, items, skip, idOf) {
  const orders = D.orders.filter(o => !skip.has(o['เลขออเดอร์']));
  const sold = {}, wrong = [];
  let goods = 0, ship = 0, off = 0, got = 0;
  orders.forEach(o => {
    const count = {};
    items.filter(i => i['เลขออเดอร์'] === o['เลขออเดอร์']).forEach(i => { const id = idOf(i); count[id] = (count[id] || 0) + 1; });
    let sum = 0;
    Object.keys(count).forEach(id => {
      const [price, n, deal] = PRICES[id] || [0], q = count[id];
      const amount = n ? Math.floor(q / n) * deal + (q % n) * price : q * price;
      sold[id] = sold[id] || [0, 0]; sold[id][0] += q; sold[id][1] += amount; sum += amount;
    });
    const s = o['การรับสินค้า'] === 'ส่งไปรษณีย์' ? 40 : 0, d = num(o['ส่วนลด']);
    goods += sum; ship += s; off += d; got += num(o['ยอดรวม']);
    if (sum + s - d !== num(o['ยอดรวม'])) wrong.push(o['เลขออเดอร์'] + ': ในระบบ ' + o['ยอดรวม'] + ' คำนวณได้ ' + (sum + s - d));
  });
  el('h2', v, 'การเงิน' + (paidOnly ? ' (ยืนยันเงินแล้ว)' : ' (รวมรอตรวจสอบ)'));
  const card = el('div', v, undefined, 'card');
  const line = (a, b) => { const l = el('div', card, undefined, 'line'); el('span', l, a); el('b', l, b); };
  const rows = [];
  CATS.forEach(c => Object.keys(sold).filter(id => catOf(id) === c).forEach(id => {
    line(nameOf(id) + ' × ' + sold[id][0], baht(sold[id][1]));
    rows.push([c, nameOf(id), sold[id][0], sold[id][1]]);
  }));
  const max = Math.max(1, ...rows.map(r => r[3]));
  [...card.children].forEach((l, i) => { const bar = document.createElement('div'); bar.className = 'bar'; bar.style.width = (rows[i][3] / max * 100) + '%'; l.after(bar); });
  line('ค่าสินค้า', baht(goods)); line('ค่าส่ง', baht(ship)); line('ส่วนลดโค้ด', '-' + baht(off)); line('ยอดรวมในระบบ', baht(got));
  if (wrong.length) el('p', card, '⚠️ ยอดไม่ตรง ให้เช็กสลิป\n' + wrong.join('\n'));
  exportBox(v, items, rows, idOf);
}

function exportBox(v, items, sales, idOf) {
  const d = el('details', v, undefined, 'card');
  el('summary', d, 'ดาวน์โหลด CSV');
  const ids = [...new Set(items.map(idOf))];
  const boxes = ids.map(id => {
    const l = el('label', d); const b = el('input', l); b.type = 'checkbox'; b.checked = true; b.onchange = () => dirty = true;
    el('span', l, ' ' + nameOf(id)); el('br', d);
    return b;
  });
  const chosen = () => ids.filter((id, i) => boxes[i].checked);
  const picked = () => items.filter(i => chosen().includes(idOf(i)));
  btn(d, 'สรุปจำนวน (สั่งผลิต)', () => {
    const jersey = {}, other = {};
    picked().forEach(i => {
      if (idOf(i) === 'jersey') {
        const row = jersey[i['ไซส์']] = jersey[i['ไซส์']] || {};
        row[colorOf(i)] = (row[colorOf(i)] || 0) + 1;
      } else { const k = JSON.stringify([i['สี'], i['ไซส์']]); other[k] = (other[k] || 0) + 1; }
    });
    const out = [];
    if (Object.keys(jersey).length) {
      const colors = [...new Set(['ดำ', 'ครีม', ...Object.values(jersey).flatMap(Object.keys)])];
      const sizes = ['S', 'M', 'L', 'XL', '2XL', '3XL', '4XL'];
      out.push(['Jersey ไซส์', ...colors, 'รวม']);
      Object.keys(jersey).sort((x, y) => sizes.indexOf(x) - sizes.indexOf(y)).forEach(z => {
        const n = colors.map(k => jersey[z][k] || 0);
        out.push([z, ...n, n.reduce((x, y) => x + y)]);
      });
    }
    if (Object.keys(other).length) {
      if (out.length) out.push([]);
      out.push(['สินค้า/สี', 'ไซส์', 'จำนวน'], ...Object.keys(other).sort().map(k => [...JSON.parse(k), other[k]]));
    }
    csv('production', out);
  }, 'main');
  btn(d, 'รายตัว (ชื่อและเบอร์เสื้อ)', () => csv('items', [['สินค้า', 'สี', 'ไซส์', 'ชื่อหลังเสื้อ', 'เบอร์', 'เลขออเดอร์'],
    ...picked().map(i => [nameOf(idOf(i)), colorOf(i), i['ไซส์'], i['ชื่อหลังเสื้อ'], i['เบอร์เสื้อ'], i['เลขออเดอร์']])]), 'main');
  btn(d, 'ยอดขาย', () => {
    const names = chosen().map(nameOf);
    csv('sales', [['หมวด', 'สินค้า', 'จำนวน', 'ยอดขาย (บาท)'], ...sales.filter(r => names.includes(r[1]))]);
  }, 'main');
}

function colorOf(i) {
  const text = i['สี'].split(' สี')[1];
  return text ? text.trim() : (COLORS[i['ตัวเลือก']] || [''])[0];
}

function csv(name, rows) {
  const cell = x => { let s = String(x === undefined ? '' : x); if (/^[=+\-@]/.test(s)) s = "'" + s; return '"' + s.replace(/"/g, '""') + '"'; };
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob(['\ufeff' + rows.map(r => r.map(cell).join(',')).join('\r\n')], { type: 'text/csv' }));
  a.download = 'rxswu-' + name + '.csv'; a.target = '_self';
  document.body.appendChild(a); a.click(); a.remove();
}

function Pickup(v) {
  const rows = D.orders.filter(o => o['การรับสินค้า'] === 'นัดรับที่คณะ' && o['สถานะ'] !== 'ยกเลิก')
    .sort((a, b) => (b['สถานะ'] === 'พร้อมรับ') - (a['สถานะ'] === 'พร้อมรับ'));
  el('p', v, 'พร้อมรับ ' + rows.filter(o => o['สถานะ'] === 'พร้อมรับ').length + ' | รับแล้ว ' + rows.filter(o => o['สถานะ'] === 'สำเร็จ').length);
  searchList(v, 'ค้นชื่อ เบอร์ หรือเลขออเดอร์', rows, o => o['เลขออเดอร์'] + o['ชื่อลูกค้า'] + o['เบอร์โทร'], (list, o) => {
    const id = o['เลขออเดอร์'], c = el('div', list, undefined, 'card');
    el('b', c, o['ชื่อลูกค้า'] + ' ' + o['เบอร์โทร']);
    el('p', c, id + ' [' + o['สถานะ'] + ']\n' + o['รายการ']);
    const got = D.log.find(l => l[2] === id && l[3] === 'รับของแล้ว');
    if (o['สถานะ'] === 'สำเร็จ' && got) el('p', c, '✅ ' + got[0] + ' โดย ' + got[1]);
    if (o['สถานะ'] === 'พร้อมรับ') btn(c, 'รับของแล้ว', () => { if (confirm('ยืนยันจ่ายของ ' + id + '?')) run('pickup', [id]); }, 'main');
  });
}

function History(v) {
  searchList(v, 'ค้นเลขออเดอร์ หรืออีเมล', D.log, l => l.join(' '), (list, l) =>
    el('p', el('div', list, undefined, 'card'), l[0] + ' | ' + l[1] + '\n' + l[2] + ' — ' + l[3]));
}

function goOrders(status) { page = 'Order'; filter = status; word = ''; render(); }

function Dashboard(v) {
  const grid = el('div', v, undefined, 'grid');
  const count = s => D.orders.filter(o => o['สถานะ'] === s).length;
  const tile = (label, value, status) => {
    const c = el('div', grid, undefined, 'card');
    el('div', c, label); el('div', c, value, 'big');
    const k = D.statuses.indexOf(status);
    if (k >= 0) c.className = 'card s' + k;
    if (status) c.onclick = () => goOrders(status);
  };
  const sum = list => list.reduce((n, o) => n + (Number(o['ยอดรวม'].replace(/,/g, '')) || 0), 0).toLocaleString() + ' ฿';
  tile('💰 เงินยืนยันแล้ว', sum(D.orders.filter(o => !['รอตรวจสอบ', 'ยกเลิก'].includes(o['สถานะ']))));
  tile('⏳ เงินรอตรวจ', sum(D.orders.filter(o => o['สถานะ'] === 'รอตรวจสอบ')), 'รอตรวจสอบ');
  D.statuses.forEach((s, i) => tile(['🔎', '✅', '🏭', '📍', '🚚', '🎉'][i] + ' ' + s, count(s), s));

  el('h2', v, 'สรุปผลิต');
  const check = el('label', v);
  const box = el('input', check); box.type = 'checkbox'; box.checked = paidOnly;
  el('span', check, ' นับเฉพาะออเดอร์ที่ยืนยันเงินแล้ว');
  box.onchange = () => { paidOnly = box.checked; render(); };
  const skip = new Set(D.orders.filter(o => o['สถานะ'] === 'ยกเลิก' || (paidOnly && o['สถานะ'] === 'รอตรวจสอบ')).map(o => o['เลขออเดอร์']));
  const items = D.items.filter(i => i['เลขออเดอร์'] && !skip.has(i['เลขออเดอร์']));
  const idOf = i => i['รหัสสินค้า'] || Object.keys(PRODUCTS).find(k => i['สี'].startsWith(PRODUCTS[k][0])) || '';
  CATS.forEach(c => {
    const total = {};
    items.filter(i => catOf(idOf(i)) === c).forEach(i => {
      const k = i['สี'] + (i['ไซส์'] && i['ไซส์'] !== '-' ? ' ไซส์ ' + i['ไซส์'] : '');
      total[k] = (total[k] || 0) + 1;
    });
    if (!Object.keys(total).length) return;
    const card = el('div', v, undefined, 'card');
    el('b', card, c + ' (' + Object.values(total).reduce((x, y) => x + y) + ' ชิ้น)');
    Object.keys(total).sort().forEach(k => { const line = el('div', card, undefined, 'line'); el('span', line, k); el('b', line, total[k]); });
  });
  if (!items.length) el('p', v, 'ยังไม่มีรายการ');
  const names = items.filter(i => i['ชื่อหลังเสื้อ']);
  if (names.length) {
    const d = el('details', v, undefined, 'card');
    el('summary', d, 'ชื่อและเบอร์หลังเสื้อ (' + names.length + ')');
    el('p', d, names.map(i => [i['สี'], i['ไซส์'], i['ชื่อหลังเสื้อ'], i['เบอร์เสื้อ'] || '-', i['เลขออเดอร์']].join(' | ')).join('\n'));
  }
  money(v, items, skip, idOf);
  el('h2', v, 'ของใกล้หมดหรือหมด');
  const low = D.stock.filter(s => s['คงเหลือ'] !== '' && Number(s['คงเหลือ']) <= 5);
  el('p', el('div', v, undefined, 'card'), low.map(s => nameOf(s.id) + ' ' + variant(s) + ' เหลือ ' + s['คงเหลือ']).join('\n') || 'ไม่มี');
}

// ช่องค้นหา + รายการ (พิมพ์แล้วไม่เสียโฟกัส)
function searchList(v, hint, rows, text, card) {
  const q = el('input', v); q.placeholder = hint; q.value = word;
  const list = el('div', v);
  const draw = () => {
    list.textContent = '';
    const found = rows.filter(r => text(r).toLowerCase().includes(word.trim().toLowerCase()));
    if (!found.length) el('p', list, 'ไม่พบรายการ');
    found.forEach(r => card(list, r));
  };
  q.oninput = () => { word = q.value; draw(); };
  draw();
}

// แก้ข้อมูลผู้ส่งตรงนี้
const SENDER = 'ชื่อร้าน / ผู้ส่ง\nที่อยู่ผู้ส่ง รหัสไปรษณีย์\nโทร 0XX-XXX-XXXX';

function labelPicker() {
  const v = $('view'); v.textContent = ''; dirty = true; // กันรีเฟรชล้างรายการที่ติ๊ก
  btn(v, '← กลับ', render);
  const rows = D.orders.filter(o => o['การรับสินค้า'] === 'ส่งไปรษณีย์' && ['ยืนยันการชำระเงิน', 'กำลังผลิต'].includes(o['สถานะ']));
  el('h2', v, 'เลือกออเดอร์ที่จะพิมพ์ (' + rows.length + ')');
  if (!rows.length) return el('p', v, 'ไม่มีออเดอร์ที่ยืนยันเงินแล้วและรอส่งไปรษณีย์');
  const items = el('label', v, undefined, 'card');
  const withItems = el('input', items); withItems.type = 'checkbox'; withItems.checked = true;
  el('span', items, ' พิมพ์รายการสินค้าบนใบ');
  let boxes;
  btn(v, 'เลือกทั้งหมด / ไม่เลือก', () => { const on = !boxes.every(b => b.checked); boxes.forEach(b => b.checked = on); });
  boxes = rows.map(o => {
    const c = el('label', v, undefined, 'card');
    const box = el('input', c); box.type = 'checkbox'; box.checked = true;
    el('span', c, ' ' + o['เลขออเดอร์'] + ' ' + o['ชื่อลูกค้า']);
    return box;
  });
  btn(v, 'สร้างใบแปะ A6 แล้วพิมพ์', () => {
    const chosen = rows.filter((o, i) => boxes[i].checked);
    if (chosen.length) printLabels(chosen, withItems.checked); else alert('ยังไม่ได้เลือกออเดอร์');
  }, 'main');
}

function printLabels(orders, withItems) {
  const w = window.open('', '_blank');
  if (!w) return alert('เบราว์เซอร์บล็อกหน้าต่างใหม่ กรุณาอนุญาตป๊อปอัป');
  const doc = w.document;
  doc.title = 'ใบแปะหน้าพัสดุ';
  const add = (tag, parent, text, cls) => {
    const e = doc.createElement(tag);
    if (text) e.textContent = text;
    if (cls) e.className = cls;
    parent.appendChild(e);
    return e;
  };
  add('style', doc.head, '@page{size:A4;margin:0}*{box-sizing:border-box}body{margin:0;font-family:sans-serif;color:#000}'
    + '.page{width:210mm;height:296mm;display:grid;grid-template:repeat(2,148mm)/repeat(2,105mm);break-after:page;overflow:hidden}.page:last-child{break-after:auto}'
    + '.label{border:1px dashed #777;padding:8mm;overflow:hidden;white-space:pre-line;overflow-wrap:anywhere;line-height:1.45}'
    + '.from{font-size:10pt;border-bottom:1px solid #000;padding-bottom:3mm}.to{font-size:15pt;margin-top:5mm}.name{font-size:18pt;font-weight:700}.items{font-size:9pt;margin-top:5mm;border-top:1px solid #000;padding-top:2mm}'
    + 'button{position:fixed;right:10px;top:10px;padding:12px 20px;font-size:16px}@media print{button{display:none}}');
  add('button', doc.body, 'พิมพ์').onclick = () => w.print();
  let page;
  orders.forEach((o, i) => {
    if (i % 4 === 0) page = add('div', doc.body, '', 'page');
    const label = add('div', page, '', 'label');
    add('div', label, 'ผู้ส่ง\n' + SENDER, 'from');
    const to = add('div', label, '', 'to');
    add('div', to, 'ผู้รับ');
    add('div', to, o['ชื่อลูกค้า'], 'name');
    add('div', to, 'โทร ' + o['เบอร์โทร']);
    add('div', to, o['ที่อยู่']);
    add('div', label, o['เลขออเดอร์'] + (withItems ? '\n' + o['รายการ'] : ''), 'items');
  });
}

function Order(v) {
  btn(v, '🖨 ใบแปะหน้าพัสดุ (A6)', labelPicker, 'main');
  const row = el('div', v, undefined, 'row');
  const s = select(row, ['ทั้งหมด', ...D.statuses, 'ยกเลิก'], filter);
  const ways = select(row, ['ทุกวิธีรับ', 'นัดรับที่คณะ', 'ส่งไปรษณีย์'], Order.way || 'ทุกวิธีรับ');
  s.onchange = () => { filter = s.value; render(); };
  ways.onchange = () => { Order.way = ways.value; render(); };
  const rows = D.orders.filter(o => (filter === 'ทั้งหมด' || o['สถานะ'] === filter)
    && (ways.value === 'ทุกวิธีรับ' || o['การรับสินค้า'] === ways.value));
  searchList(v, 'ค้นหาเลขออเดอร์ ชื่อ เบอร์', rows, o => o['เลขออเดอร์'] + o['ชื่อลูกค้า'] + o['เบอร์โทร'], orderCard);
}

// แสดงสลิปในหน้า ถ้า Drive ไม่ยอมให้แสดง ยังเปิดลิงก์ได้
function slipView(c, url) {
  const d = el('details', c);
  el('summary', d, '🧾 ดูสลิป');
  el('a', d, 'เปิดในแท็บใหม่').href = url;
  const m = url.match(/\/d\/([\w-]+)/);
  d.ontoggle = () => {
    if (!d.open || !m || d.querySelector('img')) return;
    dirty = true;
    const img = el('img', d, undefined, 'slip');
    img.alt = 'สลิป';
    img.onerror = () => img.replaceWith('แสดงในหน้านี้ไม่ได้ ให้เปิดในแท็บใหม่');
    img.src = 'https://drive.google.com/thumbnail?id=' + m[1] + '&sz=w1000';
  };
}

function orderCard(list, o) {
  const id = o['เลขออเดอร์'], status = o['สถานะ'], post = o['การรับสินค้า'] === 'ส่งไปรษณีย์';
  const c = el('div', list, undefined, status === 'ยกเลิก' ? 'card cancel' : 'card');
  const top = el('div', c, undefined, 'top');
  el('b', top, id);
  el('span', top, status, 'badge s' + [...D.statuses, 'ยกเลิก'].indexOf(status));
  const who = el('div', c, undefined, 'top');
  el('span', who, o['ชื่อลูกค้า'], 'name'); el('span', who, o['ยอดรวม'] + ' ฿', 'price');
  el('p', c, [o['เบอร์โทร'], o['ช่องทางติดต่อ'] + ' ' + o['LINE ID / ชื่อ IG'], o['วันที่']].join('\n'));
  el('p', c, o['รายการ'], 'box');
  el('p', c, (post ? '🚚 ' : '📍 ') + o['การรับสินค้า'] + '\n' + o['ที่อยู่']);
  if (o['หมายเหตุ']) el('p', c, '⚠️ ' + o['หมายเหตุ'], 'box');
  if (/^https:\/\//.test(o['ลิงก์สลิป'])) slipView(c, o['ลิงก์สลิป']);
  if (status === 'ยกเลิก') return;
  const save = changes => run('updateOrder', [id, changes, status]);
  const next = { 'รอตรวจสอบ': 'ยืนยันการชำระเงิน', 'ยืนยันการชำระเงิน': 'กำลังผลิต',
    'กำลังผลิต': post ? 'จัดส่งแล้ว' : 'พร้อมรับ', 'พร้อมรับ': 'สำเร็จ', 'จัดส่งแล้ว': 'สำเร็จ' }[status];
  if (next) btn(c, 'เปลี่ยนเป็น: ' + next, () => save({ 'สถานะ': next }), 'main');
  const d = el('details', c);
  el('summary', d, 'แก้ไข / ยกเลิก');
  const fields = {};
  ['สถานะ', 'เบอร์โทร', 'ช่องทางติดต่อ', 'LINE ID / ชื่อ IG', 'การรับสินค้า', 'ที่อยู่', 'เลขพัสดุ', 'บริษัทขนส่ง', 'หมายเหตุ'].forEach(k => {
    el('label', d, k);
    const f = k === 'สถานะ' ? select(d, D.statuses, status)
      : k === 'การรับสินค้า' ? select(d, ['นัดรับที่คณะ', 'ส่งไปรษณีย์'], o[k])
      : el(k === 'ที่อยู่' || k === 'หมายเหตุ' ? 'textarea' : 'input', d);
    if (f.tagName !== 'SELECT') f.value = o[k];
    f.oninput = () => dirty = true;
    fields[k] = f;
  });
  btn(d, 'บันทึก', () => {
    const changes = {};
    Object.keys(fields).forEach(k => { if (fields[k].value !== o[k]) changes[k] = fields[k].value; });
    save(changes);
  }, 'main');
  if (o['ที่อยู่']) btn(d, 'คัดลอกที่อยู่', () => { fields['ที่อยู่'].select(); document.execCommand('copy'); });
  btn(d, 'ยกเลิกออเดอร์', () => {
    if (confirm('ยกเลิก ' + id + ' และคืนสต็อก?')) run('cancelOrder', [id], r => {
      if (r.manual) alert('มี ' + r.manual + ' ชิ้นไม่มีข้อมูลสต็อก กรุณาปรับในหน้า Stock เอง');
    });
  });
}

function Stock(v) {
  const chips = el('div', v, undefined, 'chips');
  CATS.filter(c => D.stock.some(s => catOf(s.id) === c)).forEach(c =>
    btn(chips, c, () => { cat = c; render(); }, c === cat ? 'on' : ''));
  el('p', v, 'ช่องว่าง = ไม่จำกัดจำนวน, 0 = หมด');
  const shown = D.stock.filter(s => catOf(s.id) === cat);
  [...new Set(shown.map(s => s.id))].forEach(id => {
    const c = el('div', v, undefined, 'card');
    el('b', c, nameOf(id));
    shown.filter(s => s.id === id).forEach(s => {
      const out = s['คงเหลือ'] !== '' && Number(s['คงเหลือ']) <= 5;
      const h = el('h3', c), color = COLORS[s['สี/ลาย']];
      if (color) el('span', h, '', 'dot').style.background = color[1];
      el('span', h, [color ? color[0] : s['สี/ลาย'], s['ไซส์']].filter(x => x && x !== '-').join(' / ') || 'แบบเดียว');
      if (out) el('span', h, Number(s['คงเหลือ']) ? ' ใกล้หมด' : ' หมด', 'badge s1');
      const row = el('div', c, undefined, 'stock');
      el('span', row, 'คงเหลือ');
      const step = n => { input.value = Math.max(0, Number(input.value) + n); dirty = true; };
      btn(row, '−', () => step(-1));
      const input = el('input', row); input.inputMode = 'numeric'; input.value = s['คงเหลือ'];
      input.oninput = () => dirty = true;
      btn(row, '+', () => step(1));
      btn(row, 'บันทึก', () => run('setStock', [s.id, s['สี/ลาย'], s['ไซส์'], input.value.trim(), s['คงเหลือ']]));
    });
  });
}

function Code(v) {
  searchList(v, 'ค้นรหัสนิสิตหรือชื่อ', D.codes, r => r['รหัสนิสิต'] + r['ชื่อ-สกุล'], (list, r) => {
    const c = el('div', list, undefined, 'card'), used = r['สถานะการใช้สิทธิ์'];
    el('b', c, r['รหัสนิสิต'] + ' ' + r['ชื่อ-สกุล']);
    el('p', c, used ? used + ' | ' + r['เลขออเดอร์ที่ใช้'] + ' | ' + r['วันที่ใช้'] : 'ยังไม่ใช้สิทธิ์');
    btn(c, used ? 'คืนสิทธิ์' : 'บันทึกว่าใช้แล้ว', () => {
      const order = used ? '' : (prompt('เลขออเดอร์ที่ใช้') || '').trim();
      if (used ? confirm('คืนสิทธิ์รหัสนี้?') : order) run('setCode', [r['รหัสนิสิต'], order]);
    });
  });
}

$('reload').onclick = () => load(true);
$('sound').onclick = () => { audio = new AudioContext(); $('sound').textContent = '🔔 เสียง'; beep(); };
$('days').textContent = daysLeft > 0 ? '⏰ ปิดรอบ Jersey ในอีก ' + daysLeft + ' วัน' : 'ปิดรอบ Jersey แล้ว';
load(true);
setInterval(() => load(false), 60000);
</script>
</body>
</html>
