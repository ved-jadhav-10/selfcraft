// Renders the video. Usage: node render.js <workdir> stills t1 t2 ... | node render.js <workdir> video
// <workdir> holds clips/ (from the recordings) and node_modules (playwright-core, ffmpeg-static),
// plus mi.otf and codepoints: Material Icons from <flutter>/bin/cache/artifacts/material_fonts.
const fs = require('fs'), path = require('path'), { spawn } = require('child_process'), { pathToFileURL } = require('url');
const work = path.resolve(process.argv[2]), mode = process.argv[3];
const need = m => require(path.join(work, 'node_modules', m));
const { chromium } = need('playwright-core'), ffmpeg = need('ffmpeg-static'), TL = require('./timeline.js');

const clips = {};
for (const s of TL.scenes) for (const p of s.phones || []) if (p.clip) clips[p.clip] = JSON.parse(fs.readFileSync(path.join(work, 'clips', p.clip, 'clip.json')));
const codes = Object.fromEntries(fs.readFileSync(path.join(work, "codepoints"), "utf8").trim().split("\n").map(l => l.trim().split(/\s+/)));
const modules = Object.entries({ Habits: "check_circle", Food: "restaurant", Workouts: "fitness_center", Sleep: "bed", Fasting: "hourglass_bottom", Mood: "sentiment_satisfied", Body: "monitor_weight", Focus: "center_focus_strong", Goals: "flag", Finance: "account_balance_wallet", Reading: "menu_book" })
  .map(([name, i]) => ({ name, glyph: String.fromCodePoint(parseInt(codes[i + "_rounded"], 16)) }));
const data = { clips, modules, iconFont: pathToFileURL(path.join(work, "mi.otf")).href, base: pathToFileURL(path.join(work, 'clips')).href };

const shells = path.join(process.env.LOCALAPPDATA || '', 'ms-playwright');
const dir = fs.readdirSync(shells).filter(d => d.startsWith('chromium_headless_shell')).sort().pop();
const exe = fs.readdirSync(path.join(shells, dir), { recursive: true }).find(f => /headless[-_]shell\.exe$/.test(f));

async function open() {
  const browser = await chromium.launch({ executablePath: path.join(shells, dir, exe), args: ['--allow-file-access-from-files', '--force-color-profile=srgb'] });
  const page = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
  page.on('pageerror', e => { console.error(e); process.exit(1); });
  await page.goto(pathToFileURL(path.join(__dirname, 'video.html')).href);
  await page.evaluate(d => window.start(d), data);
  const cdp = await page.context().newCDPSession(page);
  const shot = async (t, format) => { await page.evaluate(t => window.render(t), t); return Buffer.from((await cdp.send('Page.captureScreenshot', { format, quality: format === 'jpeg' ? 96 : undefined, optimizeForSpeed: true })).data, 'base64'); };
  return { browser, shot };
}

(async () => {
  if (mode === 'stills') {
    fs.mkdirSync(path.join(work, 'stills'), { recursive: true });
    const { browser, shot } = await open();
    for (const t of process.argv.slice(4).map(Number)) fs.writeFileSync(path.join(work, 'stills', t.toFixed(2).padStart(5, '0') + '.jpg'), await shot(t, 'jpeg'));
    return browser.close();
  }
  // Split the timeline between a few browsers, each feeding its own encoder, then join losslessly.
  const n = Math.round(TL.total * TL.fps), jobs = Math.max(2, Math.floor(require('os').cpus().length / 2)), parts = [];
  await Promise.all([...Array(jobs).keys()].map(async j => {
    const a = Math.floor(n * j / jobs), b = Math.floor(n * (j + 1) / jobs), out = path.join(work, `part${j}.mp4`);
    parts[j] = out;
    const { browser, shot } = await open();
    const ff = spawn(ffmpeg, ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-c:v', 'mjpeg', '-framerate', String(TL.fps), '-i', '-',
      '-vf', 'scale=out_color_matrix=bt709:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-preset', 'fast', '-crf', '16', '-threads', '2',
      '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', out], { stdio: ['pipe', 'inherit', 'inherit'] });
    for (let i = a; i < b; i++) if (!ff.stdin.write(await shot(i / TL.fps, 'jpeg'))) await new Promise(r => ff.stdin.once('drain', r));
    ff.stdin.end();
    await new Promise((ok, bad) => ff.on('close', c => c ? bad(Error('ffmpeg ' + c)) : ok()));
    await browser.close();
  }));
  fs.writeFileSync(path.join(work, 'parts.txt'), parts.map(p => `file '${p.replace(/\\/g, '/')}'`).join('\n'));
  console.log('frames', n);
})();
