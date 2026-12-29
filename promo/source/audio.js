// Synthesises the soundtrack (no samples, so nothing to license). Usage: node audio.js <workdir>
// 100 bpm in D major: soft keys, pad, bass and light drums, plus clicks on taps and swells on cuts.
const fs = require('fs'), path = require('path');
const work = path.resolve(process.argv[2]), TL = require('./timeline.js');
const SR = 48000, N = Math.ceil(TL.total * SR), BEAT = 0.6, BAR = 2.4, LEAD = 1.2; // bars start after a half-bar pickup
const bus = () => [new Float32Array(N), new Float32Array(N)];
const music = bus(), send = bus(), drums = bus(), fx = bus();
let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647) * 2 - 1;
const hz = m => 440 * 2 ** ((m - 69) / 12), TAU = Math.PI * 2;
function add(b, t, dur, pan, fn) {
  const s = Math.round(t * SR), n = Math.round(dur * SR), l = Math.cos((pan + 1) * Math.PI / 4), r = Math.sin((pan + 1) * Math.PI / 4);
  for (let i = Math.max(0, -s); i < n && s + i < N; i++) { const v = fn(i / SR, i); b[0][s + i] += v * l; b[1][s + i] += v * r; }
}
const edge = (t, d, a, r) => Math.min(1, t / a) * Math.min(1, Math.max(0, (d - t) / r));

function keys(t, m, vel, pan = 0) { // mellow FM electric piano
  const f = hz(m), d = 1.7;
  for (const [b, g] of [[music, 1], [send, .45]]) add(b, t, d, pan, x => {
    const e = Math.exp(-x * 3.1) * edge(x, d, .004, .1);
    return g * vel * e * (Math.sin(TAU * f * x + 1.5 * Math.exp(-x * 7) * Math.sin(TAU * f * x)) + .12 * Math.exp(-x * 16) * Math.sin(TAU * f * 4 * x));
  });
}
function pad(t, d, m, g) {
  const f = hz(m);
  for (const [det, pan] of [[-.0022, -.7], [.0022, .7]]) {
    let lp = 0, lp2 = 0;
    for (const [b, k] of [[music, 1]]) add(b, t, d + .5, pan, x => {
      const ph = (f * (1 + det) * x) % 1, saw = 2 * ph - 1; lp += .055 * (saw - lp); lp2 += .055 * (lp - lp2);
      return k * g * lp2 * edge(x, d + .5, .45, .5);
    });
  }
}
function bass(t, d, m, g) { const f = hz(m); add(music, t, d, 0, x => g * edge(x, d, .012, .08) * Math.exp(-x * .9) * (Math.sin(TAU * f * x) + .28 * Math.sin(TAU * 2 * f * x) + .08 * Math.sin(TAU * 3 * f * x))); }
const kick = (t, g) => add(drums, t, .3, 0, x => g * Math.exp(-x * 15) * edge(x, .3, .001, .05) * Math.sin(TAU * (46 * x + 3.1 * (1 - Math.exp(-x * 32)))));
const noise = (b, t, d, g, pan, hp, k) => { let l = 0; add(b, t, d, pan, x => { const w = rnd(); l += hp * (w - l); return g * (w - l) * Math.exp(-x * k) * edge(x, d, .001, .02); }); };
const clap = (t, g) => { for (const o of [0, .011, .021]) noise(drums, t + o, .16, g * .5, o ? .15 : -.15, .28, 30); noise(send, t + .01, .12, g * .35, 0, .28, 26); };

// Dmaj9, A/C#, Bm7, Gmaj9
const chords = [{ b: 38, n: [62, 66, 69, 73, 76] }, { b: 37, n: [61, 64, 69, 71, 76] }, { b: 35, n: [62, 66, 69, 71, 74] }, { b: 31, n: [59, 62, 66, 69, 74] }];
const pattern = [0, 2, 4, 1, 3, 2, 4, 3];
const outro = TL.scenes[TL.scenes.length - 1].start, endBar = Math.floor((outro + BEAT - LEAD) / BAR);
keys(0.05, 69, .10, -.2); keys(0.35, 74, .11, .2); keys(0.65, 78, .12, 0); pad(0, 1.3, 57, .16); // pickup under the logo
for (let bar = 0; bar <= endBar; bar++) {
  const t = LEAD + bar * BAR, c = chords[bar % 4], last = bar === endBar, calm = bar === 0, full = bar >= 1 && !last;
  // Lift the energy in stages; breathe out before the closing scenes.
  const lift = bar >= 9 && bar < 21, d = last ? TL.total - t : BAR;
  for (const m of c.n.slice(0, 4)) pad(t, d, m - (m > 70 ? 12 : 0), last ? .085 : .1);
  if (last) { chords[0].n.forEach((m, k) => keys(t + k * .07, m, .13, k * .3 - .6)); bass(t, 2.4, 38, .2); kick(t, .4); continue; }
  pattern.forEach((k, i) => { if (calm && i % 2) return; keys(t + i * BEAT / 2 + (i % 2 ? .012 : 0), c.n[k] + (lift && i % 4 === 2 ? 12 : 0), (i % 4 ? .085 : .115) * (calm ? .8 : 1), (i % 2 ? .45 : -.45)); });
  if (calm) { bass(t, BAR * .9, c.b, .15); continue; }
  for (const [o, len, up] of [[0, 1.4, 0], [1.5, .45, 0], [2, 1.1, 0], [3.5, .45, 12]]) bass(t + o * BEAT, len * BEAT, c.b + up, up ? .12 : .21);
  for (let b = 0; b < 4; b++) {
    if (b % 2 === 0 || lift) kick(t + b * BEAT, b % 2 ? .36 : .46);
    if (b % 2) clap(t + b * BEAT, .13);
    noise(drums, t + (b + .5) * BEAT, .07, .055, .3, .75, 55);
    if (lift) for (const o of [.25, .75]) noise(drums, t + (b + o) * BEAT, .04, .022, -.35, .8, 85);
  }
}

// Interface sounds: a soft tick where the finger lands, a chime for the notification.
for (const s of TL.scenes) {
  for (const p of s.phones || []) if (p.clip) {
    const clip = JSON.parse(fs.readFileSync(path.join(work, 'clips', p.clip, 'clip.json')));
    for (const tap of clip.taps) {
      const t = s.start + ((tap.frame / 60) + .13 - (p.offset || 0)) / (p.speed || 1);
      if (t < s.end) add(fx, t, .09, .25, x => .15 * Math.exp(-x * 62) * edge(x, .09, .001, .01) * (Math.sin(TAU * 1480 * x) + .5 * Math.sin(TAU * 2960 * x)));
    }
  }
  if (s.id === 'reminders') [81, 86].forEach((m, k) => add(fx, s.start + TL.notifyAt + .08 + k * .11, .9, .2, x => .085 * Math.exp(-x * 6) * edge(x, .9, .002, .1) * Math.sin(TAU * hz(m) * x)));
  if (s.start) { let l = 0, h = 0; add(fx, s.start - .4, .85, 0, x => { const e = Math.sin(Math.PI * x / .85) ** 2; const w = rnd(); l += (.03 + .09 * e) * (w - l); h += .01 * (l - h); return .11 * e * (l - h); }); }
}

// Dotted-eighth echo and a small Schroeder reverb on the keys.
const wet = bus();
for (let ch = 0; ch < 2; ch++) {
  const src = send[ch], ec = Math.round(.45 * SR), e = new Float32Array(N);
  for (let i = 0; i < N; i++) e[i] = src[i] + (i >= ec ? e[i - ec] * .34 : 0);
  for (const d of [1557, 1617, 1491, 1422].map(x => Math.round(x * 1.35) + ch * 37)) {
    const b = new Float32Array(d); let l = 0;
    for (let i = 0; i < N; i++) { const o = b[i % d]; l += .35 * (o - l); b[i % d] = e[i] + l * .8; wet[ch][i] += o * .16; }
  }
  for (const d of [225, 556]) { const b = new Float32Array(d); for (let i = 0; i < N; i++) { const o = b[i % d], x = wet[ch][i]; wet[ch][i] = o - .5 * x; b[i % d] = x + o * .5; } }
  for (let i = 0; i < N; i++) if (i >= ec) wet[ch][i] += (e[i] - src[i]) * .5;
}
const buf = Buffer.alloc(44 + N * 4);
buf.write('RIFF', 0); buf.writeUInt32LE(36 + N * 4, 4); buf.write('WAVEfmt ', 8); buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(2, 22);
buf.writeUInt32LE(SR, 24); buf.writeUInt32LE(SR * 4, 28); buf.writeUInt16LE(4, 32); buf.writeUInt16LE(16, 34); buf.write('data', 36); buf.writeUInt32LE(N * 4, 40);
let peak = 0;
const mixOut = [0, 1].map(ch => Float32Array.from({ length: N }, (_, i) => {
  const t = i / SR, end = Math.min(1, (TL.total - t) / 1.8), v = Math.tanh((music[ch][i] + wet[ch][i] + drums[ch][i] + fx[ch][i]) * 1.15) * Math.max(0, end) * Math.min(1, t / .02);
  peak = Math.max(peak, Math.abs(v)); return v;
}));
for (let i = 0; i < N; i++) for (let ch = 0; ch < 2; ch++) buf.writeInt16LE(Math.round(mixOut[ch][i] / peak * .85 * 32767), 44 + i * 4 + ch * 2);
fs.writeFileSync(path.join(work, 'music.wav'), buf);
console.log('peak before gain', peak.toFixed(2), 'length', TL.total);
