(() => {
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('./sw.js').catch(() => {});
  }

  const HEROES = [
    { id: 'thor', icon: '⚡', short: 'Thor', full: 'Thor Odinson', real: 'God of Thunder', folder: 'pixel_thor', quote: 'Bring me Thanos!', greet: 'For Asgard! ⚡', power: 'Thunder strikes! ⚡', accent: '#38bdf8' },
    { id: 'iron', icon: '🦾', short: 'Iron', full: 'Iron Man', real: 'Tony Stark', folder: 'pixel_iron', quote: 'I am Iron Man.', greet: 'Suit online. Ready! 🦾', power: 'Thrusters engaged! 🚀', accent: '#38bdf8' },
    { id: 'spidey', icon: '🕷️', short: 'Spidey', full: 'Spider-Man', real: 'Peter Parker', folder: 'pixel_spidey', quote: 'With great power...', greet: 'Hey! Friendly buddy! 🕷️', power: 'Thwip! 🕸️', accent: '#f8fafc' },
    { id: 'cap', icon: '🛡️', short: 'Cap', full: 'Captain America', real: 'Steve Rogers', folder: 'pixel_cap', quote: 'I can do this all day.', greet: 'Avengers, assemble! 🛡️', power: 'Shield ricochet! 🛡️', accent: '#ef4444' },
    { id: 'hulk', icon: '💚', short: 'Hulk', full: 'The Hulk', real: 'Bruce Banner', folder: 'pixel_hulk', quote: 'Hulk smash!', greet: 'HULK READY! 💚', power: 'HULK SMASH!! 💥', accent: '#4ade80' },
    { id: 'widow', icon: '🕸️', short: 'Widow', full: 'Black Widow', real: 'Natasha Romanoff', folder: 'pixel_widow', quote: "I've got red in my ledger.", greet: 'Target acquired. 🕶️', power: "Widow's Bite! ⚡", accent: '#22d3ee' },
    { id: 'hawkeye', icon: '🏹', short: 'Hawkeye', full: 'Hawkeye', real: 'Clint Barton', folder: 'pixel_hawkeye', quote: 'I got a bow and arrow.', greet: 'Bullseye ready! 🏹', power: 'Trick arrow out! 🏹', accent: '#c084fc' },
    { id: 'panther', icon: '🐾', short: 'Panther', full: 'Black Panther', real: "T'Challa", folder: 'pixel_panther', quote: 'Wakanda Forever!', greet: 'Wakanda Forever! 🐾', power: 'Kinetic surge! 💜', accent: '#a855f7' },
    { id: 'scarlet', icon: '🔮', short: 'Wanda', full: 'Scarlet Witch', real: 'Wanda Maximoff', folder: 'pixel_scarlet', quote: "I don't need you to tell me who I am.", greet: 'Reality bends! 🔮', power: 'Chaos magic! ❤️‍🔥', accent: '#f43f5e' },
    { id: 'strange', icon: '👁️', short: 'Strange', full: 'Doctor Strange', real: 'Stephen Strange', folder: 'pixel_strange', quote: "Dormammu, I've come to bargain.", greet: 'Portal open! 👁️', power: 'Mystic portals! ✨', accent: '#fb923c' },
    { id: 'doom', icon: '👑', short: 'Doom', full: 'Doctor Doom', real: 'Victor von Doom', folder: 'pixel_doom', quote: 'There is only Doom!', greet: 'There is only DOOM! 👑', power: 'Bow before DOOM! 👑', accent: '#34d399' },
    { id: 'custom', icon: '🐶', short: 'Custom', full: 'Custom Buddy', real: 'Your Pet Pack', folder: 'pixel', quote: 'Good human!', greet: 'Woof! Ready! 🐾', power: 'Zoomies! 🐾', accent: '#f472b6' },
  ];

  const getHero = (id) => HEROES.find((h) => h.id === id) || HEROES[0];

  // Persistent State
  const STORAGE_KEY = 'herobuddy_mobile_v1';
  let state = { heroId: 'thor', duoOn: false, sound: true, paws: 0, streak: 0, lastWinDay: '', reminders: [] };
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || 'null');
    if (saved) state = Object.assign(state, saved);
  } catch {}
  const saveState = () => { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch {} };

  // Web Audio API Retro Synth (zero external audio files!)
  let audioCtx = null;
  function ensureAudio() {
    if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    if (audioCtx.state === 'suspended') audioCtx.resume();
  }
  function playTone(f1, f2, dur = 0.14, vol = 0.16) {
    if (!state.sound) return;
    try {
      ensureAudio();
      const osc = audioCtx.createOscillator();
      const gain = audioCtx.createGain();
      osc.type = 'triangle';
      const now = audioCtx.currentTime;
      osc.frequency.setValueAtTime(f1, now);
      osc.frequency.linearRampToValueAtTime(f2, now + dur);
      gain.gain.setValueAtTime(0.001, now);
      gain.gain.linearRampToValueAtTime(vol, now + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.001, now + dur);
      osc.connect(gain); gain.connect(audioCtx.destination);
      osc.start(now); osc.stop(now + dur + 0.02);
    } catch {}
  }
  const sfxArrival = (id) => {
    if (id === 'hulk') playTone(140, 52, 0.24, 0.25);
    else if (id === 'doom') playTone(185, 115, 0.26, 0.22);
    else if (id === 'cap') playTone(880, 1320, 0.14, 0.16);
    else if (id === 'strange') playTone(520, 980, 0.18, 0.16);
    else playTone(420, 880, 0.16, 0.16);
  };

  // Edge-Connected Flood-Fill Chroma Keyer (keeps Hulk & Doom green 100% solid!)
  const packCache = {};
  function keyImage(img) {
    const c = document.createElement('canvas');
    c.width = img.width; c.height = img.height;
    const ctx = c.getContext('2d');
    ctx.imageSmoothingEnabled = false;
    ctx.drawImage(img, 0, 0);
    const id = ctx.getImageData(0, 0, c.width, c.height);
    const d = id.data;
    const w = c.width, h = c.height;
    const vis = new Uint8Array(w * h);
    const q = [];
    const isGreen = (x, y) => {
      const i = (y * w + x) * 4;
      const r = d[i], g = d[i + 1], b = d[i + 2], a = d[i + 3];
      if (a === 0) return false;
      const maxRB = r > b ? r : b;
      return g > 175 && (g - maxRB) > 75 && r < 120 && b < 120;
    };
    for (let x = 0; x < w; x++) {
      if (isGreen(x, 0)) { vis[x] = 1; q.push(x, 0); }
      if (isGreen(x, h - 1)) { vis[(h - 1) * w + x] = 1; q.push(x, h - 1); }
    }
    for (let y = 1; y < h - 1; y++) {
      if (isGreen(0, y)) { vis[y * w] = 1; q.push(0, y); }
      if (isGreen(w - 1, y)) { vis[y * w + w - 1] = 1; q.push(w - 1, y); }
    }
    let head = 0;
    while (head < q.length) {
      const cx = q[head++], cy = q[head++];
      const i = (cy * w + cx) * 4;
      d[i + 3] = 0;
      const ns = [[cx + 1, cy], [cx - 1, cy], [cx, cy + 1], [cx, cy - 1]];
      for (const [nx, ny] of ns) {
        if (nx >= 0 && nx < w && ny >= 0 && ny < h) {
          const ni = ny * w + nx;
          if (!vis[ni] && isGreen(nx, ny)) { vis[ni] = 1; q.push(nx, ny); }
        }
      }
    }
    ctx.putImageData(id, 0, 0);
    return c;
  }

  function loadImg(url) {
    return new Promise((res) => {
      const im = new Image();
      im.onload = () => res(keyImage(im));
      im.onerror = () => res(null);
      im.src = url;
    });
  }

  function sliceStrip(canvas, count) {
    if (!canvas) return [];
    const fw = Math.floor(canvas.width / count);
    const fh = canvas.height;
    const out = [];
    for (let i = 0; i < count; i++) {
      const c = document.createElement('canvas');
      c.width = fw; c.height = fh;
      const ctx = c.getContext('2d');
      ctx.imageSmoothingEnabled = false;
      ctx.drawImage(canvas, i * fw, 0, fw, fh, 0, 0, fw, fh);
      out.push(c);
    }
    return out;
  }

  async function loadPack(heroId) {
    if (packCache[heroId]) return packCache[heroId];
    const h = getHero(heroId);
    const base = `./${h.folder}`;
    const [idle, hold, celebrate, walkRaw, wagRaw, happyRaw, tiltRaw, pawRaw, bellyRaw] = await Promise.all([
      loadImg(`${base}/idle.png`),
      loadImg(`${base}/hold.png`),
      loadImg(`${base}/celebrate.png`),
      loadImg(`${base}/walk.png`),
      loadImg(`${base}/pat_wag.png`),
      loadImg(`${base}/pat_happy.png`),
      loadImg(`${base}/pat_tilt.png`),
      loadImg(`${base}/pat_paw.png`),
      loadImg(`${base}/pat_belly.png`),
    ]);
    const pack = {
      idle,
      hold: hold || idle,
      celebrate: celebrate || idle,
      walk: sliceStrip(walkRaw, 4),
      patWag: sliceStrip(wagRaw, 3),
      patHappy: sliceStrip(happyRaw, 4),
      patTilt: sliceStrip(tiltRaw, 2),
      patPaw: sliceStrip(pawRaw, 4),
      patBelly: sliceStrip(bellyRaw, 4),
      photoUrl: `${base}/photo.jpg`,
    };
    if (!pack.walk.length) pack.walk = [idle];
    packCache[heroId] = pack;
    return pack;
  }

  // Plain-Word Reminder Parser
  function parseReminder(raw) {
    const trimmed = raw.trim();
    const now = Date.now();
    let dueAt = now + 15 * 60000;
    let text = trimmed;
    const rel = trimmed.match(/\bin\s+(\d+)\s*(s|sec|secs|second|seconds|m|min|mins|minute|minutes|h|hr|hrs|hour|hours)\b/i);
    if (rel) {
      const val = parseFloat(rel[1]);
      const u = rel[2].toLowerCase();
      dueAt = now + val * (u.startsWith('s') ? 1000 : u.startsWith('h') ? 3600000 : 60000);
      text = trimmed.replace(rel[0], '').trim() || trimmed;
    } else if (/tonight/i.test(trimmed)) {
      const d = new Date(); d.setHours(21, 0, 0, 0);
      if (d.getTime() <= now) d.setTime(now + 7200000);
      dueAt = d.getTime();
      text = trimmed.replace(/tonight/ig, '').trim() || trimmed;
    } else {
      const at = trimmed.match(/\bat\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\b/i);
      if (at) {
        let hr = parseInt(at[1], 10);
        const mn = at[2] ? parseInt(at[2], 10) : 0;
        const ap = (at[3] || '').toLowerCase();
        if (ap === 'pm' && hr < 12) hr += 12;
        if (ap === 'am' && hr === 12) hr = 0;
        const d = new Date(); d.setHours(hr, mn, 0, 0);
        if (d.getTime() <= now) d.setDate(d.getDate() + 1);
        dueAt = d.getTime();
        text = trimmed.replace(at[0], '').trim() || trimmed;
      }
    }
    return { id: Math.random().toString(36).slice(2), text, dueAt, done: false, delivered: false };
  }

  // Stage & Physics State
  const canvas = document.getElementById('stage');
  const ctx = canvas.getContext('2d');
  let W = window.innerWidth, H = window.innerHeight, DPR = Math.min(2, window.devicePixelRatio || 1);
  let SPRITE = Math.min(136, Math.max(108, Math.round(Math.min(W, H) * 0.28)));
  const floorY = () => H - SPRITE - 86;

  function resize() {
    W = window.innerWidth; H = window.innerHeight;
    DPR = Math.min(2, window.devicePixelRatio || 1);
    canvas.width = Math.round(W * DPR);
    canvas.height = Math.round(H * DPR);
    ctx.setTransform(DPR, 0, 0, DPR, 0, 0);
    ctx.imageSmoothingEnabled = false;
    SPRITE = Math.min(136, Math.max(108, Math.round(Math.min(W, H) * 0.28)));
    if (heroY > floorY()) heroY = floorY();
    if (heroX > W - SPRITE - 10) heroX = W - SPRITE - 10;
  }

  let activePack = null;
  let mode = 'idle';
  let heroX = W * 0.5 - SPRITE / 2, heroY = floorY();
  let vx = 0, vy = 0, facingRight = true, scaleX = 1, scaleY = 1, heroAlpha = 1;
  let tick = 0, frame = 0, modeTicks = 150;
  let targetX = W * 0.5, targetY = H * 0.35, webX = W * 0.5, swingAng = 0, didTeleport = false;
  let speech = '', speechLife = 0;
  let patMode = false, patStage = -1, rubAccum = 0;
  let activeRem = null;
  let focusEnd = 0;

  let particles = [], projectiles = [], shockwaves = [], portals = [], guests = [];
  let duoPartner = null, banterCooldown = 200;

  function autoRivalId(id) {
    const map = { doom: 'strange', strange: 'doom', iron: 'spidey', spidey: 'iron', thor: 'hulk', hulk: 'thor', cap: 'iron', widow: 'hawkeye', hawkeye: 'widow', scarlet: 'strange', panther: 'cap' };
    return map[id] || 'spidey';
  }
  function getBanterPair(m, p) {
    const s = [m, p].sort().join('+');
    if (s === 'doom+strange') return m === 'doom' ? ['DOOM bows to no sorcerer! 👑', 'Careful with that ego, Victor. ✨'] : ['Mind the cloak, Victor. 👁️', 'Bah! Latveria is supreme! 👑'];
    if (s === 'iron+spidey') return m === 'iron' ? ["Kid, don't touch that button.", 'Whoa Mr. Stark, cool suit! 🕷️'] : ['Hey Mr. Stark!! 🕷️', 'Eyes on the task, Underoos! 🦾'];
    if (s === 'hulk+thor') return m === 'thor' ? ['Surely I am strongest! ⚡', 'NO! HULK STRONGEST!! 💚'] : ['HULK STRONGEST! 💚', 'Point Break disagrees! ⚡'];
    if (s === 'cap+iron') return m === 'cap' ? ['I can do this all day. 🛡️', 'Yeah, I know, Cap. 🦾'] : ['Nice shield, Cap. 🦾', 'Focus up, Stark! 🛡️'];
    return [getHero(m).greet, p === 'doom' ? 'There is only DOOM! 👑' : getHero(p).quote];
  }
  async function syncDuo(announce = true) {
    document.getElementById('btnDuo').classList.toggle('active', !!state.duoOn);
    if (!state.duoOn) { duoPartner = null; return; }
    const pid = autoRivalId(state.heroId);
    const pack = await loadPack(pid);
    duoPartner = {
      id: pid, pack, x: heroX > W * 0.5 ? Math.max(16, heroX - SPRITE - 20) : Math.min(W - SPRITE - 16, heroX + SPRITE + 20),
      y: floorY() - 60, vx: 0, vy: -4, facingRight: heroX > W * 0.5, walking: false, ticks: 90,
      speech: announce ? getHero(pid).greet : '', speechLife: announce ? 2.2 : 0
    };
    if (announce) {
      sfxArrival(pid);
      setTimeout(triggerDuoBanter, 1200);
    }
  }
  function triggerDuoBanter() {
    if (!duoPartner) return;
    const [l1, l2] = getBanterPair(state.heroId, duoPartner.id);
    facingRight = duoPartner.x >= heroX;
    duoPartner.facingRight = heroX >= duoPartner.x;
    showSpeech(l1, 2.4);
    banterCooldown = 620;
    setTimeout(() => {
      if (!duoPartner) return;
      duoPartner.speech = l2; duoPartner.speechLife = 2.6; duoPartner.vy = -5;
      playTone(540, 820, 0.06, 0.12);
    }, 1500);
  }

  function showSpeech(txt, sec = 2.2) { speech = txt; speechLife = sec; }

  function spawnBurst(x, y, col, n = 10) {
    for (let i = 0; i < n; i++) {
      const a = Math.random() * Math.PI * 2, spd = 1.6 + Math.random() * 3.5;
      particles.push({ x, y, vx: Math.cos(a) * spd, vy: Math.sin(a) * spd - 1.2, life: 1, decay: 0.026, size: 4, col });
    }
  }

  function recordWin(pts = 1) {
    const today = new Date().toISOString().slice(0, 10);
    if (state.lastWinDay !== today) { state.streak = (state.streak || 0) + 1; state.lastWinDay = today; }
    state.paws += pts;
    saveState();
    refreshUI();
  }

  function unleashPower() {
    heroAlpha = 1; scaleX = 0.82; scaleY = 1.26;
    const h = getHero(state.heroId);
    showSpeech(h.power, 2.0);
    sfxArrival(h.id);
    if (h.id === 'cap') {
      mode = 'shield'; modeTicks = 160;
      const goR = heroX < W * 0.55; facingRight = goR;
      projectiles.push({ x: heroX + (goR ? SPRITE : 0), y: heroY + SPRITE * 0.5, vx: goR ? 11 : -11, vy: -1.5, kind: 'shield', bounces: 2, ret: false, life: 210 });
    } else if (h.id === 'hulk') {
      mode = 'hulk'; const goR = heroX < W * 0.5; facingRight = goR;
      vx = goR ? 4.2 : -4.2; vy = -14.5;
    } else if (h.id === 'strange') {
      mode = 'portal'; modeTicks = 84; didTeleport = false;
      targetX = heroX < W * 0.5 ? W * 0.62 : 24; targetY = H * 0.34;
      portals = [
        { cx: heroX + SPRITE / 2, cy: heroY + SPRITE / 2, r: SPRITE * 0.55, life: 92 },
        { cx: targetX + SPRITE / 2, cy: targetY + SPRITE / 2, r: SPRITE * 0.55, life: 112 },
      ];
    } else if (h.id === 'doom' || h.id === 'scarlet' || h.id === 'iron') {
      mode = h.id === 'doom' ? 'doom' : (h.id === 'scarlet' ? 'scarlet' : 'fly');
      modeTicks = 190;
      targetX = 24 + Math.random() * Math.max(40, W - SPRITE - 48);
      targetY = 110 + Math.random() * Math.max(60, H * 0.35);
    } else if (h.id === 'spidey') {
      mode = 'swing'; modeTicks = 140;
      const goR = heroX < W * 0.5; facingRight = goR;
      webX = Math.max(80, Math.min(W - 80, heroX + (goR ? 140 : -140)));
      swingAng = goR ? -0.9 : 0.9;
    } else if (h.id === 'hawkeye') {
      mode = 'shield'; modeTicks = 75;
      const goR = heroX < W * 0.55; facingRight = goR;
      projectiles.push({ x: heroX + SPRITE / 2, y: heroY + 34, vx: goR ? 12 : -12, vy: -2.2, kind: 'arrow', life: 42 });
    } else {
      mode = 'dash'; modeTicks = 110;
      targetX = 24 + Math.random() * Math.max(40, W - SPRITE - 48);
      targetY = 130 + Math.random() * Math.max(60, H * 0.42);
      if (h.id === 'panther') shockwaves.push({ cx: heroX + SPRITE / 2, cy: heroY + SPRITE * 0.6, r: 14, maxR: 130, col: '#a855f7' });
    }
  }

  async function triggerAssemble() {
    guests = [];
    const pool = HEROES.filter((h) => h.id !== state.heroId && h.id !== 'custom').sort(() => Math.random() - 0.5).slice(0, 3);
    for (let i = 0; i < pool.length; i++) {
      const p = await loadPack(pool[i].id);
      const fromL = i % 2 === 0;
      guests.push({
        pack: p, x: fromL ? -SPRITE : W + 20, y: floorY() - 50 - i * 30,
        vx: fromL ? 4.2 : -4.2, vy: -4, facingRight: fromL, speech: pool[i].greet, life: 360
      });
    }
    showSpeech(state.heroId === 'doom' ? 'DOOM SUMMONS ALL! 👑' : 'AVENGERS, ASSEMBLE! ⚡', 3.0);
    playTone(392, 784, 0.28, 0.20);
  }

  function startSled(rem) {
    activeRem = rem; rem.delivered = true; saveState();
    heroX = W + 20; heroY = floorY(); facingRight = true; mode = 'sled';
  }

  function showProud() {
    if (!activePack) return;
    document.getElementById('proudImg').src = activePack.photoUrl;
    document.getElementById('proudMsg').textContent = `The real ${getHero(state.heroId).short} is very proud of you! ⚡🐾`;
    document.getElementById('proudModal').classList.add('open');
    playTone(523, 1046, 0.26, 0.20);
  }

  function loop() {
    tick++;
    if (tick % 6 === 0) frame++;
    scaleX += (1 - scaleX) * 0.18;
    scaleY += (1 - scaleY) * 0.18;
    if (speechLife > 0) { speechLife -= 1 / 60; if (speechLife <= 0) speech = ''; }

    const fy = floorY();
    particles = particles.filter((p) => { p.x += p.vx; p.y += p.vy; p.vy += 0.06; p.life -= p.decay; return p.life > 0; });
    shockwaves = shockwaves.filter((s) => { s.r += 5.2; return s.r < s.maxR; });
    portals = portals.filter((p) => --p.life > 0);
    projectiles = projectiles.filter((pr) => {
      pr.x += pr.vx; pr.y += pr.vy; pr.life--;
      if (pr.kind === 'shield') {
        if (!pr.ret) {
          if (pr.x < 18 || pr.x > W - 18) {
            pr.vx = -pr.vx; pr.bounces--;
            spawnBurst(pr.x, pr.y, '#fff', 8); sfxArrival('cap');
            if (pr.bounces <= 0) pr.ret = true;
          }
        } else {
          const dx = (heroX + SPRITE / 2) - pr.x, dy = (heroY + SPRITE / 2) - pr.y;
          const d = Math.max(1, Math.hypot(dx, dy));
          pr.vx = (dx / d) * 14; pr.vy = (dy / d) * 14;
          if (d < 24) return false;
        }
      } else if (pr.kind === 'arrow' && (pr.life <= 1 || pr.x < 16 || pr.x > W - 16)) {
        spawnBurst(pr.x, pr.y, '#c084fc', 14); playTone(540, 820, 0.06, 0.12);
        return false;
      }
      return pr.life > 0;
    });

    guests = guests.filter((g) => {
      g.x += g.vx; g.vy += 0.42; g.y += g.vy;
      if (g.y >= fy) { g.y = fy; g.vy = Math.random() < 0.5 ? -6.5 : 0; }
      if (g.x < 12 && g.vx < 0) { g.vx = Math.abs(g.vx); g.facingRight = true; }
      if (g.x > W - SPRITE - 12 && g.vx > 0) { g.vx = -Math.abs(g.vx); g.facingRight = false; }
      return --g.life > 0;
    });

    if (duoPartner) {
      if (duoPartner.speechLife > 0) { duoPartner.speechLife -= 1 / 60; if (duoPartner.speechLife <= 0) duoPartner.speech = ''; }
      duoPartner.vy += 0.44; duoPartner.y += duoPartner.vy;
      if (duoPartner.y >= fy) { duoPartner.y = fy; duoPartner.vy = 0; }
      if (duoPartner.walking) {
        duoPartner.x += duoPartner.vx;
        if (duoPartner.x < 12) { duoPartner.x = 12; duoPartner.vx = Math.abs(duoPartner.vx); duoPartner.facingRight = true; }
        if (duoPartner.x > W - SPRITE - 12) { duoPartner.x = W - SPRITE - 12; duoPartner.vx = -Math.abs(duoPartner.vx); duoPartner.facingRight = false; }
      }
      if (--duoPartner.ticks <= 0) {
        duoPartner.walking = !duoPartner.walking;
        if (duoPartner.walking) {
          const goR = Math.abs(heroX - duoPartner.x) > 140 ? heroX > duoPartner.x : Math.random() < 0.5;
          duoPartner.facingRight = goR; duoPartner.vx = goR ? 1.6 : -1.6;
        }
        duoPartner.ticks = 110 + Math.floor(Math.random() * 80);
      }
      if (banterCooldown > 0) banterCooldown--;
      else if (Math.abs(duoPartner.x - heroX) < 190 && !speech && !duoPartner.speech) triggerDuoBanter();
    }

    if (mode === 'idle') {
      if (heroY < fy) { vy += 0.5; heroY = Math.min(fy, heroY + vy); if (heroY >= fy) vy = 0; }
      if (--modeTicks <= 0) {
        if (Math.random() < 0.55) unleashPower();
        else { mode = 'walk'; facingRight = heroX < W * 0.5; vx = facingRight ? 1.8 : -1.8; modeTicks = 150; }
      }
    } else if (mode === 'walk') {
      heroX += vx; heroY = fy;
      if (heroX < 14) { heroX = 14; vx = Math.abs(vx); facingRight = true; }
      if (heroX > W - SPRITE - 14) { heroX = W - SPRITE - 14; vx = -Math.abs(vx); facingRight = false; }
      if (--modeTicks <= 0) { mode = 'idle'; modeTicks = 150; }
    } else if (mode === 'toss') {
      vy += 0.42; heroX += vx; heroY += vy;
      if (heroX < 8) { heroX = 8; vx = Math.abs(vx) * 0.65; facingRight = true; playTone(160, 290, 0.06, 0.12); }
      if (heroX > W - SPRITE - 8) { heroX = W - SPRITE - 8; vx = -Math.abs(vx) * 0.65; facingRight = false; playTone(160, 290, 0.06, 0.12); }
      if (heroY < 60) { heroY = 60; vy = Math.abs(vy) * 0.5; }
      if (heroY >= fy) {
        heroY = fy;
        if (Math.abs(vy) > 3.5) { vy = -vy * 0.38; vx *= 0.7; scaleX = 1.26; scaleY = 0.74; playTone(150, 270, 0.07, 0.12); }
        else { vx = 0; vy = 0; mode = 'idle'; modeTicks = 150; }
      }
    } else if (mode === 'hulk') {
      vy += 0.52; heroX = Math.max(10, Math.min(W - SPRITE - 10, heroX + vx)); heroY += vy;
      if (heroY >= fy && vy > 0) {
        heroY = fy; vx = 0; vy = 0; scaleX = 1.4; scaleY = 0.62;
        shockwaves.push({ cx: heroX + SPRITE / 2, cy: fy + SPRITE - 6, r: 16, maxR: 160, col: '#4ade80' });
        spawnBurst(heroX + SPRITE / 2, fy + SPRITE, '#4ade80', 14);
        sfxArrival('hulk'); mode = 'idle'; modeTicks = 160;
      }
    } else if (mode === 'portal') {
      modeTicks--;
      if (modeTicks > 45) heroAlpha = Math.max(0, heroAlpha - 0.06);
      else if (!didTeleport) { didTeleport = true; heroX = targetX; heroY = targetY; sfxArrival('strange'); }
      else heroAlpha = Math.min(1, heroAlpha + 0.08);
      if (modeTicks <= 0) { heroAlpha = 1; vx = 0; vy = 1; mode = 'toss'; }
    } else if (mode === 'doom' || mode === 'scarlet' || mode === 'fly' || mode === 'dash') {
      const dx = targetX - heroX, dy = targetY - heroY;
      const spd = mode === 'dash' ? 0.07 : 0.04;
      heroX += dx * spd; heroY += dy * spd + Math.sin(tick * 0.1) * 0.8;
      facingRight = dx >= 0;
      if (mode === 'doom' && tick % 36 === 0) {
        projectiles.push({ x: heroX + SPRITE / 2, y: heroY + SPRITE / 2, vx: facingRight ? 9 : -9, vy: 0.4, kind: 'doombolt', life: 45 });
      }
      if (tick % 4 === 0) spawnBurst(heroX + SPRITE / 2, heroY + SPRITE * 0.7, getHero(state.heroId).accent, 1);
      if (--modeTicks <= 0) { vx = 0; vy = 1; mode = 'toss'; }
    } else if (mode === 'swing') {
      const dir = facingRight ? 1 : -1;
      swingAng += dir * 0.024;
      heroX = webX + Math.sin(swingAng) * Math.min(220, H * 0.34) - SPRITE / 2;
      heroY = 60 + Math.cos(swingAng) * Math.min(220, H * 0.34) - SPRITE / 2;
      if (--modeTicks <= 0 || Math.abs(swingAng) > 1.2) { vx = dir * 4; vy = -3; mode = 'toss'; }
    } else if (mode === 'shield') {
      if (--modeTicks <= 0 && !projectiles.length) { mode = 'idle'; modeTicks = 150; }
    } else if (mode === 'sled') {
      heroY = fy; heroX -= 4.2;
      if (heroX <= W * 0.5 - SPRITE / 2) {
        mode = 'hold';
        document.getElementById('remCardText').textContent = activeRem.text;
        document.getElementById('remCardHint').textContent = `Tap ${getHero(state.heroId).short} to mark Done (+1 🐾)`;
        document.getElementById('remCard').style.display = 'block';
        sfxArrival(state.heroId);
      }
    } else if (mode === 'stretch') {
      heroY = fy; heroX += 2.6;
      if (heroX > W + 40) { heroX = W * 0.5 - SPRITE / 2; mode = 'idle'; modeTicks = 160; }
    }

    draw();
    requestAnimationFrame(loop);
  }

  function drawSprite(img, x, y, right, sx, sy, alpha = 1) {
    if (!img) return;
    const dw = SPRITE * sx, dh = SPRITE * sy;
    const dx = x + (SPRITE - dw) / 2, dy = y + (SPRITE - dh);
    ctx.save();
    ctx.globalAlpha = alpha;
    ctx.imageSmoothingEnabled = false;
    if (!right) {
      ctx.translate(dx + dw, dy); ctx.scale(-1, 1);
      ctx.drawImage(img, 0, 0, dw, dh);
    } else {
      ctx.drawImage(img, dx, dy, dw, dh);
    }
    ctx.restore();
  }

  function drawBubble(txt, hx, hy) {
    ctx.save();
    ctx.font = 'bold 12px ui-monospace, monospace';
    const w = ctx.measureText(txt).width + 18, h = 26;
    const bx = Math.max(10, Math.min(W - w - 10, hx + SPRITE / 2 - w / 2));
    const by = Math.max(76, hy - h - 14);
    ctx.fillStyle = '#0f172a'; ctx.fillRect(bx - 2, by - 2, w + 4, h + 4);
    ctx.fillStyle = '#fffbeb'; ctx.fillRect(bx, by, w, h);
    ctx.fillStyle = '#18181b'; ctx.fillText(txt, bx + 9, by + 17);
    ctx.restore();
  }

  function draw() {
    ctx.clearRect(0, 0, W, H);
    // Subtle retro floor line
    const fy = floorY();
    ctx.fillStyle = 'rgba(255,255,255,0.06)';
    ctx.fillRect(16, fy + SPRITE - 2, W - 32, 2);

    // Portals
    for (const p of portals) {
      ctx.strokeStyle = '#fb923c'; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.ellipse(p.cx, p.cy, p.r * 0.7, p.r, 0, 0, Math.PI * 2); ctx.stroke();
    }
    // Shockwaves
    for (const s of shockwaves) {
      ctx.strokeStyle = s.col; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.ellipse(s.cx, s.cy, s.r, s.r * 0.42, 0, 0, Math.PI * 2); ctx.stroke();
    }
    // Web line
    if (mode === 'swing') {
      ctx.strokeStyle = '#fff'; ctx.lineWidth = 3;
      ctx.beginPath(); ctx.moveTo(webX, 60); ctx.lineTo(heroX + SPRITE / 2, heroY + 20); ctx.stroke();
    }
    // Doom forcefield
    if (mode === 'doom') {
      const r = SPRITE * 0.58 + Math.sin(tick * 0.15) * 3;
      ctx.fillStyle = 'rgba(52,211,153,0.15)';
      ctx.beginPath(); ctx.arc(heroX + SPRITE / 2, heroY + SPRITE / 2, r, 0, Math.PI * 2); ctx.fill();
      ctx.strokeStyle = '#34d399'; ctx.lineWidth = 3; ctx.stroke();
    }
    // Duo partner
    if (duoPartner && duoPartner.pack) {
      const di = duoPartner.walking ? duoPartner.pack.walk[frame % duoPartner.pack.walk.length] : duoPartner.pack.idle;
      drawSprite(di, duoPartner.x, duoPartner.y, duoPartner.facingRight, 1, 1, 1);
      if (duoPartner.speech) drawBubble(duoPartner.speech, duoPartner.x, duoPartner.y);
    }
    // Guest squad
    for (const g of guests) {
      const gi = g.pack.walk[frame % g.pack.walk.length] || g.pack.idle;
      drawSprite(gi, g.x, g.y, g.facingRight, 1, 1, Math.min(1, g.life / 25));
      if (g.speech && g.life > 40) drawBubble(g.speech, g.x, g.y);
    }
    // Main hero
    if (activePack && heroAlpha > 0.05) {
      let img = activePack.idle;
      if (['walk', 'sled', 'stretch', 'fly', 'doom', 'scarlet', 'dash', 'swing', 'hulk'].includes(mode))
        img = activePack.walk[frame % activePack.walk.length];
      else if (mode === 'hold') img = activePack.hold;
      else if (mode === 'celebrate') img = activePack.celebrate;
      else if (mode === 'pat') {
        const arrs = [activePack.patWag, activePack.patHappy, activePack.patTilt, activePack.patPaw, activePack.patBelly];
        const arr = arrs[Math.min(4, Math.max(0, patStage))] || [activePack.idle];
        img = arr[frame % arr.length] || activePack.idle;
      }
      const bob = mode === 'idle' ? Math.round(Math.sin(tick * 0.09) * 2) : 0;
      drawSprite(img, heroX, heroY + bob, facingRight, scaleX, scaleY, heroAlpha);
    }
    // Scarlet Chaos Orbs
    if (mode === 'scarlet') {
      for (let i = 0; i < 3; i++) {
        const a = tick * 0.11 + i * (Math.PI * 2 / 3);
        const ox = heroX + SPRITE / 2 + Math.cos(a) * SPRITE * 0.56;
        const oy = heroY + SPRITE * 0.5 + Math.sin(a) * 14;
        ctx.fillStyle = '#f43f5e'; ctx.fillRect(ox - 6, oy - 6, 12, 12);
        ctx.fillStyle = '#fff'; ctx.fillRect(ox - 2, oy - 2, 4, 4);
      }
    }
    // Projectiles
    for (const pr of projectiles) {
      if (pr.kind === 'shield') {
        ctx.fillStyle = '#dc2626'; ctx.beginPath(); ctx.arc(pr.x, pr.y, 16, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = '#fff'; ctx.beginPath(); ctx.arc(pr.x, pr.y, 11, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = '#dc2626'; ctx.beginPath(); ctx.arc(pr.x, pr.y, 7, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = '#2563eb'; ctx.beginPath(); ctx.arc(pr.x, pr.y, 4, 0, Math.PI * 2); ctx.fill();
      } else if (pr.kind === 'arrow') {
        ctx.fillStyle = '#c084fc'; ctx.fillRect(pr.x - 12, pr.y - 2, 24, 4);
      } else {
        ctx.fillStyle = '#34d399'; ctx.fillRect(pr.x - 6, pr.y - 6, 12, 12);
      }
    }
    // Particles
    for (const p of particles) {
      ctx.globalAlpha = Math.max(0, p.life);
      ctx.fillStyle = p.col;
      ctx.fillRect(p.x, p.y, p.size, p.size);
    }
    ctx.globalAlpha = 1;
    // Patting 5-heart bar
    if (patStage >= 0) {
      const sx = heroX + (SPRITE - 70) / 2, sy = Math.max(70, heroY - 22);
      for (let i = 0; i < 5; i++) {
        ctx.fillStyle = i <= patStage ? '#ec4899' : 'rgba(255,255,255,0.25)';
        ctx.fillRect(sx + i * 16, sy, 10, 10);
      }
    }
    if (speech) drawBubble(speech, heroX, heroY);
  }

  // Pointer / Touch Interactions
  let dragging = false, moved = false, lastX = 0, lastY = 0, dvx = 0, dvy = 0, lastTap = 0;
  const hitHero = (x, y) => x >= heroX - 18 && x <= heroX + SPRITE + 18 && y >= heroY - 18 && y <= heroY + SPRITE + 18;

  canvas.addEventListener('pointerdown', (e) => {
    ensureAudio();
    if (!hitHero(e.clientX, e.clientY)) return;
    canvas.setPointerCapture(e.pointerId);
    dragging = true; moved = false; lastX = e.clientX; lastY = e.clientY; dvx = 0; dvy = 0;
    if (patMode) { rubAccum = 14; updatePat(); }
    else { mode = 'dragged'; scaleX = 0.9; scaleY = 1.14; }
  });

  canvas.addEventListener('pointermove', (e) => {
    if (!dragging) return;
    const dx = e.clientX - lastX, dy = e.clientY - lastY;
    if (Math.hypot(dx, dy) > 3) moved = true;
    lastX = e.clientX; lastY = e.clientY;
    if (patMode) { rubAccum += Math.hypot(dx, dy); updatePat(); }
    else {
      dvx = dx * 0.72 + dvx * 0.28; dvy = dy * 0.72 + dvy * 0.28;
      heroX = Math.max(4, Math.min(W - SPRITE - 4, heroX + dx));
      heroY = Math.max(60, Math.min(floorY(), heroY + dy));
    }
  });

  function updatePat() {
    const st = Math.min(4, Math.floor(rubAccum / 55));
    mode = 'pat';
    if (st !== patStage) {
      patStage = st; scaleX = 1.18; scaleY = 0.86;
      playTone(420 + st * 80, 580 + st * 80, 0.08, 0.14);
      if (st === 4) showSpeech('MAXIMUM BELLY RUB! ♥', 1.8);
    }
    if (st >= 1 && Math.random() < 0.25) spawnBurst(heroX + SPRITE / 2, heroY + 18, '#ec4899', 1);
  }

  canvas.addEventListener('pointerup', () => {
    if (!dragging) return;
    dragging = false;
    if (patMode) { rubAccum = 0; patStage = -1; mode = 'idle'; modeTicks = 150; return; }
    if (!moved) {
      const now = Date.now();
      if (now - lastTap < 320) { lastTap = 0; unleashPower(); return; }
      lastTap = now;
      if (activeRem) {
        activeRem.done = true; activeRem = null;
        document.getElementById('remCard').style.display = 'none';
        recordWin(1);
        showSpeech('Task done! +1 🐾', 2.0);
        mode = 'celebrate';
        spawnBurst(heroX + SPRITE / 2, heroY + SPRITE / 2, getHero(state.heroId).accent, 14);
        playTone(523, 1046, 0.22, 0.18);
        setTimeout(() => { if (mode === 'celebrate') mode = 'idle'; }, 1200);
        if (!state.reminders.some((r) => !r.done)) setTimeout(showProud, 1300);
      } else {
        scaleX = 1.24; scaleY = 0.78;
        showSpeech(getHero(state.heroId).quote, 1.9);
        playTone(520, 780, 0.12, 0.14);
        mode = 'idle'; modeTicks = 150;
      }
    } else {
      vx = Math.max(-14, Math.min(14, dvx * 0.75));
      vy = Math.max(-14, Math.min(9, dvy * 0.75));
      mode = 'toss';
    }
  });

  // UI Wiring
  const drawer = document.getElementById('drawer');
  document.getElementById('openDrawerBtn').onclick = () => { refreshUI(); drawer.classList.add('open'); };
  document.getElementById('closeDrawerBtn').onclick = () => drawer.classList.remove('open');
  document.getElementById('btnPower').onclick = () => { ensureAudio(); unleashPower(); };
  document.getElementById('btnDuo').onclick = () => {
    ensureAudio();
    state.duoOn = !state.duoOn; saveState();
    syncDuo(true);
  };
  document.getElementById('btnAssemble').onclick = () => { ensureAudio(); triggerAssemble(); };
  document.getElementById('btnPat').onclick = (e) => {
    patMode = !patMode;
    e.currentTarget.classList.toggle('active', patMode);
    document.getElementById('hintBar').textContent = patMode ? '💖 Pat Mode ON — Rub your buddy for 5 heart stages!' : 'Drag & toss · Double-tap: Superpower · Tap Pat Mode to rub!';
  };
  document.getElementById('btnSound').onclick = (e) => {
    state.sound = !state.sound; saveState();
    e.currentTarget.textContent = state.sound ? '🔊' : '🔇';
  };
  document.getElementById('btnShare').onclick = async () => {
    const shareData = {
      title: '⚡ HeroBuddy — Avengers + Doctor Doom',
      text: 'Interactive 16-bit Avengers + Doctor Doom buddy for Mac, Windows & Phones!',
      url: 'https://github.com/binodbishwakarama-max/HeroBuddy-Mac',
    };
    try {
      if (navigator.share) {
        await navigator.share(shareData);
      } else if (navigator.clipboard) {
        await navigator.clipboard.writeText(shareData.url);
        showSpeech('Link copied! 📋', 1.8);
      }
    } catch {}
  };
  document.getElementById('addRemBtn').onclick = () => {
    const inp = document.getElementById('remInput');
    if (!inp.value.trim()) return;
    state.reminders.push(parseReminder(inp.value));
    inp.value = ''; saveState(); refreshUI(); showSpeech('Got it! 📌', 1.6);
  };
  document.querySelectorAll('[data-quick]').forEach((b) => {
    b.onclick = () => { state.reminders.push(parseReminder(b.dataset.quick)); saveState(); refreshUI(); showSpeech('Got it! 📌', 1.5); };
  });
  document.querySelectorAll('[data-focus]').forEach((b) => {
    b.onclick = () => {
      const m = parseInt(b.dataset.focus, 10);
      focusEnd = m > 0 ? Date.now() + m * 60000 : 0;
      drawer.classList.remove('open');
      showSpeech(m > 0 ? `Focus ${m}m started! 🌙` : 'Focus stopped!', 1.8);
    };
  });
  document.getElementById('btnDemoSled').onclick = () => {
    drawer.classList.remove('open');
    const r = parseReminder('Drink water & hero check! 💧');
    state.reminders.push(r); startSled(r);
  };
  document.getElementById('btnDemoStretch').onclick = () => {
    drawer.classList.remove('open');
    heroX = -SPRITE; heroY = floorY(); facingRight = true; mode = 'stretch';
    showSpeech('TIME TO STRETCH! 🧘', 2.4);
  };
  document.getElementById('btnDemoProud').onclick = () => { drawer.classList.remove('open'); showProud(); };
  document.getElementById('closeProudBtn').onclick = () => document.getElementById('proudModal').classList.remove('open');

  const snooze = (ms) => {
    if (!activeRem) return;
    activeRem.dueAt = Date.now() + ms; activeRem.delivered = false; activeRem = null;
    document.getElementById('remCard').style.display = 'none';
    mode = 'idle'; saveState(); refreshUI(); showSpeech('Snoozed! ⏰', 1.5);
  };
  document.getElementById('snooze10').onclick = () => snooze(10 * 60000);
  document.getElementById('snooze60').onclick = () => snooze(60 * 60000);
  document.getElementById('snoozeNight').onclick = () => snooze(3 * 3600000);

  async function selectHero(id, announce = true) {
    state.heroId = id; saveState();
    activePack = await loadPack(id);
    if (state.duoOn) syncDuo(false);
    if (announce) {
      scaleX = 1.24; scaleY = 0.78;
      showSpeech(getHero(id).greet, 2.2);
      sfxArrival(id);
    }
    refreshUI();
  }

  function refreshUI() {
    const h = getHero(state.heroId);
    const streak = state.streak > 0 ? `🔥${state.streak}d · ` : '';
    document.getElementById('statsPill').textContent = `${h.icon} ${h.short} · ${streak}🐾 ${state.paws}`;
    document.getElementById('btnSound').textContent = state.sound ? '🔊' : '🔇';
    document.getElementById('btnPower').textContent = `${h.icon} Power`;

    const grid = document.getElementById('rosterGrid');
    grid.innerHTML = '';
    for (const hero of HEROES) {
      const b = document.createElement('button');
      b.className = 'hero-btn' + (hero.id === state.heroId ? ' active' : '');
      b.textContent = `${hero.icon} ${hero.short}`;
      b.onclick = () => { selectHero(hero.id, true); drawer.classList.remove('open'); };
      grid.appendChild(b);
    }
    document.getElementById('loreCard').innerHTML = `<b>${h.icon} ${h.full}</b> — ${h.real}<small>"${h.quote}"</small>`;

    const list = document.getElementById('remList');
    const pending = state.reminders.filter((r) => !r.done).sort((a, b) => a.dueAt - b.dueAt);
    list.innerHTML = pending.length ? '' : '<div style="font-size:12px;color:#94a3b8;padding:4px 0;">All clear! Type a reminder above.</div>';
    for (const r of pending.slice(0, 5)) {
      const row = document.createElement('div');
      row.className = 'rem-item';
      const t = new Date(r.dueAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
      row.innerHTML = `<span>${r.text} <small style="color:#94a3b8">(${t})</small></span>`;
      const del = document.createElement('button');
      del.className = 'btn'; del.textContent = '✕';
      del.onclick = () => { state.reminders = state.reminders.filter((x) => x.id !== r.id); saveState(); refreshUI(); };
      row.appendChild(del);
      list.appendChild(row);
    }
  }

  // Reminder & Focus Scheduler
  setInterval(() => {
    const now = Date.now();
    if (focusEnd > 0 && now >= focusEnd) {
      focusEnd = 0; recordWin(2); showSpeech('Focus complete! +2 🐾', 3.0); playTone(523, 1046, 0.25, 0.2);
    }
    if (mode === 'idle' || mode === 'walk') {
      const due = state.reminders.find((r) => !r.done && !r.delivered && r.dueAt <= now);
      if (due) startSled(due);
    }
  }, 1000);

  window.addEventListener('resize', resize);
  resize();
  selectHero(state.heroId, true).then(() => loop());
})();
