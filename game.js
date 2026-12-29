const $ = id => document.getElementById(id);
const cv = $('room'), ctx = cv.getContext('2d');
const img = src => Object.assign(new Image(), {src});
const room = img('assets/room.webp'), rug = img('assets/rug.webp'), openRoom = img('assets/open.webp');
const music = new Audio('assets/background.mp3'); music.loop = true; music.volume = .35;
let P, selected = null, muted = true;

const ITEMS = ['magnifier','crowbar','book','flashlight','screwdriver','brass_handle','blue_crystal','master_key','seal_piece1','seal_piece2','seal_piece3'];
const pic = Object.fromEntries(ITEMS.map(i => [i, img(`assets/${i}.webp`)]));
const ringPic = Object.fromEntries([1,2,3].map(i => [`seal_piece${i}`, img(`assets/ring${i}.webp`)]));
const seen = new Set();
const AREAS = { books:[1325,590,1405,645], chest:[10,585,200,765], painting:[280,105,540,345], clock:[960,235,1030,315], mirror:[910,110,1090,230],
  statue:[655,250,725,325], sphere:[750,255,840,390], pedestal:[1190,370,1290,440], vase:[5,318,125,500], plant1:[748,75,868,250], plant2:[1280,72,1400,225], door:[1425,190,1618,595], note:[395,425,510,490], drawer:[285,535,445,655], chair:[545,420,755,670], rug:[205,695,1390,875] };

const q = goal => P.prolog.query(goal).once();
const is = goal => q(goal).success;
const say = t => $('msg').textContent = t;
function act(name) {
  const r = q(`perform_action(${name}, Message)`);
  if (r.success) say(String(r.Message));
  refresh();
  return r.success;
}
function refresh() {
  ctx.drawImage(is('is_solved(door)') ? openRoom : is('is_opened(rug)') && !is('is_solved(puzzle1)') ? rug : room, 0, 0, 1671, 941);
  if (!is('is_solved(door)')) [...q('placed_pieces(L)').L].forEach(p =>
    ctx.drawImage(ringPic[p], 1480, 311, 82, 82));
  const bar = $('bar'), seal = $('seal'); bar.innerHTML = ''; seal.innerHTML = '<b>The seal</b>';
  for (const item of ITEMS) {
    const has = is(`has_item(${item})`), piece = item.startsWith('seal_piece');
    const b = document.createElement('button');
    if (piece) { seal.append(b); if (!has) { b.textContent = 'Piece ' + item.slice(-1); b.disabled = true; continue; } }
    else { if (!has) continue; bar.append(b); }
    b.className = selected === item ? 'sel' : '';
    b.innerHTML = `<img src="assets/${item}.webp" alt="${item}">`;
    b.onclick = () => { selected = selected === item ? null : item; refresh(); };
  }
  const got = [1,2,3].map(i => `seal_piece${i}`).filter(p => is(`has_item(${p})`));
  const fresh = got.filter(p => !seen.has(p));
  fresh.forEach(p => seen.add(p));
  if (fresh.length) panel(...(got.length === 3 ? T.ALL_PIECES_POPUP : T.PIECE_POPUPS[fresh.at(-1)]));
  while (bar.children.length < 8) bar.append(Object.assign(document.createElement('button'), {textContent: 'Empty', disabled: true}));
}
cv.onclick = e => {
  if (!P) return;
  if (!muted) music.play().catch(() => {});
  const r = cv.getBoundingClientRect();
  const turned = matchMedia('(pointer:coarse) and (orientation:portrait)').matches;
  const x = turned ? (e.clientY - r.top) * 1671 / r.height : (e.clientX - r.left) * 1671 / r.width;
  const y = turned ? (r.right - e.clientX) * 941 / r.width : (e.clientY - r.top) * 941 / r.height;
  const hit = Object.keys(AREAS).find(k => { const [a,b,c,d] = AREAS[k]; return x>=a && x<=c && y>=b && y<=d; });
  const held = selected;
  if (hit === 'books') act('take_diary');
  else if (hit === 'chest') { act('inspect_chest'); if (is('is_revealed(chest_lock)') && !is('is_solved(chest)')) panel('The locked chest', T.DIARY, tryChest, '5 symbols, left to right'); }
  else if (hit === 'painting') { use(held === 'flashlight' ? 'light_painting' : 'inspect_painting'); if (is('is_revealed(riddle)')) panel('Hidden writing', T.RIDDLE); }
  else if (hit === 'clock') { act('inspect_clock'); if (is('is_revealed(riddle)') && !is('is_solved(clock)')) panel('The mantel clock', T.RIDDLE, tryClock, 'HH:MM'); }
  else if (hit === 'mirror') use(held === 'screwdriver' ? 'unscrew_mirror' : 'inspect_mirror');
  else if (hit === 'statue') act('search_statue');
  else if (hit === 'sphere') use(held === 'brass_handle' ? 'turn_sphere' : 'inspect_sphere');
  else if (hit === 'pedestal') use(held === 'blue_crystal' ? 'place_crystal' : 'inspect_pedestal');
  else if (hit === 'vase') act('search_vase');
  else if (hit === 'plant1' || hit === 'plant2') act('search_plant');
  else if (hit === 'door') door(held, x, y);
  else if (hit === 'note') {
    if (is('is_solved(cipher)')) say('You already solved the cipher!');
    else if (is('is_revealed(cipher)')) $('cipher').showModal();
    else if (selected === 'magnifier') { selected = null; act('use_magnifier_on_note'); $('cipher').showModal(); }
    else if (!is('is_revealed(note)')) act('inspect_note');
  } else if (hit === 'drawer') {
    if (is('is_revealed(note)') && !is('has_item(magnifier)')) act('search_drawer');
  } else if (hit === 'chair') act('search_behind_chair');
  else if (hit === 'rug') {
    if (!is('is_opened(rug)')) act('move_rug');
    else if (selected === 'crowbar') { selected = null; act('use_crowbar_on_floorboard'); }
    else act('inspect_floorboard');
  }
};
$('ok').onclick = () => {
  const a = $('ans').value.trim().toUpperCase().split(/\s+/).join(' ');
  if (a !== 'UNDER THE RUG') { $('fb').textContent = 'Not quite. Shift each letter back one.'; return; }
  act('solve_cipher'); $('cipher').close();
};
$('ans').onkeydown = e => { if (e.key === 'Enter') $('ok').click(); };
$('close').onclick = () => $('cipher').close();

(async () => {
  try {
    const swipl = await SWIPL({ arguments: ['-q'] });
    swipl.FS.writeFile('/room1.pl', await (await fetch('room1.pl')).text());
    swipl.prolog.query("consult('/room1.pl')").once();
    P = swipl;
    q('reset_game');
    await Promise.all([room.decode(), rug.decode()]);
    refresh(); say('Tap around the room to find a way out.');
  } catch (err) { say('Could not load the game: ' + err.message); }
})();
$('mus').onclick = () => {
  muted = !muted;
  muted ? music.pause() : music.play().catch(() => {});
  $('mus').textContent = muted ? 'Music ON' : 'Music OFF';
};
$('re').onclick = () => location.reload();

function use(name) { selected = null; act(name); }
function door(held, x, y) {
  const ring = x>=1455 && x<=1587 && y>=288 && y<=417;
  if (is('is_solved(door)')) act('inspect_door');
  else if (held === 'master_key') { use('open_door'); if (is('is_solved(door)')) panel('You escaped!', 'The door swings open. Congratulations!'); }
  else if (ring && !is('is_solved(seal)')) {
    if (held && held.startsWith('seal_piece')) {
      use(`place_piece(${held})`);
      if (is('is_solved(seal)')) panel('The seal is complete!', 'The three pieces fit perfectly and form a golden circle.\nThe key that opens this door is hidden in something related to nature...');
      else if (![...q('placed_pieces(L)').L].length) panel('Wrong order!', 'The ring shakes and all the pieces pop back out.\nThink about where you found each piece.');
    }
    else panel('The ring of the seal', 'The ring only accepts its pieces in the right order.\nFIRST: the piece hidden behind the glass.\nSECOND: the one hidden beneath the floor.\nTHIRD: the one given by the light.\nSelect a piece below, then tap the hollow.');
  } else act('inspect_door');
}
let solve = null;
function panel(title, text, check, hint) {
  solve = check || null;
  $('pt').textContent = title; $('px').textContent = text;
  $('pa').hidden = $('pok').hidden = !check;
  $('pa').value = ''; $('pa').placeholder = hint || ''; $('pf').textContent = '';
  $('panel').showModal();
}
function tryChest(v) {
  const w = v.split(/[\s,]+/);
  if (w.slice().sort().join() !== 'crown,key,moon,star,sun') return false;
  act(`open_chest([${w}])`); return is('is_solved(chest)');
}
function tryClock(v) {
  const m = v.match(/^(\d{1,2}):(\d{1,2})$/);
  if (!m) return false;
  act(`set_clock(${+m[1]}, ${+m[2]})`); return is('is_solved(clock)');
}
$('pok').onclick = () => {
  if (solve($('pa').value.trim().toLowerCase())) $('panel').close();
  else { $('pf').textContent = 'Wrong! Think again.'; $('pa').value = ''; }
};
$('pa').onkeydown = e => { if (e.key === 'Enter') $('pok').click(); };
$('pc').onclick = () => $('panel').close();
