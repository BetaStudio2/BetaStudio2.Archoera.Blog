<template>
  <div class="home">
    <!-- ══ Hero ══ -->
    <section class="hero">
      <div class="hero-grid-bg" aria-hidden="true"></div>
      <div class="hero-halftone" aria-hidden="true"></div>
      <div class="hero-watermark" aria-hidden="true">B2</div>
      <div class="hero-glow" aria-hidden="true"></div>

      <div class="blog-container hero-inner">
        <div class="hero-copy">
          <div class="hero-kicker">
            <span class="kicker-bracket">[</span>
            <span class="kicker-index">00</span>
            <span class="kicker-slash">/</span>
            <span>PERSONAL ARCHIVE</span>
            <span class="kicker-slash">/</span>
            <span>{{ $t('blog.heroEyebrow') }}</span>
            <span class="kicker-bracket">]</span>
            <span class="kicker-status"><i></i>ONLINE</span>
          </div>

          <h1 class="hero-title">{{ $t('blog.homeTitle') }}</h1>
          <div class="hero-title-rule"><span></span></div>
          <p class="hero-lead">{{ $t('blog.homeSubtitle') }}</p>

          <div class="hero-actions">
            <button class="blog-btn blog-btn--primary" type="button" @click="scrollToArticles">
              {{ $t('blog.exploreArticles') }}
              <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </button>
            <button class="blog-btn" type="button" @click="focusSearch">
              <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.6-3.6"/></svg>
              {{ $t('blog.searchShort') }}
              <kbd>/</kbd>
            </button>
            <a class="blog-btn blog-btn--ghost" href="https://github.com/BetaStudio2" target="_blank" rel="noopener">
              <svg viewBox="0 0 24 24" width="15" height="15" fill="currentColor" aria-hidden="true"><path d="M12 .3a12 12 0 0 0-3.79 23.4c.6.11.82-.26.82-.58v-2.23c-3.34.73-4.04-1.61-4.04-1.61-.54-1.39-1.33-1.76-1.33-1.76-1.09-.75.08-.73.08-.73 1.2.08 1.84 1.24 1.84 1.24 1.07 1.83 2.81 1.3 3.5.99.1-.78.42-1.31.76-1.61-2.67-.3-5.47-1.34-5.47-5.96 0-1.32.47-2.39 1.24-3.23-.13-.3-.54-1.53.12-3.18 0 0 1.01-.32 3.3 1.23a11.5 11.5 0 0 1 6 0c2.29-1.55 3.3-1.23 3.3-1.23.66 1.65.25 2.88.12 3.18.77.84 1.23 1.91 1.23 3.23 0 4.63-2.8 5.65-5.48 5.95.43.37.81 1.1.81 2.22v3.29c0 .32.22.7.83.58A12 12 0 0 0 12 .3Z"/></svg>
              GitHub
            </a>
          </div>

          <div class="hero-stats">
            <div class="hero-stat">
              <span class="hero-stat-value">{{ articles.length }}</span>
              <span class="hero-stat-label">ARTICLES / 文章</span>
            </div>
            <div class="hero-stat">
              <span class="hero-stat-value">{{ uniqueCategories }}</span>
              <span class="hero-stat-label">CATEGORIES / 分类</span>
            </div>
            <div class="hero-stat">
              <span class="hero-stat-value">{{ tagTotal }}</span>
              <span class="hero-stat-label">TAGS / 标签</span>
            </div>
            <div class="hero-stat hero-stat--wide">
              <span class="hero-stat-value hero-stat-value--date">{{ lastUpdatedLabel || '—' }}</span>
              <span class="hero-stat-label">LAST UPDATE</span>
            </div>
          </div>
        </div>

        <aside class="profile-panel" aria-label="Operator profile">
          <div class="profile-head">
            <span class="profile-overline">OPERATOR PROFILE</span>
            <span class="profile-code">#B2-001</span>
          </div>
          <div class="profile-body">
            <div class="profile-avatar-wrap">
              <img :src="aboutAvatar" alt="BetaStudio2" />
              <span class="avatar-status"></span>
            </div>
            <div class="profile-id">
              <h2>BetaStudio2</h2>
              <span class="profile-handle">@betastudio2 · Archoera</span>
              <div class="profile-tags">
                <span>Web Dev</span>
                <span>Arch Linux</span>
                <span>Cat Person</span>
              </div>
            </div>
          </div>
          <dl class="profile-data">
            <div><dt>STATUS</dt><dd class="is-online">● ONLINE</dd></div>
            <div><dt>STACK</dt><dd>Vue / Node / Docker</dd></div>
            <div><dt>LOCATION</dt><dd>Earth · CN</dd></div>
            <div><dt>UPDATED</dt><dd>{{ lastUpdatedLabel || '—' }}</dd></div>
          </dl>
          <div class="profile-foot">
            <span class="barcode" aria-hidden="true"></span>
            <span>BETA-ARCHIVE-{{ new Date().getFullYear() }}</span>
          </div>
        </aside>
      </div>

      <div class="hero-bottom">
        <div class="blog-container hero-bottom-inner">
          <span>SCROLL TO EXPLORE</span>
          <span class="hero-bottom-line"></span>
          <span class="hero-bottom-note">{{ $t('blog.latestArticles') }} · {{ lastUpdatedLabel || '—' }}</span>
        </div>
      </div>
    </section>

    <!-- ══ Featured transmission ══ -->
    <section v-if="featuredArticle" class="blog-container featured-section">
      <div class="section-head">
        <span class="section-index">01</span>
        <div class="section-title-group">
          <span class="section-overline">FEATURED TRANSMISSION</span>
          <h2 class="section-title">{{ $t('blog.featured') }}</h2>
        </div>
        <span class="section-rule"></span>
        <span class="section-note">{{ formatDate(featuredArticle.created) }}</span>
      </div>

      <article class="featured-card" role="link" tabindex="0" @click="openArticle(featuredArticle)" @keydown.enter.prevent="openArticle(featuredArticle)" @keydown.space.prevent="openArticle(featuredArticle)">
        <div class="featured-media">
          <img v-if="featuredArticle.cover" :src="coverUrl(featuredArticle)" :alt="featuredArticle.title" />
          <div v-else class="featured-fallback">
            <span class="featured-fallback-mark">{{ featuredCategory.slice(0, 1) || 'B' }}</span>
            <span class="featured-fallback-label">TRANSMISSION / {{ topCategoryPath(featuredArticle.category, featuredArticle.path) }}</span>
          </div>
          <span class="featured-badge">FEATURED <i></i> 01</span>
        </div>

        <div class="featured-content">
          <div class="featured-meta">
            <span class="featured-cat" @click.stop="openCategory(featuredArticle)">{{ featuredCategory }}</span>
            <span class="featured-dot"></span>
            <span class="featured-date">{{ formatDate(featuredArticle.created) }}</span>
          </div>
          <h3 class="featured-title">{{ featuredArticle.title }}</h3>
          <p v-if="featuredArticle.description" class="featured-desc">{{ featuredArticle.description }}</p>

          <div class="featured-tags" v-if="featuredArticle.tags?.length">
            <span v-for="tag in featuredArticle.tags.slice(0, 4)" :key="tag" class="blog-tag">{{ tag }}</span>
          </div>

          <div class="featured-foot">
            <span class="featured-cta">
              {{ $t('blog.readTransmission') }}
              <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </span>
            <span class="featured-code">DOC / {{ String(featuredArticle.path).split('/').pop()?.slice(0, 12) || '000' }}</span>
          </div>
        </div>
      </article>
    </section>

    <!-- ══ Archive + sidebar ══ -->
    <section class="blog-container archive-section">
      <div class="section-head">
        <span class="section-index">02</span>
        <div class="section-title-group">
          <span class="section-overline">LATEST ENTRIES</span>
          <h2 class="section-title">{{ $t('blog.latestArticles') }}</h2>
        </div>
        <span class="section-rule"></span>
        <span class="section-note">{{ gridArticles.length }} ENTRIES</span>
      </div>

      <div class="archive-layout">
        <div class="archive-main">
          <div class="archive-toolbar">
            <div class="search-field" :class="{ 'is-focused': searchFocused }">
              <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.6-3.6"/></svg>
              <input
                ref="searchInput"
                v-model="query"
                type="text"
                :placeholder="$t('blog.search')"
                :aria-label="$t('blog.search')"
                @focus="searchFocused = true"
                @blur="searchFocused = false"
              />
              <kbd v-if="!query">/</kbd>
              <button v-else class="search-clear" type="button" aria-label="clear" @click="query = ''">×</button>
            </div>

            <div class="filter-chips">
              <button class="blog-chip" :class="{ 'is-active': activeCategory === '' }" type="button" @click="activeCategory = ''">
                {{ $t('blog.allCategories') }}
              </button>
              <button
                v-for="cat in topCategories"
                :key="cat.path"
                class="blog-chip"
                :class="{ 'is-active': activeCategory === cat.name }"
                type="button"
                @click="activeCategory = cat.name"
              >
                {{ cat.name }}
              </button>
            </div>

            <button class="sort-toggle" type="button" @click="sortNewest = !sortNewest">
              <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M3 6h13M3 12h9M3 18h5M17 15l3 3 3-3M20 18V6"/></svg>
              <span>{{ sortNewest ? $t('blog.sortNewest') : $t('blog.sortOldest') }}</span>
            </button>
          </div>

          <div v-if="loading" class="state-panel">
            <span class="state-spinner"></span>
            <span>LOADING ARCHIVE…</span>
          </div>

          <div v-else-if="error" class="state-panel state-panel--error">
            <span class="state-mark">!</span>
            <p>{{ $t('blog.loadFailed', { msg: error }) }}</p>
            <button class="blog-btn blog-btn--outline blog-btn--sm" type="button" @click="init">{{ $t('blog.retry') }}</button>
          </div>

          <template v-else>
            <div v-if="gridArticles.length" class="archive-grid">
              <article
                v-for="(article, index) in gridArticles"
                :key="article.path"
                class="post-card"
                role="link"
                tabindex="0"
                :style="{ animationDelay: `${index * 0.045}s` }"
                @click="openArticle(article)"
                @keydown.enter.prevent="openArticle(article)"
                @keydown.space.prevent="openArticle(article)"
              >
                <div class="post-cover">
                  <img v-if="article.cover" :src="coverUrl(article)" :alt="article.title" loading="lazy" />
                  <div v-else class="post-cover-fallback">
                    <span class="post-fallback-mark">{{ topCategoryPath(article.category, article.path).slice(0, 1) || 'B' }}</span>
                  </div>
                  <span class="post-index">{{ String(index + 1).padStart(2, '0') }}</span>
                  <span class="post-category" @click.stop="openCategory(article)">{{ topCategoryPath(article.category, article.path) }}</span>
                </div>

                <div class="post-body">
                  <div class="post-meta">
                    <span>{{ formatDate(article.created) }}</span>
                    <span class="post-dot"></span>
                    <span>ARCHIVE ENTRY</span>
                  </div>
                  <h3 class="post-title">{{ article.title }}</h3>
                  <p v-if="article.description" class="post-desc">{{ article.description }}</p>

                  <div class="post-foot">
                    <div v-if="article.tags?.length" class="post-tags">
                      <span v-for="tag in article.tags.slice(0, 2)" :key="tag" class="blog-tag">{{ tag }}</span>
                      <span v-if="article.tags.length > 2" class="blog-tag blog-tag--more">+{{ article.tags.length - 2 }}</span>
                    </div>
                    <span v-else class="post-foot-code">NO TAGS</span>
                    <span class="post-cta">
                      READ
                      <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
                    </span>
                  </div>
                </div>
              </article>
            </div>

            <div v-else class="state-panel state-panel--empty">
              <span class="state-mark">⌕</span>
              <p>{{ $t('blog.noResults') }}</p>
              <button class="blog-btn blog-btn--outline blog-btn--sm" type="button" @click="clearFilters">{{ $t('blog.clearFilters') }}</button>
            </div>
          </template>
        </div>

        <aside class="archive-rail">
          <section class="rail-panel rail-categories">
            <header class="rail-head">
              <h3>{{ $t('blog.categories') }}</h3>
              <span class="rail-code">A / INDEX</span>
            </header>
            <div class="rail-body">
              <nav class="cat-list">
                <button
                  class="cat-item"
                  :class="{ 'is-active': activeCategory === '' }"
                  type="button"
                  @click="activeCategory = ''"
                >
                  <span>{{ $t('blog.allCategories') }}</span>
                  <span class="cat-count">{{ articles.length }}</span>
                </button>
                <button
                  v-for="cat in topCategories"
                  :key="cat.path"
                  class="cat-item"
                  :class="{ 'is-active': activeCategory === cat.name }"
                  type="button"
                  @click="filterCategory(cat.name)"
                >
                  <span>{{ cat.name }}</span>
                  <span class="cat-count">{{ countDocs(cat) }}</span>
                </button>
              </nav>
            </div>
          </section>

          <section v-if="allTags.length" class="rail-panel">
            <header class="rail-head">
              <h3>{{ $t('blog.tagsCloud') }}</h3>
              <span class="rail-code">B / TAGS</span>
            </header>
            <div class="rail-body">
              <div class="rail-tags">
                <button v-for="item in allTags" :key="item.name" class="rail-tag" type="button" @click="selectTag(item.name)">
                  <span>#{{ item.name }}</span>
                  <i>{{ item.count }}</i>
                </button>
              </div>
            </div>
          </section>

          <section class="rail-panel rail-about">
            <header class="rail-head">
              <h3>{{ $t('blog.aboutMe') }}</h3>
              <span class="rail-code">C / PROFILE</span>
            </header>
            <div class="rail-body rail-about-body">
              <img :src="aboutAvatar" alt="BetaStudio2" class="rail-avatar" />
              <div>
                <p>{{ $t('blog.aboutText') }}</p>
                <a href="https://github.com/BetaStudio2" target="_blank" rel="noopener" class="rail-link">
                  GitHub
                  <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M7 17 16.2 7.8M17 17V7H7"/></svg>
                </a>
              </div>
            </div>
          </section>

          <section class="rail-panel rail-status">
            <header class="rail-head">
              <h3>ARCHIVE STATUS</h3>
              <span class="rail-code">D / SYS</span>
            </header>
            <div class="rail-body">
              <div class="rail-status-row"><span>ENTRIES</span><strong>{{ articles.length }}</strong></div>
              <div class="rail-status-row"><span>CATEGORIES</span><strong>{{ uniqueCategories }}</strong></div>
              <div class="rail-status-row"><span>TAGS</span><strong>{{ tagTotal }}</strong></div>
              <div class="rail-status-row"><span>STATE</span><strong class="is-online">ONLINE</strong></div>
            </div>
          </section>
        </aside>
      </div>
    </section>

    <!-- ══ Category directory ══ -->
    <section class="blog-container category-section" v-if="store.categories.length">
      <div class="section-head">
        <span class="section-index">03</span>
        <div class="section-title-group">
          <span class="section-overline">BROWSE BY DOSSIER</span>
          <h2 class="section-title">{{ $t('blog.browseCategories') }}</h2>
        </div>
        <span class="section-rule"></span>
        <span class="section-note">{{ topCategories.length }} DIRECTORIES</span>
      </div>

      <div class="directory-grid">
        <button
          v-for="(cat, ci) in topCategories"
          :key="cat.path"
          class="directory-card"
          type="button"
          @click="openCategory({ path: cat.path })"
        >
          <span class="directory-number">{{ String(ci + 1).padStart(2, '0') }}</span>
          <span class="directory-icon">
            <svg viewBox="0 0 24 24" width="19" height="19" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/></svg>
          </span>
          <span class="directory-name">{{ cat.name }}</span>
          <span class="directory-count">{{ $t('blog.articleCount', { count: countDocs(cat) }) }}</span>
          <span class="directory-arrow">
            <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
          </span>
        </button>
      </div>
    </section>

    <!-- ══ About banner ══ -->
    <section class="blog-container about-section">
      <div class="about-banner">
        <span class="about-watermark" aria-hidden="true">ABOUT</span>
        <div class="about-avatar"><img :src="aboutAvatar" alt="BetaStudio2" /></div>
        <div class="about-copy">
          <span class="blog-kicker">// ABOUT / 档案</span>
          <h2>{{ $t('blog.aboutMe') }}</h2>
          <p>{{ $t('blog.aboutText') }}</p>
        </div>
        <div class="about-actions">
          <a class="blog-btn blog-btn--outline blog-btn--sm" href="https://github.com/BetaStudio2" target="_blank" rel="noopener">
            GitHub
            <svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M7 17 16.2 7.8M17 17V7H7"/></svg>
          </a>
          <button class="blog-btn blog-btn--ghost blog-btn--sm" type="button" @click="scrollToArticles">
            {{ $t('blog.latestArticles') }} →
          </button>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useBlogStore, type ArticleListItem } from '@/blog/stores/blog'
import { STATIC_MODE, withBase, asset } from '@/utils/siteMode'

const router = useRouter()
const store = useBlogStore()

const aboutAvatar = asset('images/about-cover.jpg')

const articles = ref<ArticleListItem[]>([])
const loading = ref(true)
const error = ref<string | null>(null)

// ── 搜索 / 筛选 / 排序 ──
const query = ref('')
const activeCategory = ref('')
const sortNewest = ref(true)
const searchInput = ref<HTMLInputElement | null>(null)
const searchFocused = ref(false)

const uniqueCategories = computed(() => {
  const cats = new Set(articles.value.map(a => a.category.split('/')[0]))
  return cats.size
})

const topCategories = computed(() => {
  return store.categories.filter(c => c.type === 'folder' || c.children)
})

const allTags = computed(() => {
  const counts = new Map<string, number>()
  for (const a of articles.value) {
    for (const tag of a.tags || []) counts.set(tag, (counts.get(tag) || 0) + 1)
  }
  return [...counts.entries()]
    .map(([name, count]) => ({ name, count }))
    .sort((a, b) => b.count - a.count || a.name.localeCompare(b.name))
    .slice(0, 16)
})

const tagTotal = computed(() => {
  const tags = new Set<string>()
  for (const a of articles.value) for (const tag of a.tags || []) tags.add(tag)
  return tags.size
})

const lastUpdatedLabel = computed(() => {
  let latest = ''
  for (const a of articles.value) {
    if (a.created && a.created > latest) latest = a.created
  }
  return latest ? formatDate(latest) : ''
})

const featuredArticle = computed<ArticleListItem | null>(() => articles.value[0] || null)

const featuredCategory = computed(() => {
  const a = featuredArticle.value
  if (!a) return ''
  return topCategoryPath(a.category, a.path)
})

const filteredArticles = computed(() => {
  let list = articles.value
  const q = query.value.trim().toLowerCase()
  if (q) {
    list = list.filter(a => [a.title, a.description, a.category, ...(a.tags || [])].join(' ').toLowerCase().includes(q))
  }
  if (activeCategory.value) {
    list = list.filter(a => topCategoryPath(a.category, a.path) === activeCategory.value)
  }
  return sortNewest.value ? list : [...list].reverse()
})

/** 首页“最新文章”最多展示 6 篇（搜索 / 分类筛选时保留完整结果） */
const MAX_LATEST_ARTICLES = 6

const isFiltering = computed(() => !!query.value.trim() || !!activeCategory.value)

/** 无筛选时把最新一篇留给 featured，避免首页重复出现 */
const gridArticles = computed(() => {
  const featured = featuredArticle.value
  const base = (!isFiltering.value && featured && filteredArticles.value.length > 1)
    ? filteredArticles.value.filter(a => a.path !== featured.path)
    : filteredArticles.value
  return isFiltering.value ? base : base.slice(0, MAX_LATEST_ARTICLES)
})

function countDocs(node: any): number {
  if (node.type === 'document') return 1
  if (node.children) return node.children.reduce((sum: number, child: any) => sum + countDocs(child), 0)
  return 0
}

function formatCategory(cat: string): string {
  const parts = String(cat || '').split('/').filter(Boolean)
  return parts[0] || ''
}

/** 首页卡片上的分类标签只显示一级分类，点击也应跳到该一级分类 */
function topCategoryPath(cat: string, fallback: string): string {
  const first = formatCategory(cat)
  if (first) return first
  return String(fallback || '').split('/').filter(Boolean)[0] || ''
}

function formatDate(date: string): string {
  if (!date) return ''
  const d = new Date(date)
  if (Number.isNaN(d.getTime())) return date
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${y}.${m}.${day}`
}

function coverUrl(article: ArticleListItem): string {
  if (!article.cover) return ''
  if (STATIC_MODE) return withBase(article.cover)
  const base = `/documents/category-files/${article.path.split('/').map(encodeURIComponent).join('/')}`
  return `${base}/${article.cover.split('/').map(encodeURIComponent).join('/')}`
}

function openArticle(article: ArticleListItem | null) {
  if (!article) return
  router.push(`/blog/article/${article.path}`)
}

function openCategory(article: { path: string; category?: string } | null) {
  if (!article) return
  const target = topCategoryPath(article.category || '', article.path)
  if (!target) return
  router.push(`/blog/category/${target}`)
}

function selectTag(tag: string) {
  query.value = tag
  activeCategory.value = ''
  scrollToArticles()
}

function filterCategory(name: string) {
  activeCategory.value = activeCategory.value === name ? '' : name
  scrollToArticles()
}

function clearFilters() {
  query.value = ''
  activeCategory.value = ''
}

function scrollToArticles() {
  const el = document.querySelector('.archive-section')
  const container = document.querySelector<HTMLElement>('.blog-app')
  if (el && container) {
    const top = el.getBoundingClientRect().top + container.scrollTop - 84
    container.scrollTo({ top, behavior: 'smooth' })
  }
}

function focusSearch() {
  searchInput.value?.focus()
  scrollToArticles()
}

function onGlobalKeydown(e: KeyboardEvent) {
  const target = e.target as HTMLElement
  const isTyping = /^(INPUT|TEXTAREA)$/.test(target.tagName) || target.isContentEditable
  if (e.key === '/' && !isTyping) {
    e.preventDefault()
    focusSearch()
  }
  if (e.key === 'Escape' && document.activeElement === searchInput.value) {
    searchInput.value?.blur()
  }
}

function onFocusSearch() {
  focusSearch()
}

onMounted(() => {
  window.addEventListener('keydown', onGlobalKeydown)
  window.addEventListener('blog:focus-search', onFocusSearch)
})
onUnmounted(() => {
  window.removeEventListener('keydown', onGlobalKeydown)
  window.removeEventListener('blog:focus-search', onFocusSearch)
})

async function init() {
  loading.value = true
  error.value = null
  try {
    await store.fetchCategories()
    const flat = store.flattenArticles()
    flat.sort((a, b) => {
      if (!a.created) return 1
      if (!b.created) return -1
      return b.created.localeCompare(a.created)
    })
    articles.value = flat
  } catch (e: any) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

onMounted(init)
</script>

<style lang="scss" scoped>
.home {
  --rail-width: 292px;
}

/* ══ Hero ═══════════════════════════════════════════════════════════════ */
.hero {
  position: relative;
  overflow: hidden;
  padding: clamp(46px, 6.5vw, 86px) 0 0;
  border-bottom: 1px solid var(--ak-border);
}

.hero-grid-bg {
  position: absolute;
  inset: 0;
  pointer-events: none;
  background-image:
    linear-gradient(var(--blog-grid-line) 1px, transparent 1px),
    linear-gradient(90deg, var(--blog-grid-line) 1px, transparent 1px);
  background-size: 52px 52px;
  mask-image: linear-gradient(to bottom, #000, transparent 92%);
  -webkit-mask-image: linear-gradient(to bottom, #000, transparent 92%);
}

.hero-halftone {
  position: absolute;
  top: 0;
  right: 0;
  width: 46%;
  height: 100%;
  pointer-events: none;
  background-image: radial-gradient(circle, var(--ak-fg-subtle) 1px, transparent 1px);
  background-size: 11px 11px;
  opacity: .13;
  mask-image: radial-gradient(ellipse at 70% 30%, #000, transparent 68%);
  -webkit-mask-image: radial-gradient(ellipse at 70% 30%, #000, transparent 68%);
}

.hero-glow {
  position: absolute;
  top: -20%;
  left: 24%;
  width: 54%;
  height: 120%;
  pointer-events: none;
  background: radial-gradient(ellipse at center, var(--blog-glow), transparent 64%);
  filter: blur(26px);
}

.hero-watermark {
  position: absolute;
  right: -1.5vw;
  top: 2%;
  font-family: var(--ak-font-display);
  font-size: clamp(190px, 25vw, 380px);
  font-weight: 700;
  line-height: .8;
  letter-spacing: -.04em;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-border-strong);
  opacity: .22;
  pointer-events: none;
  user-select: none;
}

.hero-inner {
  position: relative;
  z-index: 1;
  display: grid;
  grid-template-columns: minmax(0, 1.12fr) minmax(320px, .88fr);
  gap: clamp(34px, 5vw, 76px);
  align-items: center;
  padding-bottom: clamp(46px, 6vw, 78px);
}

.hero-copy { min-width: 0; }

.hero-kicker {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 7px;
  font-family: var(--ak-font-label);
  font-size: 10px;
  font-weight: 600;
  letter-spacing: .16em;
  line-height: 1;
  text-transform: uppercase;
  color: var(--ak-fg-muted);
}

.kicker-bracket { color: var(--ak-accent); }
.kicker-index { color: var(--ak-accent); }
.kicker-slash { color: var(--ak-fg-subtle); }

.kicker-status {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  margin-left: 4px;
  padding: 4px 7px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-muted);
}

.kicker-status i {
  width: 5px;
  height: 5px;
  background: var(--ak-success);
  animation: blog-pulse 2s ease-in-out infinite;
}

.hero-title {
  margin: 20px 0 0;
  max-width: 800px;
  font-family: var(--ak-font-display);
  font-size: clamp(48px, 6.4vw, 88px);
  font-weight: 700;
  line-height: .92;
  letter-spacing: -.025em;
  color: var(--ak-fg);
  text-wrap: balance;
}

.hero-title-rule {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 20px 0 16px;
}

.hero-title-rule span {
  width: 68px;
  height: 3px;
  background: var(--ak-accent);
}

.hero-title-rule::after {
  content: '// RHODES ISLAND · PERSONAL NODE';
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .14em;
  color: var(--ak-fg-subtle);
}

.hero-lead {
  max-width: 560px;
  margin: 0;
  font-size: clamp(14.5px, 1.1vw, 17px);
  line-height: 1.8;
  color: var(--ak-fg-muted);
}

.hero-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 9px;
  margin-top: 28px;
}

.hero-actions kbd {
  display: inline-flex;
  align-items: center;
  height: 18px;
  padding: 0 4px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
  color: var(--ak-fg-subtle);
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
}

.hero-stats {
  display: flex;
  align-items: stretch;
  margin-top: 38px;
  padding-top: 18px;
  border-top: 1px solid var(--ak-border);
}

.hero-stat {
  flex: 1;
  min-width: 0;
  padding-right: 18px;
  border-right: 1px solid var(--ak-border-subtle);
}

.hero-stat + .hero-stat { padding-left: 18px; }
.hero-stat:last-child { border-right: 0; padding-right: 0; }
.hero-stat--wide { flex: 1.15; }

.hero-stat-value {
  display: block;
  font-family: var(--ak-font-display);
  font-size: 31px;
  font-weight: 700;
  line-height: 1;
  color: var(--ak-fg);
}

.hero-stat-value--date { font-size: 21px; letter-spacing: .01em; }

.hero-stat-label {
  display: block;
  margin-top: 6px;
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .08em;
  color: var(--ak-fg-subtle);
  white-space: nowrap;
}

/* Operator profile panel */
.profile-panel {
  position: relative;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  box-shadow: var(--blog-shadow-2);
}

.profile-panel::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  z-index: 1;
  border-style: solid;
  border-width: 12px 12px 0 0;
  border-color: var(--ak-accent) transparent transparent transparent;
}

.profile-panel::after {
  content: '';
  position: absolute;
  right: 0;
  bottom: 0;
  width: 16px;
  height: 16px;
  border-right: 1px solid var(--ak-accent-2);
  border-bottom: 1px solid var(--ak-accent-2);
  opacity: .7;
  pointer-events: none;
}

.profile-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 12px 16px;
  border-bottom: 1px solid var(--ak-border);
  background: var(--ak-bg-surface-2);
}

.profile-overline {
  font-family: var(--ak-font-label);
  font-size: 9.5px;
  font-weight: 600;
  letter-spacing: .2em;
  color: var(--ak-fg-muted);
}

.profile-code {
  font-family: var(--ak-font-mono);
  font-size: 9px;
  letter-spacing: .08em;
  color: var(--ak-accent);
}

.profile-body {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 20px 18px 17px;
}

.profile-avatar-wrap {
  position: relative;
  flex: none;
  width: 74px;
  height: 74px;
  padding: 3px;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-bg-inset);
}

.profile-avatar-wrap img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.avatar-status {
  position: absolute;
  right: 1px;
  bottom: 1px;
  width: 9px;
  height: 9px;
  border: 2px solid var(--ak-bg-surface);
  background: var(--ak-success);
}

.profile-id { min-width: 0; }

.profile-id h2 {
  margin: 0;
  font-family: var(--ak-font-display);
  font-size: 25px;
  font-weight: 700;
  line-height: 1;
  letter-spacing: .02em;
  color: var(--ak-fg);
}

.profile-handle {
  display: block;
  margin-top: 6px;
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  color: var(--ak-fg-subtle);
}

.profile-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  margin-top: 10px;
}

.profile-tags span {
  padding: 3px 6px;
  border: 1px solid var(--ak-border-subtle);
  background: var(--ak-bg-surface-2);
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  line-height: 1.2;
  color: var(--ak-fg-muted);
}

.profile-data {
  display: grid;
  grid-template-columns: 1fr 1fr;
  margin: 0;
  border-top: 1px solid var(--ak-border-subtle);
}

.profile-data > div {
  padding: 9px 16px;
  border-bottom: 1px solid var(--ak-border-subtle);
}

.profile-data > div:nth-child(odd) { border-right: 1px solid var(--ak-border-subtle); }

.profile-data dt {
  margin: 0;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-subtle);
}

.profile-data dd {
  margin: 4px 0 0;
  overflow: hidden;
  font-size: 11.5px;
  line-height: 1.4;
  color: var(--ak-fg-secondary);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.profile-data .is-online {
  color: var(--ak-success);
  font-family: var(--ak-font-mono);
  font-size: 10px;
}

.profile-foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 16px;
  background: var(--ak-bg-inset);
}

.barcode {
  width: 96px;
  height: 16px;
  background: repeating-linear-gradient(90deg, var(--ak-fg-muted) 0 1px, transparent 1px 3px, var(--ak-fg-muted) 3px 5px, transparent 5px 8px);
  opacity: .3;
}

.profile-foot span:last-child {
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-subtle);
}

.hero-bottom {
  position: relative;
  z-index: 1;
  border-top: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
}

.hero-bottom-inner {
  display: flex;
  align-items: center;
  gap: 16px;
  height: 38px;
  overflow: hidden;
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .14em;
  text-transform: uppercase;
  color: var(--ak-fg-subtle);
  white-space: nowrap;
}

.hero-bottom-line {
  flex: 1;
  height: 1px;
  background: linear-gradient(90deg, var(--ak-border), transparent);
}

.hero-bottom-note { color: var(--ak-fg-muted); }

/* ══ Sections ═══════════════════════════════════════════════════════════ */
.featured-section,
.archive-section,
.category-section,
.about-section {
  padding-top: clamp(56px, 6vw, 92px);
}

/* ══ Featured ═══════════════════════════════════════════════════════════ */
.featured-card {
  position: relative;
  display: grid;
  grid-template-columns: 1.06fr .94fr;
  min-height: 360px;
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  cursor: pointer;
  transition: border-color .2s, box-shadow .2s, transform .2s var(--blog-ease);
}

.featured-card:hover {
  border-color: var(--ak-accent-muted);
  box-shadow: var(--blog-shadow-2);
  transform: translateY(-2px);
}

.featured-media {
  position: relative;
  min-height: 300px;
  overflow: hidden;
  background: var(--ak-bg-inset);
  border-right: 1px solid var(--ak-border);
}

.featured-media::after {
  content: '';
  position: absolute;
  inset: 0;
  pointer-events: none;
  background:
    linear-gradient(90deg, transparent 60%, color-mix(in srgb, var(--ak-bg-surface) 62%, transparent)),
    repeating-linear-gradient(0deg, transparent 0 3px, rgba(0, 0, 0, .055) 3px 4px);
}

.featured-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform .6s var(--blog-ease);
}

.featured-card:hover .featured-media img { transform: scale(1.035); }

.featured-fallback {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  overflow: hidden;
  background:
    radial-gradient(circle at 30% 22%, var(--ak-accent-subtle), transparent 52%),
    radial-gradient(circle at 78% 78%, color-mix(in srgb, var(--ak-accent-2) 10%, transparent), transparent 55%),
    var(--ak-bg-inset);
}

.featured-fallback::before {
  content: '';
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(var(--blog-grid-line) 1px, transparent 1px),
    linear-gradient(90deg, var(--blog-grid-line) 1px, transparent 1px);
  background-size: 30px 30px;
  mask-image: radial-gradient(circle at center, #000, transparent 76%);
  -webkit-mask-image: radial-gradient(circle at center, #000, transparent 76%);
}

.featured-fallback-mark {
  position: relative;
  font-family: var(--ak-font-display);
  font-size: clamp(100px, 12vw, 170px);
  font-weight: 700;
  line-height: 1;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-fg-subtle);
  opacity: .48;
}

.featured-fallback-label {
  position: absolute;
  left: 18px;
  bottom: 16px;
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .15em;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
}

.featured-badge {
  position: absolute;
  top: 0;
  left: 0;
  z-index: 2;
  display: inline-flex;
  align-items: center;
  gap: 7px;
  height: 28px;
  padding: 0 11px;
  background: var(--ak-accent);
  color: var(--ak-accent-fg);
  font-family: var(--ak-font-label);
  font-size: 9px;
  font-weight: 700;
  letter-spacing: .15em;
}

.featured-badge i {
  width: 5px;
  height: 5px;
  background: currentColor;
}

.featured-content {
  position: relative;
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding: clamp(24px, 3.2vw, 42px);
  min-width: 0;
}

.featured-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
  letter-spacing: .08em;
}

.featured-cat { color: var(--ak-accent); cursor: pointer; }

.featured-cat:hover { color: var(--ak-accent-hover); text-decoration: underline; }
.featured-dot { width: 3px; height: 3px; background: var(--ak-fg-subtle); }

.featured-title {
  margin: 14px 0 12px;
  font-family: var(--ak-font-display);
  font-size: clamp(26px, 3vw, 40px);
  font-weight: 700;
  line-height: 1.12;
  letter-spacing: .005em;
  color: var(--ak-fg);
  display: -webkit-box;
  -webkit-line-clamp: 3;
  line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.featured-desc {
  margin: 0;
  font-size: 13.5px;
  line-height: 1.8;
  color: var(--ak-fg-muted);
  display: -webkit-box;
  -webkit-line-clamp: 3;
  line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.featured-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 16px;
}

.featured-foot {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 14px;
  margin-top: 24px;
  padding-top: 16px;
  border-top: 1px solid var(--ak-border-subtle);
}

.featured-cta {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  font-family: var(--ak-font-label);
  font-size: 11px;
  font-weight: 600;
  letter-spacing: .12em;
  text-transform: uppercase;
  color: var(--ak-accent);
}

.featured-card:hover .featured-cta svg { transform: translateX(3px); }
.featured-cta svg { transition: transform .2s; }

.featured-code {
  overflow: hidden;
  font-family: var(--ak-font-mono);
  font-size: 8px;
  letter-spacing: .08em;
  color: var(--ak-fg-subtle);
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ══ Archive ════════════════════════════════════════════════════════════ */
.archive-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) var(--rail-width);
  gap: clamp(24px, 3.4vw, 46px);
  align-items: start;
}

.archive-main { min-width: 0; }

.archive-toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 9px;
  margin-bottom: 18px;
}

.search-field {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1 1 240px;
  max-width: 340px;
  height: 38px;
  padding: 0 11px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  color: var(--ak-fg-subtle);
  transition: border-color .15s, box-shadow .15s, background .15s;
}

.search-field.is-focused {
  border-color: var(--ak-accent);
  background: var(--ak-bg-surface-2);
  box-shadow: 0 0 0 3px var(--ak-accent-subtle);
}

.search-field input {
  flex: 1;
  min-width: 0;
  height: 100%;
  border: 0;
  outline: 0;
  background: transparent;
  color: var(--ak-fg);
  font-family: var(--ak-font-body);
  font-size: 12.5px;
}

.search-field input::placeholder { color: var(--ak-fg-subtle); }

.search-field kbd {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 18px;
  height: 18px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
  color: var(--ak-fg-subtle);
  font-family: var(--ak-font-mono);
  font-size: 9px;
}

.search-clear {
  border: 0;
  background: none;
  color: var(--ak-fg-muted);
  font-size: 17px;
  line-height: 1;
}

.search-clear:hover { color: var(--ak-fg); }

.filter-chips {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  flex: 1 1 auto;
}

.sort-toggle {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 30px;
  padding: 0 10px;
  border: 1px solid var(--ak-border);
  background: transparent;
  color: var(--ak-fg-muted);
  font-size: 11px;
  white-space: nowrap;
  transition: color .15s, border-color .15s, background .15s;
}

.sort-toggle:hover {
  color: var(--ak-accent);
  border-color: var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
}

.archive-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 15px;
}

.post-card {
  position: relative;
  display: flex;
  flex-direction: column;
  min-width: 0;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  cursor: pointer;
  animation: post-in .45s var(--blog-ease) both;
  transition: transform .22s var(--blog-ease), border-color .2s, box-shadow .2s, background .2s;
}

.post-card:hover {
  transform: translateY(-3px);
  border-color: var(--ak-accent-muted);
  background: var(--ak-bg-surface-2);
  box-shadow: var(--blog-shadow-2);
}

@keyframes post-in {
  from { opacity: 0; transform: translateY(14px); }
  to { opacity: 1; transform: translateY(0); }
}

.post-cover {
  position: relative;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  background: var(--ak-bg-inset);
  border-bottom: 1px solid var(--ak-border);
}

.post-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform .45s var(--blog-ease);
}

.post-card:hover .post-cover img { transform: scale(1.045); }

.post-cover-fallback {
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  overflow: hidden;
  background:
    radial-gradient(circle at 28% 22%, var(--ak-accent-subtle), transparent 58%),
    var(--ak-bg-inset);
}

.post-cover-fallback::before {
  content: '';
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(var(--blog-grid-line) 1px, transparent 1px),
    linear-gradient(90deg, var(--blog-grid-line) 1px, transparent 1px);
  background-size: 26px 26px;
  mask-image: radial-gradient(circle at center, #000, transparent 78%);
  -webkit-mask-image: radial-gradient(circle at center, #000, transparent 78%);
}

.post-fallback-mark {
  position: relative;
  font-family: var(--ak-font-display);
  font-size: 62px;
  font-weight: 700;
  line-height: 1;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-fg-subtle);
  opacity: .45;
}

.post-index {
  position: absolute;
  top: 0;
  left: 0;
  display: grid;
  place-items: center;
  min-width: 32px;
  height: 23px;
  border-right: 1px solid var(--ak-border);
  border-bottom: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  color: var(--ak-accent);
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
}

.post-category {
  position: absolute;
  cursor: pointer;
  left: 10px;
  bottom: 10px;
  max-width: calc(100% - 20px);
  padding: 4px 7px;
  overflow: hidden;
  border: 1px solid var(--ak-accent-muted);
  background: color-mix(in srgb, var(--ak-bg-surface) 88%, transparent);
  color: var(--ak-accent);
  font-family: var(--ak-font-label);
  font-size: 8.5px;
  font-weight: 600;
  letter-spacing: .12em;
  text-transform: uppercase;
  text-overflow: ellipsis;
  white-space: nowrap;
  backdrop-filter: blur(6px);
}

.post-body {
  display: flex;
  flex-direction: column;
  flex: 1;
  padding: 15px 17px 13px;
}

.post-meta {
  display: flex;
  align-items: center;
  gap: 7px;
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .06em;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
}

.post-dot { width: 3px; height: 3px; background: var(--ak-fg-subtle); }

.post-title {
  margin: 9px 0 7px;
  font-family: var(--ak-font-display);
  font-size: 18px;
  font-weight: 700;
  line-height: 1.35;
  letter-spacing: .005em;
  color: var(--ak-fg);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  transition: color .15s;
}

.post-card:hover .post-title { color: var(--ak-accent); }

.post-desc {
  margin: 0;
  font-size: 12.5px;
  line-height: 1.7;
  color: var(--ak-fg-muted);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.post-foot {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 10px;
  margin-top: auto;
  padding-top: 14px;
}

.post-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  min-width: 0;
}

.blog-tag--more {
  color: var(--ak-fg-subtle);
  border-style: dashed;
}

.blog-tag--more::before { content: ''; }

.post-foot-code {
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-subtle);
}

.post-cta {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  flex: none;
  font-family: var(--ak-font-label);
  font-size: 8.5px;
  font-weight: 600;
  letter-spacing: .13em;
  color: var(--ak-fg-subtle);
  transition: color .15s;
}

.post-card:hover .post-cta { color: var(--ak-accent); }
.post-card:hover .post-cta svg { transform: translateX(2px); }
.post-cta svg { transition: transform .15s; }

/* ── Rail ── */
.archive-rail {
  position: sticky;
  top: calc(var(--blog-header-h) + 26px);
  display: flex;
  flex-direction: column;
  gap: 14px;
  min-width: 0;
}

.rail-panel {
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
}

.rail-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 10px 13px;
  border-bottom: 1px solid var(--ak-border);
  background: var(--ak-bg-surface-2);
}

.rail-head h3 {
  margin: 0;
  font-family: var(--ak-font-display);
  font-size: 15.5px;
  font-weight: 700;
  line-height: 1;
  letter-spacing: .02em;
  color: var(--ak-fg);
}

.rail-code {
  flex: none;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .08em;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
}

.rail-body { padding: 9px 13px 13px; }

.cat-list {
  display: flex;
  flex-direction: column;
  gap: 1px;
}

.cat-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  width: 100%;
  padding: 7px 7px;
  border: 0;
  border-left: 2px solid transparent;
  background: transparent;
  color: var(--ak-fg-secondary);
  font-size: 12px;
  text-align: left;
  transition: color .15s, background .15s, border-color .15s;
}

.cat-item:hover,
.cat-item.is-active {
  border-left-color: var(--ak-accent);
  background: var(--ak-accent-subtle);
  color: var(--ak-fg);
}

.cat-item span:first-child {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.cat-count {
  flex: none;
  font-family: var(--ak-font-mono);
  font-size: 9px;
  color: var(--ak-fg-subtle);
}

.rail-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
}

.rail-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 6px;
  border: 1px solid var(--ak-border-subtle);
  background: transparent;
  color: var(--ak-fg-muted);
  font-size: 10.5px;
  line-height: 1.2;
  transition: color .15s, border-color .15s, background .15s;
}

.rail-tag:hover {
  color: var(--ak-accent);
  border-color: var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
}

.rail-tag i {
  font-family: var(--ak-font-mono);
  font-size: 8px;
  font-style: normal;
  color: var(--ak-fg-subtle);
}

.rail-about-body {
  display: flex;
  align-items: flex-start;
  gap: 11px;
}

.rail-avatar {
  flex: none;
  width: 44px;
  height: 44px;
  object-fit: cover;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
}

.rail-about p {
  margin: 0;
  font-size: 11.5px;
  line-height: 1.7;
  color: var(--ak-fg-muted);
}

.rail-link {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  margin-top: 7px;
  font-family: var(--ak-font-label);
  font-size: 9.5px;
  font-weight: 600;
  letter-spacing: .1em;
  color: var(--ak-accent);
}

.rail-status-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 5px 0;
  border-bottom: 1px dashed var(--ak-border-subtle);
  font-family: var(--ak-font-mono);
  font-size: 9px;
  color: var(--ak-fg-subtle);
  letter-spacing: .06em;
}

.rail-status-row:last-child { border-bottom: 0; }

.rail-status-row strong {
  font-weight: 500;
  color: var(--ak-fg-secondary);
}

.rail-status-row .is-online { color: var(--ak-success); }

/* ── States ── */
.state-panel {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  min-height: 300px;
  padding: 38px 20px;
  border: 1px dashed var(--ak-border-strong);
  background: var(--ak-bg-surface);
  font-family: var(--ak-font-mono);
  font-size: 10px;
  letter-spacing: .1em;
  color: var(--ak-fg-muted);
  text-transform: uppercase;
}

.state-spinner {
  width: 26px;
  height: 26px;
  border: 2px solid var(--ak-border);
  border-top-color: var(--ak-accent);
  border-radius: 50%;
  animation: blog-spin .7s linear infinite;
}

.state-mark {
  font-family: var(--ak-font-display);
  font-size: 38px;
  line-height: 1;
  color: var(--ak-accent);
  opacity: .7;
}

.state-panel p {
  margin: 0;
  font-family: var(--ak-font-body);
  font-size: 13px;
  line-height: 1.6;
  letter-spacing: 0;
  text-transform: none;
  color: var(--ak-fg-muted);
  text-align: center;
}

.state-panel--error .state-mark { color: var(--ak-danger); }
.state-panel--empty { min-height: 250px; }

/* ══ Category directory ═════════════════════════════════════════════════ */
.category-section { padding-bottom: 0; }

.directory-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(225px, 1fr));
  gap: 11px;
}

.directory-card {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 10px;
  min-height: 154px;
  padding: 17px;
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  text-align: left;
  transition: transform .2s var(--blog-ease), border-color .2s, background .2s, box-shadow .2s;
}

.directory-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0;
  width: 2px;
  background: var(--ak-accent);
  opacity: 0;
  transition: opacity .2s;
}

.directory-card:hover {
  transform: translateY(-3px);
  border-color: var(--ak-accent-muted);
  background: var(--ak-bg-surface-2);
  box-shadow: var(--blog-shadow-2);
}

.directory-card:hover::before { opacity: 1; }

.directory-number {
  position: absolute;
  top: 12px;
  right: 13px;
  font-family: var(--ak-font-display);
  font-size: 28px;
  font-weight: 700;
  line-height: 1;
  color: var(--ak-fg-subtle);
  opacity: .35;
}

.directory-icon {
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
  color: var(--ak-accent);
}

.directory-name {
  max-width: 100%;
  overflow: hidden;
  font-family: var(--ak-font-display);
  font-size: 18.5px;
  font-weight: 700;
  line-height: 1.2;
  color: var(--ak-fg);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.directory-count {
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .06em;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
}

.directory-arrow {
  position: absolute;
  right: 15px;
  bottom: 15px;
  color: var(--ak-fg-subtle);
  transition: color .15s, transform .15s;
}

.directory-card:hover .directory-arrow {
  color: var(--ak-accent);
  transform: translateX(2px);
}

/* ══ About ══════════════════════════════════════════════════════════════ */
.about-section { padding-bottom: 0; }

.about-banner {
  position: relative;
  display: grid;
  grid-template-columns: auto minmax(0, 1fr) auto;
  align-items: center;
  gap: clamp(16px, 2.6vw, 30px);
  padding: clamp(24px, 3.4vw, 38px);
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background:
    linear-gradient(110deg, var(--ak-accent-subtle), transparent 46%),
    var(--ak-bg-surface);
}

.about-banner::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  width: 3px;
  height: 100%;
  background: var(--ak-accent);
}

.about-watermark {
  position: absolute;
  right: -10px;
  bottom: -20px;
  font-family: var(--ak-font-display);
  font-size: clamp(90px, 11vw, 150px);
  font-weight: 700;
  line-height: .8;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-border-strong);
  opacity: .28;
  pointer-events: none;
}

.about-avatar {
  position: relative;
  z-index: 1;
  width: 68px;
  height: 68px;
  padding: 3px;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-bg-inset);
}

.about-avatar img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.about-copy { position: relative; z-index: 1; min-width: 0; }

.about-copy h2 {
  margin: 7px 0 7px;
  font-family: var(--ak-font-display);
  font-size: 25px;
  font-weight: 700;
  line-height: 1.1;
  color: var(--ak-fg);
}

.about-copy p {
  max-width: 620px;
  margin: 0;
  font-size: 12.5px;
  line-height: 1.8;
  color: var(--ak-fg-muted);
}

.about-actions {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  align-items: stretch;
  gap: 7px;
}

/* ══ Responsive ═════════════════════════════════════════════════════════ */
@media (max-width: 1080px) {
  .home { --rail-width: 258px; }
  .archive-grid { gap: 12px; }
  .post-title { font-size: 17px; }
}

@media (max-width: 960px) {
  .hero-inner {
    grid-template-columns: 1fr;
    gap: 32px;
  }

  .profile-panel {
    width: min(100%, 520px);
  }

  .archive-layout { grid-template-columns: 1fr; }

  .archive-rail {
    position: static;
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .rail-about, .rail-status { grid-column: auto; }
}

@media (max-width: 780px) {
  .featured-card { grid-template-columns: 1fr; }
  .featured-media { min-height: 220px; border-right: 0; border-bottom: 1px solid var(--ak-border); }
  .featured-title { font-size: clamp(25px, 5vw, 32px); }
}

@media (max-width: 680px) {
  .featured-section,
  .archive-section,
  .category-section,
  .about-section { padding-top: 44px; }

  .hero { padding-top: 28px; }
  .hero-title { font-size: clamp(36px, 10vw, 52px); }
  .hero-title-rule { margin: 16px 0 14px; }
  .hero-title-rule::after { display: none; }
  .hero-lead { font-size: 14px; line-height: 1.75; }
  .hero-actions { margin-top: 22px; }
  .hero-stats { flex-wrap: wrap; gap: 0; }
  .hero-stat {
    flex: 1 1 45%;
    padding: 10px 0;
    border-right: 0;
    border-bottom: 1px solid var(--ak-border-subtle);
  }
  .hero-stat + .hero-stat { padding-left: 0; }
  .hero-stat:nth-child(odd) { padding-right: 12px; }
  .hero-stat:nth-child(even) { padding-left: 12px; border-left: 1px solid var(--ak-border-subtle); }
  .hero-stat:nth-last-child(-n+2) { border-bottom: 0; }
  .hero-stat-value { font-size: 26px; }
  .hero-stat-value--date { font-size: 18px; }

  .profile-panel { width: 100%; }
  .profile-body { padding: 14px 15px; }
  .profile-avatar-wrap { width: 58px; height: 58px; }
  .profile-id h2 { font-size: 22px; }
  .profile-data,
  .profile-foot { display: none; }

  .featured-media { min-height: 180px; }
  .featured-content { padding: 20px 18px; }

  .post-cover { aspect-ratio: 16 / 8; }

  .archive-grid { grid-template-columns: 1fr; }
  .archive-toolbar { gap: 8px; }
  .search-field { flex: 1 1 100%; max-width: none; }
  .filter-chips {
    flex-wrap: nowrap;
    overflow-x: auto;
    scrollbar-width: none;
    padding-bottom: 2px;
  }
  .filter-chips::-webkit-scrollbar { display: none; }
  .blog-chip { flex: 0 0 auto; }
  .sort-toggle span { display: none; }

  .archive-rail { grid-template-columns: 1fr; }
  /* 分类 chips 已在工具栏，移动端不再重复一整块分类索引 */
  .rail-categories,
  .rail-about,
  .rail-status { display: none; }

  .directory-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; }
  .directory-card { min-height: 138px; padding: 13px; }
  .directory-name { font-size: 16px; }
  .directory-number { font-size: 22px; }

  .about-banner { grid-template-columns: auto 1fr; align-items: flex-start; }
  .about-actions { grid-column: 1 / -1; flex-direction: row; flex-wrap: wrap; }
}

@media (max-width: 440px) {
  .hero-kicker { gap: 5px; font-size: 8.5px; }
  .hero-kicker .kicker-status { display: none; }
  .hero-title { font-size: clamp(32px, 9.8vw, 44px); }

  .hero-actions {
    display: grid;
    grid-template-columns: 1fr 1fr;
    align-items: stretch;
  }
  .hero-actions .blog-btn { justify-content: center; }
  .hero-actions .blog-btn--ghost {
    border-color: var(--ak-border);
    background: var(--ak-bg-surface);
  }
  .hero-actions .blog-btn:first-child { grid-column: 1 / -1; }
  .hero-actions kbd { display: none; }

  .hero-stats {
    display: grid;
    grid-template-columns: 1fr 1fr;
  }
  .hero-stats .hero-stat {
    flex: initial;
    padding: 10px 12px;
    border-left: 0;
    border-right: 1px solid var(--ak-border-subtle);
    border-bottom: 1px solid var(--ak-border-subtle);
  }
  .hero-stats .hero-stat:nth-child(2n) { border-right: 0; }
  .hero-stats .hero-stat:nth-last-child(-n+2) { border-bottom: 0; }
  .hero-stat-value { font-size: 24px; }
  .hero-stat-value--date { font-size: 16px; }

  .directory-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 7px; }
  .directory-card { min-height: 128px; padding: 12px; }
  .directory-icon { width: 34px; height: 34px; }
  .directory-name { font-size: 15px; }
  .directory-number { font-size: 20px; }
  .about-avatar { width: 52px; height: 52px; }
}
</style>