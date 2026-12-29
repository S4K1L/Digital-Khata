{
/* Digital Khata: working prototype. view() draws one screen from the state S; the gallery reuses it. */
const $ = (s, r = document) => r.querySelector(s);
const esc = s => String(s).replace(/[&<>"']/g, c => '&#' + c.charCodeAt(0) + ';');
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const TODAY = '2026-12-29';

/* ---------- sample data ---------- */
const P = {
  rice: ['চাল', 'Rice', 'kg', 70], oil: ['তেল', 'Oil', 'l', 180], sugar: ['চিনি', 'Sugar', 'kg', 120],
  dal: ['ডাল', 'Lentils', 'kg', 140], egg: ['ডিম', 'Eggs', 'pc', 12], onion: ['পেঁয়াজ', 'Onion', 'kg', 60],
  soap: ['সাবান', 'Soap', 'pc', 50], biscuit: ['বিস্কুট', 'Biscuits', 'pc', 20], salt: ['লবণ', 'Salt', 'kg', 40]
};
/* extra built-in pictures for goods the shopkeeper adds; nothing is ever uploaded */
const MORE = { potato: ['আলু', 'Potato'], milk: ['দুধ', 'Milk'], tea: ['চা', 'Tea'], flour: ['আটা', 'Flour'], chili: ['মরিচ', 'Chilli'], bread: ['পাউরুটি', 'Bread'], drink: ['কোক', 'Soft drink'], wash: ['গুঁড়া সাবান', 'Washing powder'], paste: ['টুথপেস্ট', 'Toothpaste'], noodle: ['নুডলস', 'Noodles'], candle: ['মোমবাতি', 'Candle'], garlic: ['রসুন', 'Garlic'] };
const PICS = { ...P, ...MORE };
const GOODS = () => Object.entries(P).map(([id, [bn, en, u, r]]) => ({ id, bn, en, u, r, ic: id }));
const line = (g, q = 1) => ({ g: g.id, bn: g.bn, en: g.en, u: g.u, ic: g.ic, q, r: g.r });
const UNIT = { kg: ['কেজি', 'kg'], l: ['লিটার', 'L'], pc: ['টি', 'pc'] };
const METHOD = { cash: ['হাতে', 'Cash', '#1b6e3c'], bkash: ['বিকাশ', 'bKash', '#c2185b'], nagad: ['নগদ', 'Nagad', '#c4480c'], bank: ['ব্যাংক', 'Bank', '#24528f'] };
const COVERS = ['#6b2f1c', '#1f4d3f', '#27406e', '#7b1f2b', '#8a5a1c', '#4d3563'];
const sale = (date, items, paid = 0) => ({ t: 'sale', date, items: items.map(([p, q]) => line({ id: p, bn: P[p][0], en: P[p][1], u: P[p][2], r: P[p][3], ic: p }, q)), paid });
const pay = (date, amt, m = 'cash') => ({ t: 'pay', date, amt, m });
const DATA = [
  { id: 1, bn: 'রহিম', en: 'Rahim', tel: '01555-010101', c: 0, f: 0, tx: [
    sale('2026-12-18', [['rice', 3], ['dal', 1], ['biscuit', 5]]), pay('2026-12-20', 200),
    sale('2026-12-29', [['rice', 2], ['oil', 1], ['sugar', 2], ['soap', 2]], 200)] },
  { id: 2, bn: 'করিম', en: 'Karim', tel: '01555-010102', c: 1, f: 1, tx: [
    sale('2026-12-21', [['rice', 10], ['oil', 2]], 60), sale('2026-12-28', [['egg', 10], ['onion', 2], ['biscuit', 1]], 10)] },
  { id: 3, bn: 'সালমা', en: 'Salma', tel: '01555-010103', c: 3, f: 2, tx: [
    sale('2026-12-22', [['oil', 1], ['dal', 1], ['onion', 1], ['salt', 0.5]], 0), pay('2026-12-27', 500, 'bkash')] },
  { id: 4, bn: 'আবদুল্লাহ', en: 'Abdullah', tel: '01555-010104', c: 2, f: 3, tx: [
    sale('2026-12-19', [['rice', 5], ['salt', 1]], 0), pay('2026-12-25', 390)] },
  { id: 5, bn: 'নাসিমা', en: 'Nasima', tel: '01555-010105', c: 5, f: 4, tx: [
    sale('2026-12-02', [['rice', 20], ['oil', 5]], 0)] },
  { id: 6, bn: 'জামাল', en: 'Jamal', tel: '01555-010106', c: 4, f: 5, tx: [
    sale('2026-12-11', [['oil', 3]], 0)] }
];
const copy = o => JSON.parse(JSON.stringify(o));
const CART0 = () => ({ mode: 'pic', items: [], d: { n: '', q: '1', u: 'pc', r: '' }, f: 'r', how: '', paid: '', ed: null, pg: 0 });
const G0 = () => ({ id: null, n: '', u: 'pc', r: '', ic: 'abc' });
const S0 = () => ({ v: 2, goods: GOODS(), g: G0(), sheet: null, sb: null, lang: 'bn', theme: 'leather', voice: true, shop: '', scr: 'cover', hist: [], data: copy(DATA), cid: 1, page: 2, q: '',
  cart: CART0(), pay: { amt: '', m: 'cash', ed: null }, nc: { id: null, name: '', tel: '', c: 1, f: 6 }, pin: 0, toast: null, prev: null, sent: '' });
let S = S0();

/* ---------- money, dates, words ---------- */
const L = (bn, en) => S.lang === 'bn' ? bn : en;
const dg = s => S.lang === 'bn' ? String(s).replace(/\d/g, d => '০১২৩৪৫৬৭৮৯'[d]) : String(s);
const tk = n => '৳' + dg(Math.abs(Math.round(n)).toLocaleString('en-IN'));
const MB = ['জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে'], ME = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(' ');
const day = d => { const [, m, x] = d.split('-').map(Number); return d === TODAY ? L('আজ, ', 'Today, ') + dg(x) + ' ' + L(MB, ME)[m - 1] : dg(x) + ' ' + L(MB, ME)[m - 1]; };
const nm = c => esc(S.lang === 'bn' ? c.bn : c.en);
const pn = x => esc(S.lang === 'bn' ? x.bn : x.en) || L('মাল', 'Goods');
const of1 = x => L({ kg: '১ কেজির', l: '১ লিটারের', pc: '১টির' }[x.u] + ' দাম', 'Price of 1 ' + UNIT[x.u][1]);
const un = x => L(...UNIT[x.u]);
const total = x => x.items ? x.items.reduce((a, i) => a + i.q * i.r, 0) : x.amt;
const live = () => S.data.filter(c => !c.hide);
const left = x => x.void ? 0 : x.t === 'sale' ? total(x) - x.paid : -x.amt;
const due = c => c.tx.reduce((a, x) => a + left(x), 0);
const cust = () => S.data.find(c => c.id === S.cid);
const draft = () => { const d = S.cart.d; return +d.r > 0 && +d.q > 0 ? d.q * d.r : 0; };
const cartTotal = () => Math.round(S.cart.items.reduce((a, i) => a + i.q * i.r, 0) + draft());
const cartPaid = () => ({ all: 0, none: cartTotal(), some: Math.min(+S.cart.paid || 0, cartTotal()) })[S.cart.how] ?? 0;
const dueWord = n => n > 0 ? L('বাকি', 'owes') : n < 0 ? L('জমা', 'advance') : L('বাকি নেই', 'all paid');
const cls = n => n > 0 ? 'red' : 'grn';

/* ---------- drawings ---------- */
const IC = {
  back: '<path d="M15 5l-7 7 7 7"/>', fwd: '<path d="M9 5l7 7-7 7"/>', find: '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>', plus: '<path d="M12 5v14M5 12h14"/>', minus: '<path d="M5 12h14"/>',
  bank: '<path d="M4 10l8-6 8 6zM6 10v8M10 10v8M14 10v8M18 10v8M4 19h16"/>',
  tick: '<path d="M5 13l5 5 9-11"/>', say: '<path d="M4 10v4h3l5 4V6L7 10z"/><path d="M15.5 9a4 4 0 010 6M18 6.5a8 8 0 010 11"/>', mic: '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0012 0M12 17v4"/>',
  bag: '<path d="M5 9h14l-1 11H6z"/><path d="M9 9V7a3 3 0 016 0v2"/><path d="M12 12v5M9.700 14.800L12 17l2.300-2.200"/>', cash: '<rect x="3" y="7" width="18" height="11" rx="2"/><circle cx="12" cy="12.500" r="2.600"/><path d="M6 10v0M18 15v0"/>',
  book: '<path d="M6 4h12v16H6a2 2 0 01-2-2V6a2 2 0 012-2z"/><path d="M8 4v16M11 9h4M11 13h4"/>', sum: '<path d="M5 20V11M12 20V5M19 20v-7"/>', gear: '<circle cx="12" cy="12" r="3"/><path d="M12 3v3M12 18v3M3 12h3M18 12h3M5.600 5.600l2.200 2.200M16.200 16.200l2.200 2.200M18.400 5.600l-2.200 2.200M7.800 16.200l-2.200 2.200"/>',
  list: '<path d="M9 6h11M9 12h11M9 18h11M4 6h1M4 12h1M4 18h1"/>', msg: '<path d="M4 5h16v11H10l-5 4v-4H4z"/>', print: '<path d="M7 9V4h10v5M7 17H4V9h16v8h-3M7 14h10v6H7z"/>', share: '<circle cx="6" cy="12" r="2.500"/><circle cx="17" cy="6" r="2.500"/><circle cx="17" cy="18" r="2.500"/><path d="M8.200 10.800l6.600-3.600M8.200 13.200l6.600 3.600"/>',
  del: '<path d="M9 5h11v14H9l-6-7z"/><path d="M12 9.500l5 5M17 9.500l-5 5"/>', lock: '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>', cloud: '<path d="M7 18a4 4 0 01-.500-8A6 6 0 0118 9.500a4.300 4.300 0 01-.500 8.500z"/><path d="M9.500 13.500l2 2 3.500-4"/>',
  phone: '<path d="M6 3h4l1.500 5L9 10a12 12 0 005 5l2-2.500 5 1.500v4a2 2 0 01-2 2A16 16 0 014 5a2 2 0 012-2z"/>', cam: '<path d="M4 8h4l2-3h4l2 3h4v11H4z"/><circle cx="12" cy="13" r="3.500"/>', globe: '<circle cx="12" cy="12" r="8.500"/><path d="M3.500 12h17M12 3.500c5 5 5 12 0 17M12 3.500c-5 5-5 12 0 17"/>', pen: '<path d="M4 20l1-5L16 4l4 4L9 19z"/>', ban: '<circle cx="12" cy="12" r="8.500"/><path d="M6 6l12 12"/>', half: '<circle cx="12" cy="12" r="8.500"/><path d="M12 3.500v17"/><path d="M12 8h7M12 12h8.500M12 16h7"/>', full: '<circle cx="12" cy="12" r="8.500"/><path d="M8 12.500l3 3 5.500-6.500"/>'
};
const I = n => `<svg class="i" viewBox="0 0 24 24" aria-hidden="true">${IC[n]}</svg>`;
const PIC = {
  rice: '<path d="M11 14q13-6 26 0l3 25q-16 6-32 0z" fill="#efe3c2"/><path d="M11 14q13-6 26 0l-3-6q-10 3-20 0z" fill="#c9b98d"/><rect x="15" y="21" width="18" height="12" rx="2" fill="#2f7d4a"/><path d="M24 23c4 3 4 6 0 8c-4-2-4-5 0-8" fill="#fff"/>',
  oil: '<path d="M20 5h8v6l5 6v23q-9 4-18 0V17l5-6z" fill="#f0b429"/><rect x="19" y="4" width="10" height="5" rx="1.500" fill="#b3261e"/><path d="M15 23h18v10H15z" fill="#fff"/><path d="M24 24c3 4 3 7 0 7s-3-3 0-7" fill="#e09a10"/>',
  sugar: '<path d="M10 12h28l-2 28H12z" fill="#dcecf7"/><path d="M10 12l3-5h22l3 5z" fill="#8fb9d6"/><rect x="17" y="21" width="7" height="7" fill="#fff" stroke="#8fb9d6"/><rect x="24" y="25" width="7" height="7" fill="#fff" stroke="#8fb9d6"/>',
  dal: '<path d="M6 23h36q-2 17-18 17T6 23z" fill="#9c6b3f"/><ellipse cx="24" cy="23" rx="18" ry="7" fill="#e8762c"/><g fill="#f6a55f"><circle cx="17" cy="22" r="2"/><circle cx="24" cy="20" r="2"/><circle cx="31" cy="23" r="2"/><circle cx="23" cy="25" r="2"/></g>',
  egg: '<ellipse cx="17" cy="27" rx="9.500" ry="12" fill="#e9b98d"/><ellipse cx="31" cy="28" rx="9.500" ry="12" fill="#f7dfc6"/><ellipse cx="28" cy="23" rx="3" ry="4" fill="#fff" opacity=".7"/>',
  onion: '<path d="M24 5c1 8 16 11 16 23 0 9-8 13-16 13S8 37 8 28C8 16 23 13 24 5z" fill="#a43b62"/><path d="M24 12c-6 8-8 18-2 28M24 12c6 8 8 18 2 28" fill="none" stroke="#d98aa6" stroke-width="2"/>',
  soap: '<rect x="6" y="17" width="36" height="21" rx="8" fill="#e56b8c"/><rect x="6" y="15" width="36" height="19" rx="8" fill="#f79bb3"/><rect x="14" y="20" width="20" height="9" rx="4" fill="none" stroke="#fff" stroke-width="2"/><circle cx="37" cy="9" r="3.500" fill="#bfe1f3"/><circle cx="30" cy="7" r="2" fill="#bfe1f3"/>',
  biscuit: '<circle cx="24" cy="25" r="16" fill="#a96a2a"/><circle cx="24" cy="23" r="16" fill="#dca054"/><g fill="#a96a2a"><circle cx="18" cy="18" r="1.800"/><circle cx="30" cy="18" r="1.800"/><circle cx="24" cy="24" r="1.800"/><circle cx="17" cy="28" r="1.800"/><circle cx="31" cy="28" r="1.800"/></g>',
  salt: '<path d="M12 10h24v31H12z" fill="#2f6db3"/><path d="M12 10l3-4h18l3 4z" fill="#1d4b80"/><circle cx="24" cy="25" r="8" fill="#fff"/><path d="M20 27l4-6 4 6z" fill="#2f6db3"/>',
  potato: '<path d="M8 28q0-14 15-16 16-2 17 13 0 15-17 15Q8 40 8 28z" fill="#c79a5b"/><g fill="#93692f"><circle cx="18" cy="23" r="1.500"/><circle cx="29" cy="21" r="1.500"/><circle cx="24" cy="31" r="1.500"/><circle cx="33" cy="30" r="1.500"/></g>',
  milk: '<path d="M13 17l5-9h12l5 9v24H13z" fill="#fff" stroke="#9db8cc" stroke-width="1.500"/><path d="M13 24h22v10H13z" fill="#2f86c9"/><path d="M18 8h12v-3H18z" fill="#2f86c9"/><circle cx="24" cy="29" r="3" fill="#fff"/>',
  tea: '<path d="M8 19h26v11q0 11-13 11T8 30z" fill="#fff" stroke="#b9a184" stroke-width="1.500"/><path d="M34 22h3q5 0 5 5t-5 5h-4" fill="none" stroke="#b9a184" stroke-width="2.500"/><ellipse cx="21" cy="20" rx="12" ry="3" fill="#a4501c"/><path d="M16 13q-3-3 0-6M25 13q-3-3 0-6" fill="none" stroke="#9a8f84" stroke-width="2"/>',
  flour: '<path d="M10 12h28l2 29H8z" fill="#fbf3dd" stroke="#cdb98c" stroke-width="1.500"/><path d="M10 12l3-6h22l3 6z" fill="#d6822b"/><path d="M24 20v15M24 24l-5-3M24 24l5-3M24 30l-5-3M24 30l5-3" stroke="#d6822b" stroke-width="2.500" fill="none"/>',
  chili: '<path d="M33 14c4 14-7 25-24 26 11-5 13-13 14-23z" fill="#cc2a1e"/><path d="M22 17q2-6 7-6t5 5q-6 3-12 1z" fill="#2f7d4a"/><path d="M29 11q1-5 6-6" stroke="#2f7d4a" stroke-width="3" fill="none"/>',
  bread: '<path d="M7 20q0-9 9-9h17q8 0 8 9 0 4-3 5v14H10V25q-3-1-3-5z" fill="#b9732c"/><path d="M11 20q0-5 6-5h15q5 0 5 5 0 3-3 3v12H14V23q-3 0-3-3z" fill="#f3d5a0"/>',
  drink: '<path d="M20 5h8v7q6 5 6 12v17H14V24q0-7 6-12z" fill="#4a1b10"/><path d="M14 23h20v10H14z" fill="#d32b21"/><path d="M17 29q4-4 7-1t7-1" stroke="#fff" stroke-width="2" fill="none"/><rect x="19" y="3" width="10" height="4" rx="1.500" fill="#d32b21"/>',
  wash: '<path d="M11 8h26v33H11z" fill="#2a59b5"/><path d="M11 8h26v8H11z" fill="#f0b429"/><circle cx="24" cy="28" r="8" fill="#fff"/><circle cx="21" cy="27" r="3" fill="#a9d3f0"/><circle cx="27" cy="30" r="2.300" fill="#a9d3f0"/>',
  paste: '<path d="M6 19h29l3 3v7l-3 3H6z" fill="#fff" stroke="#9db8cc" stroke-width="1.500"/><path d="M6 23h29v5H6z" fill="#d32b21"/><rect x="38" y="21" width="6" height="9" rx="1.500" fill="#2a59b5"/>',
  noodle: '<path d="M8 12h32v28H8z" fill="#f0b429"/><path d="M8 12h32v6H8z" fill="#cc2a1e"/><path d="M13 25q4-4 7 0t7 0 7 0M13 30q4-4 7 0t7 0 7 0M13 35q4-4 7 0t7 0 7 0" stroke="#fff6d8" stroke-width="2.300" fill="none"/>',
  candle: '<path d="M17 20h14v21H17z" fill="#f6efe0" stroke="#cdb98c" stroke-width="1.500"/><path d="M24 20v-4" stroke="#333" stroke-width="2"/><path d="M24 4q6 7 0 12-6-5 0-12z" fill="#ef8a1d"/><path d="M17 26q3 5 5 0" fill="#fff" stroke="#cdb98c"/>',
  garlic: '<path d="M24 6q1 8 9 13 8 6 5 14-3 8-14 8t-14-8q-3-8 5-14 8-5 9-13z" fill="#f7f1ea" stroke="#b9a3b5" stroke-width="1.500"/><path d="M24 14q-8 10-4 26M24 14q8 10 4 26" fill="none" stroke="#c9b2c6" stroke-width="1.500"/>'
};
const INKS = ['#1d6350', '#7a3b8f', '#a3502a', '#27568f', '#8a2f4d', '#5d5a1e'];
const letter = x => { const t = (S.lang === 'bn' ? x.bn : x.en).trim(), c = [...t][0] || '?'; return `<rect x="4" y="4" width="40" height="40" rx="10" fill="${INKS[[...t].reduce((a, k) => a + k.charCodeAt(0), 0) % 6]}"/><text x="24" y="33" text-anchor="middle" font-size="26" font-weight="800" fill="#fff" font-family="Anek Bangla,Noto Sans Bengali,sans-serif">${esc(c.toUpperCase())}</text>`; };
const pic = x => `<svg class="pic" viewBox="0 0 48 48" aria-hidden="true">${PIC[x.ic] || letter(x)}</svg>`;
const FACES = [
  ['#b97a4e', '#3b6ea8', '<path d="M12 20q0-13 12-13t12 13q-3-6-12-6t-12 6z" fill="#1c1512"/><path d="M19 28q5-3 10 0" stroke="#1c1512" stroke-width="3" fill="none"/>'],
  ['#a5683f', '#e8e2d2', '<path d="M12 17q1-10 12-10t12 10z" fill="#fff" stroke="#c9c2b0"/><path d="M14 25q1 15 10 15t10-15q-3 5-10 5t-10-5z" fill="#5b5048"/>'],
  ['#c98d62', '#d9a11e', '<path d="M24 4C10 4 9 18 10 40h7q-6-10-3-20 4-7 10-7t10 7q3 10-3 20h7C39 18 38 4 24 4z" fill="#a32b52"/>'],
  ['#b97a4e', '#5d8a4f', '<path d="M12 19q0-12 12-12t12 12q-2-4-12-4t-12 4z" fill="#8c8780"/><g fill="none" stroke="#222" stroke-width="1.600"><circle cx="19" cy="21" r="3.600"/><circle cx="29" cy="21" r="3.600"/></g>'],
  ['#a5683f', '#6d3f86', '<path d="M24 5C11 5 10 16 11 34q3-3 3-14 4-6 10-6t10 6q0 11 3 14C38 16 37 5 24 5z" fill="#1c1512"/><circle cx="24" cy="15.500" r="1.600" fill="#b3261e"/>'],
  ['#8d5836', '#b5452c', '<path d="M12 19q-1-12 12-12t12 12l-3-4H15z" fill="#14100e"/>'],
  null,
  ['#c98d62', '#2f7d6a', '<path d="M12 19q0-12 12-12t12 12q-4-5-12-5t-12 5z" fill="#1c1512"/>'],
  ['#8d5836', '#d9d4c5', '<path d="M12 16q1-9 12-9t12 9z" fill="#2f7d4a"/><path d="M16 27q1 12 8 12t8-12q-3 4-8 4t-8-4z" fill="#d8d3c9"/>'],
  ['#c98d62', '#27406e', '<path d="M24 4C10 4 9 18 10 40h7q-6-10-3-20 4-7 10-7t10 7q3 10-3 20h7C39 18 38 4 24 4z" fill="#1f1a2e"/>'],
  ['#a5683f', '#a3502a', '<path d="M12 21q-1-14 12-14t12 14q-5-8-12-8t-12 8z" fill="#c9c4bb"/><circle cx="24" cy="8" r="5" fill="#c9c4bb"/>'],
  ['#b97a4e', '#8a2f4d', '<path d="M12 19q-1-12 12-12t12 12q-3-5-12-5t-12 5z" fill="#1c1512"/><path d="M15 26q1 13 9 13t9-13q-3 5-9 5t-9-5z" fill="#1c1512"/>']
];
const face = f => { const x = FACES[f]; return x ? `<svg class="face" viewBox="0 0 48 48" aria-hidden="true"><rect width="48" height="48" fill="#cfdde0"/><path d="M4 48q2-13 20-13t20 13z" fill="${x[1]}"/><rect x="20" y="29" width="8" height="9" fill="${x[0]}"/><ellipse cx="24" cy="22" rx="10.500" ry="12.500" fill="${x[0]}"/><circle cx="19.500" cy="21" r="1.400"/><circle cx="28.500" cy="21" r="1.400"/><path d="M20.500 27.500q3.500 2.600 7 0" fill="none" stroke="#5a2416" stroke-width="1.500"/>${x[2]}</svg>` : `<svg class="face" viewBox="0 0 48 48" aria-hidden="true"><rect width="48" height="48" fill="#cfdde0"/><circle cx="24" cy="19" r="9" fill="#5f7a82"/><path d="M6 48q2-17 18-17t18 17z" fill="#5f7a82"/></svg>`; };

/* ---------- pieces ---------- */
const b = (a, html, c = '', x = '') => `<button type="button" data-a="${a}" class="${c}" ${x}>${html}</button>`;
const top_ = (title, right = '', who = false) => `<header class="top">${b('back', I('back'), 'ib', `aria-label="${L('পেছনে', 'Back')}"`)}${who ? face(cust().f) : ''}<h3>${title}</h3>${right}</header>`;
const pad = (dot) => `<div class="pad">${[1, 2, 3, 4, 5, 6, 7, 8, 9, dot ? '.' : '00', 0, 'x'].map(k => b('k:' + k, k === 'x' ? I('del') : dg(k), '', k === 'x' ? `aria-label="${L('মুছুন', 'Delete')}"` : '')).join('')}</div>`;
const shown = v => `<span>৳</span>${v === '' ? '<i>' + dg(0) + '</i>' : dg((+v).toLocaleString('en-IN'))}`;
const lines = () => S.cart.items.map((x, i) => `<div>${pic(x)}${b('qty:' + i, `<b>${pn(x)}</b>${dg(+x.q)} ${un(x)}`, 'qn', `aria-label="${L('পরিমাণ বদলান', 'Change quantity')}"`)}${b('q:' + i + ':-1', I('minus'), 'st', `aria-label="${L('কমান', 'Less')}"`)}${b('q:' + i + ':1', I('plus'), 'st', `aria-label="${L('বাড়ান', 'More')}"`)}${x.u === 'pc' ? '' : b('q:' + i + ':.5', '+½', 'st', `aria-label="${L('আধা যোগ', 'Add half')}"`)}${b('price:' + i, tk(x.q * x.r), 'pr', `aria-label="${L('দাম বদলান', 'Change price')}"`)}</div>`).join('');
const sug = () => { const q = S.cart.d.n.trim().toLowerCase(), g = S.goods.filter(x => !x.hide && (!q || x.bn.includes(q) || x.en.toLowerCase().includes(q))).slice(0, 8); return g.length ? g.map(x => b('sug:' + x.id, pic(x) + pn(x))).join('') : `<p>${L('নতুন মাল। ছবির তাকেও যোগ হবে।', 'New product. It joins your pictures too.')}</p>`; };
const sheetHtml = () => { if (!S.sheet) return ''; const [k, i] = S.sheet, x = S.cart.items[i], ok = b('close', I('tick') + L('ঠিক আছে', 'Done'), 'main'), wrap = h => `<div class="sheet"><div role="dialog" aria-modal="true">${h}</div></div>`;
  if (k === 'price') return wrap(`<h3>${`${pn(x)}: ${of1(x)}`}</h3><div class="amt">${shown(String(x.r || ''))}</div>${pad()}${ok}`);
  if (k === 'qty') return wrap(`<h3>${L(`${pn(x)} কত ${un(x)}?`, `How many ${un(x)} of ${pn(x)}?`)}</h3><div class="amt"><span>${un(x)}</span>${dg(x.q || 0)}</div>${pad(1)}${ok}`);
  if (k === 'gr') return wrap(`<h3>${of1(S.g)}</h3><div class="amt">${shown(String(S.g.r || ''))}</div>${pad()}${ok}`);
  if (k === 'lines') return wrap(`<h3>${L('যা যা লেখা হয়েছে', 'Written so far')}</h3><div class="lines">${lines()}</div>${ok}`);
  if (k === 'hide') return wrap(`<h3>${L(`${nm(cust())}-এর ${tk(due(cust()))} ${dueWord(due(cust()))}। তবু সরাবেন?`, `${nm(cust())}: ${tk(due(cust()))} ${dueWord(due(cust()))}. Put away anyway?`)}</h3><p>${L('নাম দিয়ে খুঁজলে খাতা আবার পাবেন।', 'You can find it again by searching the name.')}</p>${b('hide:1', L('হ্যাঁ, সরান', 'Yes, put away'), 'main')}${b('close', L('না, থাক', 'No, keep it'), 'opt mid')}`);
  const e = cust().tx[i]; return wrap(`<h3>${L('এই লেখা ঠিক করুন', 'Correct this entry')}</h3>${e.void ? b('void:' + i, I('back') + L('কাটা লেখা ফিরিয়ে আনুন', 'Bring this entry back'), 'opt') : b('edit:' + i, I('pen') + (e.t === 'pay' ? L('টাকার পরিমাণ বদলান', 'Change the amount') : L('মাল, দাম বা টাকা বদলান', 'Change goods, price or money')), 'opt') + `<div class="dt">${b('dt:' + i + ':-1', I('back'), 'st', `aria-label="${L('এক দিন আগে', 'One day earlier')}"`)}<span>${L('তারিখ', 'Date')}<b>${day(e.date)}</b></span>${b('dt:' + i + ':1', I('fwd'), 'st', `aria-label="${L('এক দিন পরে', 'One day later')}" ${e.date >= TODAY ? 'disabled' : ''}`)}</div>` + b('void:' + i, I('del') + L('পুরো লেখা কেটে দিন', 'Cross out the whole entry'), 'opt red')}${b('close', L('থাক', 'Close'), 'main')}`); };
const nav = on => `<nav class="nav">${[['home', 'book', L('খাতা', 'Khata')], ['today', 'sum', L('আজকের হিসাব', 'Today')], ['settings', 'gear', L('সেটিংস', 'Settings')]].map(([s, i, t]) => b('tab:' + s, I(i) + `<span>${t}</span>`, on === s ? 'on' : '', on === s ? 'aria-current="page"' : '')).join('')}</nav>`;
const cover = c => S.theme === 'halkhata' ? '#a3172a' : COVERS[c];
const bookHtml = c => { const d = due(c); return `<button type="button" class="bk" data-a="open:${c.id}" style="--c:${cover(c.c)}"><span class="lab">${face(c.f)}<b>${nm(c)}</b><em class="${cls(d)}">${d ? tk(d) : I('tick')} <small>${dueWord(d)}</small></em></span></button>`; };
const shelf = () => {
  const last = c => c.tx.length ? c.tx[c.tx.length - 1].date : '9999', q = S.q.trim().toLowerCase(), r = S.data.filter(c => !c.hide || q).sort((a, z) => last(z) > last(a) ? 1 : last(z) < last(a) ? -1 : 0).filter(c => !q || c.bn.includes(q) || c.en.toLowerCase().includes(q) || c.tel.replace('-', '').includes(q));
  if (!live().length && !q) return `<div class="empty"><div class="bk ghost"></div><h3>${L('তাক খালি', 'The shelf is empty')}</h3><p>${L('প্রথম কাস্টমারের খাতা বানান। নাম দিলেই হবে।', 'Make the first customer’s khata. Only a name is needed.')}</p></div>`;
  if (!r.length) return `<div class="empty"><h3>${L('এই নামে খাতা নেই', 'No khata with this name')}</h3><p>${L('নিচের বোতামে চাপ দিয়ে নতুন খাতা বানান।', 'Press the button below to make one.')}</p></div>`;
  let h = ''; for (let i = 0; i < r.length; i += 2) h += `<div class="row">${r.slice(i, i + 2).map(bookHtml).join('')}</div>`; return h;
};
const pageHtml = (c, i) => {
  const x = c.tx[i], n = c.tx.length;
  if (!x) return `<article class="page"><div class="pin"><h2 class="hand">${nm(c)}</h2><div class="blank"><p>${L('খাতা এখনো খালি।', 'This khata is still blank.')}</p><p>${L('নিচের লাল বা সবুজ বোতামে চাপ দিন।', 'Press the red or green button below.')}</p></div></div></article>`;
  const T = total(x), rem = T - x.paid;
  const body = x.t === 'pay'
    ? `<div class="got">${I('cash')}<p>${L('টাকা দিয়েছে', 'Gave money')}</p><strong>${tk(x.amt)}</strong><p>${L(METHOD[x.m][0], METHOD[x.m][1])}</p></div>`
    : (x.items ? `<table><tbody>${x.items.slice(0, 5).map(k => `<tr><td>${pic(k)}<span class="hand">${pn(k)}</span></td><td>${dg(+k.q)} ${un(k)} × ${dg(k.r)}</td><td>${tk(k.q * k.r)}</td></tr>`).join('')}${x.items.length > 5 ? `<tr><td colspan="3">${L('আরও', 'and')} ${dg(x.items.length - 5)} ${L('টি মাল', 'more')}</td></tr>` : ''}</tbody></table>` : '')
      + `<dl><dt>${L('মোট দাম', 'Total price')}</dt><dd>${tk(T)}</dd><dt class="grn">${L('দিয়েছে', 'Paid')}</dt><dd class="grn">${tk(x.paid)}</dd>${rem > 0 ? `<dt class="red">${L('এই মালের বাকি', 'Left on this')}</dt><dd class="red">${tk(rem)}</dd>` : ''}</dl>${rem <= 0 && !x.void ? `<div class="stamp">${L('পরিশোধ', 'PAID')}</div>` : ''}`;
  return `<article class="page ${x.void ? 'void' : ''}"><div class="pin"><div class="ph"><h2 class="hand">${nm(c)}</h2><span>${L('পাতা', 'Page')} ${dg(i + 1)}/${dg(n)}${x.edited ? `<small>${L('ঠিক করা হয়েছে', 'Corrected')}</small>` : ''}</span></div>
  <div class="eh ${x.t === 'pay' ? 'grn' : 'red'}"><b>${x.t === 'pay' ? L('টাকা দিল', 'Gave money') : L('মাল নিল', 'Took goods')}</b><span>${x.date === TODAY ? L('আজ', 'Today') : day(x.date)}</span>${b('fix:' + i, I('pen') + L('ঠিক করুন', 'Edit'), 'fix')}</div>${body}${x.void ? `<div class="stamp bad">${L('বাতিল', 'CANCELLED')}</div>` : ''}</div></article>`;
};
const dueBar = c => { const d = due(c); return `<div class="due"><span>${d < 0 ? L('জমা আছে', 'Advance') : L('মোট বাকি', 'Total due')}</span><strong class="${cls(d)}">${tk(d)}</strong>${b('say', I('say'), 'ib spk', `aria-label="${L('শুনুন', 'Listen')}"`)}</div>`; };

/* ---------- screens ---------- */
const V = {
  cover: () => `<div class="cov" style="--c:${cover(0)}"><svg viewBox="0 0 120 80" class="logo" aria-hidden="true"><path d="M60 22Q38 8 8 14v52q30-6 52 8 22-14 52-8V14Q82 8 60 22z" fill="#f3d690"/><path d="M60 22v52" stroke="#6b2f1c" stroke-width="2.500"/><path d="M18 27q18-3 32 4M18 39q18-3 32 4M18 51q18-3 32 4M70 31q14-7 32-4M70 43q14-7 32-4M70 55q14-7 32-4" stroke="#a9743a" stroke-width="2.500" fill="none"/></svg>
    <h2>${L('ডিজিটাল খাতা', 'Digital Khata')}</h2><p>${L('দোকানের বাকির হিসাব, এক জায়গায়', 'Your shop’s dues, in one place')}</p><div class="sp"></div>
    <div class="langs">${b('lang:bn', 'বাংলা', S.lang === 'bn' ? 'on' : '', `aria-pressed="${S.lang === 'bn'}"`)}${b('lang:en', 'English', S.lang === 'en' ? 'on' : '', `aria-pressed="${S.lang === 'en'}"`)}</div>${b('go:setup', L('খাতা খুলুন', 'Open the khata'), 'gold')}</div>`,
  setup: () => `<div class="form"><h2>${L('আপনার দোকানের নাম কী?', 'What is your shop called?')}</h2><label class="fld"><span class="sr">${L('দোকানের নাম', 'Shop name')}</span><input data-i="shop" id="shop" value="${esc(S.shop)}" placeholder="${L('যেমন: মান্নান স্টোর', 'e.g. Mannan Store')}" autocomplete="off">${b('mic:shop', I('mic'), 'ib', `aria-label="${L('বলে লিখুন', 'Say it')}"`)}</label><p class="tip">${I('mic')} ${L('লিখতে না চাইলে মাইকে চাপ দিয়ে নাম বলুন।', 'Don’t want to type? Press the mic and say the name.')}</p><div class="sp"></div>${b('start', I('tick') + L('ঠিক আছে', 'Done'), 'main')}${b('start', L('পরে লিখব', 'Later'), 'plain')}</div>`,
  home: () => `<div class="wood"><header class="shop"><div><b>${esc(S.shop || L('মান্নান স্টোর', 'Mannan Store'))}</b><span>${L('সবার কাছে মোট বাকি', 'Everyone owes you')}</span></div><strong>${tk(live().reduce((a, c) => a + Math.max(0, due(c)), 0))}</strong></header>
    <label class="find">${I('find')}<span class="sr">${L('কাস্টমার খুঁজুন', 'Find customer')}</span><input data-i="q" value="${esc(S.q)}" placeholder="${L('নাম বা মোবাইল নম্বর', 'Name or mobile number')}" autocomplete="off">${b('mic:q', I('mic'), 'ib', `aria-label="${L('বলে খুঁজুন', 'Say the name')}"`)}</label>
    <div class="shelf">${shelf()}</div><div class="newb">${b('newk', I('plus') + L('নতুন খাতা', 'New khata'), 'gold')}</div></div>${nav('home')}`,
  khata: () => { const c = cust(), n = c.tx.length; return `<div class="wood kh">${top_(b('editc', face(c.f) + `<span>${nm(c)}</span>` + I('pen'), 'who', `aria-label="${nm(c)}: ${L('নাম বা রং বদলান', 'edit name or colour')}"`), b('go:list', I('list') + `<span>${L('সব', 'All')}</span>`, 'tb') + b('go:remind', I('msg') + `<span>${L('তাগাদা', 'Remind')}</span>`, 'tb'))}
    <div class="stack"><div class="book">${pageHtml(c, S.page)}</div></div><div class="turn">${b('turn:-1', I('back') + L('আগের পাতা', 'Older'), '', S.page <= 0 ? 'disabled' : '')}${b('turn:1', L('পরের পাতা', 'Newer') + I('fwd'), '', S.page >= n - 1 ? 'disabled' : '')}</div>
    ${dueBar(c)}<div class="two">${b('sale', I('bag') + L('মাল নিল', 'Took goods'), 'r')}${b('pay', I('cash') + L('টাকা দিল', 'Gave money'), 'g')}</div></div>`; },
  sale: () => { const k = S.cart, d = k.d, t = cartTotal(), gs = S.goods.filter(g => !g.hide), pgs = Math.max(1, Math.ceil(gs.length / 8)), pg = Math.min(k.pg, pgs - 1), n = k.items.length;
    return `${top_(k.ed !== null ? L('মাল ঠিক করুন', 'Correct the goods') : nm(cust()) + ' ' + L('কী নিল?', 'took what?'), '', true)}<div class="body sl">
    <div class="seg">${b('mode:pic', L('ছবি দেখে', 'Pick pictures'), k.mode === 'pic' ? 'on' : '', `aria-pressed="${k.mode === 'pic'}"`)}${b('mode:wr', L('নাম-দাম লিখে', 'Type name, price'), k.mode === 'wr' ? 'on' : '', `aria-pressed="${k.mode === 'wr'}"`)}</div>
    ${k.mode === 'pic' ? `<div class="tiles">${gs.slice(pg * 8, pg * 8 + 8).map(g => { const i = k.items.find(x => x.g === g.id); return b('add:' + g.id, pic(g) + `<span>${pn(g)}</span>` + (i ? `<em>${dg(+i.q)}</em>` : ''), i ? 'on' : ''); }).join('')}${b('newg', I('plus') + `<span>${L('নতুন মাল', 'New product')}</span>`, 'nw')}</div>
    ${pgs > 1 ? `<div class="pgr">${b('pg:-1', I('back') + L('আগের', 'Before'), '', pg ? '' : 'disabled')}<span>${dg(pg + 1)}/${dg(pgs)}</span>${b('pg:1', L('আরও মাল', 'More goods') + I('fwd'), '', pg < pgs - 1 ? '' : 'disabled')}</div>` : ''}
    <div class="lines">${n ? lines() : `<p>${L('মালের ছবিতে চাপ দিন। দুইবার চাপ দিলে দুইটা।', 'Press a picture. Press twice for two.')}</p>`}</div>`
    : `<label class="fld"><span>${L('মালের নাম (না দিলেও চলবে)', 'Product name (optional)')}</span><input data-i="dn" id="dname" value="${esc(d.n)}" autocomplete="off">${b('mic:dn', I('mic'), 'ib', `aria-label="${L('নাম বলুন', 'Say the name')}"`)}</label><div class="sug">${sug()}</div>
    <div class="dq"><div class="${k.f === 'q' ? 'on' : ''}">${b('f:q', `<span>${L('কত?', 'How many?')}</span><b>${dg(d.q || 0)}</b>`, '', `aria-pressed="${k.f === 'q'}"`)}${b('unit', un(d), 'ut', `aria-label="${L('মাপ বদলান', 'Change unit')}: ${un(d)}"`)}</div><div class="${k.f === 'r' ? 'on' : ''}">${b('f:r', `<span>${of1(d)}</span><b>${shown(d.r)}</b>`, '', `aria-pressed="${k.f === 'r'}"`)}</div></div>${pad(k.f === 'q')}
    <div class="duo">${b('lines', n ? `${dg(n)} ${L('টি মাল দেখুন', n > 1 ? 'items, see' : 'item, see')}` : L('এখনো ১টাও না', 'None added yet'), '', n ? '' : 'disabled')}${b('more', I('plus') + L('আরও মাল', 'Add another'), '', draft() ? '' : 'disabled')}</div>`}</div>
    <footer class="foot"><div><span>${L('মোট দাম', 'Total price')}</span><strong>${tk(t)}</strong></div>${b('next', L('এরপর', 'Next') + I('fwd'), 'main', t ? '' : 'disabled')}</footer>`; },
  how: () => { const k = S.cart, t = cartTotal(), l = t - cartPaid(); return `${top_(L('টাকা দিয়েছে?', 'Did they pay?'), '', true)}<div class="body"><div class="big"><span>${L('মোট দাম', 'Total price')}</span><strong>${tk(t)}</strong></div>
    <div class="how">${[['all', 'ban', L('দেয়নি', 'Not now'), L('সব বাকি', 'All on due'), 'r'], ['some', 'half', L('কিছু দিল', 'Paid some'), L('কিছু বাকি', 'Some on due'), 'y'], ['none', 'full', L('সব দিল', 'Paid all'), L('বাকি নেই', 'No due'), 'g']].map(([v, i, a, s, c]) => b('how:' + v, I(i) + `<b>${a}</b><span>${s}</span>`, c + (k.how === v ? ' on' : ''), `aria-pressed="${k.how === v}"`)).join('')}</div>
    ${k.how === 'some' ? `<div class="amt sm"><small>${L('কত দিল?', 'How much?')}</small>${shown(k.paid)}</div>${pad()}` : k.how ? `<div class="res">${I(k.how === 'all' ? 'book' : 'full')}<p>${k.how === 'all' ? L('পুরো দাম খাতায় বাকি লেখা হবে।', 'The full price will be written as due.') : L('নগদ বিক্রি। খাতায় পরিশোধ লেখা হবে।', 'A paid sale. The page will say paid.')}</p></div>` : `<div class="res"><p>${L('একটা বেছে নিন।', 'Choose one.')}</p></div>`}</div>
    <footer class="foot"><div><span>${L('বাকি থাকল', 'Left to pay')}</span><strong class="${k.how ? cls(l) : ''}">${k.how ? tk(l) : '—'}</strong></div>${b('savesale', I('tick') + (k.ed !== null ? L('ঠিক করে রাখুন', 'Save change') : L('খাতায় লিখুন', 'Write it')), 'main', k.how && (k.how !== 'some' || +k.paid) ? '' : 'disabled')}</footer>`; },
  pay: () => { const c = cust(), ed = S.pay.ed, d = due(c) - (ed !== null ? left(c.tx[ed]) : 0), a = +S.pay.amt || 0, l = d - a; return `${top_(ed !== null ? L('টাকা ঠিক করুন', 'Correct the amount') : nm(c) + ' ' + L('কত টাকা দিল?', 'gave how much?'), '', true)}<div class="body">
    <div class="amt">${shown(S.pay.amt)}</div><div class="chips">${d > 0 ? b('set:' + d, L('পুরো বাকি ', 'Full due ') + tk(d)) : ''}${[100, 500].map(n => b('set:' + n, tk(n))).join('')}</div>${pad()}
    <div class="meth">${Object.entries(METHOD).map(([m, x]) => b('m:' + m, `<i style="background:${x[2]}">${{ cash: I('cash'), bkash: 'b', nagad: 'N', bank: I('bank') }[m]}</i>` + L(x[0], x[1]), S.pay.m === m ? 'on' : '', `aria-pressed="${S.pay.m === m}"`)).join('')}</div></div>
    <footer class="foot"><div><span>${l < 0 ? L('জমা থাকবে', 'Kept as advance') : L('এরপর বাকি', 'Due after this')}</span><strong class="${cls(l)}">${tk(l)}</strong></div>${b('savepay', I('tick') + (ed !== null ? L('ঠিক করে রাখুন', 'Save change') : L('খাতায় লিখুন', 'Write it')), 'main', a ? '' : 'disabled')}</footer>`; },
  list: () => { const c = cust(); return `${top_(L('সব লেখা', 'All entries'), '', true)}<div class="body rows">${c.tx.map((x, i) => [x, i]).reverse().map(([x, i]) => b('page:' + i, `<i class="${x.t === 'pay' ? 'gb' : 'rb'}">${I(x.t === 'pay' ? 'cash' : 'bag')}</i><span><b>${x.t === 'pay' ? L('টাকা দিল', 'Gave money') : L('মাল নিল', 'Took goods')}</b>${day(x.date)}${x.void ? ' (' + L('বাতিল', 'cancelled') + ')' : ''}</span><strong class="${x.t === 'pay' ? 'grn' : left(x) ? 'red' : 'grn'}">${x.t === 'pay' ? '−' + tk(x.amt) : left(x) ? '+' + tk(left(x)) : I('tick') + tk(total(x))}</strong>`, x.void ? 'vd' : '')).join('')}</div>${dueBar(c)}<footer class="foot">${b('go:stmt', I('share') + L('হিসাবের কাগজ', 'Statement'), 'main wide')}</footer>`; },
  stmt: () => { const c = cust(), ok = c.tx.filter(x => !x.void), pu = ok.filter(x => x.t === 'sale').reduce((a, x) => a + total(x), 0), pa = ok.reduce((a, x) => a + (x.t === 'sale' ? x.paid : x.amt), 0), d = due(c);
    return `${top_(L('হিসাবের কাগজ', 'Statement'))}<div class="body"><div class="slip"><h3>${esc(S.shop || L('মান্নান স্টোর', 'Mannan Store'))}</h3><p>${L('ধউর, তুরাগ, ঢাকা', 'Dhour, Turag, Dhaka')}</p><h4>${nm(c)}</h4><dl><dt>${L('আগের বাকি', 'Earlier due')}</dt><dd>${tk(0)}</dd><dt>${L('মাল নিয়েছে', 'Goods taken')}</dt><dd>${tk(pu)}</dd><dt>${L('টাকা দিয়েছে', 'Money given')}</dt><dd class="grn">− ${tk(pa)}</dd></dl><div class="sum"><span>${d < 0 ? L('জমা আছে', 'Advance') : L('এখন বাকি', 'Due now')}</span><strong class="${cls(d)}">${tk(d)}</strong></div><p>${dg(29)} ${L('ডিসেম্বর', 'December')} ${dg(2026)}</p><p class="hand">${L('ধন্যবাদ', 'Thank you')}</p></div></div><footer class="foot">${b('done:share', I('share') + L('পাঠান', 'Send'), 'main')}${b('done:print', I('print') + L('প্রিন্ট', 'Print'), 'main')}</footer>`; },
  remind: () => { const c = cust(), d = due(c); return `${top_(L('তাগাদা পাঠান', 'Send a reminder'), '', true)}<div class="body">${d > 0 ? `<div class="sms"><p>${L(`আসসালামু আলাইকুম ${nm(c)}। ${esc(S.shop || 'মান্নান স্টোর')}-এ আপনার বাকি ${tk(d)}। সুবিধামতো দিয়ে যাবেন। ধন্যবাদ।`, `Hello ${nm(c)}. Your due at ${esc(S.shop || 'Mannan Store')} is ${tk(d)}. Please pay when it suits you. Thank you.`)}</p></div><p class="tip">${L('এই লেখাটা যাবে:', 'This message goes to:')} ${dg(c.tel)}</p>${b('done:wa', I('share') + 'WhatsApp', 'opt')}${b('done:sms', I('msg') + 'SMS', 'opt')}${b('done:call', I('phone') + L('ফোন করুন', 'Call'), 'opt')}` : `<div class="res">${I('full')}<p>${L('কোনো বাকি নেই। তাগাদা লাগবে না।', 'Nothing is due, so no reminder is needed.')}</p></div>`}</div>`; },
  newc: () => { const n = S.nc, h = n.id && cust().hide; return `${top_(n.id ? L('খাতা ঠিক করুন', 'Edit this khata') : L('নতুন খাতা', 'New khata'))}<div class="body nc"><div class="pv"><div class="bk" style="--c:${cover(n.c)}"><span class="lab">${face(n.f)}<b data-pv>${esc(n.name) || L('নাম', 'Name')}</b></span></div><p>${L('চেহারা আর রং বেছে নিন। তাকে দেখেই চিনবেন।', 'Pick a face and a colour, so you know the book at a glance.')}</p></div>
    <label class="fld"><span>${L('নাম', 'Name')}</span><input data-i="name" id="cname" value="${esc(n.name)}" autocomplete="off">${b('mic:name', I('mic'), 'ib', `aria-label="${L('নাম বলুন', 'Say the name')}"`)}</label>
    <label class="fld"><span>${L('মোবাইল (না দিলেও চলবে)', 'Mobile (optional)')}</span><input data-i="tel" id="ctel" inputmode="tel" value="${esc(n.tel)}" autocomplete="off"></label>
    <div class="faces" role="group" aria-label="${L('চেহারা', 'Face')}">${[0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 6].map(i => b('face:' + i, face(i), n.f === i ? 'on' : '', `aria-label="${L('চেহারা', 'Face')} ${dg(i + 1)}" aria-pressed="${n.f === i}"`)).join('')}</div>
    <div class="sw" role="group" aria-label="${L('খাতার রং', 'Cover colour')}">${COVERS.map((c, i) => b('cov:' + i, n.c === i ? I('tick') : '', '', `style="background:${c}" aria-label="${L('রং', 'Colour')} ${dg(i + 1)}" aria-pressed="${n.c === i}"`)).join('')}</div>${n.id ? b(h ? 'show' : 'hide', h ? L('খাতা তাকে ফিরিয়ে আনুন', 'Put back on the shelf') : L('খাতা তাক থেকে সরান', 'Take off the shelf'), 'plain') : ''}</div><footer class="foot">${b('savec', I('tick') + (n.id ? L('ঠিক করে রাখুন', 'Save change') : L('খাতা বানান', 'Make khata')), 'main wide')}</footer>`; },
  goods: () => `${top_(L('আমার মাল', 'My goods'))}<div class="body gl"><p>${L('নাম, দাম বা ছবি বদলাতে মালে চাপ দিন।', 'Press a product to change its name, price or picture.')}</p><div class="tiles">${S.goods.filter(g => !g.hide).map(g => b('eg:' + g.id, pic(g) + `<span>${pn(g)}</span><small>${tk(g.r)}</small>`)).join('')}</div></div><footer class="foot">${b('newg', I('plus') + L('নতুন মাল', 'New product'), 'main wide')}</footer>`,
  good: () => { const g = S.g, x = { bn: g.n, en: g.n, ic: g.ic }; return `${top_(g.id ? L('মাল ঠিক করুন', 'Edit product') : L('নতুন মাল', 'New product'))}<div class="body gd"><div class="gp"><div data-gp>${pic(x)}</div><label class="fld"><span>${L('মালের নাম', 'Product name')}</span><input data-i="gn" id="gname" value="${esc(g.n)}" autocomplete="off">${b('mic:gn', I('mic'), 'ib', `aria-label="${L('নাম বলুন', 'Say the name')}"`)}</label></div>
    <div class="seg t3">${Object.keys(UNIT).map(u => b('gu:' + u, L(...UNIT[u]), g.u === u ? 'on' : '', `aria-pressed="${g.u === u}"`)).join('')}</div>${b('gr', `<span>${of1(g)}</span><strong>${g.r ? tk(g.r) : L('দাম দিন', 'Set price')}</strong>`, 'opt')}
    <p>${L('ছবি বেছে নিন', 'Choose a picture')}</p><div class="ics">${icons()}</div>${g.id ? b('hideg', L('এই মাল আর বেচি না', 'I no longer sell this'), 'plain') : ''}</div><footer class="foot">${b('saveg', I('tick') + L('রাখুন', 'Save'), 'main wide')}</footer>`; },
  today: () => { let cr = 0, got = 0, sold = 0; live().forEach(c => c.tx.forEach(x => { if (x.date !== TODAY || x.void) return; if (x.t === 'sale') { sold += total(x); got += x.paid; cr += left(x); } else got += x.amt; }));
    const o = live().filter(c => due(c) > 0).map(c => [c, c.tx[c.tx.length - 1].date]).filter(o => o[1] < '2026-12-22').sort((a, z) => a[1] < z[1] ? -1 : 1).slice(0, 3);
    return `<header class="top solo"><h3>${L('আজকের হিসাব', 'Today')}</h3><span>${dg(29)} ${L('ডিসেম্বর', 'December')}</span></header><div class="body td"><div class="fig g">${I('cash')}<span>${L('হাতে টাকা পেলেন', 'Money you got')}</span><strong>${tk(got)}</strong></div><div class="fig r">${I('bag')}<span>${L('বাকি গেল', 'Went on due')}</span><strong>${tk(cr)}</strong></div><div class="fig">${I('sum')}<span>${L('মোট বিক্রি', 'Total sold')}</span><strong>${tk(sold)}</strong></div><h4>${L('অনেক দিন টাকা দেয়নি', 'Not paid for a long time')}</h4><div class="rows">${o.map(([c, d]) => b('rem:' + c.id, face(c.f) + `<span><b>${nm(c)}</b>${L('শেষ লেখা', 'Last entry')} ${day(d)}</span><strong class="red">${tk(due(c))}</strong>${I('msg')}`)).join('')}</div></div>${nav('today')}`; },
  settings: () => `<header class="top solo"><h3>${L('সেটিংস', 'Settings')}</h3></header><div class="body set">${b('go:backup', I('cloud') + `<span><b>${L('খাতা নিরাপদ আছে', 'Your khata is safe')}</b>${L('আজ সকাল ৯:৪১ এ কপি রাখা হয়েছে', 'Copied today at 9:41 am')}</span>` + I('fwd'), 'safe')}
    <div class="sr2"><span>${I('globe')}${L('ভাষা', 'Language')}</span><div class="seg">${b('lang:bn', 'বাংলা', S.lang === 'bn' ? 'on' : '', `aria-pressed="${S.lang === 'bn'}"`)}${b('lang:en', 'English', S.lang === 'en' ? 'on' : '', `aria-pressed="${S.lang === 'en'}"`)}</div></div>
    <div class="sr2"><span>${I('say')}${L('পড়ে শোনাবে', 'Read aloud')}</span><div class="seg">${b('voice:1', L('হ্যাঁ', 'Yes'), S.voice ? 'on' : '', `aria-pressed="${S.voice}"`)}${b('voice:0', L('না', 'No'), S.voice ? '' : 'on', `aria-pressed="${!S.voice}"`)}</div></div>
    <div class="sr2"><span>${I('book')}${L('খাতার চেহারা', 'Khata look')}</span><div class="seg">${b('theme:leather', L('চামড়া', 'Leather'), S.theme === 'leather' ? 'on' : '', `aria-pressed="${S.theme === 'leather'}"`)}${b('theme:halkhata', L('হালখাতা', 'Halkhata'), S.theme === 'halkhata' ? 'on' : '', `aria-pressed="${S.theme === 'halkhata'}"`)}</div></div>
    ${b('go:goods', I('bag') + `<span><b>${L('আমার মাল ও দাম', 'My goods and prices')}</b></span>` + I('fwd'), 'opt')}${b('go:pin', I('lock') + `<span><b>${L('গোপন নম্বর (পিন)', 'PIN lock')}</b></span>` + I('fwd'), 'opt')}${b('done:help', I('phone') + `<span><b>${L('সাহায্যের জন্য ফোন', 'Call for help')}</b></span>` + I('fwd'), 'opt')}</div>${nav('settings')}`,
  backup: () => `${top_(L('খাতার কপি', 'Safe copy'))}<div class="body"><div class="res ok">${I('cloud')}<h3>${L('সব লেখা নিরাপদ', 'Every entry is safe')}</h3><p>${L('ফোন হারালেও খাতা হারাবে না। ইন্টারনেট পেলে কপি নিজে নিজে হয়।', 'Even if the phone is lost, the khata is not. Copies are made by themselves when there is internet.')}</p></div>${b('done:google', I('lock') + L('Google দিয়ে খাতা বেঁধে রাখুন', 'Tie the khata to my Google account'), 'opt')}${b('done:restore', I('book') + L('পুরনো খাতা এই ফোনে আনুন', 'Bring my khata to this phone'), 'opt')}</div>`,
  pin: () => `<div class="pinl">${b('back', I('back'), 'ib', `aria-label="${L('পেছনে', 'Back')}"`)}${I('lock')}<h2>${L('গোপন নম্বর দিন', 'Enter your PIN')}</h2><div class="dots">${[0, 1, 2, 3].map(i => `<i class="${i < S.pin ? 'on' : ''}"></i>`).join('')}</div>${pad()}${b('done:forgot', L('নম্বর ভুলে গেছি', 'I forgot it'), 'plain')}</div>`
};
const icons = () => ['abc', ...Object.keys(PICS)].map(k => b('gi:' + k, pic({ ic: k, bn: S.g.n || 'অ', en: S.g.n || 'A' }), S.g.ic === k ? 'on' : '', `aria-label="${k === 'abc' ? L('প্রথম অক্ষর', 'First letter') : L(PICS[k][0], PICS[k][1])}" aria-pressed="${S.g.ic === k}"`)).join('');
const toast = () => S.toast ? `<div class="toast" role="status">${S.toast.say ? I('say') : I('tick')}<span>${S.toast.msg}</span>${S.toast.undo ? b('undo', L('ফেরত নিন', 'Undo')) : ''}</div>` : '';
const view = () => `<div class="scr s-${S.scr} th-${S.theme}" lang="${S.lang}">${V[S.scr]()}${sheetHtml()}${toast()}</div>`;

/* ---------- 3D page turn: the sheet is cut into strips, each hinged on the one before it ---------- */
const app = $('#app'), N = 8; // N = strips in the turning page
let busy = false;
function sheet(html) {
  const bk = $('.book', app), w = bk.clientWidth, sw = w / N, st = [];
  const root = document.createElement('div'); root.className = 'sheet3d'; root.inert = true; let par = root;
  for (let i = 0; i < N; i++) {
    const s = document.createElement('div'); s.className = 'strip'; s.style.cssText = `width:${sw + .7}px;left:${i ? sw : 0}px`;
    s.innerHTML = `<div class="f">${html}<u></u></div><div class="bf"></div>`;
    const pg = s.firstChild.firstElementChild; pg.style.width = w + 'px'; pg.style.left = -i * sw + 'px';
    par.append(s); par = s; st.push(s);
  }
  const sh = document.createElement('div'); sh.className = 'cast'; bk.append(sh, root);
  return p => { const k = Math.sin(Math.PI * p); let a = -180 * p + 40 * k, sum = 0;
    st.forEach((s, i) => { const r = i ? -80 * k / (N - 1) : a; sum += r; s.style.transform = `rotateY(${r}deg)`; $(':scope>.f>u', s).style.opacity = Math.min(.42, Math.abs(Math.sin(sum * Math.PI / 180)) * .38); });
    sh.style.opacity = (1 - p) * k * 1.1; };
}
const run = (from, to, ms, f, end) => { const t0 = performance.now(); const go = t => { const x = Math.min(1, Math.max(0, (t - t0) / ms)), e = x < .5 ? 2 * x * x : 1 - (2 - 2 * x) ** 2 / 2; f(from + (to - from) * e); x < 1 ? requestAnimationFrame(go) : end(); }; requestAnimationFrame(go); };
function begin(dir) { // returns a setter where 0 = start of the turn and 1 = finished
  const c = cust(), bk = $('.book', app), i = S.page + dir; if (!bk || i < 0 || i >= c.tx.length) return null;
  const front = pageHtml(c, dir > 0 ? S.page : i); bk.innerHTML = pageHtml(c, dir > 0 ? i : S.page);
  const set = sheet(front), f = p => set(dir > 0 ? p : 1 - p); f(0); return f;
}
function turn(dir) {
  if (busy) return; if (calm.matches) { const i = S.page + dir; if (cust().tx[i]) { S.page = i; draw(); } return; }
  const f = begin(dir); if (!f) return; busy = true; run(0, 1, 560, f, () => { busy = false; S.page += dir; draw(); });
}
let drag = null;
app.addEventListener('pointerdown', e => { if (!busy && !calm.matches && e.target.closest('.book') && !e.target.closest('button')) drag = { x: e.clientX, y: e.clientY, id: e.pointerId, p: 0 }; });
app.addEventListener('pointermove', e => {
  if (!drag || e.pointerId !== drag.id) return; const dx = e.clientX - drag.x;
  if (!drag.f) { if (Math.abs(dx) < 9 || Math.abs(dx) < Math.abs(e.clientY - drag.y)) return; drag.dir = dx < 0 ? 1 : -1; drag.f = begin(drag.dir); if (!drag.f) { drag = null; return; } drag.w = $('.book', app).getBoundingClientRect().width; busy = true; try { app.setPointerCapture(e.pointerId); } catch { /* pointer already gone */ } }
  drag.p = Math.min(1, Math.max(0, -dx * drag.dir / drag.w)); drag.f(drag.p);
});
const drop = () => { const d = drag; drag = null; if (!d || !d.f) return; const ok = d.p > .22; run(d.p, ok ? 1 : 0, 320, d.f, () => { busy = false; if (ok) S.page += d.dir; draw(); }); };
app.addEventListener('pointerup', drop); app.addEventListener('pointercancel', drop);

/* taking a book off the shelf: it comes forward, then the cover swings open */
function openBook(id) { S.sheet = null;
  const el = app.querySelector(`[data-a="open:${id}"]`), R = app.getBoundingClientRect(), r = el && el.getBoundingClientRect();
  S.cid = id; S.page = Math.max(0, cust().tx.length - 1); go('khata');
  if (!r || calm.matches) return; busy = true;
  const o = document.createElement('div'); o.className = 'opening'; o.inert = true; o.style.setProperty('--c', cover(cust().c)); o.innerHTML = '<div><i></i></div>'; app.append(o); const k = o.firstChild;
  const sx = r.width / R.width, sy = r.height / R.height, x = (r.left - R.left) / R.width * 100, y = (r.top - R.top) / R.height * 100;
  run(0, 1, 260, p => k.style.transform = `translate(${x * (1 - p)}%,${y * (1 - p)}%) scale(${sx + (1 - sx) * p},${sy + (1 - sy) * p})`, () => run(0, 1, 400, p => k.style.transform = `rotateY(${-118 * p}deg)`, () => { o.remove(); busy = false; }));
}

/* ---------- actions ---------- */
const go = (s, keep = true) => { if (keep) S.hist.push(S.scr); S.scr = s; S.toast = null; draw(); };
const say = (msg, undo = false, voice = false) => { S.toast = { msg, undo, say: voice }; draw(); const t = S.toast; setTimeout(() => { if (S.toast === t && !busy) { S.toast = null; $('.toast', app)?.remove(); } }, undo ? 9000 : 5000); };
const speak = t => { try { const u = new SpeechSynthesisUtterance(t); u.lang = S.lang === 'bn' ? 'bn-BD' : 'en-GB'; u.rate = .9; speechSynthesis.cancel(); speechSynthesis.speak(u); } catch { /* the caption still shows */ } };
const slot = () => { const [k, i] = S.sheet || []; return k === 'price' ? [S.cart.items[i], 'r'] : k === 'qty' ? [S.cart.items[i], 'q'] : k === 'gr' ? [S.g, 'r'] : S.scr === 'pay' ? [S.pay, 'amt'] : S.scr === 'how' ? [S.cart, 'paid'] : [S.cart.d, S.cart.f]; };
const snap = () => { S.prev = copy({ data: S.data, goods: S.goods }); };
const same = n => S.goods.find(g => !g.hide && [g.bn.toLowerCase(), g.en.toLowerCase()].includes(n.trim().toLowerCase()));
/* moves the typed line into the list; a new name also becomes a picture button for next time */
const commit = () => { const d = S.cart.d, n = d.n.trim(); if (draft()) { let g = n && same(n); if (n && !g) { const k = Object.keys(PICS).find(i => PICS[i][0] === n || PICS[i][1].toLowerCase() === n.toLowerCase()); g = { id: 'c' + Date.now(), bn: n, en: n, u: d.u, r: +d.r, ic: k || 'abc' }; S.goods.push(g); } S.cart.items.unshift({ ...line(g || { id: null, bn: '', en: '', ic: 'abc' }, +d.q), u: d.u, r: +d.r }); } S.cart.d = CART0().d; S.cart.f = 'r'; };
const fixed = i => { S.scr = 'khata'; S.hist = ['home']; S.page = i; say(L('ঠিক করা হয়েছে', 'Corrected'), true); };
const wrote = () => { // return to the khata and turn to the new page
  const n = cust().tx.length; S.scr = 'khata'; S.hist = ['home']; S.toast = null; S.page = Math.max(0, n - 2); draw(); if (n > 1) turn(1);
  setTimeout(() => say(L('খাতায় লেখা হয়েছে', 'Written in the khata'), true), n > 1 && !calm.matches ? 620 : 0);
};
const A = {
  go: s => go(s), tab: s => { S.hist = []; go(s, false); }, back: () => { S.sheet = null; go(S.hist.pop() || 'home', false); },
  start: () => { S.hist = []; go('home', false); }, open: id => openBook(+id), turn: d => turn(+d), page: i => { S.page = +i; S.hist = ['home']; go('khata', false); },
  sale: () => { S.cart = CART0(); go('sale'); }, pay: () => { S.pay = S0().pay; go('pay'); }, mode: m => { if (m === 'pic') commit(); S.cart.mode = m; draw(); },
  add: id => { const g = S.goods.find(x => x.id === id), i = S.cart.items.find(x => x.g === id); if (i) i.q = +i.q + 1; else { S.cart.items.unshift(line(g)); if (!g.r) { S.sheet = ['price', 0]; S.fresh = true; } } draw(); },
  pg: d => { S.cart.pg = Math.max(0, S.cart.pg + +d); draw(); }, f: k => { S.cart.f = k; S.fresh = true; draw(); }, unit: () => { const u = Object.keys(UNIT); S.cart.d.u = u[(u.indexOf(S.cart.d.u) + 1) % 3]; draw(); },
  sug: id => { const g = S.goods.find(x => x.id === id); Object.assign(S.cart.d, { n: L(g.bn, g.en), u: g.u, r: String(g.r || '') }); S.cart.f = 'q'; S.fresh = true; draw(); },
  more: () => { commit(); draw(); }, next: () => { commit(); go('how'); }, lines: () => { S.sheet = ['lines']; draw(); },
  newg: () => { S.g = G0(); go('good'); }, eg: id => { const g = S.goods.find(x => x.id === id); S.g = { id, n: L(g.bn, g.en), u: g.u, r: g.r, ic: g.ic, set: true }; go('good'); }, gu: u => { S.g.u = u; draw(); }, gi: k => { S.g.ic = k; S.g.set = true; draw(); }, gr: () => { S.sheet = ['gr']; S.fresh = true; draw(); },
  saveg: () => { const f = S.g, n = f.n.trim(); if (!n) return say(L('আগে মালের নাম লিখুন', 'Write the product name first')); const o = S.goods.find(g => g.id === f.id), dup = same(n); if (dup && dup !== o) return say(L('এই নামে মাল আছে', 'You already have a product with this name'));
    snap(); const g = o || { id: 'c' + Date.now() }; if (!o || n !== L(o.bn, o.en)) g.bn = g.en = n; Object.assign(g, { u: f.u, r: +f.r || 0, ic: f.ic }); if (!o) S.goods.push(g); const to = S.hist.pop() || 'goods'; S.scr = to;
    if (to === 'sale' && !o) { S.cart.pg = Math.floor((S.goods.filter(x => !x.hide).length - 1) / 8); S.cart.items.unshift(line(g)); if (!g.r) { S.sheet = ['price', 0]; S.fresh = true; } } S.toast = null; draw(); if (!S.sheet) say(L('মাল রাখা হয়েছে', 'Product saved')); },
  hideg: () => { snap(); S.goods.find(g => g.id === S.g.id).hide = true; S.scr = S.hist.pop() || 'goods'; say(L('মাল সরানো হয়েছে', 'Product removed'), true); },
  q: (i, d) => { const x = S.cart.items[i]; x.q = Math.max(0, +x.q + +d); if (!x.q) S.cart.items.splice(i, 1); if (S.sheet && !S.cart.items.length) S.sheet = null; draw(); },
  price: i => { S.sb = S.sheet; S.sheet = ['price', +i]; S.fresh = true; draw(); }, qty: i => { S.sb = S.sheet; S.sheet = ['qty', +i]; S.fresh = true; draw(); },
  close: () => { const [k, i] = S.sheet, x = S.cart.items[i]; if (k === 'price' || k === 'qty') { x.r = +x.r || 0; x.q = +x.q || 1; S.sheet = S.sb; } else S.sheet = null; S.sb = null; S.fresh = false; draw(); },
  fix: i => { S.toast = null; S.sheet = ['fix', +i]; draw(); }, dt: (i, d) => { const c = cust(), x = c.tx[i], [y, m, a] = x.date.split('-').map(Number), n = new Date(Date.UTC(y, m - 1, a + +d)).toISOString().slice(0, 10); if (n > TODAY) return; x.date = n; x.edited = true; c.tx.sort((p, q) => p.date < q.date ? -1 : p.date > q.date ? 1 : 0); S.page = c.tx.indexOf(x); S.sheet = ['fix', S.page]; draw(); },
  edit: i => { i = +i; S.sheet = null; const x = cust().tx[i], t = total(x); if (x.t === 'pay') { S.pay = { amt: String(x.amt), m: x.m, ed: i }; S.fresh = true; return go('pay'); }
    S.cart = { ...CART0(), items: copy(x.items), how: x.paid <= 0 ? 'all' : x.paid >= t ? 'none' : 'some', paid: String(x.paid || ''), ed: i }; const o = x.items[0]; if (x.items.length === 1 && !o.bn) Object.assign(S.cart, { mode: 'wr', items: [], d: { n: '', q: String(o.q), u: o.u, r: String(o.r) } }); go('sale'); },
  editc: () => { const c = cust(); S.nc = { id: c.id, name: L(c.bn, c.en), tel: c.tel, c: c.c, f: c.f }; go('newc'); }, face: i => { S.nc.f = +i; draw(); },
  hide: y => { if (!y && due(cust())) { S.sheet = ['hide']; return draw(); } S.sheet = null; snap(); cust().hide = true; S.scr = 'home'; S.hist = []; say(L('খাতা সরানো হয়েছে', 'The khata is put away'), true); }, show: () => { cust().hide = false; S.hist = []; go('home', false); say(L('খাতা তাকে ফিরেছে', 'Back on the shelf')); },
  k: k => { if (S.scr === 'pin') { S.pin = k === 'x' ? Math.max(0, S.pin - 1) : S.pin + 1; draw(); if (S.pin >= 4) { S.pin = 0; S.hist = []; go('home', false); } return; }
    const [o, f] = slot(); let v = S.fresh && k !== 'x' ? '' : String(o[f] || ''); S.fresh = false; if (k === '.' && (f !== 'q' || v.includes('.'))) return; v = k === 'x' ? v.slice(0, -1) : (v + k).replace(/^\./, '0.').replace(/^0+(?=\d)/, '').replace(/(\.\d{3})\d+/, '$1').slice(0, 7); o[f] = f === 'q' ? v : v.replace(/^0+/, '').slice(0, 6); draw(); },
  how: h => { S.cart.how = h; S.fresh = true; draw(); }, set: n => { S.pay.amt = String(n); draw(); }, m: m => { S.pay.m = m; draw(); },
  savesale: () => { const k = S.cart, c = cust(); snap(); if (k.ed !== null) { Object.assign(c.tx[k.ed], { items: k.items, paid: cartPaid(), edited: true }); return fixed(k.ed); } c.tx.push({ t: 'sale', date: TODAY, items: k.items, paid: cartPaid() }); wrote(); },
  savepay: () => { const p = S.pay, c = cust(); snap(); if (p.ed !== null) { Object.assign(c.tx[p.ed], { amt: +p.amt, m: p.m, edited: true }); return fixed(p.ed); } c.tx.push(pay(TODAY, +p.amt, p.m)); wrote(); },
  void: i => { snap(); S.sheet = null; const x = cust().tx[i]; x.void = !x.void; say(x.void ? L('লেখাটা কেটে দেওয়া হয়েছে', 'The entry is crossed out') : L('লেখাটা ফিরে এসেছে', 'The entry is back'), true); },
  undo: () => { S.data = S.prev.data; S.goods = S.prev.goods; S.sheet = null; S.page = Math.max(0, Math.min(S.page, cust().tx.length - 1)); say(L('ফেরত নেওয়া হয়েছে', 'Taken back')); },
  say: () => { const c = cust(), d = due(c), t = d > 0 ? L(`${c.bn}-এর বাকি ${tk(d).slice(1)} টাকা`, `${c.en} owes ${tk(d).slice(1)} taka`) : d < 0 ? L(`${c.bn}-এর ${tk(d).slice(1)} টাকা জমা আছে`, `${c.en} has ${tk(d).slice(1)} taka in advance`) : L(`${c.bn}-এর কোনো বাকি নেই`, `${c.en} owes nothing`); if (S.voice) speak(t); say(esc(t), false, true); },
  newk: () => { S.nc = S0().nc; go('newc'); }, rem: id => { S.cid = +id; go('remind'); }, lang: l => setLang(l), theme: t => { S.theme = t; draw(); shots(); }, voice: v => { S.voice = v === '1'; draw(); }, cov: i => { S.nc.c = +i; draw(); },
  mic: () => say(L('আসল অ্যাপে এখানে বলে লেখা যাবে', 'In the real app, you speak here and it writes')),
  savec: () => { const f = S.nc, n = f.name.trim(); if (!n) return say(L('আগে নাম লিখুন বা বলুন', 'Write or say the name first')); if (f.id) { snap(); const c = cust(); if (n !== L(c.bn, c.en)) c.bn = c.en = n; Object.assign(c, { tel: f.tel, c: f.c, f: f.f }); S.scr = 'khata'; S.hist = ['home']; return say(L('ঠিক করা হয়েছে', 'Corrected'), true); } const id = Date.now(); S.data.unshift({ id, bn: n, en: n, tel: f.tel, c: f.c, f: f.f, tx: [] }); S.cid = id; S.page = 0; S.hist = ['home']; go('khata', false); },
  done: w => say({ share: L('আসল অ্যাপে WhatsApp খুলবে', 'The real app opens WhatsApp here'), print: L('আসল অ্যাপে প্রিন্ট হবে', 'The real app prints here'), wa: L('আসল অ্যাপে WhatsApp খুলবে, লেখা তৈরি থাকবে', 'The real app opens WhatsApp with the text ready'), sms: L('আসল অ্যাপে SMS খুলবে, লেখা তৈরি থাকবে', 'The real app opens SMS with the text ready'), google: L('আসল অ্যাপে Google অ্যাকাউন্ট বাছতে বলবে', 'The real app asks which Google account to use') }[w] || L('আসল অ্যাপে এটা কাজ করবে', 'This works in the real app'))
};
function draw() { const sc = $('.shelf,.lines', app)?.scrollTop, was = $('.scr', app)?.className; app.innerHTML = view(); const n = $('.shelf,.lines', app); if (n && was === $('.scr', app).className && S.scr === 'home') n.scrollTop = sc; }
app.addEventListener('click', e => { const t = e.target.closest('[data-a]'); if (!t || busy) return; const a = t.dataset.a, [f, ...x] = a.split(':'); A[f](...x); const n = document.activeElement === document.body && app.querySelector(`[data-a="${a}"]`); if (n) n.focus({ preventScroll: true }); });
app.addEventListener('input', e => { const k = e.target.dataset.i, v = e.target.value; if (k === 'q') { S.q = v; $('.shelf', app).innerHTML = shelf(); } else if (k === 'dn') { S.cart.d.n = v; $('.sug', app).innerHTML = sug(); } else if (k === 'gn') { S.g.n = v; if (!S.g.set) { const t = v.trim().toLowerCase(); S.g.ic = t.length > 1 && Object.keys(PICS).find(i => PICS[i][0] === t || PICS[i][1].toLowerCase() === t) || 'abc'; } $('[data-gp]', app).innerHTML = pic({ ic: S.g.ic, bn: v, en: v }); $('.ics', app).innerHTML = icons(); } else if (k === 'shop') S.shop = v; else if (k) { S.nc[k] = v; if (k === 'name') $('[data-pv]', app).textContent = v || L('নাম', 'Name'); } });

/* ---------- the design page around the phone ---------- */
const GO = Object.fromEntries(GOODS().map(g => [g.id, g]));
const CART = () => ({ ...CART0(), items: [['soap', 2], ['sugar', 2], ['oil', 1], ['rice', 2]].map(([p, q]) => line(GO[p], q)) });
const SHOTS = L0 => ({
  cover: {}, setup: {}, empty: { scr: 'home', data: [] }, home: {}, khata: {}, paypage: { scr: 'khata', page: 1 }, sale: { cart: CART() }, typed: { scr: 'sale', cart: { ...CART(), items: [line(GO.dal)], mode: 'wr', f: 'q', d: { n: L0('মুড়ি', 'Puffed rice'), q: '2.5', u: 'kg', r: '90' } } }, goods: {}, good: { g: { id: null, n: L0('আলু', 'Potato'), u: 'kg', r: 35, ic: 'potato' } },
  fix: { scr: 'khata', sheet: ['fix', 2] }, editc: { scr: 'newc', nc: { id: 1, name: L0('রহিম', 'Rahim'), tel: '01555-010101', c: 0, f: 0 } },
  how: { cart: { ...CART(), how: 'some', paid: '200' } }, pay: { pay: { amt: '200', m: 'cash', ed: null } }, list: {}, stmt: {}, remind: {}, newc: {}, today: {}, settings: {}, backup: {}, pin: { pin: 2 }
});
function shots() { const keep = S, SHOT = SHOTS(L); document.querySelectorAll('[data-shot]').forEach(el => { const n = el.dataset.shot; S = { ...S0(), lang: keep.lang, theme: keep.theme, scr: n, ...SHOT[n] }; try { el.innerHTML = view(); } finally { S = keep; } }); }
function setLang(l) { S.lang = l; S.toast = null; draw(); shots(); document.querySelectorAll('[data-lang]').forEach(x => x.setAttribute('aria-pressed', x.dataset.lang === l)); }
document.querySelectorAll('[data-lang]').forEach(x => x.addEventListener('click', () => setLang(x.dataset.lang)));
const TRY = { edit: () => { S.cid = 1; S.page = cust().tx.length - 1; S.hist = ['home']; S.scr = 'khata'; A.fix(S.page); }, add: () => { S.cid = 1; S.hist = ['home']; S.scr = 'khata'; A.sale(); A.newg(); }, open: () => { S.hist = []; go('home', false); setTimeout(() => openBook(1), 350); }, turn: () => { if (S.scr !== 'khata' || S.cid !== 1 || S.page < 1) { S.cid = 1; S.page = cust().tx.length - 1; S.hist = ['home']; go('khata', false); } setTimeout(() => turn(-1), 250); },
  sale: () => { S.cid = 1; S.hist = ['home']; S.scr = 'khata'; A.sale(); }, pay: () => { S.cid = 1; S.hist = ['home']; S.scr = 'khata'; A.pay(); }, reset: () => { const l = S.lang; S = S0(); setLang(l); } };
document.querySelectorAll('[data-try]').forEach(x => x.addEventListener('click', () => { if (busy) return; S.sheet = null; TRY[x.dataset.try](); if (innerWidth < 760) $('#phone').scrollIntoView({ block: 'center', behavior: calm.matches ? 'auto' : 'smooth' }); }));

const boot = () => { S.scr = 'home'; setLang(S.lang); };
boot();
}
