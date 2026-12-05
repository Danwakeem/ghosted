#!/usr/bin/env node
// Review desk (decision D-0011): a phone-friendly page for the owner to review pending requests
// and candidate assets, and to approve, deny or leave feedback. Every decision runs the normal
// tooling (`scripts/studio approve|deny ... --yes`), so records, ledger and checks are unchanged.
// No login by the owner's choice: the opentunnel route has a random, unguessable name.
//
//   node scripts/review-desk.mjs [--port 4790]     (scripts/review-desk starts it and the tunnel)

import { createServer } from 'node:http';
import { execFile } from 'node:child_process';
import { createReadStream, existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { extname, join } from 'node:path';
import { createHash } from 'node:crypto';
import { findRoot, prod, inside, listRequests, readYamlFile, listTakes, loadTake } from './studio-lib/project.mjs';
import { loadCatalog } from './studio-lib/assets.mjs';

const root = findRoot();
const portArg = process.argv.indexOf('--port');
const PORT = portArg > 0 ? Number(process.argv[portArg + 1]) : 4790;
const STUDIO = join(root, 'scripts', 'studio');
const FEEDBACK = prod(root, 'feedback');

const MIME = { '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp', '.gif': 'image/gif',
  '.mp4': 'video/mp4', '.mov': 'video/quicktime', '.webm': 'video/webm', '.mp3': 'audio/mpeg', '.wav': 'audio/wav', '.m4a': 'audio/mp4', '.ogg': 'audio/ogg',
  '.yaml': 'text/plain; charset=utf-8', '.md': 'text/plain; charset=utf-8', '.txt': 'text/plain; charset=utf-8' };

// Phone-sized previews: images are scaled once with ffmpeg into .studio-cache (originals stay intact).
const CACHE = join(root, '.studio-cache', 'review-desk', 'previews');
const preview = (p, w) => `/img?p=${encodeURIComponent(p)}&w=${w}`;
function makePreview(p, w) {
  const abs = inside(root, p);
  const key = createHash('sha256').update(`${p}:${statSync(abs).mtimeMs}:${w}`).digest('hex').slice(0, 24);
  const out = join(CACHE, `${key}.jpg`);
  if (existsSync(out)) return Promise.resolve(out);
  mkdirSync(CACHE, { recursive: true });
  return new Promise((resolve, reject) => execFile('ffmpeg', ['-v', 'error', '-y', '-i', abs, '-vf', `scale='min(${w},iw)':-2`, '-q:v', '4', out],
    (err) => (err ? reject(err) : resolve(out))));
}

const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const media = (p) => `/media?p=${encodeURIComponent(p)}`;

function studio(args) {
  return new Promise((resolve) => {
    execFile(STUDIO, args, { cwd: root, timeout: 120000 }, (err, stdout, stderr) => {
      resolve({ ok: !err, out: `${stdout}${stderr}`.trim() || (err ? String(err.message) : 'done') });
    });
  });
}

// --- rendering --------------------------------------------------------------------------

function mediaTag(p) {
  const ext = extname(p).toLowerCase();
  if (['.mp4', '.mov', '.webm'].includes(ext)) return `<video src="${media(p)}" controls playsinline preload="metadata"></video>`;
  if (['.mp3', '.wav', '.m4a'].includes(ext)) return `<audio src="${media(p)}" controls></audio>`;
  if (MIME[ext]?.startsWith('image/')) return `<a href="${media(p)}"><img src="${preview(p, 1200)}" loading="lazy" alt="${esc(p)}"></a>`;
  return `<a href="${media(p)}">${esc(p)}</a>`;
}

function lineDiff(curPath, newPath) {
  try {
    const cur = readFileSync(inside(root, curPath), 'utf8').split('\n');
    const nxt = readFileSync(inside(root, newPath), 'utf8').split('\n');
    const a = new Set(cur), b = new Set(nxt);
    const out = [...cur.filter((l) => !b.has(l)).map((l) => `<del>- ${esc(l)}</del>`), ...nxt.filter((l) => !a.has(l)).map((l) => `<ins>+ ${esc(l)}</ins>`)];
    return out.length ? `<pre class="diff">${out.join('\n')}</pre>` : '';
  } catch {
    return '';
  }
}

function details(r) {
  const s = r.subject ?? {};
  const parts = [];
  if (r.kind === 'budget') parts.push(`<p class="big">$${Number(r.amount_usd).toFixed(2)}</p>`);
  if (r.kind === 'config') {
    parts.push(`<ul>${(s.changes ?? []).map((c) => `<li><code>${esc(c)}</code></li>`).join('')}</ul>`);
    if (r.state === 'pending') parts.push(lineDiff(s.file, s.proposed));
  }
  if (r.kind === 'asset') parts.push(`<div class="grid">${(s.files ?? []).map((f) => mediaTag(f.path)).join('')}</div>`);
  if (r.kind === 'spec' && s.spec) {
    const sp = s.spec;
    parts.push(`<p>${esc(sp.purpose ?? '')}</p><p>${esc(sp.duration_s)} s · model ${esc(s.model ?? sp.strategy?.model ?? '?')} · up to ${esc(s.max_attempts)} take(s) · at most $${Number(s.budget_usd ?? 0).toFixed(2)}${s.estimate_per_take_usd ? ` · about $${Number(s.estimate_per_take_usd).toFixed(2)} per take` : ''}</p>`);
    if (sp.actions?.length) parts.push(`<p><b>Action</b></p><ol>${sp.actions.map((a) => `<li>${esc(typeof a === 'string' ? a : a.description ?? JSON.stringify(a))}</li>`).join('')}</ol>`);
    if (sp.acceptance?.length) parts.push(`<p><b>Accept when</b></p><ul>${sp.acceptance.map((a) => `<li>${esc(typeof a === 'string' ? a : a.criterion ?? JSON.stringify(a))}</li>`).join('')}</ul>`);
    const pdir = prod(root, 'scenes', s.shot.split('-')[0], 'shots', s.shot.split('-')[1], 'prompts');
    const pfile = existsSync(pdir) ? readdirSync(pdir).filter((f) => /^t\d{3}\.md$/.test(f)).sort().at(-1) : null;
    if (pfile) parts.push(`<p><b>Video prompt</b> (${esc(pfile)})</p><pre class="diff" style="white-space:pre-wrap">${esc(readFileSync(join(pdir, pfile), 'utf8'))}</pre>`);
    const frames = [...(sp.keyframes ?? []), ...(sp.references ?? [])];
    if (frames.length) parts.push(`<div class="grid">${frames.map((k) => `<figure>${mediaTag(k.path)}<figcaption>${esc(k.role)}</figcaption></figure>`).join('')}</div>`);
  }
  if (r.kind === 'take') {
    parts.push(`<div class="grid">${(s.media ?? []).map((m) => mediaTag(m.path)).join('')}</div>`);
    try {
      const rv = readYamlFile(inside(root, s.review));
      parts.push(`<p><b>Continuity: ${esc(rv.recommendation)}</b> (confidence ${esc(rv.confidence)}, ${esc(s.blocking_findings)} blocking)</p><p>${esc(rv.summary)}</p>`);
    } catch {
      /* review not readable */
    }
  }
  if (r.kind === 'timeline') parts.push(`<p>${esc((s.clips ?? []).length)} clip(s)</p>`);
  return parts.join('');
}

function form(action, fields, label, cls, withNote, noteRequired) {
  const hidden = Object.entries(fields).map(([k, v]) => `<input type="hidden" name="${k}" value="${esc(v)}">`).join('');
  const note = withNote ? `<textarea name="note" rows="2" placeholder="${noteRequired ? 'Why? (required)' : 'Note (optional)'}" ${noteRequired ? 'required' : ''}></textarea>` : '';
  return `<form method="post" action="/act">${hidden}<input type="hidden" name="action" value="${action}">${note}<button class="${cls}">${label}</button></form>`;
}

function actions(fields, { approve = 'Approve', canDecide = true } = {}) {
  return `<details class="act"><summary>Decide</summary>
    ${canDecide ? form(fields.asset ? 'canonical' : 'approve', fields, approve, 'ok', true, false) : ''}
    ${canDecide && !fields.asset ? form('deny', fields, 'Deny', 'no', true, true) : ''}
    ${form('feedback', fields, 'Send feedback only', 'fb', true, true)}
  </details>`;
}

// The work list: pending requests first, then candidate designs nobody has asked about yet.
function inbox() {
  const reqs = listRequests(root);
  const pending = reqs.filter((r) => r.state === 'pending');
  const decided = reqs.filter((r) => r.state !== 'pending').slice(-10).reverse();
  const prodYaml = readYamlFile(prod(root, 'production.yaml'));
  const cat = loadCatalog(root).doc.assets;
  const pendingAssets = new Set(pending.filter((r) => r.kind === 'asset').map((r) => r.subject.asset));
  const candidates = Object.entries(cat).flatMap(([id, a]) => {
    const v = [...a.versions].reverse().find((x) => x.status === 'candidate');
    return v && !pendingAssets.has(id) ? [{ id, a, v }] : [];
  });
  return { reqs, pending, decided, prodYaml, cat, candidates };
}

function thumb(r) {
  const s = r.subject ?? {};
  const p = r.kind === 'asset' ? s.files?.[0]?.path : r.kind === 'take' ? null : r.kind === 'spec' ? s.spec?.keyframes?.[0]?.path : null;
  if (p && MIME[extname(p).toLowerCase()]?.startsWith('image/')) return `<img class="thumb" src="${preview(p, 160)}" loading="lazy" alt="">`;
  return `<span class="thumb icon">${{ budget: '$', config: '⚙', spec: '🎬', take: '▶', timeline: '🎞', asset: '🖼' }[r.kind] ?? '•'}</span>`;
}

const row = (href, img, title, sub) => `<a class="row" href="${href}">${img}<span><b>${esc(title)}</b><br><small>${esc(sub)}</small></span><span class="chev">›</span></a>`;

// Generated takes (newest first), with their latest continuity review, for browsing clips.
function allTakes() {
  return listTakes(root).flatMap((dir) => {
    let t;
    try {
      t = loadTake(root, dir);
    } catch {
      return [];
    }
    if (t.target?.kind !== 'shot' || !(t.outputs ?? []).length) return [];
    const shotDir = prod(root, t.target.dir);
    const rdir = join(shotDir, 'reviews');
    const rfile = existsSync(rdir) ? readdirSync(rdir).filter((f) => new RegExp(`^${t.id}-r\\d+\\.yaml$`).test(f)).sort().at(-1) : null;
    let review = null;
    try {
      if (rfile) review = readYamlFile(join(rdir, rfile));
    } catch {
      /* unreadable review */
    }
    const sheet = `${t.target.dir}/reviews/evidence/${t.id}/contact-sheet.png`;
    return [{ t, review, sheet: existsSync(prod(root, sheet)) ? sheet : null }];
  }).sort((a, b) => (a.t.created_at < b.t.created_at ? 1 : -1));
}

function takePage(shot, id) {
  const { prodYaml } = inbox();
  const x = allTakes().find(({ t }) => t.target.shot === shot && t.id === id);
  if (!x) return null;
  const { t, review, sheet } = x;
  const rv = review ? `<p><b>Continuity: ${esc(review.recommendation)}</b> (confidence ${esc(review.confidence)})</p><p>${esc(review.summary)}</p>
${(review.findings ?? []).length ? `<ul>${review.findings.map((f) => `<li><b>${esc(f.severity)}</b> ${esc(f.description ?? f.finding ?? f.summary ?? JSON.stringify(f))}</li>`).join('')}</ul>` : ''}` : '<p class="meta">No continuity review yet.</p>';
  return shell(prodYaml, null, `<p><a href="/">‹ All items</a></p><div class="card"><h3>${esc(shot)} · ${esc(t.id)} · ${esc(t.status)}</h3>
<p class="meta">${esc(t.model)} · spec v${esc(t.spec_version)} · attempt ${esc(t.attempt)} · ${t.cost?.usd != null ? `$${Number(t.cost.usd).toFixed(2)}` : `est. $${Number(t.estimate_usd ?? 0).toFixed(2)}`} · ${esc(t.created_at)}</p>
${t.outputs.map((o) => mediaTag(o.path)).join('')}
${t.decision?.reason ? `<p class="meta">Decision: ${esc(t.decision.state)}, ${esc(t.decision.reason)}</p>` : ''}
${rv}${sheet ? `<p><b>Contact sheet</b></p>${mediaTag(sheet)}` : ''}
<details><summary>Prompt</summary><pre class="diff" style="white-space:pre-wrap">${esc(t.request?.prompt ?? '')}</pre></details>
${actions({ take: `${shot}-${t.id}` }, { canDecide: false })}</div>`);
}

function listPage(flash) {
  const { pending, decided, prodYaml, candidates } = inbox();
  const takes = allTakes();
  const fb = existsSync(FEEDBACK) ? readdirSync(FEEDBACK).filter((f) => f.endsWith('.md')).sort().reverse().slice(0, 5) : [];
  return shell(prodYaml, flash, `
<h2>Waiting for you (${pending.length})</h2>
<div class="card list">${row('/lines', '<span class="thumb icon">🎙</span>', 'Record dialogue lines', 'Your voice for each spoken line (D-0017)')}</div>
${pending.length ? `<div class="card list">${pending.map((r) => row(`/r/${r.id}`, thumb(r), r.summary, `${r.id} · ${r.kind}`)).join('')}</div>` : '<div class="card">Nothing pending.</div>'}
${candidates.length ? `<h2>Candidate designs (${candidates.length})</h2><div class="card list">${candidates.map(({ id, a, v }) => row(`/a/${id}`,
    `<img class="thumb" src="${preview(v.files[0].path, 160)}" loading="lazy" alt="">`, a.name, `${id} v${v.version} · ${a.type}`)).join('')}</div>` : ''}
${takes.length ? `<h2>Takes (${takes.length})</h2><div class="card list">${takes.map(({ t, review, sheet }) => row(`/t/${t.target.shot}/${t.id}`,
    sheet ? `<img class="thumb" src="${preview(sheet, 160)}" loading="lazy" alt="">` : '<span class="thumb icon">▶</span>',
    `${t.target.shot} ${t.id} · ${t.status}`, `${t.model}${t.cost?.usd != null ? ` · $${Number(t.cost.usd).toFixed(2)}` : ''}${review ? ` · review: ${review.recommendation}` : ''}`)).join('')}</div>` : ''}
${fb.length ? `<h2>Your recent feedback</h2><div class="card"><ul>${fb.map((f) => `<li><a href="${media(`feedback/${f}`)}">${esc(f)}</a></li>`).join('')}</ul></div>` : ''}
${decided.length ? `<h2>Recently decided</h2><div class="card"><ul>${decided.map((r) => `<li><b class="state-${esc(r.state)}">${esc(r.id)} ${esc(r.state)}</b> ${esc(r.summary.slice(0, 90))}${r.note ? ` · <i>${esc(r.note)}</i>` : ''}</li>`).join('')}</ul></div>` : ''}`);
}

function requestPage(id) {
  const { reqs, prodYaml } = inbox();
  const r = reqs.find((x) => x.id === id);
  if (!r) return null;
  const decide = r.state !== 'pending'
    ? `<p class="state-${esc(r.state)}"><b>${esc(r.state)}</b> by ${esc(r.decided_by)} ${esc(r.decided_at)}${r.note ? ` · ${esc(r.note)}` : ''}</p>`
    : prodYaml.approvals?.allow_flag ? actions({ id: r.id }) : '<p class="meta">approvals.allow_flag is off: approve this one in a terminal.</p>';
  return shell(prodYaml, null, `<p><a href="/">‹ All items</a></p><div class="card"><h3>${esc(r.id)} · ${esc(r.kind)}</h3><p>${esc(r.summary)}</p>
<p class="meta">Why: ${esc(r.reason)}</p>${details(r)}${decide}</div>`);
}

function assetPage(id) {
  const { cat, prodYaml } = inbox();
  const a = cat[id];
  if (!a) return null;
  const v = [...a.versions].reverse().find((x) => x.status === 'candidate') ?? a.versions.at(-1);
  return shell(prodYaml, null, `<p><a href="/">‹ All items</a></p><div class="card"><h3>${esc(a.name)}</h3>
<p class="meta">${esc(id)} v${v.version} · ${esc(a.type)} · ${esc(v.status)}</p><p>${esc(a.description)}</p>
<div class="grid big">${v.files.map((f) => `<figure>${mediaTag(f.path)}<figcaption>${esc(f.role)}</figcaption></figure>`).join('')}</div>
${v.status === 'candidate' ? actions({ asset: id, version: v.version }, { approve: 'Make canonical' }) : ''}</div>`);
}

// Dialogue recording (D-0017): the owner records each line on the phone; files land in
// production/audio/dialogue/recordings/ (git-ignored media). The newest take of a line is used.
const LINES = prod(root, 'audio', 'dialogue', 'lines.yaml');
const REC = prod(root, 'audio', 'dialogue', 'recordings');
const AUDIO_EXT = { 'audio/mp4': 'm4a', 'audio/x-m4a': 'm4a', 'audio/aac': 'm4a', 'audio/webm': 'webm', 'audio/ogg': 'ogg', 'audio/mpeg': 'mp3', 'audio/wav': 'wav', 'audio/x-wav': 'wav', 'video/mp4': 'm4a', 'video/webm': 'webm' };
const recordingsFor = (id) => (existsSync(REC) ? readdirSync(REC).filter((f) => f.startsWith(`${id}-`)).sort().reverse() : []);

function linesPage(flash) {
  const { prodYaml } = inbox();
  const lines = existsSync(LINES) ? readYamlFile(LINES).lines ?? [] : [];
  const audio = (f) => `<audio src="${media(`audio/dialogue/recordings/${f}`)}" controls preload="none" style="width:100%"></audio>`;
  return shell(prodYaml, flash, `<p><a href="/">‹ All items</a></p>
<p class="meta">Tap Record, say the line, tap Stop. It uploads by itself. Record as many takes as you like: the newest is used. Or attach a file you recorded elsewhere.</p>
${lines.map((l) => {
    const recs = recordingsFor(l.id);
    return `<div class="card"><h3>${esc(l.character)} · ${esc(l.shot)}</h3><p class="big" style="font-size:20px">“${esc(l.text)}”</p>
<p class="meta">${esc(l.delivery ?? '')}</p>
<button class="ok rec" data-line="${esc(l.id)}">● Record</button>
<label class="meta" style="display:block;margin-top:8px">or attach a file <input type="file" accept="audio/*" data-line="${esc(l.id)}" class="file"></label>
${recs.length ? `<p class="meta">Newest take (${recs.length} total):</p>${audio(recs[0])}${recs.length > 1 ? `<details><summary class="meta">Older takes</summary>${recs.slice(1).map(audio).join('')}</details>` : ''}` : '<p class="meta">Not recorded yet.</p>'}
</div>`;
  }).join('')}
<script>
const up = async (line, blob) => {
  const r = await fetch('/upload?line=' + encodeURIComponent(line), { method: 'POST', headers: { 'Content-Type': blob.type || 'application/octet-stream' }, body: blob });
  location.href = '/lines?ok=' + (r.ok ? 1 : 0) + '&msg=' + encodeURIComponent(await r.text());
};
let rec = null, chunks = [], btn = null;
document.querySelectorAll('.rec').forEach((b) => b.onclick = async () => {
  if (rec && rec.state === 'recording') { rec.stop(); return; }
  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
    chunks = []; btn = b; rec = new MediaRecorder(stream);
    rec.ondataavailable = (e) => chunks.push(e.data);
    rec.onstop = () => { stream.getTracks().forEach((t) => t.stop()); b.textContent = 'Uploading…'; up(b.dataset.line, new Blob(chunks, { type: rec.mimeType })); };
    rec.start(); b.textContent = '■ Stop'; b.className = 'no rec';
  } catch (e) { alert('Microphone not available: ' + e.message); }
});
document.querySelectorAll('.file').forEach((i) => i.onchange = () => i.files[0] && up(i.dataset.line, i.files[0]));
</script>`);
}

function shell(prodYaml, flash, body) {
  return `<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(prodYaml.title)} review desk</title><style>
body{font:16px/1.4 -apple-system,system-ui,sans-serif;margin:0;background:#f4efe6;color:#2b2522}
header{background:#6b4a32;color:#fff;padding:12px 16px;position:sticky;top:0;z-index:1}
header h1{font-size:18px;margin:0} header p{margin:2px 0 0;font-size:13px;opacity:.85}
main{padding:12px;max-width:900px;margin:auto} h2{font-size:15px;text-transform:uppercase;letter-spacing:.05em;color:#6b4a32;margin:20px 4px 8px}
.card{background:#fff;border-radius:12px;padding:12px 14px;margin:0 0 12px;box-shadow:0 1px 3px #0002}
.card h3{margin:0 0 4px;font-size:16px} .meta{font-size:12px;color:#7a6f68} .big{font-size:28px;font-weight:600;margin:4px 0}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(140px,1fr));gap:8px;margin:8px 0}
.grid img,.grid video{width:100%;border-radius:8px;display:block} figure{margin:0} figcaption{font-size:12px;color:#7a6f68}
video{width:100%;border-radius:8px} pre.diff{font-size:12px;overflow-x:auto;background:#faf7f2;padding:8px;border-radius:8px}
del{color:#a33;text-decoration:none} ins{color:#286;text-decoration:none} code{font-size:12px;word-break:break-word}
details.act summary{display:inline-block;background:#c99a3b;color:#fff;padding:8px 16px;border-radius:8px;font-weight:600;cursor:pointer}
form{margin:8px 0} textarea{width:100%;box-sizing:border-box;font:inherit;padding:8px;border-radius:8px;border:1px solid #ccc}
button{font:inherit;font-weight:600;border:0;border-radius:8px;padding:10px 16px;margin-top:4px;color:#fff;width:100%}
.ok{background:#3f6b4a}.no{background:#b5472b}.fb{background:#6b6f86}
.flash{padding:10px 14px;border-radius:10px;margin-bottom:12px;white-space:pre-wrap;font-size:13px}.flash.good{background:#dcefdc}.flash.bad{background:#f6d6cf}
.state-approved{color:#3f6b4a}.state-denied{color:#b5472b} li{margin:2px 0}
.list{padding:0;overflow:hidden} .row{display:flex;align-items:center;gap:12px;padding:10px 12px;border-bottom:1px solid #eee;color:inherit;text-decoration:none}
.row:last-child{border-bottom:0} .row span:nth-child(2){flex:1;min-width:0} .row small{color:#7a6f68}
.thumb{width:56px;height:56px;border-radius:8px;object-fit:cover;flex:none;background:#efe6d6;display:flex;align-items:center;justify-content:center;font-size:24px}
.chev{font-size:24px;color:#c99a3b} .grid.big{grid-template-columns:1fr} a{color:#6b4a32}
</style></head><body><header><h1><a href="/" style="color:#fff;text-decoration:none">${esc(prodYaml.title)} · review desk</a></h1>
<p>mode ${esc(prodYaml.generation?.mode)} · <a style="color:#fff" href="">refresh</a></p></header><main>
${flash ? `<div class="flash ${flash.ok ? 'good' : 'bad'}">${esc(flash.msg)}</div>` : ''}
${body}
</main></body></html>`;
}

// --- actions ----------------------------------------------------------------------------

function writeFeedback(subject, note) {
  mkdirSync(FEEDBACK, { recursive: true });
  const ts = new Date().toISOString().replace(/\.\d+Z$/, 'Z');
  const slug = subject.replace(/[^a-z0-9-]+/gi, '-').toLowerCase();
  const file = join(FEEDBACK, `${ts.replace(/:/g, '')}-${slug}.md`);
  writeFileSync(file, `---\nsubject: ${subject}\nfrom: owner (review desk)\nat: ${ts}\nstatus: open\n---\n\n${note.trim()}\n`, { flag: 'wx' });
  return `Feedback saved for ${subject}. The director picks it up next session.`;
}

async function act(f) {
  const note = (f.note ?? '').trim();
  const idOk = /^R-\d{4}$/.test(f.id ?? '');
  const assetOk = /^[a-z0-9]+(-[a-z0-9]+)*$/.test(f.asset ?? '') && /^\d+$/.test(f.version ?? '');
  if (f.action === 'feedback') {
    if (!note) return { ok: false, msg: 'Feedback needs some text.' };
    if (idOk) return { ok: true, msg: writeFeedback(f.id, note) };
    if (assetOk) return { ok: true, msg: writeFeedback(`${f.asset}-v${f.version}`, note) };
    if (/^sc\d{2,3}-sh\d{3}[a-z]?-[tia]\d{3}$/.test(f.take ?? '')) return { ok: true, msg: writeFeedback(f.take, note) };
  }
  if (f.action === 'approve' && idOk) return studio(['approve', f.id, '--yes', '--note', note || 'Approved on the review desk']);
  if (f.action === 'deny' && idOk) {
    if (!note) return { ok: false, msg: 'Say why when you deny, so the studio can fix it.' };
    return studio(['deny', f.id, '--yes', '--note', note]);
  }
  if (f.action === 'canonical' && assetOk) {
    const req = await studio(['request', 'asset', f.asset, f.version, '--reason', 'Owner chose it on the review desk']);
    const id = /R-\d{4}/.exec(req.out)?.[0];
    if (!req.ok || !id) return req;
    const res = await studio(['approve', id, '--yes', '--note', note || 'Made canonical on the review desk']);
    if (note && res.ok) writeFeedback(`${f.asset}-v${f.version}`, note);
    return res;
  }
  return { ok: false, msg: 'Unknown action.' };
}

// --- server -----------------------------------------------------------------------------

function serveFile(req, res, p) {
  let abs;
  try {
    abs = inside(root, p);
  } catch {
    res.writeHead(400).end('bad path');
    return;
  }
  if (!existsSync(abs) || !statSync(abs).isFile()) return res.writeHead(404).end('not on this machine');
  const type = MIME[extname(abs).toLowerCase()];
  if (!type) return res.writeHead(403).end('not a media file');
  const size = statSync(abs).size;
  const m = /bytes=(\d*)-(\d*)/.exec(req.headers.range ?? '');
  if (m) {
    const start = m[1] ? Number(m[1]) : Math.max(0, size - Number(m[2]));
    const end = m[1] && m[2] ? Math.min(Number(m[2]), size - 1) : size - 1;
    if (start > end || start >= size) return res.writeHead(416, { 'Content-Range': `bytes */${size}` }).end();
    res.writeHead(206, { 'Content-Type': type, 'Content-Range': `bytes ${start}-${end}/${size}`, 'Accept-Ranges': 'bytes', 'Content-Length': end - start + 1 });
    return createReadStream(abs, { start, end }).pipe(res);
  }
  res.writeHead(200, { 'Content-Type': type, 'Content-Length': size, 'Accept-Ranges': 'bytes', 'Cache-Control': 'private, max-age=300' });
  createReadStream(abs).pipe(res);
}

let busy = Promise.resolve();
createServer((req, res) => {
  const url = new URL(req.url, 'http://desk');
  res.setHeader('X-Robots-Tag', 'noindex');
  const html = (fn) => {
    try {
      const out = fn();
      if (out === null) return res.writeHead(404, { 'Content-Type': 'text/plain' }).end('not found');
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' }).end(out);
    } catch (e) {
      res.writeHead(500, { 'Content-Type': 'text/plain' }).end(`review desk error: ${e.message}`);
    }
  };
  if (req.method === 'GET' && url.pathname === '/') {
    const flash = url.searchParams.get('msg') ? { ok: url.searchParams.get('ok') === '1', msg: url.searchParams.get('msg') } : null;
    return html(() => listPage(flash));
  }
  let m;
  if (req.method === 'GET' && (m = /^\/r\/(R-\d{4})$/.exec(url.pathname))) return html(() => requestPage(m[1]));
  if (req.method === 'GET' && (m = /^\/a\/([a-z0-9-]+)$/.exec(url.pathname))) return html(() => assetPage(m[1]));
  if (req.method === 'GET' && url.pathname === '/lines') {
    const flash = url.searchParams.get('msg') ? { ok: url.searchParams.get('ok') === '1', msg: url.searchParams.get('msg') } : null;
    return html(() => linesPage(flash));
  }
  if (req.method === 'POST' && url.pathname === '/upload') {
    const id = url.searchParams.get('line') ?? '';
    const lines = existsSync(LINES) ? readYamlFile(LINES).lines ?? [] : [];
    const type = String(req.headers['content-type'] ?? '').split(';')[0].trim();
    const ext = AUDIO_EXT[type];
    if (!lines.some((l) => l.id === id)) return res.writeHead(400).end('Unknown line.');
    if (!ext) return res.writeHead(415).end(`Unsupported audio type: ${type || 'none'}`);
    const parts = [];
    let size = 0;
    req.on('data', (c) => {
      size += c.length;
      if (size > 50 * 1024 * 1024) req.destroy();
      else parts.push(c);
    });
    req.on('end', () => {
      mkdirSync(REC, { recursive: true });
      const ts = new Date().toISOString().replace(/[-:]/g, '').replace(/\.\d+Z$/, 'Z');
      const file = join(REC, `${id}-${ts}.${ext}`);
      writeFileSync(file, Buffer.concat(parts), { flag: 'wx' });
      res.writeHead(200, { 'Content-Type': 'text/plain' }).end(`Saved ${id} (${(size / 1024).toFixed(0)} KB).`);
    });
    return;
  }
  if (req.method === 'GET' && (m = /^\/t\/(sc\d{2,3}-sh\d{3}[a-z]?)\/([tia]\d{3})$/.exec(url.pathname))) return html(() => takePage(m[1], m[2]));
  if (req.method === 'GET' && url.pathname === '/media') return serveFile(req, res, url.searchParams.get('p') ?? '');
  if (req.method === 'GET' && url.pathname === '/img') {
    const p = url.searchParams.get('p') ?? '';
    const w = url.searchParams.get('w') === '160' ? 160 : 1200;
    if (!MIME[extname(p).toLowerCase()]?.startsWith('image/')) return res.writeHead(400).end('not an image');
    makePreview(p, w).then(
      (file) => {
        res.writeHead(200, { 'Content-Type': 'image/jpeg', 'Cache-Control': 'private, max-age=86400' });
        createReadStream(file).pipe(res);
      },
      () => serveFile(req, res, p),
    );
    return;
  }
  if (req.method === 'POST' && url.pathname === '/act') {
    let body = '';
    req.on('data', (c) => {
      body += c;
      if (body.length > 20000) req.destroy();
    });
    req.on('end', () => {
      const f = Object.fromEntries(new URLSearchParams(body));
      busy = busy.then(async () => {
        let r;
        try {
          r = await act(f);
        } catch (e) {
          r = { ok: false, msg: e.message };
        }
        res.writeHead(303, { Location: `/?ok=${r.ok ? 1 : 0}&msg=${encodeURIComponent(r.out ?? r.msg)}` }).end();
      });
    });
    return;
  }
  res.writeHead(404).end('not found');
}).listen(PORT, '127.0.0.1', () => console.log(`review desk on http://127.0.0.1:${PORT}`));
