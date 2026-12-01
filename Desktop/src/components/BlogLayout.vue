<template>
  <!-- Splash Screen: Terminal-frame dmesg boot -->
  <Transition name="splash-fade">
    <div v-if="showSplash" class="boot-splash">
      <div class="decor-prompt">❯ _</div>
      <div class="decor-terminal">BetaStudio2 小栈
---
node v22.14.0
vue 3.5.40</div>
      <div class="splash-terminal">
        <div class="splash-header">
          <span class="splash-title">BetaStudio2 小栈 — Boot Sequence</span>
          <span class="splash-subtitle">{{ statusText }}</span>
        </div>
        <div class="splash-body" ref="viewportRef">
          <div v-for="(entry, i) in log" :key="i" class="boot-line" :class="entry.type">
            <span class="boot-msg">{{ entry.text }}</span>
          </div>
          <div v-if="!bootDone" class="boot-line typing">
            <span class="boot-msg">{{ typingText }}<span class="cursor">▊</span></span>
          </div>
        </div>
        <div class="boot-progress-track">
          <div class="boot-progress" :style="{ width: pct + '%' }"></div>
        </div>
      </div>
    </div>
  </Transition>

  <div class="blog-app ak-scope ak-theme" :data-theme="theme">
    <header class="site-header">
      <div class="header-bar">
        <router-link to="/blog/" class="brand">
          <span class="brand-mark">
            <svg viewBox="0 0 32 32" width="22" height="22" fill="none" aria-hidden="true">
              <path d="M16 2.5 29.5 16 16 29.5 2.5 16Z" stroke="currentColor" stroke-width="1.4"/>
              <path d="M16 9 23 16l-7 7-7-7Z" fill="currentColor" opacity=".18"/>
              <path d="M16 13.2 18.8 16 16 18.8 13.2 16Z" fill="currentColor"/>
            </svg>
          </span>
          <span class="brand-copy">
            <span class="brand-name">BetaStudio2</span>
            <span class="brand-sub">PRIVATE ARCHIVE · 小栈</span>
          </span>
        </router-link>

        <nav class="header-nav" aria-label="Primary">
          <router-link
            to="/blog/"
            class="nav-tab"
            :class="{ 'is-active': route.name === 'blog-home' }"
          >
            <span class="nav-cn">{{ $t('blog.home') }}</span>
            <span class="nav-en">HOME</span>
          </router-link>
          <button class="nav-tab" type="button" @click="scrollToCategories">
            <span class="nav-cn">{{ $t('blog.navCategories') }}</span>
            <span class="nav-en">ARCHIVE</span>
          </button>
          <button class="nav-tab" type="button" @click="scrollToAbout">
            <span class="nav-cn">{{ $t('blog.navAbout') }}</span>
            <span class="nav-en">PROFILE</span>
          </button>
        </nav>

        <div class="header-actions">
          <button class="header-search" type="button" :aria-label="$t('blog.commandSearch')" @click="openPalette">
            <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.6-3.6"/></svg>
            <span class="search-label">{{ $t('blog.searchShort') }}</span>
            <kbd>Ctrl K</kbd>
          </button>

          <button
            class="icon-btn"
            type="button"
            :class="{ 'is-active': theme === 'light' }"
            :title="theme === 'dark' ? $t('blog.themeLight') : $t('blog.themeDark')"
            :aria-label="theme === 'dark' ? $t('blog.themeLight') : $t('blog.themeDark')"
            @click="toggleTheme"
          >
            <svg v-if="theme === 'dark'" viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true">
              <circle cx="12" cy="12" r="4.2"/><path d="M12 2.5v2M12 19.5v2M4.2 4.2l1.4 1.4M18.4 18.4l1.4 1.4M2.5 12h2M19.5 12h2M4.2 19.8l1.4-1.4M18.4 5.6l1.4-1.4"/>
            </svg>
            <svg v-else viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true">
              <path d="M20.2 15.6A8.2 8.2 0 0 1 8.4 3.8 8.5 8.5 0 1 0 20.2 15.6Z"/>
            </svg>
          </button>

          <a class="icon-btn github-btn" href="https://github.com/BetaStudio2" target="_blank" rel="noopener" aria-label="GitHub">
            <svg viewBox="0 0 24 24" width="17" height="17" fill="currentColor" aria-hidden="true"><path d="M12 .3a12 12 0 0 0-3.79 23.4c.6.11.82-.26.82-.58v-2.23c-3.34.73-4.04-1.61-4.04-1.61-.54-1.39-1.33-1.76-1.33-1.76-1.09-.75.08-.73.08-.73 1.2.08 1.84 1.24 1.84 1.24 1.07 1.83 2.81 1.3 3.5.99.1-.78.42-1.31.76-1.61-2.67-.3-5.47-1.34-5.47-5.96 0-1.32.47-2.39 1.24-3.23-.13-.3-.54-1.53.12-3.18 0 0 1.01-.32 3.3 1.23a11.5 11.5 0 0 1 6 0c2.29-1.55 3.3-1.23 3.3-1.23.66 1.65.25 2.88.12 3.18.77.84 1.23 1.91 1.23 3.23 0 4.63-2.8 5.65-5.48 5.95.43.37.81 1.1.81 2.22v3.29c0 .32.22.7.83.58A12 12 0 0 0 12 .3Z"/></svg>
          </a>

          <button class="icon-btn menu-btn" type="button" :aria-label="$t('blog.openMenu')" @click="drawerOpen = true">
            <svg viewBox="0 0 24 24" width="19" height="19" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h10"/></svg>
          </button>
        </div>
      </div>

      <div class="header-status">
        <div class="header-status-inner">
          <div class="status-left">
            <span class="status-item"><i class="status-led"></i>{{ $t('blog.statusOnline') }}</span>
            <span class="status-sep"></span>
            <span class="status-item">ARCHIVE / B2</span>
            <span class="status-sep"></span>
            <span class="status-item">VUE 3.5 · VITE</span>
          </div>
          <span class="status-mid">{{ $t('blog.statusMid') }}</span>
          <div class="status-right">
            <span class="status-item">{{ clock }}</span>
            <span class="status-sep"></span>
            <span class="status-item"><i class="status-led is-cyan"></i>LOCAL</span>
          </div>
        </div>
      </div>

      <div class="header-progress"><div class="header-progress-bar" ref="progressBarRef"></div></div>
    </header>

    <main class="blog-main">
      <router-view v-slot="{ Component }">
        <Transition name="page-fade" mode="out-in">
          <component :is="Component" />
        </Transition>
      </router-view>
    </main>

    <Transition name="float-fade">
      <button v-if="showBackTop" class="fab-top" type="button" :aria-label="$t('blog.backToTop')" @click="scrollToTop">
        <svg viewBox="0 0 24 24" width="19" height="19" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 19V5M5 12l7-7 7 7"/></svg>
      </button>
    </Transition>

    <footer class="site-footer">
      <div class="footer-inner">
        <div class="footer-grid">
          <div class="footer-brand-block">
            <router-link to="/blog/" class="footer-brand">
              <span class="brand-mark">
                <svg viewBox="0 0 32 32" width="20" height="20" fill="none" aria-hidden="true">
                  <path d="M16 2.5 29.5 16 16 29.5 2.5 16Z" stroke="currentColor" stroke-width="1.4"/>
                  <path d="M16 9 23 16l-7 7-7-7Z" fill="currentColor" opacity=".18"/>
                  <path d="M16 13.2 18.8 16 16 18.8 13.2 16Z" fill="currentColor"/>
                </svg>
              </span>
              <span class="brand-copy">
                <span class="brand-name">BetaStudio2</span>
                <span class="brand-sub">PRIVATE ARCHIVE · 小栈</span>
              </span>
            </router-link>
            <p class="footer-tagline">{{ $t('blog.footerTagline') }}</p>
            <span class="footer-code"><i></i>EST. 2024 / RHODES ARCHIVE</span>
          </div>

          <div class="footer-col">
            <h4>{{ $t('blog.footerNav') }}</h4>
            <router-link to="/blog/">{{ $t('blog.home') }}</router-link>
            <a href="#" @click.prevent="scrollToCategories">{{ $t('blog.navCategories') }}</a>
            <a href="#" @click.prevent="scrollToAbout">{{ $t('blog.navAbout') }}</a>
          </div>

          <div class="footer-col">
            <h4>{{ $t('blog.footerExplore') }}</h4>
            <a href="#" @click.prevent="openPalette">{{ $t('blog.searchShort') }}</a>
            <a href="https://github.com/BetaStudio2" target="_blank" rel="noopener">GitHub ↗</a>
            <a href="#" @click.prevent="scrollToTop">{{ $t('blog.backToTop') }}</a>
          </div>

          <div class="footer-status-card">
            <span class="blog-overline">SYSTEM STATUS</span>
            <div class="footer-status-row"><span>ARCHIVE</span><strong class="footer-status-live">ONLINE</strong></div>
            <div class="footer-status-row"><span>LOCAL TIME</span><strong>{{ clock }}</strong></div>
            <div class="footer-status-row"><span>BUILD</span><strong>VUE / PRTS</strong></div>
          </div>
        </div>
        <div class="footer-bottom">
          <span>&copy; {{ new Date().getFullYear() }} BetaStudio2. {{ $t('blog.footerMadeWith') }}.</span>
          <span class="blog-mono">MATERIAL 3 × ARKNIGHTS UI</span>
        </div>
      </div>
    </footer>
  </div>

  <PerfCounter ref="perfRef" />

  <!-- Mobile drawer -->
  <Teleport to="body">
    <Transition name="drawer-fade">
      <div v-if="drawerOpen" class="mobile-scrim ak-theme" :data-theme="theme" @click="drawerOpen = false"></div>
    </Transition>
    <Transition name="drawer-slide">
      <aside v-if="drawerOpen" class="mobile-drawer ak-scope ak-theme" :data-theme="theme" role="dialog" aria-modal="true">
        <div class="drawer-head">
          <span class="brand">
            <span class="brand-mark">
              <svg viewBox="0 0 32 32" width="20" height="20" fill="none" aria-hidden="true">
                <path d="M16 2.5 29.5 16 16 29.5 2.5 16Z" stroke="currentColor" stroke-width="1.4"/>
                <path d="M16 13.2 18.8 16 16 18.8 13.2 16Z" fill="currentColor"/>
              </svg>
            </span>
            <span class="brand-copy">
              <span class="brand-name">BetaStudio2</span>
              <span class="brand-sub">PRIVATE ARCHIVE</span>
            </span>
          </span>
          <button class="icon-btn" type="button" :aria-label="$t('blog.closeMenu')" @click="drawerOpen = false">
            <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18"/></svg>
          </button>
        </div>

        <div class="drawer-section">
          <span class="drawer-section-title">NAVIGATION</span>
          <nav class="drawer-nav">
            <router-link to="/blog/" :class="{ 'is-active': route.name === 'blog-home' }" @click="drawerOpen = false">
              {{ $t('blog.home') }} <span class="nav-en">HOME</span>
            </router-link>
            <a href="#" @click.prevent="closeDrawerAnd(scrollToCategories)">
              {{ $t('blog.navCategories') }} <span class="nav-en">ARCHIVE</span>
            </a>
            <a href="#" @click.prevent="closeDrawerAnd(scrollToAbout)">
              {{ $t('blog.navAbout') }} <span class="nav-en">PROFILE</span>
            </a>
          </nav>
        </div>

        <div class="drawer-section">
          <span class="drawer-section-title">ACTIONS</span>
          <nav class="drawer-nav">
            <button type="button" @click="closeDrawerAnd(openPalette)">
              {{ $t('blog.commandSearch') }} <span class="nav-en">CTRL K</span>
            </button>
            <button type="button" @click="toggleTheme">
              {{ theme === 'dark' ? $t('blog.themeLight') : $t('blog.themeDark') }}
              <span class="nav-en">{{ theme === 'dark' ? 'ARCHIVE' : 'TERMINAL' }}</span>
            </button>
            <a href="https://github.com/BetaStudio2" target="_blank" rel="noopener">
              GitHub <span class="nav-en">↗</span>
            </a>
          </nav>
        </div>

        <div class="drawer-foot">
          <span class="blog-mono" style="font-size:9px;letter-spacing:.12em;color:var(--ak-fg-subtle);">B2 · PRIVATE ARCHIVE · {{ new Date().getFullYear() }}</span>
        </div>
      </aside>
    </Transition>
  </Teleport>

  <!-- Command palette -->
  <Teleport to="body">
    <Transition name="palette-fade">
      <div
        v-if="paletteOpen"
        class="command-overlay ak-scope ak-theme"
        :data-theme="theme"
        role="dialog"
        aria-modal="true"
        @click.self="closePalette"
      >
        <div class="command-panel">
          <div class="command-head">
            <svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.6-3.6"/></svg>
            <input
              ref="paletteInput"
              v-model="paletteQuery"
              type="text"
              :placeholder="$t('blog.commandPlaceholder')"
              @keydown="onPaletteKeydown"
            />
            <span class="command-esc">ESC</span>
          </div>

          <div class="command-body">
            <div class="command-label">
              <span>{{ paletteQuery ? $t('blog.commandResults') : $t('blog.commandRecent') }}</span>
              <span>{{ paletteResults.length }} ENTRIES</span>
            </div>

            <div v-if="paletteLoading" class="command-loading">
              <i></i>{{ $t('blog.commandLoading') }}
            </div>

            <template v-else>
              <button
                v-for="(item, index) in paletteResults"
                :key="item.path"
                type="button"
                class="command-item"
                :class="{ 'is-active': index === paletteActive }"
                @mouseenter="paletteActive = index"
                @click="openPaletteResult(item)"
              >
                <span class="command-index">{{ String(index + 1).padStart(2, '0') }}</span>
                <span class="command-copy">
                  <span class="command-title">{{ item.title }}</span>
                  <span class="command-meta">
                    <span>{{ topCategory(item) }}</span>
                    <i class="dot"></i>
                    <span>{{ formatDate(item.created) }}</span>
                  </span>
                </span>
                <svg class="command-arrow" viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
              </button>

              <div v-if="!paletteResults.length" class="command-empty">
                {{ $t('blog.commandEmpty') }}
              </div>
            </template>
          </div>

          <div class="command-foot">
            <span><kbd>↑</kbd><kbd>↓</kbd>{{ $t('blog.commandNavigate') }}</span>
            <span><kbd>↵</kbd>{{ $t('blog.commandOpen') }}</span>
            <span>{{ $t('blog.commandCloseHint') }}</span>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup lang="ts">
import '@fontsource-variable/oswald'
import '@fontsource-variable/jetbrains-mono'
import '@mooncellwiki/prts-design-css/tokens.css'
import '@mooncellwiki/prts-design-css/scope.css'
import '@mooncellwiki/prts-design-css/decor/index.css'
import '@mooncellwiki/prts-design-css/forced-colors.css'
import '@/blog/styles/ak-blog.scss'

import { ref, computed, nextTick, onMounted, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import PerfCounter from '@/perfcounter/PerfCounter.vue'
import { asset } from '@/utils/siteMode'
import { isMobileDevice } from '@/utils/device'
import { useBlogStore, type ArticleListItem } from '@/blog/stores/blog'

const route = useRoute()
const router = useRouter()
const store = useBlogStore()
const perfRef = ref<InstanceType<typeof PerfCounter> | null>(null)

/* ── Theme: terminal (dark) / archive (light) ── */
type BlogTheme = 'dark' | 'light'
const theme = ref<BlogTheme>('dark')

function readTheme() {
  try {
    const saved = localStorage.getItem('beta-blog-theme')
    if (saved === 'light' || saved === 'dark') theme.value = saved
  } catch { /* ignore */ }
}

function toggleTheme() {
  theme.value = theme.value === 'dark' ? 'light' : 'dark'
}

watch(theme, (value) => {
  try { localStorage.setItem('beta-blog-theme', value) } catch { /* ignore */ }
})

/* ── Clock / status strip ── */
const clock = ref('')
let clockTimer: ReturnType<typeof setInterval> | null = null

function tickClock() {
  const now = new Date()
  clock.value = now.toLocaleTimeString('en-GB', { hour12: false })
}

/* ── Keyboard shortcut: Ctrl+Shift+P toggle PerfCounter ── */
function onKeyDown(e: KeyboardEvent) {
  if (e.ctrlKey && e.shiftKey && e.key === 'P') {
    e.preventDefault()
    perfRef.value?.toggle()
    return
  }
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
    e.preventDefault()
    if (paletteOpen.value) closePalette()
    else openPalette()
    return
  }
  if (e.key === 'Escape') {
    if (paletteOpen.value) closePalette()
    if (drawerOpen.value) drawerOpen.value = false
  }
}

function onTogglePerf() { perfRef.value?.toggle() }

/* ── Mobile drawer ── */
const drawerOpen = ref(false)

function closeDrawerAnd(action: () => void) {
  drawerOpen.value = false
  nextTick(action)
}

/* ── Command palette ── */
const paletteOpen = ref(false)
const paletteQuery = ref('')
const paletteActive = ref(0)
const paletteInput = ref<HTMLInputElement | null>(null)
const paletteLoading = ref(false)

const allArticles = computed<ArticleListItem[]>(() => {
  return [...store.flattenArticles()].sort((a, b) => {
    if (!a.created) return 1
    if (!b.created) return -1
    return b.created.localeCompare(a.created)
  })
})

const paletteResults = computed<ArticleListItem[]>(() => {
  const q = paletteQuery.value.trim().toLowerCase()
  let list = allArticles.value
  if (q) {
    list = list.filter(item =>
      [item.title, item.description, item.category, ...(item.tags || [])]
        .join(' ')
        .toLowerCase()
        .includes(q)
    )
  }
  return list.slice(0, 8)
})

async function openPalette() {
  paletteOpen.value = true
  paletteQuery.value = ''
  paletteActive.value = 0
  await nextTick()
  paletteInput.value?.focus()
  if (!store.categories.length) {
    paletteLoading.value = true
    try { await store.fetchCategories() } catch { /* ignore */ } finally { paletteLoading.value = false }
  }
}

function closePalette() {
  paletteOpen.value = false
  paletteQuery.value = ''
}

function onPaletteKeydown(e: KeyboardEvent) {
  const count = paletteResults.value.length
  if (e.key === 'ArrowDown') {
    e.preventDefault()
    if (count) paletteActive.value = (paletteActive.value + 1) % count
  } else if (e.key === 'ArrowUp') {
    e.preventDefault()
    if (count) paletteActive.value = (paletteActive.value - 1 + count) % count
  } else if (e.key === 'Enter') {
    e.preventDefault()
    const item = paletteResults.value[paletteActive.value]
    if (item) openPaletteResult(item)
  }
}

function openPaletteResult(item: ArticleListItem) {
  closePalette()
  router.push(`/blog/article/${item.path}`)
}

function topCategory(item: ArticleListItem): string {
  return String(item.category || item.path || '').split('/').filter(Boolean)[0] || 'UNSORTED'
}

function formatDate(date: string): string {
  if (!date) return '—'
  const d = new Date(date)
  if (Number.isNaN(d.getTime())) return date
  return `${d.getFullYear()}.${String(d.getMonth() + 1).padStart(2, '0')}.${String(d.getDate()).padStart(2, '0')}`
}

watch(paletteQuery, () => { paletteActive.value = 0 })

/* ── Loading bar ── */
const progressBarRef = ref<HTMLDivElement | null>(null)
const showBackTop = ref(false)
let loadingTimer: ReturnType<typeof setTimeout> | null = null

function advanceBar(pct: number) {
  if (!progressBarRef.value) return
  progressBarRef.value.style.width = pct + '%'
}

function showBar() {
  if (!progressBarRef.value) return
  const bar = progressBarRef.value
  bar.style.opacity = '1'
  bar.style.transition = 'width .18s ease, opacity .25s ease'
  advanceBar(0)
  void bar.offsetWidth
  advanceBar(68)
}

function completeBar() {
  if (!progressBarRef.value) return
  progressBarRef.value.style.transition = 'width .1s ease, opacity .4s ease'
  advanceBar(100)
  if (loadingTimer) clearTimeout(loadingTimer)
  loadingTimer = setTimeout(() => {
    if (progressBarRef.value) progressBarRef.value.style.opacity = '0'
    loadingTimer = null
  }, 200)
}

/** 回到顶部按钮：以 .blog-app 作为滚动容器 */
function onBlogScroll() {
  const el = document.querySelector<HTMLElement>('.blog-app')
  showBackTop.value = !!el && el.scrollTop > 320
}

function scrollToTop() {
  const el = document.querySelector<HTMLElement>('.blog-app')
  if (el) el.scrollTo({ top: 0, behavior: 'smooth' })
  else window.scrollTo({ top: 0, behavior: 'smooth' })
}

function scrollToSection(selector: string) {
  const el = document.querySelector(selector)
  if (!el) return
  const container = document.querySelector<HTMLElement>('.blog-app')
  if (container) {
    const top = el.getBoundingClientRect().top + container.scrollTop - 90
    container.scrollTo({ top, behavior: 'smooth' })
  } else {
    el.scrollIntoView({ behavior: 'smooth' })
  }
}

function scrollToCategories() {
  if (route.name !== 'blog-home') {
    router.push('/blog/').then(() => setTimeout(() => scrollToSection('.category-section'), 350))
  } else {
    scrollToSection('.category-section')
  }
}

function scrollToAbout() {
  if (route.name !== 'blog-home') {
    router.push('/blog/').then(() => setTimeout(() => scrollToSection('.about-section'), 350))
  } else {
    scrollToSection('.about-section')
  }
}

/* ── Lifecycle ── */
onMounted(() => {
  readTheme()
  tickClock()
  clockTimer = setInterval(tickClock, 30000)
  window.addEventListener('keydown', onKeyDown)
  window.addEventListener('toggle-perfcounter', onTogglePerf)
  const el = document.querySelector<HTMLElement>('.blog-app')
  if (el) el.addEventListener('scroll', onBlogScroll, { passive: true })
  showBar()
  setTimeout(completeBar, 120)
  // 移动端直接呈现内容，跳过桌面风格的 boot 动画。
  if (showSplash.value) startBoot()
})

onUnmounted(() => {
  window.removeEventListener('keydown', onKeyDown)
  window.removeEventListener('toggle-perfcounter', onTogglePerf)
  const el = document.querySelector<HTMLElement>('.blog-app')
  if (el) el.removeEventListener('scroll', onBlogScroll)
  if (loadingTimer) clearTimeout(loadingTimer)
  if (clockTimer) clearInterval(clockTimer)
})

// Route change loading / close overlays / reset scroll
watch(() => route.path, (newPath, oldPath) => {
  drawerOpen.value = false
  paletteOpen.value = false
  if (oldPath && newPath !== oldPath) {
    const el = document.querySelector<HTMLElement>('.blog-app')
    if (el) el.scrollTop = 0
    showBar()
    setTimeout(completeBar, 80)
  }
})

/* ── Real Boot Sequence with API Checks ── */

interface BootEntry {
  type: string
  text: string
}

const showSplash = ref(!isMobileDevice())
const viewportRef = ref<HTMLElement | null>(null)
const log = ref<BootEntry[]>([])
const typingText = ref('')
const bootDone = ref(false)
const pct = ref(0)
const statusText = ref('')

function commitLine(type: string, text: string) {
  log.value.push({ type, text })
}

function delay(ms: number) {
  return new Promise(r => setTimeout(r, ms))
}

async function bootStep(step: { type: string; label: string; action?: () => Promise<void> }, pctStart: number, pctEnd: number, total: number) {
  pct.value = pctStart
  statusText.value = '[' + (log.value.length + 1) + '/' + total + ']'

  if (log.value.length === 0) {
    for (let i = 1; i <= 4; i++) {
      typingText.value = step.label.slice(0, i)
      await delay(25 + Math.random() * 30)
    }
    commitLine(step.type, step.label)
    typingText.value = ''
    pct.value = pctStart + (pctEnd - pctStart) * 0.3
    await delay(80)
  } else {
    commitLine(step.type, step.label)
    await delay(10)
    pct.value = pctStart + (pctEnd - pctStart) * 0.4
  }

  if (step.action) {
    try {
      await step.action()
      const last = log.value[log.value.length - 1]
      last.type = 'ok'
    } catch (e: any) {
      const last = log.value[log.value.length - 1]
      last.type = 'warn'
    }
  }

  pct.value = pctEnd
  scrollBottom()
  await delay(10)
}

async function startBoot() {
  const steps = [
    { type: 'info', label: 'boot' },
    { type: 'info', label: 'Booting BetaStudio2 小栈 ...' },
    { type: 'info', label: 'Initializing Vue application' },
    { type: 'info', label: 'Mounting Pinia store modules' },
    { type: 'info', label: 'Configuring route table, 8 entries' },
    {
      type: 'info', label: 'Connecting to API server',
      action: async () => { await delay(90) }
    },
    {
      type: 'info', label: 'Fetching document index',
      action: async () => { await delay(120) }
    },
    {
      type: 'info', label: 'Pre-loading Live2D assets',
      action: async () => {
        try {
          const s = JSON.parse(localStorage.getItem('webword_settings') || '{}')
          if (s.live2dEnabled === false || s.live2dEnabled === 'false') return
        } catch { /* ignore */ }

        const { canRunLive2D } = await import('@/utils/gpu-detector')
        if (!canRunLive2D()) return

        const scripts = [
          asset('live2d/Core/live2dcubismcore.js'),
          asset('live2d/model/model-bundle.js'),
          asset('live2d/viewer.bundle.js'),
        ]
        for (const src of scripts) {
          await new Promise<void>((resolve, reject) => {
            const el = document.createElement('script')
            el.src = src
            el.async = true
            el.onload = () => resolve()
            el.onerror = () => reject(new Error(`Failed to load: ${src}`))
            document.head.appendChild(el)
          })
        }
      }
    },
    { type: 'info', label: 'Applying styles and assets' },
    { type: 'info', label: 'Rendering application viewport' },
    { type: 'ok', label: 'All systems operational.  Welcome, BetaStudio2.' },
  ]

  const total = steps.length
  for (let i = 0; i < total; i++) {
    const pctStart = (i / total) * 100
    const pctEnd = ((i + 1) / total) * 100
    await bootStep(steps[i], pctStart, pctEnd, total)
  }

  bootDone.value = true
  statusText.value = 'Ready.'
  await delay(700)
  showSplash.value = false
}

function scrollBottom() {
  setTimeout(() => {
    viewportRef.value?.scrollTo({ top: viewportRef.value.scrollHeight, behavior: 'smooth' })
  }, 20)
}
</script>

<style lang="scss">
/* ── Terminal-frame dmesg Boot Splash ── */
.boot-splash {
  position: absolute;
  inset: 0;
  z-index: 9999;
  display: flex;
  align-items: center;
  justify-content: center;
  background:
    radial-gradient(circle, rgba(139, 92, 246, .07) 1px, transparent 1px),
    radial-gradient(ellipse at 50% 50%, rgba(139, 92, 246, .08) 0%, transparent 60%),
    radial-gradient(ellipse 500px 400px at 15% 20%, rgba(139, 92, 246, .06) 0%, transparent 60%),
    radial-gradient(ellipse 400px 300px at 85% 80%, rgba(99, 102, 241, .05) 0%, transparent 60%),
    #0b0b14;
  background-size: 28px 28px, 100% 100%, 100% 100%, 100% 100%, auto;
  background-repeat: repeat, no-repeat, no-repeat, no-repeat, no-repeat;

  &::before {
    content: '';
    position: absolute;
    pointer-events: none;
    z-index: 0;
    inset: 0;
    border: 1px solid rgba(139, 92, 246, .04);
  }

  &::after {
    content: '{  }';
    position: absolute;
    top: 50px;
    left: 50px;
    font-family: 'JetBrains Mono', monospace;
    font-size: 56px;
    color: rgba(139, 92, 246, .12);
    letter-spacing: 6px;
    pointer-events: none;
    line-height: 1;
    font-weight: 200;
  }
}

.boot-splash .decor-terminal {
  position: absolute;
  bottom: 60px;
  right: 60px;
  font-family: 'JetBrains Mono', monospace;
  font-size: 13px;
  color: rgba(139, 92, 246, .12);
  pointer-events: none;
  text-align: right;
  line-height: 1.8;
  white-space: pre;
  letter-spacing: .02em;
}

.boot-splash .decor-prompt {
  position: absolute;
  top: 50%;
  left: 40px;
  font-family: 'JetBrains Mono', monospace;
  font-size: 36px;
  color: rgba(139, 92, 246, .08);
  pointer-events: none;
  transform: translateY(-50%);
  line-height: 1.4;
}

.splash-terminal {
  width: 660px;
  max-width: 92vw;
  border: 1px solid rgba(139, 92, 246, .2);
  overflow: hidden;
  background: #000;
  box-shadow:
    0 0 4px rgba(139, 92, 246, .08),
    0 0 20px rgba(139, 92, 246, .06),
    0 0 80px rgba(139, 92, 246, .03),
    inset 0 0 30px rgba(0, 0, 0, .5);
  position: relative;
}

.splash-terminal::after {
  content: '';
  position: absolute;
  inset: 0;
  pointer-events: none;
  z-index: 2;
  background: repeating-linear-gradient(
    0deg,
    transparent,
    transparent 2px,
    rgba(0, 0, 0, .03) 2px,
    rgba(0, 0, 0, .03) 4px
  );
}

.splash-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 14px;
  background: linear-gradient(180deg, rgba(139, 92, 246, .07), rgba(139, 92, 246, .03));
  border-bottom: 1px solid rgba(139, 92, 246, .1);
  font-family: 'JetBrains Mono', 'Fira Code', 'Consolas', monospace;
  position: relative;
  z-index: 3;

  &::before {
    content: '';
    display: flex;
    gap: 6px;
    width: 44px;
    height: 10px;
    background:
      radial-gradient(circle 4px at 4px 50%, rgba(255, 95, 87, .7) 100%, transparent),
      radial-gradient(circle 4px at 16px 50%, rgba(255, 189, 46, .7) 100%, transparent),
      radial-gradient(circle 4px at 28px 50%, rgba(39, 201, 63, .7) 100%, transparent);
    background-size: 12px 8px;
    background-repeat: no-repeat;
    background-position: 0 50%, 12px 50%, 24px 50%;
    order: -1;
    opacity: .6;
  }
}

.splash-title {
  font-size: 12px;
  font-weight: 600;
  color: rgba(255, 255, 255, .45);
  letter-spacing: .02em;
  margin-left: 8px;
}

.splash-subtitle {
  font-size: 11px;
  color: rgba(139, 92, 246, .5);
}

.splash-body {
  height: 320px;
  overflow-y: auto;
  padding: 20px;
  scroll-behavior: smooth;
  font-family: 'JetBrains Mono', 'Fira Code', 'Consolas', monospace;
  font-size: 14px;
  line-height: 1.7;
  color: #c0c0c0;
  position: relative;
  z-index: 1;

  &::before {
    content: '';
    position: absolute;
    inset: 0;
    pointer-events: none;
    background: radial-gradient(ellipse at 50% 50%, transparent 60%, rgba(0, 0, 0, .25) 100%);
    z-index: 1;
  }
}

.splash-body::-webkit-scrollbar { width: 4px; }
.splash-body::-webkit-scrollbar-track { background: transparent; }
.splash-body::-webkit-scrollbar-thumb { background: rgba(255, 255, 255, .04); }

.boot-line {
  white-space: pre-wrap;
  word-break: break-all;
  min-height: 1.7em;
  position: relative;
  z-index: 2;
}

.boot-line.info .boot-msg { color: #c0c0c0; }
.boot-line.ok .boot-msg {
  color: #a78bfa;
  text-shadow: 0 0 6px rgba(167, 139, 250, .15);
}
.boot-line.warn .boot-msg {
  color: #fbbf24;
  text-shadow: 0 0 6px rgba(251, 191, 36, .1);
}

.typing .boot-msg { text-shadow: 0 0 4px rgba(167, 139, 250, .08); }

.cursor {
  color: #a78bfa;
  text-shadow: 0 0 8px rgba(167, 139, 250, .4);
  animation: blink .6s step-end infinite;
}

@keyframes blink {
  0%, 100% { opacity: 1; }
  50% { opacity: 0; }
}

.boot-progress-track {
  height: 3px;
  background: rgba(255, 255, 255, .03);
  position: relative;
  z-index: 3;
}

.boot-progress {
  height: 100%;
  background: linear-gradient(90deg, #a78bfa, #22d3ee);
  transition: width .2s ease;
  box-shadow: 0 0 8px rgba(167, 139, 250, .2);
}

.splash-fade-enter-active { transition: opacity .4s ease; }
.splash-fade-leave-active { transition: opacity .5s ease; }
.splash-fade-enter-from,
.splash-fade-leave-to { opacity: 0; }

/* ── Page transition ── */
.page-fade-enter-active,
.page-fade-leave-active {
  transition: opacity .2s ease, transform .2s ease;
}
.page-fade-enter-from {
  opacity: 0;
  transform: translateY(8px);
}
.page-fade-leave-to {
  opacity: 0;
  transform: translateY(-6px);
}

@media (max-width: 640px) {
  .splash-body { height: 260px; padding: 16px; font-size: 12.5px; }
  .boot-splash .decor-terminal,
  .boot-splash .decor-prompt { display: none; }
  .boot-splash::after { display: none; }
}
</style>