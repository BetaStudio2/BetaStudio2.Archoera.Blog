<template>
  <div class="article-page">
    <div v-if="loading" class="blog-container state-panel">
      <span class="state-spinner"></span>
      <span>LOADING DOCUMENT…</span>
    </div>

    <div v-else-if="error" class="blog-container state-panel state-panel--error">
      <span class="state-mark">!</span>
      <p>{{ error }}</p>
      <router-link to="/blog/" class="blog-btn blog-btn--outline blog-btn--sm">{{ $t('blog.backHome') }}</router-link>
    </div>

    <template v-else-if="article">
      <!-- ══ Article header ══ -->
      <header class="article-header">
        <div class="article-grid-bg" aria-hidden="true"></div>
        <div class="article-halftone" aria-hidden="true"></div>

        <div class="blog-container">
          <div class="header-top">
            <button class="back-btn" type="button" @click="goBack">
              <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><polyline points="15 18 9 12 15 6"/></svg>
              {{ $t('common.back') }}
            </button>

            <div class="breadcrumb">
              <router-link to="/blog/" class="breadcrumb-link">{{ $t('blog.home') }}</router-link>
              <span class="breadcrumb-sep">/</span>
              <span v-if="categoryParts.length" class="breadcrumb-current">{{ categoryParts[0] }}</span>
              <template v-if="categoryParts.length > 1">
                <span class="breadcrumb-sep">/</span>
                <span class="breadcrumb-current">{{ categoryParts.slice(1).join(' / ') }}</span>
              </template>
            </div>
          </div>

          <div class="article-header-grid">
            <div class="header-main">
              <div class="article-kicker">
                <span class="kicker-line"></span>
                <span>ARTICLE</span>
                <span v-if="article.meta?.category" class="kicker-category">/ {{ categoryParts.join(' / ') }}</span>
              </div>

              <h1 class="article-title">{{ article.title }}</h1>
              <p v-if="article.meta?.subtitle" class="article-subtitle">{{ article.meta.subtitle }}</p>

              <div class="article-meta">
                <div v-if="author" class="meta-item meta-author">
                  <img v-if="author.avatar" :src="author.avatar" class="author-avatar" alt="" />
                  <span>{{ author.display_name }}</span>
                </div>
                <span v-if="article.meta?.created" class="meta-item">
                  <svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="3" y1="10" x2="21" y2="10"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="16" y1="2" x2="16" y2="6"/></svg>
                  {{ article.meta.created }}
                </span>
                <span v-if="article.meta?.reading_time_minutes" class="meta-item">
                  <svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                  {{ $t('blog.minutes', { count: article.meta.reading_time_minutes }) }}
                </span>
                <span class="meta-item meta-id">DOC / {{ articleCode }}</span>
                <button class="meta-copy" type="button" @click="copyLink">
                  <svg v-if="!copied" viewBox="0 0 24 24" width="11" height="11" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><rect x="9" y="9" width="12" height="12" rx="1"/><path d="M5 15H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h10a1 1 0 0 1 1 1v1"/></svg>
                  <svg v-else viewBox="0 0 24 24" width="11" height="11" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="m4 12 5 5L20 6"/></svg>
                  {{ copied ? $t('blog.copied') : $t('blog.copyLink') }}
                </button>
              </div>
            </div>

            <aside class="doc-panel">
              <div class="doc-head">
                <span>DOCUMENT DATA</span>
                <span>#{{ articleCode }}</span>
              </div>
              <dl class="doc-data">
                <div><dt>CATEGORY</dt><dd>{{ article.meta?.category || '—' }}</dd></div>
                <div><dt>PUBLISHED</dt><dd>{{ article.meta?.created || '—' }}</dd></div>
                <div><dt>READ TIME</dt><dd>{{ article.meta?.reading_time_minutes ? $t('blog.minutes', { count: article.meta.reading_time_minutes }) : '—' }}</dd></div>
              </dl>
              <div class="doc-actions">
                <button class="blog-btn blog-btn--outline blog-btn--sm" type="button" @click="copyLink">
                  <svg v-if="!copied" viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><rect x="9" y="9" width="12" height="12" rx="1"/><path d="M5 15H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h10a1 1 0 0 1 1 1v1"/></svg>
                  <svg v-else viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="m4 12 5 5L20 6"/></svg>
                  {{ copied ? $t('blog.copied') : $t('blog.copyLink') }}
                </button>
              </div>
            </aside>
          </div>
        </div>
      </header>

      <!-- ══ Cover ══ -->
      <div v-if="coverUrl" class="blog-container cover-wrap">
        <div class="article-cover">
          <img :src="coverUrl" :alt="article.title" />
          <div class="cover-fade"></div>
          <span class="cover-corner cover-corner--tl"></span>
          <span class="cover-corner cover-corner--br"></span>
          <span class="cover-code">VISUAL / {{ categoryParts[0] || 'DOCUMENT' }}</span>
        </div>
      </div>

      <!-- ══ Body + TOC ══ -->
      <div class="blog-container article-layout">
        <article class="article-body">
          <div
            ref="contentRef"
            class="article-prose"
            v-html="renderedContent"
            @click="handleContentClick"
          ></div>

          <!-- Tags -->
          <div v-if="article.meta?.tags?.length" class="article-tags">
            <span class="blog-overline">{{ $t('blog.tagsLabel') }}</span>
            <div class="article-tag-list">
              <span v-for="tag in article.meta.tags" :key="tag" class="blog-tag">{{ tag }}</span>
            </div>
          </div>

          <!-- References -->
          <div v-if="article.meta?.references?.length" class="article-references">
            <div class="references-head">
              <span class="section-index">REF</span>
              <h3>{{ $t('blog.referencesTitle') }}</h3>
            </div>
            <ol class="refs-list">
              <li v-for="(ref, i) in article.meta.references" :key="i">
                <a :href="ref.url" target="_blank" rel="noopener">
                  {{ ref.title }}
                  <span v-if="ref.publisher" class="ref-publisher">— {{ ref.publisher }}</span>
                </a>
              </li>
            </ol>
          </div>

          <div class="article-end"><span>// END OF ARTICLE</span></div>

          <!-- Author card -->
          <div v-if="author" class="author-card">
            <div class="author-avatar-wrap">
              <img :src="author.avatar || defaultAvatar" :alt="author.display_name" class="author-card-avatar" />
            </div>
            <div class="author-card-info">
              <span class="blog-overline">{{ $t('blog.authorTagline') }}</span>
              <h4>{{ author.display_name }}</h4>
            </div>
            <a href="https://github.com/BetaStudio2" target="_blank" rel="noopener" class="blog-btn blog-btn--ghost blog-btn--sm">
              GitHub
              <svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M7 17 16.2 7.8M17 17V7H7"/></svg>
            </a>
          </div>

          <!-- Prev / Next -->
          <div v-if="prevArticle || nextArticle" class="post-nav">
            <button v-if="prevArticle" class="post-nav-item prev" type="button" @click="openArticle(prevArticle)">
              <span class="post-nav-label">← {{ $t('blog.prevArticle') }}</span>
              <span class="post-nav-title">{{ prevArticle.title }}</span>
            </button>
            <button v-if="nextArticle" class="post-nav-item next" type="button" @click="openArticle(nextArticle)">
              <span class="post-nav-label">{{ $t('blog.nextArticle') }} →</span>
              <span class="post-nav-title">{{ nextArticle.title }}</span>
            </button>
          </div>
        </article>

        <!-- Sidebar: Table of contents -->
        <aside class="article-sidebar" v-if="toc.length">
          <div class="toc-panel">
            <div class="toc-head">
              <div>
                <span class="toc-overline">ON THIS PAGE</span>
                <h4 class="toc-title">{{ $t('blog.tocTitle') }}</h4>
              </div>
              <span class="toc-percent">{{ readPct }}%</span>
            </div>
            <div class="toc-progress"><div class="toc-progress-bar" :style="{ width: readPct + '%' }"></div></div>
            <nav class="toc-nav">
              <a
                v-for="(item, i) in toc"
                :key="i"
                :href="item.href"
                class="toc-link"
                :class="{ 'toc-active': activeToc === item.href }"
                @click.prevent="scrollToHeading(item.href)"
              >
                <span class="toc-index">{{ String(i + 1).padStart(2, '0') }}</span>
                <span class="toc-text">{{ item.text }}</span>
              </a>
            </nav>
            <div class="toc-foot">
              <button type="button" @click="copyLink">
                {{ copied ? $t('blog.copied') : $t('blog.copyLink') }}
              </button>
              <span>{{ articleCode }}</span>
            </div>
          </div>
          <div class="sidebar-note">TERMINAL / DOCUMENT VIEWER</div>
        </aside>
      </div>

      <!-- ══ Related ══ -->
      <div v-if="relatedArticles.length" class="blog-container related-section">
        <div class="section-head">
          <span class="section-index">03</span>
          <div class="section-title-group">
            <span class="section-overline">KEEP READING</span>
            <h2 class="section-title">{{ $t('blog.relatedPosts') }}</h2>
          </div>
          <span class="section-rule"></span>
          <span class="section-note">{{ relatedArticles.length }} ENTRIES</span>
        </div>

        <div class="related-grid">
          <article v-for="item in relatedArticles" :key="item.path" class="related-card" role="link" tabindex="0" @click="openArticle(item)" @keydown.enter.prevent="openArticle(item)" @keydown.space.prevent="openArticle(item)">
            <div class="related-cover">
              <img v-if="item.cover" :src="itemCoverUrl(item)" :alt="item.title" />
              <div v-else class="related-fallback">
                <span>{{ item.category.split('/')[0].slice(0, 1) || 'B' }}</span>
                <i>{{ item.category.split('/')[0] }}</i>
              </div>
            </div>
            <div class="related-body">
              <span class="related-cat">{{ item.category.split('/')[0] }}</span>
              <h3>{{ item.title }}</h3>
              <span class="related-date">{{ formatListDate(item.created) }}</span>
            </div>
          </article>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch, nextTick, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { api } from '@/blog/services/api'
import { useBlogStore, type ArticleListItem } from '@/blog/stores/blog'
import { STATIC_MODE, withBase, asset } from '@/utils/siteMode'
import type { ArticleResponse } from '@/blog/types'

const route = useRoute()
const router = useRouter()
const store = useBlogStore()
const { t, locale } = useI18n()
const contentRef = ref<HTMLElement | null>(null)
const defaultAvatar = asset('images/about-cover.jpg')

const article = ref<ArticleResponse | null>(null)
const loading = ref(true)
const error = ref<string | null>(null)
const activeToc = ref('')
const readPct = ref(0)
const copied = ref(false)
let copyTimer: ReturnType<typeof setTimeout> | null = null

// GitHub Pages 会把 /blog/article/xxx 301 到 /blog/article/xxx/，
// 使 path 参数末尾多一个斜杠；统一去掉，保证能和导出数据里的路径对上
function normalizePath(raw: unknown): string {
  return String(raw || '').replace(/\/+$/, '')
}

const articlePath = computed(() => normalizePath(route.params.path))

const articleCode = computed(() => {
  const raw = String(article.value?.meta?.id || articlePath.value.split('/').pop() || 'B2DOC')
  const ascii = raw.replace(/[^a-zA-Z0-9]+/g, '').slice(0, 6).toUpperCase()
  return ascii || 'B2DOC'
})

const author = computed(() => article.value?.author || null)

const categoryParts = computed(() => {
  if (!article.value?.meta?.category) return []
  return article.value.meta.category.split('/')
})

const renderedContent = computed(() => {
  if (!article.value?.content) return '<p>' + t('blog.noContent') + '</p>'
  // 静态模式下资源路径已在构建期改写为带 base 的绝对地址，无需再处理
  if (STATIC_MODE) return article.value.content
  // Rewrite relative URLs to absolute paths under /documents/category-files/
  const rawPath = articlePath.value
  const basePath = `/documents/category-files/${encodeURI(rawPath)}`
  return article.value.content.replace(
    /(src|href)\s*=\s*"((?!https?:\/\/|\/\/|\/|data:|#|mailto:)[^"]*)"/gi,
    (_, attr, url) => `${attr}="${basePath}/${url}"`
  ).replace(
    /(src|href)\s*=\s*'((?!https?:\/\/|\/\/|\/|data:|#|mailto:)[^']*)'/gi,
    (_, attr, url) => `${attr}='${basePath}/${url}'`
  )
})

interface TocItem {
  href: string
  text: string
}

const toc = computed<TocItem[]>(() => {
  if (!article.value?.meta?.sections) return []
  return article.value.meta.sections.map(s => ({
    href: `#${s.id}`,
    text: s.title
  }))
})

/** 文章封面横幅：优先 cover，缺省时回退正文第一张图片资源 */
const coverUrl = computed(() => {
  const meta = article.value?.meta
  const coverAsset = Array.isArray(meta?.assets)
    ? meta.assets.find(a => a && a.type === 'image' && a.path)
    : null
  const cover = meta?.cover || coverAsset?.path
  if (!cover) return ''
  if (/^https?:\/\//i.test(cover)) return cover
  if (cover.startsWith('/static/') || cover.startsWith('/background/')) return withBase(cover)
  if (STATIC_MODE) {
    const seg = articlePath.value.split('/').map(encodeURIComponent).join('/')
    return withBase(`/static/documents/${seg}/${cover}`)
  }
  const base = `/documents/category-files/${encodeURI(articlePath.value)}`
  return `${base}/${cover.split('/').map(encodeURIComponent).join('/')}`
})

/** 按发布时间排序的全局文章列表，用于上一篇 / 下一篇 / 相关文章 */
const sortedArticles = computed<ArticleListItem[]>(() => {
  return [...store.flattenArticles()].sort((a, b) => b.created.localeCompare(a.created))
})
const currentIndex = computed(() => sortedArticles.value.findIndex(a => a.path === articlePath.value))
const prevArticle = computed(() => currentIndex.value > 0 ? sortedArticles.value[currentIndex.value - 1] : null)
const nextArticle = computed(() => currentIndex.value >= 0 ? sortedArticles.value[currentIndex.value + 1] || null : null)
const relatedArticles = computed<ArticleListItem[]>(() => {
  const list = sortedArticles.value.filter(a => a.path !== articlePath.value)
  const cat = String(article.value?.meta?.category || '').split('/')[0]
  const same = list.filter(a => a.category.split('/')[0] === cat)
  const others = list.filter(a => a.category.split('/')[0] !== cat)
  return [...same, ...others].slice(0, 3)
})

function openArticle(item: ArticleListItem) {
  router.push(`/blog/article/${item.path}`)
}

function formatListDate(date: string): string {
  if (!date) return ''
  const d = new Date(date)
  if (Number.isNaN(d.getTime())) return date
  return `${d.getFullYear()}.${String(d.getMonth() + 1).padStart(2, '0')}.${String(d.getDate()).padStart(2, '0')}`
}

function itemCoverUrl(item: ArticleListItem): string {
  if (!item.cover) return ''
  if (STATIC_MODE) return withBase(item.cover)
  const base = `/documents/category-files/${item.path.split('/').map(encodeURIComponent).join('/')}`
  return `${base}/${item.cover.split('/').map(encodeURIComponent).join('/')}`
}

async function copyLink() {
  const url = window.location.href
  try {
    await navigator.clipboard.writeText(url)
  } catch {
    const ta = document.createElement('textarea')
    ta.value = url
    ta.setAttribute('readonly', '')
    ta.style.position = 'fixed'
    ta.style.opacity = '0'
    document.body.appendChild(ta)
    ta.select()
    document.execCommand('copy')
    ta.remove()
  }
  copied.value = true
  if (copyTimer) clearTimeout(copyTimer)
  copyTimer = setTimeout(() => { copied.value = false }, 2000)
}

function handleContentClick(e: MouseEvent) {
  const target = e.target as HTMLElement
  if (target.tagName === 'A' && target.getAttribute('href')?.startsWith('#')) {
    e.preventDefault()
    scrollToHeading(target.getAttribute('href')!)
  }
}

// 点击目录后的平滑滚动期间，锁定 TOC 高亮为目标章节，避免被 onScroll 的中间章节覆盖
let tocScrollLock = false
let tocScrollEndTimer: number | undefined

function onTocScrollEnd() {
  tocScrollLock = false
  clearTimeout(tocScrollEndTimer)
}

/**
 * 文章配图是 loading="lazy"：如果目标章节在图片下方，平滑滚动途中图片才加载，
 * 高度突然增加会把目标推走，表现为“点了目录却停不到位置 / 越点越往下”。
 * 跳转前先把正文里的懒加载图片放出来，并等它们完成（最多等 1.2s）。
 */
async function ensureArticleImagesReady() {
  const root = contentRef.value
  if (!root) return
  const pending: Promise<unknown>[] = []
  root.querySelectorAll<HTMLImageElement>('img[loading="lazy"]').forEach(img => {
    if (img.complete) return
    if (img.getAttribute('width') && img.getAttribute('height')) {
      img.loading = 'eager'
      return
    }
    img.loading = 'eager'
    pending.push(new Promise<void>(resolve => {
      img.addEventListener('load', () => resolve(), { once: true })
      img.addEventListener('error', () => resolve(), { once: true })
    }))
  })
  if (!pending.length) return
  await Promise.race([
    Promise.all(pending),
    new Promise<void>(resolve => window.setTimeout(resolve, 1200)),
  ])
}

async function scrollToHeading(href: string) {
  const id = href.replace('#', '')
  const el = document.getElementById(id)
  if (!el) return

  activeToc.value = href
  tocScrollLock = true
  clearTimeout(tocScrollEndTimer)
  tocScrollEndTimer = window.setTimeout(onTocScrollEnd, 1200)

  await ensureArticleImagesReady()

  const container = document.querySelector<HTMLElement>('.blog-app')
  if (container) {
    const containerRect = container.getBoundingClientRect()
    const elRect = el.getBoundingClientRect()
    const offset = elRect.top - containerRect.top - 80
    container.scrollTo({ top: container.scrollTop + offset, behavior: 'smooth' })
  }

  history.replaceState(null, '', href)
}

function goBack() {
  if (window.history.length > 1) {
    router.back()
  } else {
    router.push('/blog/')
  }
}

function onScroll() {
  const container = document.querySelector<HTMLElement>('.blog-app')
  if (container) {
    const max = container.scrollHeight - container.clientHeight
    readPct.value = max > 0 ? Math.min(100, Math.round((container.scrollTop / max) * 100)) : 0
  }
  if (tocScrollLock) return
  if (!toc.value.length) return
  const baseTop = container ? container.getBoundingClientRect().top : 0
  const headings = toc.value.map(t => {
    const el = document.getElementById(t.href.replace('#', ''))
    return el ? { href: t.href, top: el.getBoundingClientRect().top - baseTop } : null
  }).filter(Boolean) as { href: string; top: number }[]

  let current = ''
  for (const h of headings) {
    if (h.top <= 80) current = h.href
  }
  if (!current && headings.length) current = headings[0].href
  activeToc.value = current
}

/**
 * Recreate <script> elements inside contentRef so inline scripts actually execute.
 * Browser's innerHTML (used by v-html) discards script execution.
 */
function recreateScripts() {
  const el = contentRef.value
  if (!el) return
  el.querySelectorAll('script').forEach((s) => {
    const ns = document.createElement('script')
    for (let i = 0; i < s.attributes.length; i++) {
      ns.setAttribute(s.attributes[i].name, s.attributes[i].value)
    }
    ns.textContent = s.textContent
    s.replaceWith(ns)
  })
}

let loadSeq = 0

async function init() {
  const seq = ++loadSeq
  loading.value = true
  error.value = null
  try {
    const path = articlePath.value
    if (!path) throw new Error(t('blog.invalidArticlePath'))
    if (!store.categories.length) {
      try { await store.fetchCategories() } catch { /* 上下篇导航为可选增强，不阻断正文 */ }
    }
    const res = await api.getCategoryContent(path)
    // 连续点击相关文章 / 上一篇下一篇时，忽略已经过期的请求
    if (seq !== loadSeq) return
    article.value = res
  } catch (e: any) {
    if (seq === loadSeq) error.value = e.message
  } finally {
    if (seq === loadSeq) loading.value = false
  }
}

watch(() => article.value?.content, () => {
  if (article.value?.content) {
    nextTick(recreateScripts)
  }
})

// 同一路由组件内切换文章（相关文章 / 上一篇 / 下一篇）不会重新挂载，
// 必须监听路径变化重新拉取正文。
watch(articlePath, (nextPath, prevPath) => {
  if (!nextPath || nextPath === prevPath) return
  article.value = null
  activeToc.value = ''
  readPct.value = 0
  copied.value = false
  init()
})

// 界面语言切换时按对应语言版本重新加载文章内容
watch(locale, () => {
  if (route.params.path) init()
})

onMounted(() => {
  init()
  const container = document.querySelector<HTMLElement>('.blog-app')
  if (container) {
    container.addEventListener('scroll', onScroll, { passive: true })
    container.addEventListener('scrollend', onTocScrollEnd)
  }
})

onUnmounted(() => {
  clearTimeout(tocScrollEndTimer)
  if (copyTimer) clearTimeout(copyTimer)
  const container = document.querySelector<HTMLElement>('.blog-app')
  if (container) {
    container.removeEventListener('scroll', onScroll)
    container.removeEventListener('scrollend', onTocScrollEnd)
  }
})
</script>

<style lang="scss" scoped>
.article-page { padding-bottom: 100px; }

/* ══ Header ═════════════════════════════════════════════════════════════ */
.article-header {
  position: relative;
  overflow: hidden;
  padding: clamp(30px, 4.4vw, 58px) 0 clamp(32px, 4.6vw, 54px);
  border-bottom: 1px solid var(--ak-border);
}

.article-grid-bg {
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

.article-halftone {
  position: absolute;
  top: 0;
  right: 0;
  width: 38%;
  height: 100%;
  pointer-events: none;
  background-image: radial-gradient(circle, var(--ak-fg-subtle) 1px, transparent 1px);
  background-size: 11px 11px;
  opacity: .11;
  mask-image: radial-gradient(ellipse at 68% 24%, #000, transparent 68%);
  -webkit-mask-image: radial-gradient(ellipse at 68% 24%, #000, transparent 68%);
}

.header-top {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 14px;
  margin-bottom: 26px;
}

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
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  letter-spacing: .05em;
  text-transform: uppercase;
}

.breadcrumb-link { color: var(--ak-accent); }
.breadcrumb-link:hover { color: var(--ak-accent-hover); }
.breadcrumb-sep { color: var(--ak-fg-subtle); }
.breadcrumb-current { color: var(--ak-fg-subtle); }

.article-header-grid {
  position: relative;
  z-index: 1;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 286px;
  gap: clamp(26px, 4vw, 56px);
  align-items: end;
}

.header-main { min-width: 0; }

.article-kicker {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 12px;
  font-family: var(--ak-font-label);
  font-size: 9.5px;
  font-weight: 600;
  letter-spacing: .18em;
  text-transform: uppercase;
  color: var(--ak-accent);

  .kicker-line { width: 20px; height: 2px; background: var(--ak-accent); }
  .kicker-category { color: var(--ak-fg-subtle); }
}

.article-title {
  margin: 0;
  max-width: 950px;
  font-family: var(--ak-font-display);
  font-size: clamp(32px, 4.5vw, 60px);
  font-weight: 700;
  line-height: .98;
  letter-spacing: -.02em;
  color: var(--ak-fg);
  text-wrap: balance;
}

.article-subtitle {
  max-width: 760px;
  margin: 14px 0 0;
  font-size: 15px;
  line-height: 1.65;
  color: var(--ak-fg-muted);
}

.article-meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 14px;
  margin-top: 22px;
  font-family: var(--ak-font-mono);
  font-size: 9.5px;
  letter-spacing: .04em;
  color: var(--ak-fg-subtle);
}

.meta-item {
  display: inline-flex;
  align-items: center;
  gap: 5px;
}

.meta-author { color: var(--ak-fg-secondary); }

.author-avatar {
  width: 22px;
  height: 22px;
  object-fit: cover;
  border: 1px solid var(--ak-border);
  border-radius: 50%;
}

.meta-id {
  padding: 3px 6px;
  border: 1px solid var(--ak-border-subtle);
  background: var(--ak-bg-surface);
  color: var(--ak-accent);
  font-size: 8.5px;
}

.meta-copy {
  display: none;
  align-items: center;
  gap: 4px;
  padding: 3px 7px;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-accent-subtle);
  color: var(--ak-accent);
  font-family: var(--ak-font-label);
  font-size: 8.5px;
  font-weight: 600;
  letter-spacing: .06em;
  line-height: 1.2;
}

/* Document data panel */
.doc-panel {
  position: relative;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  box-shadow: var(--blog-shadow-2);
}

.doc-panel::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  border-style: solid;
  border-width: 10px 10px 0 0;
  border-color: var(--ak-accent) transparent transparent transparent;
}

.doc-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 11px 14px;
  border-bottom: 1px solid var(--ak-border);
  background: var(--ak-bg-surface-2);
  font-family: var(--ak-font-label);
  font-size: 9px;
  font-weight: 600;
  letter-spacing: .18em;
  color: var(--ak-fg-muted);
}

.doc-head span:last-child { color: var(--ak-accent); font-family: var(--ak-font-mono); }

.doc-data { margin: 0; }

.doc-data > div {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  padding: 8px 14px;
  border-bottom: 1px solid var(--ak-border-subtle);
}

.doc-data dt {
  margin: 0;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .1em;
  color: var(--ak-fg-subtle);
}

.doc-data dd {
  margin: 0;
  min-width: 0;
  overflow: hidden;
  font-size: 10.5px;
  color: var(--ak-fg-secondary);
  text-align: right;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.doc-actions {
  padding: 10px 12px;
  background: var(--ak-bg-inset);
}

.doc-actions .blog-btn { width: 100%; }

/* ══ Cover ══════════════════════════════════════════════════════════════ */
.cover-wrap { padding-top: clamp(26px, 4vw, 44px); }

.article-cover {
  position: relative;
  aspect-ratio: 2.35 / 1;
  max-height: 460px;
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
  box-shadow: var(--blog-shadow-2);
}

.article-cover img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.cover-fade {
  position: absolute;
  inset: 0;
  pointer-events: none;
  background: linear-gradient(to bottom, transparent 52%, color-mix(in srgb, var(--ak-bg-canvas) 56%, transparent));
}

.cover-corner {
  position: absolute;
  width: 22px;
  height: 22px;
  pointer-events: none;
  border-color: var(--ak-accent-2);
  border-style: solid;
}

.cover-corner--tl { top: 8px; left: 8px; border-width: 1px 0 0 1px; }
.cover-corner--br { right: 8px; bottom: 8px; border-width: 0 1px 1px 0; }

.cover-code {
  position: absolute;
  left: 14px;
  bottom: 12px;
  padding: 4px 7px;
  border: 1px solid var(--ak-border);
  background: color-mix(in srgb, var(--ak-bg-canvas) 78%, transparent);
  color: var(--ak-fg-muted);
  font-family: var(--ak-font-mono);
  font-size: 8px;
  letter-spacing: .12em;
  text-transform: uppercase;
  backdrop-filter: blur(6px);
}

/* ══ Layout ═════════════════════════════════════════════════════════════ */
.article-layout {
  display: flex;
  justify-content: center;
  gap: clamp(28px, 4vw, 54px);
  max-width: 1360px;
  padding-top: clamp(30px, 4vw, 46px);
}

.article-body {
  flex: 1;
  min-width: 0;
  max-width: 920px;
  animation: article-in .5s var(--blog-ease) both;
}

@keyframes article-in {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

.article-sidebar {
  width: 276px;
  flex: none;
  position: sticky;
  top: calc(var(--blog-header-h) + 26px);
  align-self: flex-start;
  max-height: calc(100vh - 120px);
  overflow-y: auto;
  display: none;
}

@media (min-width: 1024px) {
  .article-sidebar { display: block; }
}

.toc-panel {
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
}

.toc-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 10px;
  padding: 12px 13px 9px;
  border-bottom: 1px solid var(--ak-border-subtle);
  background: var(--ak-bg-surface-2);
}

.toc-overline {
  display: block;
  margin-bottom: 4px;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .13em;
  color: var(--ak-fg-subtle);
}

.toc-title {
  margin: 0;
  font-family: var(--ak-font-display);
  font-size: 17px;
  font-weight: 700;
  line-height: 1;
  color: var(--ak-fg);
}

.toc-percent {
  flex: none;
  font-family: var(--ak-font-mono);
  font-size: 10px;
  color: var(--ak-accent);
}

.toc-progress {
  height: 2px;
  background: var(--ak-border-subtle);
  overflow: hidden;
}

.toc-progress-bar {
  height: 100%;
  background: linear-gradient(90deg, var(--ak-accent), var(--ak-accent-2));
  transition: width .15s linear;
}

.toc-nav {
  display: flex;
  flex-direction: column;
  gap: 1px;
  padding: 8px;
}

.toc-link {
  display: flex;
  align-items: baseline;
  gap: 7px;
  padding: 6px 7px;
  border-left: 2px solid transparent;
  color: var(--ak-fg-muted);
  font-size: 11.5px;
  line-height: 1.5;
  transition: color .15s, background .15s, border-color .15s;
}

.toc-link:hover {
  color: var(--ak-fg);
  background: var(--ak-bg-hover);
}

.toc-link.toc-active {
  border-left-color: var(--ak-accent);
  background: var(--ak-accent-subtle);
  color: var(--ak-accent);
}

.toc-index {
  flex: none;
  font-family: var(--ak-font-mono);
  font-size: 8px;
  color: var(--ak-fg-subtle);
}

.toc-link.toc-active .toc-index { color: var(--ak-accent); }

.toc-text {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
}

.toc-foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 8px 12px;
  border-top: 1px solid var(--ak-border);
  background: var(--ak-bg-inset);
}

.toc-foot button {
  padding: 0;
  border: 0;
  background: none;
  color: var(--ak-accent);
  font-family: var(--ak-font-label);
  font-size: 9px;
  font-weight: 600;
  letter-spacing: .08em;
  text-transform: uppercase;
}

.toc-foot span {
  overflow: hidden;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  color: var(--ak-fg-subtle);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.sidebar-note {
  margin-top: 10px;
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  letter-spacing: .14em;
  color: var(--ak-fg-subtle);
  text-align: right;
}

/* ══ Tags / refs / end ══════════════════════════════════════════════════ */
.article-tags {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  margin-top: clamp(34px, 4vw, 52px);
  padding-top: 22px;
  border-top: 1px solid var(--ak-border);
}

.article-tags > .blog-overline { padding-top: 5px; }

.article-tag-list {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
}

.article-references {
  margin-top: 30px;
  padding: 18px 20px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
}

.references-head {
  display: flex;
  align-items: center;
  gap: 9px;
  margin-bottom: 12px;
}

.references-head .section-index {
  width: 30px;
  height: 22px;
  font-size: 8.5px;
}

.references-head h3 {
  margin: 0;
  font-family: var(--ak-font-display);
  font-size: 17px;
  font-weight: 700;
  color: var(--ak-fg);
}

.refs-list {
  margin: 0;
  padding-left: 18px;
}

.refs-list li {
  margin-bottom: 7px;
  font-size: 12px;
  line-height: 1.6;
}

.refs-list a {
  color: var(--ak-fg-muted);
  transition: color .15s;
}

.refs-list a:hover { color: var(--ak-accent); }
.ref-publisher { color: var(--ak-fg-subtle); }

.article-end {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 14px;
  margin: 50px 0 34px;
  color: var(--ak-accent);
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  letter-spacing: .18em;
  opacity: .55;
}

.article-end::before,
.article-end::after {
  content: '';
  height: 1px;
  flex: 1;
  background: linear-gradient(90deg, transparent, var(--ak-border-strong));
}

.article-end::after { background: linear-gradient(90deg, var(--ak-border-strong), transparent); }

/* ══ Author card ════════════════════════════════════════════════════════ */
.author-card {
  position: relative;
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 16px 18px;
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background:
    linear-gradient(110deg, var(--ak-accent-subtle), transparent 48%),
    var(--ak-bg-surface);
}

.author-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0;
  width: 2px;
  background: var(--ak-accent);
}

.author-avatar-wrap { flex: none; }

.author-card-avatar {
  display: block;
  width: 50px;
  height: 50px;
  object-fit: cover;
  border: 1px solid var(--ak-accent-muted);
  background: var(--ak-bg-inset);
}

.author-card-info {
  flex: 1;
  min-width: 0;
}

.author-card-info h4 {
  margin: 4px 0 0;
  font-family: var(--ak-font-display);
  font-size: 18px;
  font-weight: 700;
  color: var(--ak-fg);
}

/* ══ Prev / next ════════════════════════════════════════════════════════ */
.post-nav {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 9px;
  margin-top: 14px;
}

.post-nav > :only-child { grid-column: 1 / -1; }

.post-nav-item {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 7px;
  min-width: 0;
  padding: 14px 16px;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  text-align: left;
  transition: border-color .18s, background .18s, transform .18s var(--blog-ease);
}

.post-nav-item:hover {
  border-color: var(--ak-accent-muted);
  background: var(--ak-bg-surface-2);
  transform: translateY(-2px);
}

.post-nav-item.next {
  align-items: flex-end;
  text-align: right;
}

.post-nav-label {
  font-family: var(--ak-font-label);
  font-size: 9px;
  font-weight: 600;
  letter-spacing: .1em;
  text-transform: uppercase;
  color: var(--ak-accent);
}

.post-nav-title {
  overflow: hidden;
  font-family: var(--ak-font-display);
  font-size: 13.5px;
  font-weight: 700;
  line-height: 1.4;
  color: var(--ak-fg-secondary);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  transition: color .15s;
}

.post-nav-item:hover .post-nav-title { color: var(--ak-fg); }

/* ══ Related ════════════════════════════════════════════════════════════ */
.related-section { padding-top: clamp(56px, 6vw, 88px); }

.related-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
}

.related-card {
  overflow: hidden;
  border: 1px solid var(--ak-border);
  background: var(--ak-bg-surface);
  cursor: pointer;
  transition: transform .2s var(--blog-ease), border-color .2s, box-shadow .2s;
}

.related-card:hover {
  transform: translateY(-3px);
  border-color: var(--ak-accent-muted);
  box-shadow: var(--blog-shadow-2);
}

.related-cover {
  position: relative;
  height: 120px;
  overflow: hidden;
  background:
    radial-gradient(circle at 30% 20%, var(--ak-accent-subtle), transparent 60%),
    var(--ak-bg-inset);
  border-bottom: 1px solid var(--ak-border);
}

.related-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform .35s var(--blog-ease);
}

.related-card:hover .related-cover img { transform: scale(1.045); }

.related-fallback {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 3px;
}

.related-fallback span {
  font-family: var(--ak-font-display);
  font-size: 46px;
  font-weight: 700;
  line-height: 1;
  color: transparent;
  -webkit-text-stroke: 1px var(--ak-accent-muted);
  opacity: .8;
}

.related-fallback i {
  font-family: var(--ak-font-mono);
  font-size: 7.5px;
  font-style: normal;
  letter-spacing: .12em;
  color: var(--ak-fg-subtle);
  text-transform: uppercase;
}

.related-body { padding: 12px 14px 14px; }

.related-cat {
  font-family: var(--ak-font-mono);
  font-size: 8px;
  letter-spacing: .08em;
  color: var(--ak-accent);
  text-transform: uppercase;
}

.related-body h3 {
  margin: 5px 0 7px;
  overflow: hidden;
  font-family: var(--ak-font-display);
  font-size: 14.5px;
  font-weight: 700;
  line-height: 1.4;
  color: var(--ak-fg);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  transition: color .15s;
}

.related-card:hover .related-body h3 { color: var(--ak-accent); }

.related-date {
  font-family: var(--ak-font-mono);
  font-size: 8.5px;
  color: var(--ak-fg-subtle);
}

/* ══ States ═════════════════════════════════════════════════════════════ */
.state-panel {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  min-height: 360px;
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

/* ══ Responsive ═════════════════════════════════════════════════════════ */
@media (max-width: 1080px) {
  .article-sidebar { width: 248px; }
}

@media (max-width: 900px) {
  .article-header-grid { grid-template-columns: 1fr; align-items: start; }
  .doc-panel { width: min(100%, 480px); }
  .article-layout { flex-direction: column; gap: 26px; }
  .article-sidebar { display: none; }
  .article-body { max-width: 100%; }
}

@media (max-width: 680px) {
  .article-page { padding-bottom: 68px; }
  .article-header { padding: 20px 0 22px; }
  .header-top { gap: 9px; margin-bottom: 16px; }
  .article-title { font-size: clamp(26px, 7.2vw, 36px); }
  .article-subtitle { font-size: 13px; }
  .article-meta { gap: 8px; margin-top: 14px; }
  .meta-id { display: none; }
  .meta-copy { display: inline-flex; }

  /* The mobile header already shows category / date / read time; drop the
     duplicate large document panel and keep a compact copy action. */
  .doc-panel { display: none; }

  .cover-wrap { padding-top: 18px; }
  .article-cover { aspect-ratio: 1.9 / 1; max-height: 240px; }

  .related-section { padding-top: 40px; }
  .related-grid { grid-template-columns: 1fr 1fr; gap: 8px; }
  .related-cover { height: 96px; }
  .related-body h3 { font-size: 13px; }

  .article-tags { flex-direction: column; gap: 8px; }
  .article-references { padding: 14px 15px; }
  .author-card { padding: 14px; gap: 11px; }
  .author-card-avatar { width: 42px; height: 42px; }

  .post-nav { grid-template-columns: 1fr; gap: 7px; }
  .post-nav-item.next { align-items: flex-start; text-align: left; }

  .state-panel { min-height: 280px; }
}

@media (max-width: 440px) {
  .related-grid { grid-template-columns: 1fr; }
  .related-cover { height: 110px; }
  .author-card .blog-btn { display: none; }
  .article-meta { gap: 7px; }
}
</style>