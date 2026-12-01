import { createRouter, createWebHistory } from 'vue-router'
import { isMobileDevice, prefersDesktopShell } from '@/utils/device'

// 桌面外壳按需加载：移动端被重定向到 /blog/ 时不会下载桌面窗口与 Live2D。
const Home = () => import('@/views/Home.vue')

const router = createRouter({
  // base 让站点可部署在 GitHub Pages 的子路径（如 /BetaStudio2-Blog/）
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'home',
      component: Home
    },
    // ── Blog ──
    {
      path: '/blog',
      component: () => import('@/components/BlogLayout.vue'),
      children: [
        { path: '', redirect: { path: '/blog/' } },
        {
          path: '/blog/',
          name: 'blog-home',
          component: () => import('@/blog/views/Home.vue')
        },
        {
          path: '/blog/category/:path(.*)',
          name: 'blog-category',
          component: () => import('@/blog/views/Category.vue')
        },
        {
          path: '/blog/article/:path(.*)',
          name: 'blog-article',
          component: () => import('@/blog/views/Article.vue')
        }
      ]
    },
    // ── WebWord ──
    {
      path: '/webword',
      name: 'webword',
      component: () => import('@/components/WebWordWrapper.vue')
    }
  ]
})

// 移动端直接进入纯博客界面，不加载桌面外壳。
// 需要桌面版时可用 ?desktop=1 或在 localStorage 写入 beta-force-desktop=1。
router.beforeEach((to) => {
  if (to.path === '/' && isMobileDevice() && !prefersDesktopShell()) {
    return { path: '/blog/', replace: true }
  }
})

export default router
