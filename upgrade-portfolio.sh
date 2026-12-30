#!/usr/bin/env bash
# Run inside your portfolio folder:  bash upgrade-portfolio.sh
set -euo pipefail
command -v npm >/dev/null || { echo "Install Node.js 20 or newer first."; exit 1; }
[ -f profile.jpg ] || { echo "Run this inside your portfolio folder (profile.jpg not found)."; exit 1; }

BK="backup-$(date +%Y%m%d-%H%M%S)"; mkdir "$BK"
for f in index.html style.css script.js package.json vite.config.js src public; do
  [ -e "$f" ] && mv "$f" "$BK/"
done
mkdir -p src public
cp profile.jpg public/

cat > package.json <<'EOF'
{
  "name": "portfolio", "private": true, "type": "module",
  "scripts": { "dev": "vite", "build": "vite build", "preview": "vite preview" },
  "dependencies": { "vue": "^3.5.0" },
  "devDependencies": { "vite": "^6.0.0", "@vitejs/plugin-vue": "^5.2.0", "tailwindcss": "^4.0.0", "@tailwindcss/vite": "^4.0.0" }
}
EOF

cat > vite.config.js <<'EOF'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwind from '@tailwindcss/vite'
export default defineConfig({ base: './', plugins: [vue(), tailwind()] })
EOF

cat > index.html <<'EOF'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Churchil Walter Okello, full-stack developer</title>
<meta name="description" content="Full-stack developer in Kenya building web platforms with Laravel, Vue and NestJS.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,700&family=Instrument+Sans:wght@400;600&display=swap" rel="stylesheet">
</head>
<body><div id="app"></div><script type="module" src="/src/main.js"></script></body>
</html>
EOF

cat > src/main.js <<'EOF'
import { createApp } from 'vue'
import App from './App.vue'
import './style.css'
createApp(App).mount('#app')
EOF

cat > src/data.js <<'EOF'
// Edit this file to change content.
export const featured = [
  { id: 'amazons', name: 'Amazons Network', url: 'https://amazonsnetwork.co.ke',
    text: 'The official website of a fibre internet provider, run entirely from a custom CMS. Staff edit with live preview and version history, follow installation requests through to the installation team, and publish the blog.',
    stack: ['React', 'Laravel', 'Vue', 'Inertia', 'PostgreSQL'] },
  { id: 'bizznext', name: 'BizzNext', url: 'https://bizznext.nimo.co.ke',
    text: 'Find shops, salons and services nearby in Kenya, see what they posted today, and call or WhatsApp in one tap. Includes M-Pesa subscriptions, live updates and owner analytics.',
    stack: ['NestJS', 'TypeScript', 'Vue', 'PostGIS', 'Redis', 'M-Pesa'] },
  { id: 'kwetu', name: 'Kwetu Market', url: 'https://kwetu-market.nimo.co.ke',
    text: 'Connects smallholder farms to household kitchens, with ordering, courier delivery, role-based administration and stock traced to each batch.',
    stack: ['Laravel', 'Vue', 'Pinia', 'Tailwind', 'PostgreSQL'] },
]
export const more = [
  ['Agent referral system', 'Referrals, agent wallets and automatic payouts for Amazons Network.', 'Go, Vue, PostgreSQL'],
  ['Inventory management system', 'Stock tracking, order processing and reporting for Amazons Network.', 'Laravel'],
  ['Panna Music Company website', 'Product listings and categories for a shop in Eldoret.', 'React'],
  ['Online grocery store', 'Catalogue, cart, checkout and order tracking. University project.', 'E-commerce'],
]
export const experience = [
  ['Full-Stack Developer', 'Amazons Network', 'May 2026 to present', [
    'Build and maintain the company website and the CMS that runs it.',
    'Turned website installation enquiries into a tracked workflow, from request to installation team.',
    'Give staff control of website content, with live preview and version history, without needing a developer.']],
  ['Web Developer Intern', 'Panna Music Centre, Samsung service centre in Eldoret', 'June to September 2025', [
    'Designed and built the company website with a mobile-first layout.',
    'Built a React storefront with category filtering that non-technical staff could manage.']],
  ['ICT Attachment', 'Kenya Airports Authority, Kisumu International Airport', 'June to August 2024', [
    'Provided level I and II support for hardware, software and networks.',
    'Supported flight information displays and the airport operations database.']],
]
export const skills = {
  Frontend: 'Vue, React, Nuxt, TypeScript, JavaScript, Tailwind CSS',
  Backend: 'Laravel, PHP, NestJS, Node.js, Go',
  Data: 'PostgreSQL, PostGIS, MySQL, Redis',
  'Servers and networks': 'Linux, nginx, Docker, AWS, LAN/WAN, VPN',
}
EOF

cat > src/App.vue <<'EOF'
<script setup>
import { ref, watchEffect } from 'vue'
import { featured, more, experience, skills } from './data'

let saved = null
try { saved = localStorage.getItem('theme') } catch {}
const dark = ref(saved ? saved === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches)
watchEffect(() => {
  document.documentElement.classList.toggle('dark', dark.value)
  try { localStorage.setItem('theme', dark.value ? 'dark' : 'light') } catch {}
})
const active = ref(null)
const spots = [[80, 80], [340, 130], [150, 340]]
</script>

<template>
  <header class="wrap nav">
    <strong>Churchil</strong>
    <nav><a href="#work">Work</a><a href="#experience">Experience</a><a href="#contact">Contact</a>
      <button @click="dark = !dark">{{ dark ? 'Light' : 'Dark' }}</button></nav>
  </header>
  <main class="wrap">
    <section class="hero">
      <div>
        <h1>Churchil Walter Okello</h1>
        <p class="lead">Full-stack developer in Kenya. I build web platforms with Laravel, Vue and NestJS, and I understand the networks they run on.</p>
        <p><a class="btn" href="#work">See my work</a> <a class="btn ghost" href="mailto:walterchurchil58@gmail.com">Email me</a></p>
      </div>
      <svg viewBox="0 0 420 420" class="map" aria-label="Map of featured projects">
        <a v-for="(p, i) in featured" :key="p.id" :href="'#' + p.id" :class="{ on: active === i }"
           @mouseenter="active = i" @mouseleave="active = null" @focus="active = i" @blur="active = null">
          <line x1="210" y1="200" :x2="spots[i][0]" :y2="spots[i][1]" />
          <circle :cx="spots[i][0]" :cy="spots[i][1]" r="14" />
          <text :x="spots[i][0]" :y="spots[i][1] + 40">{{ p.name }}</text>
        </a>
        <image href="/profile.jpg" x="145" y="135" width="130" height="130" preserveAspectRatio="xMidYMin slice" style="clip-path: circle(50%)" />
      </svg>
    </section>

    <section id="work">
      <h2>Selected work</h2>
      <article v-for="p in featured" :id="p.id" :key="p.id" class="case">
        <h3>{{ p.name }}</h3>
        <div>
          <p>{{ p.text }}</p>
          <ul class="tags"><li v-for="s in p.stack" :key="s">{{ s }}</li></ul>
          <a class="link" :href="p.url" target="_blank" rel="noopener">Visit {{ p.name }}</a>
        </div>
      </article>
      <ul class="more">
        <li v-for="[n, d, s] in more" :key="n"><h4>{{ n }}</h4><p>{{ d }}</p><small>{{ s }}</small></li>
      </ul>
    </section>

    <section id="experience">
      <h2>Experience</h2>
      <article v-for="[role, org, when, points] in experience" :key="org" class="case">
        <div><h4>{{ role }}</h4><small>{{ when }}</small></div>
        <div><p>{{ org }}</p><ul class="points"><li v-for="x in points" :key="x">{{ x }}</li></ul></div>
      </article>
    </section>

    <section>
      <h2>Skills</h2>
      <dl><template v-for="(v, k) in skills" :key="k"><dt>{{ k }}</dt><dd>{{ v }}</dd></template></dl>
    </section>

    <section>
      <h2>Education</h2>
      <p><b>BSc Information and Communication Technology</b>, Maseno University, 2021 to 2026. Second Class Honours, Upper Division.</p>
      <p>Certificate of Proficiency in Computer Applications, Kenya Institute of Management, 2021.</p>
      <p>Nairobi School, KCSE B+, 2021.</p>
      <p>Languages: English, Kiswahili, Luo, French.</p>
    </section>

    <footer id="contact">
      <h2>Have a project or a role in mind?</h2>
      <a class="btn" href="mailto:walterchurchil58@gmail.com">walterchurchil58@gmail.com</a>
      <p><a href="tel:+254704698679">0704 698 679</a></p>
      <p><a href="https://github.com/churchil" target="_blank" rel="noopener">GitHub</a></p>
    </footer>
  </main>
</template>
EOF

cat > src/style.css <<'EOF'
@import "tailwindcss";
:root { --bg: #f4f6fb; --card: #fff; --ink: #0c1633; --dim: #4a5573; --line: #dbe0ee; --accent: #2b47f0; --on: #fff; color-scheme: light; }
.dark { --bg: #0b1230; --card: #131c42; --ink: #eef1ff; --dim: #a9b2d6; --line: #27325f; --accent: #8ea2ff; --on: #0b1230; color-scheme: dark; }
html { scroll-behavior: smooth; }
body { background: var(--bg); color: var(--ink); font: 1.05rem/1.65 'Instrument Sans', system-ui, sans-serif; }
h1, h2, h3, h4 { font-family: 'Bricolage Grotesque', system-ui, sans-serif; font-weight: 700; line-height: 1.1; }
h1 { font-size: clamp(3rem, 8vw, 5.8rem); letter-spacing: -.035em; }
h2 { font-size: clamp(2rem, 4vw, 3rem); margin-bottom: 2rem; }
h3 { font-size: 2rem; } h4 { font-size: 1.2rem; }
.wrap { max-width: 72rem; margin: auto; padding: 0 1.5rem; }
.nav, .nav nav { display: flex; align-items: center; justify-content: space-between; gap: 1.2rem; flex-wrap: wrap; }
.nav { padding-block: 1.25rem; } button { cursor: pointer; }
section, footer { padding-block: 4.5rem; scroll-margin-top: 1rem; }
.hero { display: grid; gap: 2rem; align-items: center; min-height: 80vh; }
.lead { font-size: 1.3rem; color: var(--dim); max-width: 32rem; margin-block: 1.5rem; }
.btn { display: inline-block; background: var(--accent); color: var(--on); padding: .8rem 1.4rem; border-radius: 99px; font-weight: 600; margin: 0 .5rem .5rem 0; }
.ghost { background: none; color: var(--ink); border: 1px solid var(--line); }
.map { width: 100%; max-width: 30rem; margin: auto; overflow: visible; }
.map line { stroke: var(--line); stroke-width: 2; }
.map circle { fill: var(--card); stroke: var(--accent); stroke-width: 4; }
.map text { fill: var(--ink); text-anchor: middle; font-weight: 600; font-size: 17px; }
.map .on line { stroke: var(--accent); stroke-dasharray: 6 8; animation: flow 1s linear infinite; }
.map .on circle { fill: var(--accent); }
@keyframes flow { to { stroke-dashoffset: 28; } }
.case { display: grid; gap: 1rem; padding-block: 2.5rem; border-top: 1px solid var(--line); scroll-margin-top: 1rem; }
.tags { display: flex; flex-wrap: wrap; gap: .5rem; margin-block: 1rem; }
.tags li { border: 1px solid var(--line); border-radius: 99px; padding: .15rem .8rem; font-size: .85rem; }
.link { color: var(--accent); font-weight: 600; text-decoration: underline; }
.more { display: grid; gap: 1rem; grid-template-columns: repeat(auto-fit, minmax(15rem, 1fr)); margin-top: 2rem; }
.more li { background: var(--card); border-radius: 1rem; padding: 1.5rem; }
small, dd, .more p, .points { color: var(--dim); }
.points { list-style: disc; padding-left: 1.2rem; }
dt { font-weight: 600; margin-top: 1rem; }
@media (min-width: 52rem) { .hero { grid-template-columns: 1.15fr 1fr; } .case { grid-template-columns: 1fr 2fr; } }
@media (prefers-reduced-motion: reduce) { html { scroll-behavior: auto; } .map .on line { animation: none; } }
EOF

npm install
npm run build
echo "Done. Old files are in $BK. Preview with: npm run dev"
