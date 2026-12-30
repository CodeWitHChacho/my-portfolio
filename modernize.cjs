// Run inside your portfolio folder:  node modernize.cjs
const fs = require('fs');
const path = require('path');
const isOld = (f) => fs.existsSync(f) && fs.readFileSync(f, 'utf8').includes('id="bg-canvas"');

// 1. Find your original page (in this folder, or in the backup the last script made)
const backups = fs.readdirSync('.').filter((d) => /^backup-\d/.test(d)).sort();
const source = isOld('index.html') ? 'index.html'
  : backups.map((d) => path.join(d, 'index.html')).find(isOld);
if (!source) throw new Error('Original index.html not found. Run this in your portfolio folder.');
let html = fs.readFileSync(source, 'utf8');
if (html.includes('class="node-wrap"')) { console.log('Already applied.'); process.exit(0); }

function swap(re, fn, what) {
  if (!re.test(html)) throw new Error('Could not find ' + what + '. Nothing was changed.');
  html = html.replace(re, fn);
}

// 2. Node map around your photo
swap(/<div class="photo-area reveal">[\s\S]*?<\/div>/, (photo) => `<div class="node-wrap">
        <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
          <path d="M50 50 L12 14 M50 50 L90 46 M50 50 L18 88"/>
        </svg>
        ${photo}
        <a class="node n1 magnetic" href="#p-amazons">Amazons Network</a>
        <a class="node n2 magnetic" href="#p-bizz">BizzNext</a>
        <a class="node n3 magnetic" href="#p-kwetu">Kwetu Market</a>
      </div>`, 'the photo');

// 3. Projects: your card style, three new ones first
const card = (id, title, tag, desc, url) => `
      <div class="card project-card reveal"${id ? ` id="${id}"` : ''}>
        <h4>${title}</h4>
        <p class="eyebrow">${tag}</p>
        <p class="project-desc">${desc}</p>${url ? `
        <a class="visit" href="${url}" target="_blank" rel="noopener">Visit site</a>` : ''}
      </div>`;
const fresh = card('p-amazons', 'Amazons Network Website & CMS', 'React | Laravel | Vue | PostgreSQL',
    'The official website of a fibre internet provider, run from a custom CMS with live preview, version history, installation request tracking and a blog.', 'https://amazonsnetwork.co.ke')
  + card('p-bizz', 'BizzNext', 'NestJS | Vue | PostGIS | M-Pesa',
    'Find shops, salons and services nearby, see what they posted today, and call or WhatsApp them in one tap.', 'https://bizznext.nimo.co.ke')
  + card('p-kwetu', 'Kwetu Market', 'Laravel | Vue | PostgreSQL',
    'Connects smallholder farms to household kitchens, with ordering, courier delivery and stock traced to each batch.', 'https://kwetu-market.nimo.co.ke');
swap(/(<section id="projects"[\s\S]*?<div class="projects-grid">)/, (m) => m + fresh, 'the projects grid');

// 4. Current role
swap(/<div class="timeline-title">Front End Developer<\/div>[\s\S]*?<\/ul>/, () => `<div class="timeline-title">Full-Stack Developer</div>
        <div class="timeline-meta">Amazons Network | 05/2026 — Present</div>
        <div class="timeline-desc">
          <ul>
            <li>Build and maintain the company website and the CMS that runs it.</li>
            <li>Turned website installation enquiries into a tracked workflow, from request to installation team.</li>
            <li>Give staff control of website content, with live preview and version history, without needing a developer.</li>
          </ul>`, 'your current role');

// 5. Small gaps: missing skills and the GitHub link
swap(/<span class="pill">PHP<\/span>/, (m) => m + '\n          <span class="pill">NestJS</span>\n          <span class="pill">PostgreSQL</span>\n          <span class="pill">Go</span>', 'the backend skills');
html = html.replace('href="https://github.com"', 'href="https://github.com/churchil"');

// 6. Spacing fixes and node styles, added after your own CSS
swap(/<\/head>/, () => `<style>
section { padding: 36px 0; scroll-margin-top: 70px; }
.hero-grid { min-height: 0; padding-top: 90px; }
.projects-grid { grid-template-columns: repeat(6, 1fr); }
.project-card { grid-column: span 3; display: flex; flex-direction: column; align-items: flex-start; }
.project-card:nth-child(-n+3) { grid-column: span 2; }
.visit { margin-top: auto; padding-top: 12px; color: var(--accent); font-size: 13px; font-weight: 700; }
.node-wrap { position: relative; width: 100%; max-width: 420px; margin: 0 auto; padding: 40px 50px; }
.node-wrap > svg { position: absolute; inset: 0; width: 100%; height: 100%; }
.node-wrap path { stroke: var(--accent); stroke-width: 1.5; fill: none; stroke-dasharray: 5 7; vector-effect: non-scaling-stroke; animation: flow 1.2s linear infinite; }
@keyframes flow { to { stroke-dashoffset: -24; } }
.node { position: absolute; z-index: 3; display: flex; align-items: center; gap: 8px; padding: 8px 14px; border-radius: 100px; background: var(--bg); border: 1px solid var(--accent); color: var(--text); font-size: 12px; font-weight: 600; text-decoration: none; box-shadow: 0 0 24px var(--accent-soft); white-space: nowrap; }
.node::before { content: ''; width: 8px; height: 8px; border-radius: 50%; background: var(--accent); }
.n1 { left: 0; top: 8%; } .n2 { right: 0; top: 44%; } .n3 { left: 2%; bottom: 7%; }
@media (max-width: 860px) { .project-card, .project-card:nth-child(-n+3) { grid-column: span 6; } }
@media (prefers-reduced-motion: reduce) { .node-wrap path { animation: none; } }
</style>
</head>`, 'the page head');

// 7. Undo the rebuild (moved aside, not deleted), then save
if (source !== 'index.html') {
  fs.mkdirSync('unused-rebuild', { recursive: true });
  for (const f of ['index.html', 'src', 'public', 'package.json', 'package-lock.json', 'vite.config.js'])
    if (fs.existsSync(f)) fs.renameSync(f, path.join('unused-rebuild', f));
  for (const f of ['style.css', 'script.js'])
    if (fs.existsSync(path.join(path.dirname(source), f))) fs.copyFileSync(path.join(path.dirname(source), f), f);
} else {
  fs.copyFileSync('index.html', 'index.before-modernize.html');
}
fs.writeFileSync('index.html', html);
console.log('Done. Open index.html in your browser.');
