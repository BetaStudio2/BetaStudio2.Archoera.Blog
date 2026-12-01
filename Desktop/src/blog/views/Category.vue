<template>
  <div class="category-page">
    <div v-if="loading" class="blog-container state-panel">
      <span class="state-spinner"></span>
      <span>LOADING DOSSIER…</span>
    </div>

    <div v-else-if="error" class="blog-container state-panel state-panel--error">
      <span class="state-mark">!</span>
      <p>{{ error }}</p>
      <router-link to="/blog/" class="blog-btn blog-btn--outline blog-btn--sm">{{ $t('blog.backHome') }}</router-link>
    </div>

    <template v-else>
      <!-- ══ Category header ══ -->
      <header class="category-header">
        <div class="category-grid-bg" aria-hidden="true"></div>
        <div class="category-halftone" aria-hidden="true"></div>
        <span class="category-watermark" aria-hidden="true">{{ (currentCategory?.name || pathParts[pathParts.length - 1] || 'A').slice(0, 1) }}</span>

        <div class="blog-container header-grid">
          <div class="header-main">
            <button class="back-btn" type="button" @click="goBack">
              <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><polyline points="15 18 9 12 15 6"/></svg>
              {{ $t('common.back') }}
            </button>

            <div class="breadcrumb">
              <router-link to="/blog/" class="breadcrumb-link">{{ $t('blog.home') }}</router-link>
              <span class="breadcrumb-sep">/</span>
              <span v-for="(part, i) in pathParts" :key="i">
                <template v-if="i < pathParts.length - 1">
                  <span class="breadcrumb-current">{{ part }}</span>
                  <span class="breadcrumb-sep">/</span>
                </template>
                <span v-else class="breadcrumb-active">{{ part }}</span>
              </span>
            </div>

            <div class="section-kicker">// CATEGORY DOSSIER</div>

            <div class="cat-title-row">
              <h1 class="cat-title">{{ currentCategory?.name || pathParts[pathParts.length - 1] }}</h1>
              <span class="cat-count-badge">{{ $t('blog.articleCount', { count: articles.length }) }}</span>
            </div>

            <p v-if="currentCategory?.description" class="cat-desc">{{ currentCategory.description }}</p>
            <p v-else class="cat-desc cat-desc--muted">ARCHIVE NODE / {{ pathParts.join(' / ') || 'ROOT' }}</p>
          </div>

          <aside class="cat-info-panel">
            <div class="cat-info-head">
              <span>CATEGORY DATA</span>
              <span>#{{ String(pathParts.length).padStart(2, '0') }}</span>
            </div>
            <div class="cat-info-grid">
              <div>
                <span class="cat-info-value">{{ articles.length }}</span>
                <span class="cat-info-label">ARTICLES</span>
              </div>
              <div>
                <span class="cat-info-value">{{ subCategories.length }}</span>
                <span class="cat-info-label">SUBDIRS</span>
              </div>
              <div class="cat-info-wide">
                <span class="cat-info-value cat-info-value--date">{{ lastUpdated || '—' }}</span>
                <span class="cat-info-label">LAST UPDATE</span>
              </div>
            </div>
            <div class="cat-info-foot">
              <span class="barcode" aria-hidden="true"></span>
              <span>PATH / {{ pathParts.join(' / ') || 'ROOT' }}</span>
            </div>
          </aside>
        </div>
      </header>

      <!-- ══ Sub-categories ══ -->
      <div v-if="subCategories.length" class="blog-container sub-section">
        <div class="section-head">
          <span class="section-index">01</span>
          <div class="section-title-group">
            <span class="section-overline">DIRECTORIES</span>
            <h2 class="section-title">{{ $t('blog.subCategories') }}</h2>
          </div>
          <span class="section-rule"></span>
          <span class="section-note">{{ subCategories.length }} NODES</span>
        </div>

        <div class="sub-categories">
          <button
            v-for="(sub, si) in subCategories"
            :key="sub.path"
            class="sub-cat-card"
            type="button"
            :style="{ animationDelay: `${si * 0.05}s` }"
            @click="navigateTo(sub)"
          >
            <span class="sub-cat-index">{{ String(si + 1).padStart(2, '0') }}</span>
            <span class="sub-cat-icon">
              <svg v-if="sub.type === 'folder'" viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/></svg>
              <svg v-else viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            </span>
            <span class="sub-cat-info">
              <span class="sub-cat-name">{{ sub.title || sub.name }}</span>
              <span v-if="sub.description" class="sub-cat-desc">{{ sub.description }}</span>
              <span v-else class="sub-cat-desc">{{ sub.type === 'folder' ? 'DIRECTORY NODE' : 'DOCUMENT NODE' }}</span>
            </span>
            <svg class="sub-cat-arrow" viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
          </button>
        </div>
      </div>

      <!-- ══ Articles ══ -->
      <div v-if="articles.length" class="blog-container articles-section">
        <div class="section-head">
          <span class="section-index">{{ subCategories.length ? '02' : '01' }}</span>
          <div class="section-title-group">
            <span class="section-overline">ARCHIVE ENTRIES</span>
            <h2 class="section-title">{{ $t('blog.articlesTitle') }}</h2>
          </div>
          <span class="section-rule"></span>
          <span class="section-note">{{ $t('blog.articleCount', { count: articles.length }) }}</span>
        </div>

        <div class="articles-list">
          <article
            v-for="(article, ai) in articles"
            :key="article.path"
            class="article-row"
            role="link"
            tabindex="0"
            :style="{ animationDelay: `${ai * 0.035}s` }"
            @click="openArticle(article)"
            @keydown.enter.prevent="openArticle(article)"
            @keydown.space.prevent="openArticle(article)"
          >
            <span class="row-index">{{ String(ai + 1).padStart(2, '0') }}</span>

            <div class="row-body">
              <div class="row-top">
                <span class="row-cat">{{ article.category.split('/')[0] }}</span>
                <span class="row-date">{{ formatDate(article.created) }}</span>
              </div>
              <h3 class="row-title">{{ article.title }}</h3>
              <p v-if="article.description" class="row-desc">{{ article.description }}</p>
              <div v-if="article.tags?.length" class="row-tags">
                <span v-for="tag in article.tags.slice(0, 4)" :key="tag" class="blog-tag">{{ tag }}</span>
              </div>
            </div>

            <span class="row-arrow">
              <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </span>
          </article>
        </div>
      </div>

      <div v-else class="blog-container empty-state">
        <span class="state-mark">⌕</span>
        <p>{{ $t('blog.categoryEmpty') }}</p>
        <router-link to="/blog/" class="blog-btn blog-btn--outline blog-btn--sm">{{ $t('blog.backHome') }}</router-link>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useBlogStore, type ArticleListItem } from '@/blog/stores/blog'
import type { CategoryNode } from '@/blog/types'

const route = useRoute()
const router = useRouter()
const store = useBlogStore()

const loading = ref(true)
const error = ref<string | null>(null)

// 去掉尾部斜杠（Pages 目录式 URL 会重定向并补上斜杠）
function normalizePath(raw: unknown): string {
  return String(raw || '').replace(/\/+$/, '')
}

const pathParts = computed(() => {
  const path = normalizePath(route.params.path)
  return path ? path.split('/') : []
})

const currentCategory = computed<CategoryNode | null>(() => {
  const path = normalizePath(route.params.path)
  if (!path) return null
  return findNode(store.categories, path)
})

const articles = computed<ArticleListItem[]>(() => {
  if (!currentCategory.value) return []
  const flat = store.flattenArticles(currentCategory.value.children || [])
  const path = normalizePath(route.params.path)
  return flat.filter(a => a.category === path || a.category.startsWith(path + '/'))
})

/** 子分类只展示目录；直属文档由下方文章列表负责，避免同一篇出现两次 */
const subCategories = computed<CategoryNode[]>(() => {
  return (currentCategory.value?.children || []).filter(
    child => child.type === 'folder' || !!child.children?.length
  )
})

const lastUpdated = computed(() => {
  let latest = ''
  for (const a of articles.value) {
    if (a.created && a.created > latest) latest = a.created
  }
  return latest ? formatDate(latest) : ''
})

function findNode(nodes: CategoryNode[], targetPath: string): CategoryNode | null {
  for (const node of nodes) {
    if (node.path === targetPath) return node
    if (node.children) {
      const found = findNode(node.children, targetPath)
      if (found) return found
    }
  }
  return null
}

function formatDate(date: string): string {
  if (!date) return ''
  const d = new Date(date)
  if (Number.isNaN(d.getTime())) return date
  return `${d.getFullYear()}.${String(d.getMonth() + 1).padStart(2, '0')}.${String(d.getDate()).padStart(2, '0')}`
}

function navigateTo(node: CategoryNode) {
  if (node.type === 'document') {
    router.push(`/blog/article/${node.path}`)
  } else {
    router.push(`/blog/category/${node.path}`)
  }
}

function openArticle(article: ArticleListItem) {
  router.push(`/blog/article/${article.path}`)
}

async function init() {
  loading.value = true
  error.value = null
  try {
    if (!store.categories.length) {
      await store.fetchCategories()
    }
  } catch (e: any) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function goBack() {
  if (window.history.length > 1) {
    router.back()
  } else {
    router.push('/blog/')
  }
}

onMounted(init)
</script>

<style lang="scss" scoped>
.category-page {
  padding-bottom: 96px;
}

/* ══ Header ═════════════════════════════════════════════════════════════ */
.category-header {
  position: relative;
  overflow: hidden;
  padding: clamp(34px, 5vw, 66px) 0 clamp(36px, 5vw, 62px);
  border-bottom: 1px solid var(--ak-border);
}

.category-grid-bg {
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

.category-halftone {
  position: absolute;
  top: 0;
  right: 0;
  width: 40%;
  height: 100%;
  pointer-events: none;
  background-image: radial-gradient(circle, var(--ak-fg-subtle) 1px, transparent 1px);
  background-size: 11px 11px;
  opacity: .12;
  mask-image: radial-gradient(ellipse at 70% 30%, #000, transparent 70%);
  -webkit-mask-image: radial-gradient(ellipse at 70% 30%, #000, transparent 70%);
}

.category-watermark {
  position: absolute;
  right: -1vw;
  top: 50%;
  transform: translateY(-50%);
  font-family: var(--ak-font-display);
  font-size: clamp(180px, 24vw, 340px);
  font-weight: 700;
  line-height: .8;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-border-strong);
  opacity: .18;
  pointer-events: none;
  user-select: none;
}

.header-grid {
  position: relative;
  z-index: 1;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 286px;
  gap: clamp(26px, 4vw, 56px);
  align-items: center;
}

.header-main { min-width: 0; }

.back-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  height: 30px;
  padding: 0 10px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  color: var(--ak-fg-muted);
  font-size: 11.5px;
  transition: color .15s, border-color .15s, background .15s;
}

.back-btn:hover {
  color: var(--ak-fg);
  border-color: var(--ak-fg-muted);
  background: var(--ak-bg-surface-2);
}

.breadcrumb {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  margin: 15px 0 18px;
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  letter-spacing: .05em;
  text-transform: uppercase;
}

.breadcrumb-link { color: var(--ak-accent); }
.breadcrumb-link:hover { color: var(--ak-accent-hover); }
.breadcrumb-sep { color: var(--ak-fg-subtle); }
.breadcrumb-current { color: var(--ak-fg-subtle); }
.breadcrumb-active { color: var(--ak-fg-muted); }

.section-kicker {
  margin-bottom: 9px;
  font-family: var(--ak-font-label);
  font-size: 9.5px;
  font-weight: 600;
  letter-spacing: .18em;
  text-transform: uppercase;
  color: var(--ak-accent);
}

.cat-title-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 14px;
  position: relative;
  z-index: 1;
}

.cat-title {
  margin: 0;
  font-family: var(--ak-font-display);
  font-size: clamp(34px, 4.6vw, 62px);
  font-weight: 700;
  line-height: .95;
  letter-spacing: -.015em;
  color: var(--ak-fg);
}

.cat-count-badge {
  display: inline-flex;
  align-items: center;
  height: 24px;
  padding: 0 8px;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
  color: var(--ak-accent);
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
}

.cat-desc {
  max-width: 640px;
  margin: 14px 0 0;
  font-size: 13.5px;
  line-height: 1.8;
  color: var(--ak-fg-muted);
}

.cat-desc--muted {
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  letter-spacing: .08em;
  text-transform: uppercase;
  color: var(--ak-fg-subtle);
}

/* Category data panel */
.cat-info-panel {
  position: relative;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  box-shadow: var(--blog-shadow-2);
}

.cat-info-panel::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  border-style: solid;
  border-width: 10px 10px 0 0;
  border-color: var(--ak-accent) transparent transparent transparent;
}

.cat-info-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 11px 14px;
  border-bottom: 1px solid var(--ak-border);
  background: var(--ak-bg-surface-2);
  font-family: var(--ak-font-label);
  font-size: 9px;
  font-weight: 600;
  letter-spacing: .18em;
  color: var(--ak-fg-muted);
}

.cat-info-head span:last-child { color: var(--ak-accent); font-family: var(--ak-font-mono); }

.cat-info-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
}

.cat-info-grid > div {
  padding: 13px 14px;
  border-bottom: 1px solid var(--ak-border-subtle);
}

.cat-info-grid > div:nth-child(odd) { border-right: 1px solid var(--ak-border-subtle); }
.cat-info-wide { grid-column: 1 / -1; border-right: 0 !important; }

.cat-info-value {
  display: block;
  font-family: var(--ak-font-display);
  font-size: 26px;
  font-weight: 700;
  line-height: 1;
  color: var(--ak-fg);
}

.cat-info-value--date { font-size: 17px; }

.cat-info-label {
  display: block;
  margin-top: 5px;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-subtle);
}

.cat-info-foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 9px 14px;
  background: var(--ak-bg-inset);
}

.cat-info-foot span:last-child {
  overflow: hidden;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .08em;
  color: var(--ak-fg-subtle);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.barcode {
  flex: none;
  width: 64px;
  height: 14px;
  background: repeating-linear-gradient(90deg, var(--ak-fg-muted) 0 1px, transparent 1px 3px, var(--ak-fg-muted) 3px 5px, transparent 5px 8px);
  opacity: .3;
}

/* ══ Sections ═══════════════════════════════════════════════════════════ */
.sub-section { padding-top: clamp(46px, 5vw, 72px); }
.articles-section { padding-top: clamp(46px, 5vw, 72px); }

.sub-categories {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 10px;
}

.sub-cat-card {
  position: relative;
  display: flex;
  align-items: center;
  gap: 13px;
  padding: 14px 16px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  color: var(--ak-fg-secondary);
  text-align: left;
  animation: row-in .4s var(--blog-ease) both;
  transition: transform .2s var(--blog-ease), border-color .2s, background .2s, box-shadow .2s;
}

.sub-cat-card:hover {
  transform: translateY(-2px);
  border-color: var(--ak-accent-muted);
  background: var(--ak-bg-surface-2);
  box-shadow: var(--blog-shadow-2);
}

.sub-cat-index {
  flex: none;
  width: 22px;
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  color: var(--ak-fg-subtle);
}

.sub-cat-icon {
  display: grid;
  place-items: center;
  width: 34px;
  height: 34px;
  flex: none;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
  color: var(--ak-accent);
}

.sub-cat-info {
  flex: 1;
  min-width: 0;
}

.sub-cat-name {
  display: block;
  overflow: hidden;
  font-family: var(--ak-font-display);
  font-size: 16px;
  font-weight: 700;
  line-height: 1.2;
  color: var(--ak-fg);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.sub-cat-desc {
  display: block;
  margin-top: 4px;
  overflow: hidden;
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .04em;
  color: var(--ak-fg-subtle);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.sub-cat-arrow {
  flex: none;
  color: var(--ak-fg-subtle);
  transition: color .15s, transform .15s;
}

.sub-cat-card:hover .sub-cat-arrow {
  color: var(--ak-accent);
  transform: translateX(2px);
}

/* ══ Article rows ═══════════════════════════════════════════════════════ */
.articles-list {
  display: flex;
  flex-direction: column;
  gap: 7px;
}

.article-row {
  position: relative;
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 15px 18px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  cursor: pointer;
  animation: row-in .4s var(--blog-ease) both;
  transition: transform .18s var(--blog-ease), border-color .18s, background .18s, box-shadow .18s;
}

.article-row::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0;
  width: 2px;
  background: var(--ak-accent);
  opacity: 0;
  transition: opacity .18s;
}

.article-row:hover {
  transform: translateX(3px);
  border-color: var(--ak-accent-muted);
  background: var(--ak-bg-surface-2);
  box-shadow: var(--blog-shadow-1);
}

.article-row:hover::before { opacity: 1; }

@keyframes row-in {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

.row-index {
  flex: none;
  width: 28px;
  font-family: var(--ak-font-display);
  font-size: 17px;
  font-weight: 700;
  line-height: 1;
  color: var(--ak-fg-subtle);
}

.row-body { flex: 1; min-width: 0; }

.row-top {
  display: flex;
  align-items: center;
  gap: 9px;
  margin-bottom: 4px;
  font-family: var(--ak-font-mono);
  font-size: 8px;
  letter-spacing: .06em;
  text-transform: uppercase;
}

.row-cat { color: var(--ak-accent); }
.row-date { color: var(--ak-fg-subtle); }

.row-title {
  margin: 0 0 4px;
  overflow: hidden;
  font-family: var(--ak-font-display);
  font-size: 17px;
  font-weight: 700;
  line-height: 1.35;
  color: var(--ak-fg);
  text-overflow: ellipsis;
  transition: color .15s;
}

.article-row:hover .row-title { color: var(--ak-accent); }

.row-desc {
  margin: 0 0 8px;
  overflow: hidden;
  font-size: 12.5px;
  line-height: 1.65;
  color: var(--ak-fg-muted);
  display: -webkit-box;
  -webkit-line-clamp: 1;
  line-clamp: 1;
  -webkit-box-orient: vertical;
}

.row-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 4px;
}

.row-arrow {
  flex: none;
  color: var(--ak-fg-subtle);
  transition: color .15s, transform .15s;
}

.article-row:hover .row-arrow {
  color: var(--ak-accent);
  transform: translateX(3px);
}

/* ══ States ═════════════════════════════════════════════════════════════ */
.state-panel {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  min-height: 320px;
  padding: 38px 20px;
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

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  min-height: 280px;
  padding: 38px 20px;
  border: 1px dashed var(--ak-border-strong);
  background: var(--ak-bg-surface);
}

.empty-state p {
  margin: 0;
  font-size: 13px;
  color: var(--ak-fg-muted);
}

/* ══ Responsive ═════════════════════════════════════════════════════════ */
@media (max-width: 900px) {
  .header-grid { grid-template-columns: 1fr; }
  .cat-info-panel { width: min(100%, 480px); }
  .cat-info-grid { grid-template-columns: 1fr 1fr 1fr; }
  .cat-info-grid > div:nth-child(odd) { border-right: 0; }
  .cat-info-grid > div:not(:last-child) { border-right: 1px solid var(--ak-border-subtle) !important; }
  .cat-info-wide { grid-column: auto; }
}

@media (max-width: 680px) {
  .category-page { padding-bottom: 72px; }
  .category-header { padding: 22px 0 24px; }
  .cat-title { font-size: clamp(28px, 8vw, 42px); }
  .cat-desc { font-size: 12.5px; }
  .cat-info-panel { width: 100%; }
  .cat-info-grid { grid-template-columns: repeat(3, 1fr); }
  .cat-info-grid > div { border-bottom: 0; }
  .cat-info-grid > div:not(:last-child) { border-right: 1px solid var(--ak-border-subtle) !important; }
  .cat-info-grid > div:last-child { border-right: 0 !important; }
  .cat-info-wide { grid-column: auto; }
  .cat-info-value { font-size: 22px; }
  .cat-info-value--date { font-size: 15px; }
  .cat-info-foot { display: none; }

  .sub-section,
  .articles-section { padding-top: 34px; }
  .sub-categories { grid-template-columns: 1fr; gap: 7px; }
  .sub-cat-card { padding: 12px 13px; }
  .sub-cat-index { display: none; }

  .article-row { padding: 12px 13px; gap: 10px; }
  .article-row:hover { transform: none; }
  .row-index { display: none; }
  .row-title { font-size: 15px; }
  .row-desc { -webkit-line-clamp: 2; line-clamp: 2; }
}

@media (max-width: 440px) {
  .cat-title-row { gap: 8px; }
  .cat-count-badge { height: 21px; font-size: 8.5px; }
  .cat-info-grid { grid-template-columns: repeat(3, 1fr); }
  .cat-info-grid > div:not(:last-child) { border-right: 1px solid var(--ak-border-subtle) !important; }
  .cat-info-grid > div:last-child { border-right: 0 !important; }
  .cat-info-value { font-size: 20px; }
  .cat-info-value--date { font-size: 14px; }
}
</style>