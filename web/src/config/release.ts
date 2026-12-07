// Facts about the current mobile release, shown on the download page.
// The APKs are served straight from GitHub Releases: /releases/latest/download/<file> always
// points at the newest release, so the site doesn't host the files itself.
// In CI (.github/workflows/deploy-web.yml) the repo, version, date and APK sizes come from the
// latest GitHub Release through VITE_* variables; the values after ?? are local fallbacks.
// The app ships one APK per CPU type (flutter build apk --split-per-abi), which is
// about a third of the size of a single APK that carries all three.
const env = import.meta.env
const mb = (v: string | undefined, fallback: number) => (v ? Number(v) : fallback)

// "owner/name" of the GitHub repo that holds the releases. It must be public, or the
// files can't be downloaded without a GitHub login. CI fills this in automatically.
const repo = env.VITE_GITHUB_REPO || 'your-github-user/math-tricks'
const latest = `https://github.com/${repo}/releases/latest/download`

export const release = {
  version: env.VITE_RELEASE_VERSION ?? '1.0.0',
  date: env.VITE_RELEASE_DATE ?? '2026-12-08',
  // 64-bit ARM: practically every Android phone sold since 2017.
  apkUrl: `${latest}/math-tricks.apk`,
  releasesUrl: `https://github.com/${repo}/releases`,
  apkSizeMb: mb(env.VITE_APK_SIZE_MB, 17.1),
  otherApks: [
    { label: 'Older 32-bit phones', url: `${latest}/math-tricks-armv7.apk`, sizeMb: mb(env.VITE_APK_ARMV7_SIZE_MB, 14.4) },
    { label: 'Chromebooks and emulators (x86_64)', url: `${latest}/math-tricks-x86_64.apk`, sizeMb: mb(env.VITE_APK_X86_64_SIZE_MB, 18.5) },
  ],
  minAndroid: 'Android 7.0 (Nougat) or newer',
  minIos: 'iOS 13 or newer',
  appStoreUrl: null as string | null, // set once the App Store listing is live
  changelog: [
    '102 mental math tricks across multiplication, division, squares, powers and roots, percentages, and adding and subtracting',
    'Worked steps for every problem, plus a "Show how" hint',
    'Mix mode for reviewing a whole category',
    'Speed drills: +, −, ×, ÷ at three levels, 30/60/120 seconds, with best scores',
    'Progress: day streak, accuracy by category, mastered tricks and weak spots',
    'Light and dark themes. No ads, no account, works offline',
  ],
}
