// Facts about the current mobile release, shown on the download page.
// Update these whenever new APKs are copied into public/downloads/.
// The app ships one APK per CPU type (flutter build apk --split-per-abi), which is
// about a third of the size of a single APK that carries all three.
export const release = {
  version: '1.0.0',
  date: '2026-12-08',
  // 64-bit ARM: practically every Android phone sold since 2017.
  apkPath: '/downloads/math-tricks.apk',
  apkSizeMb: 17.1,
  otherApks: [
    { label: 'Older 32-bit phones', path: '/downloads/math-tricks-armv7.apk', sizeMb: 14.4 },
    { label: 'Chromebooks and emulators (x86_64)', path: '/downloads/math-tricks-x86_64.apk', sizeMb: 18.5 },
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
