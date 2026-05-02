import { serverHost } from '../../config/config.default'

const defaultAvatarSvg = `
<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96">
  <defs>
    <linearGradient id="avatarBg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#ffe766"/>
      <stop offset="100%" stop-color="#ffbf5f"/>
    </linearGradient>
  </defs>
  <rect width="96" height="96" rx="48" fill="url(#avatarBg)"/>
  <circle cx="48" cy="37" r="16" fill="#ffffff" fill-opacity="0.95"/>
  <path d="M22 79c4-14 15-22 26-22s22 8 26 22" fill="#ffffff" fill-opacity="0.95"/>
</svg>
`.trim()

export const DEFAULT_AVATAR = `data:image/svg+xml;charset=UTF-8,${encodeURIComponent(defaultAvatarSvg)}`

export function normalizeAvatarUrl(rawUrl) {
  if (!rawUrl) return DEFAULT_AVATAR

  const value = String(rawUrl).trim()
  if (!value) return DEFAULT_AVATAR

  if (value.startsWith('data:image/')) return value
  if (value.startsWith('http://') || value.startsWith('https://')) return value
  if (value.startsWith('/web/download/')) return `${serverHost}${value}`

  if (value.includes('/files/')) {
    const fileName = value.split('/').pop()
    return fileName ? `${serverHost}/web/download/${fileName}` : DEFAULT_AVATAR
  }

  if (!value.includes('/')) {
    return `${serverHost}/web/download/${value}`
  }

  return value
}

export function handleAvatarError(event) {
  if (!event?.target) return
  if (event.target.dataset.avatarFallbackApplied === 'true') return
  event.target.dataset.avatarFallbackApplied = 'true'
  event.target.src = DEFAULT_AVATAR
}
