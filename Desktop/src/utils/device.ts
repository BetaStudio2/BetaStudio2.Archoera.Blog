/**
 * Device / viewport helpers.
 *
 * The blog is the only page laid out for phones; the desktop shell is a
 * mouse-and-window experience. Mobile clients are redirected to /blog/.
 * `?desktop=1` (and the stored override) is an escape hatch for testing or
 * for someone who explicitly wants the desktop shell on a tablet.
 */
export function isMobileDevice(): boolean {
  if (typeof window === 'undefined' || typeof navigator === 'undefined') return false

  const ua = navigator.userAgent || ''
  const mobileUA = /Android|iPhone|iPad|iPod|Mobile|Windows Phone|IEMobile|Opera Mini|HarmonyOS|HuaweiBrowser|MiuiBrowser/i.test(ua)
  // iPadOS 13+ reports a desktop Safari UA; touch points distinguish it.
  const iPadOS = /Macintosh/i.test(ua) && (navigator.maxTouchPoints || 0) > 1
  const coarse = typeof window.matchMedia === 'function'
    && window.matchMedia('(pointer: coarse)').matches
  const narrow = Math.min(window.innerWidth || 0, window.innerHeight || 0) <= 820

  return mobileUA || iPadOS || (coarse && narrow)
}

/** Explicit desktop-shell request from the user / QA. */
export function prefersDesktopShell(): boolean {
  try {
    const params = new URLSearchParams(window.location.search)
    if (params.get('desktop') === '1') return true
  } catch { /* ignore */ }

  try {
    return localStorage.getItem('beta-force-desktop') === '1'
  } catch {
    return false
  }
}
