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
