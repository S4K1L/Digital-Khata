// Every drawing in the app, as SVG. Nothing is ever uploaded or fetched.

/// Line icons, 24 x 24.
const iconArt = <String, String>{
  'back':
      '<path d="M15 5l-7 7 7 7"/>',
  'fwd':
      '<path d="M9 5l7 7-7 7"/>',
  'find':
      '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
  'plus':
      '<path d="M12 5v14M5 12h14"/>',
  'minus':
      '<path d="M5 12h14"/>',
  'bank':
      '<path d="M4 10l8-6 8 6zM6 10v8M10 10v8M14 10v8M18 10v8M4 19h16"/>',
  'tick':
      '<path d="M5 13l5 5 9-11"/>',
  'say':
      '<path d="M4 10v4h3l5 4V6L7 10z"/><path d="M15.5 9a4 4 0 010 6M18 6.5a8 8 0 010 11"/>',
  'mic':
      '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0012 0M12 17v4"/>',
  'bag':
      '<path d="M5 9h14l-1 11H6z"/><path d="M9 9V7a3 3 0 016 0v2"/><path d="M12 12v5M9.700 14.800L12 17l2.300-2.200"/>',
  'cash':
      '<rect x="3" y="7" width="18" height="11" rx="2"/><circle cx="12" cy="12.500" r="2.600"/><path d="M6 10v0M18 15v0"/>',
  'cart':
      '<path d="M3 4h3l2.5 11h9.5l2.5-8H7"/><circle cx="10" cy="19.5" r="1.3"/><circle cx="17" cy="19.5" r="1.3"/>',
  'book':
      '<path d="M6 4h12v16H6a2 2 0 01-2-2V6a2 2 0 012-2z"/><path d="M8 4v16M11 9h4M11 13h4"/>',
  'sum':
      '<path d="M5 20V11M12 20V5M19 20v-7"/>',
  'gear':
      '<circle cx="12" cy="12" r="3"/><path d="M12 3v3M12 18v3M3 12h3M18 12h3M5.600 5.600l2.200 2.200M16.200 16.200l2.200 2.200M18.400 5.600l-2.200 2.200M7.800 16.200l-2.200 2.200"/>',
  'list':
      '<path d="M9 6h11M9 12h11M9 18h11M4 6h1M4 12h1M4 18h1"/>',
  'msg':
      '<path d="M4 5h16v11H10l-5 4v-4H4z"/>',
  'print':
      '<path d="M7 9V4h10v5M7 17H4V9h16v8h-3M7 14h10v6H7z"/>',
  'share':
      '<circle cx="6" cy="12" r="2.500"/><circle cx="17" cy="6" r="2.500"/><circle cx="17" cy="18" r="2.500"/><path d="M8.200 10.800l6.600-3.600M8.200 13.200l6.600 3.600"/>',
  'del':
      '<path d="M9 5h11v14H9l-6-7z"/><path d="M12 9.500l5 5M17 9.500l-5 5"/>',
  'lock':
      '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 018 0v3"/>',
  'cloud':
      '<path d="M7 18a4 4 0 01-.500-8A6 6 0 0118 9.500a4.300 4.300 0 01-.500 8.500z"/><path d="M9.500 13.500l2 2 3.500-4"/>',
  'phone':
      '<path d="M6 3h4l1.500 5L9 10a12 12 0 005 5l2-2.500 5 1.500v4a2 2 0 01-2 2A16 16 0 014 5a2 2 0 012-2z"/>',
  'cam':
      '<path d="M4 8h4l2-3h4l2 3h4v11H4z"/><circle cx="12" cy="13" r="3.500"/>',
  'globe':
      '<circle cx="12" cy="12" r="8.500"/><path d="M3.500 12h17M12 3.500c5 5 5 12 0 17M12 3.500c-5 5-5 12 0 17"/>',
  'pen':
      '<path d="M4 20l1-5L16 4l4 4L9 19z"/>',
  'ban':
      '<circle cx="12" cy="12" r="8.500"/><path d="M6 6l12 12"/>',
  'half':
      '<circle cx="12" cy="12" r="8.500"/><path d="M12 3.500v17"/><path d="M12 8h7M12 12h8.500M12 16h7"/>',
  'full':
      '<circle cx="12" cy="12" r="8.500"/><path d="M8 12.500l3 3 5.500-6.500"/>',
};

/// Pictures of goods, 48 x 48. The key is what is stored on a product.
const goodsArt = <String, String>{
  'rice':
      '<path d="M11 14q13-6 26 0l3 25q-16 6-32 0z" fill="#efe3c2"/><path d="M11 14q13-6 26 0l-3-6q-10 3-20 0z" fill="#c9b98d"/><rect x="15" y="21" width="18" height="12" rx="2" fill="#2f7d4a"/><path d="M24 23c4 3 4 6 0 8c-4-2-4-5 0-8" fill="#fff"/>',
  'oil':
      '<path d="M20 5h8v6l5 6v23q-9 4-18 0V17l5-6z" fill="#f0b429"/><rect x="19" y="4" width="10" height="5" rx="1.500" fill="#b3261e"/><path d="M15 23h18v10H15z" fill="#fff"/><path d="M24 24c3 4 3 7 0 7s-3-3 0-7" fill="#e09a10"/>',
  'sugar':
      '<path d="M10 12h28l-2 28H12z" fill="#dcecf7"/><path d="M10 12l3-5h22l3 5z" fill="#8fb9d6"/><rect x="17" y="21" width="7" height="7" fill="#fff" stroke="#8fb9d6"/><rect x="24" y="25" width="7" height="7" fill="#fff" stroke="#8fb9d6"/>',
  'dal':
      '<path d="M6 23h36q-2 17-18 17T6 23z" fill="#9c6b3f"/><ellipse cx="24" cy="23" rx="18" ry="7" fill="#e8762c"/><g fill="#f6a55f"><circle cx="17" cy="22" r="2"/><circle cx="24" cy="20" r="2"/><circle cx="31" cy="23" r="2"/><circle cx="23" cy="25" r="2"/></g>',
  'egg':
      '<ellipse cx="17" cy="27" rx="9.500" ry="12" fill="#e9b98d"/><ellipse cx="31" cy="28" rx="9.500" ry="12" fill="#f7dfc6"/><ellipse cx="28" cy="23" rx="3" ry="4" fill="#fff" opacity=".7"/>',
  'onion':
      '<path d="M24 5c1 8 16 11 16 23 0 9-8 13-16 13S8 37 8 28C8 16 23 13 24 5z" fill="#a43b62"/><path d="M24 12c-6 8-8 18-2 28M24 12c6 8 8 18 2 28" fill="none" stroke="#d98aa6" stroke-width="2"/>',
  'soap':
      '<rect x="6" y="17" width="36" height="21" rx="8" fill="#e56b8c"/><rect x="6" y="15" width="36" height="19" rx="8" fill="#f79bb3"/><rect x="14" y="20" width="20" height="9" rx="4" fill="none" stroke="#fff" stroke-width="2"/><circle cx="37" cy="9" r="3.500" fill="#bfe1f3"/><circle cx="30" cy="7" r="2" fill="#bfe1f3"/>',
  'biscuit':
      '<circle cx="24" cy="25" r="16" fill="#a96a2a"/><circle cx="24" cy="23" r="16" fill="#dca054"/><g fill="#a96a2a"><circle cx="18" cy="18" r="1.800"/><circle cx="30" cy="18" r="1.800"/><circle cx="24" cy="24" r="1.800"/><circle cx="17" cy="28" r="1.800"/><circle cx="31" cy="28" r="1.800"/></g>',
  'salt':
      '<path d="M12 10h24v31H12z" fill="#2f6db3"/><path d="M12 10l3-4h18l3 4z" fill="#1d4b80"/><circle cx="24" cy="25" r="8" fill="#fff"/><path d="M20 27l4-6 4 6z" fill="#2f6db3"/>',
  'potato':
      '<path d="M8 28q0-14 15-16 16-2 17 13 0 15-17 15Q8 40 8 28z" fill="#c79a5b"/><g fill="#93692f"><circle cx="18" cy="23" r="1.500"/><circle cx="29" cy="21" r="1.500"/><circle cx="24" cy="31" r="1.500"/><circle cx="33" cy="30" r="1.500"/></g>',
  'milk':
      '<path d="M13 17l5-9h12l5 9v24H13z" fill="#fff" stroke="#9db8cc" stroke-width="1.500"/><path d="M13 24h22v10H13z" fill="#2f86c9"/><path d="M18 8h12v-3H18z" fill="#2f86c9"/><circle cx="24" cy="29" r="3" fill="#fff"/>',
  'tea':
      '<path d="M8 19h26v11q0 11-13 11T8 30z" fill="#fff" stroke="#b9a184" stroke-width="1.500"/><path d="M34 22h3q5 0 5 5t-5 5h-4" fill="none" stroke="#b9a184" stroke-width="2.500"/><ellipse cx="21" cy="20" rx="12" ry="3" fill="#a4501c"/><path d="M16 13q-3-3 0-6M25 13q-3-3 0-6" fill="none" stroke="#9a8f84" stroke-width="2"/>',
  'flour':
      '<path d="M10 12h28l2 29H8z" fill="#fbf3dd" stroke="#cdb98c" stroke-width="1.500"/><path d="M10 12l3-6h22l3 6z" fill="#d6822b"/><path d="M24 20v15M24 24l-5-3M24 24l5-3M24 30l-5-3M24 30l5-3" stroke="#d6822b" stroke-width="2.500" fill="none"/>',
  'chili':
      '<path d="M33 14c4 14-7 25-24 26 11-5 13-13 14-23z" fill="#cc2a1e"/><path d="M22 17q2-6 7-6t5 5q-6 3-12 1z" fill="#2f7d4a"/><path d="M29 11q1-5 6-6" stroke="#2f7d4a" stroke-width="3" fill="none"/>',
  'bread':
      '<path d="M7 20q0-9 9-9h17q8 0 8 9 0 4-3 5v14H10V25q-3-1-3-5z" fill="#b9732c"/><path d="M11 20q0-5 6-5h15q5 0 5 5 0 3-3 3v12H14V23q-3 0-3-3z" fill="#f3d5a0"/>',
  'drink':
      '<path d="M20 5h8v7q6 5 6 12v17H14V24q0-7 6-12z" fill="#4a1b10"/><path d="M14 23h20v10H14z" fill="#d32b21"/><path d="M17 29q4-4 7-1t7-1" stroke="#fff" stroke-width="2" fill="none"/><rect x="19" y="3" width="10" height="4" rx="1.500" fill="#d32b21"/>',
  'wash':
      '<path d="M11 8h26v33H11z" fill="#2a59b5"/><path d="M11 8h26v8H11z" fill="#f0b429"/><circle cx="24" cy="28" r="8" fill="#fff"/><circle cx="21" cy="27" r="3" fill="#a9d3f0"/><circle cx="27" cy="30" r="2.300" fill="#a9d3f0"/>',
  'paste':
      '<path d="M6 19h29l3 3v7l-3 3H6z" fill="#fff" stroke="#9db8cc" stroke-width="1.500"/><path d="M6 23h29v5H6z" fill="#d32b21"/><rect x="38" y="21" width="6" height="9" rx="1.500" fill="#2a59b5"/>',
  'noodle':
      '<path d="M8 12h32v28H8z" fill="#f0b429"/><path d="M8 12h32v6H8z" fill="#cc2a1e"/><path d="M13 25q4-4 7 0t7 0 7 0M13 30q4-4 7 0t7 0 7 0M13 35q4-4 7 0t7 0 7 0" stroke="#fff6d8" stroke-width="2.300" fill="none"/>',
  'candle':
      '<path d="M17 20h14v21H17z" fill="#f6efe0" stroke="#cdb98c" stroke-width="1.500"/><path d="M24 20v-4" stroke="#333" stroke-width="2"/><path d="M24 4q6 7 0 12-6-5 0-12z" fill="#ef8a1d"/><path d="M17 26q3 5 5 0" fill="#fff" stroke="#cdb98c"/>',
  'garlic':
      '<path d="M24 6q1 8 9 13 8 6 5 14-3 8-14 8t-14-8q-3-8 5-14 8-5 9-13z" fill="#f7f1ea" stroke="#b9a3b5" stroke-width="1.500"/><path d="M24 14q-8 10-4 26M24 14q8 10 4 26" fill="none" stroke="#c9b2c6" stroke-width="1.500"/>',
};

/// Skin, clothes and hair of each face. Number 6 is the plain grey one.
const faceArt = <(String, String, String)?>[
  (
    '#b97a4e',
    '#3b6ea8',
    '<path d="M12 20q0-13 12-13t12 13q-3-6-12-6t-12 6z" fill="#1c1512"/><path d="M19 28q5-3 10 0" stroke="#1c1512" stroke-width="3" fill="none"/>',
  ),
  (
    '#a5683f',
    '#e8e2d2',
    '<path d="M12 17q1-10 12-10t12 10z" fill="#fff" stroke="#c9c2b0"/><path d="M14 25q1 15 10 15t10-15q-3 5-10 5t-10-5z" fill="#5b5048"/>',
  ),
  (
    '#c98d62',
    '#d9a11e',
    '<path d="M24 4C10 4 9 18 10 40h7q-6-10-3-20 4-7 10-7t10 7q3 10-3 20h7C39 18 38 4 24 4z" fill="#a32b52"/>',
  ),
  (
    '#b97a4e',
    '#5d8a4f',
    '<path d="M12 19q0-12 12-12t12 12q-2-4-12-4t-12 4z" fill="#8c8780"/><g fill="none" stroke="#222" stroke-width="1.600"><circle cx="19" cy="21" r="3.600"/><circle cx="29" cy="21" r="3.600"/></g>',
  ),
  (
    '#a5683f',
    '#6d3f86',
    '<path d="M24 5C11 5 10 16 11 34q3-3 3-14 4-6 10-6t10 6q0 11 3 14C38 16 37 5 24 5z" fill="#1c1512"/><circle cx="24" cy="15.500" r="1.600" fill="#b3261e"/>',
  ),
  (
    '#8d5836',
    '#b5452c',
    '<path d="M12 19q-1-12 12-12t12 12l-3-4H15z" fill="#14100e"/>',
  ),
  null,
  (
    '#c98d62',
    '#2f7d6a',
    '<path d="M12 19q0-12 12-12t12 12q-4-5-12-5t-12 5z" fill="#1c1512"/>',
  ),
  (
    '#8d5836',
    '#d9d4c5',
    '<path d="M12 16q1-9 12-9t12 9z" fill="#2f7d4a"/><path d="M16 27q1 12 8 12t8-12q-3 4-8 4t-8-4z" fill="#d8d3c9"/>',
  ),
  (
    '#c98d62',
    '#27406e',
    '<path d="M24 4C10 4 9 18 10 40h7q-6-10-3-20 4-7 10-7t10 7q3 10-3 20h7C39 18 38 4 24 4z" fill="#1f1a2e"/>',
  ),
  (
    '#a5683f',
    '#a3502a',
    '<path d="M12 21q-1-14 12-14t12 14q-5-8-12-8t-12 8z" fill="#c9c4bb"/><circle cx="24" cy="8" r="5" fill="#c9c4bb"/>',
  ),
  (
    '#b97a4e',
    '#8a2f4d',
    '<path d="M12 19q-1-12 12-12t12 12q-3-5-12-5t-12 5z" fill="#1c1512"/><path d="M15 26q1 13 9 13t9-13q-3 5-9 5t-9-5z" fill="#1c1512"/>',
  ),
];
