<div align="center">

<img src="docs/readme/banner.png" alt="Math Tricks: do math in your head, faster than your calculator" width="100%">

<br>

[![CI](https://img.shields.io/github/actions/workflow/status/james719-code/Math-Tricks/ci.yml?branch=main&style=for-the-badge&label=CI&labelColor=0B0B0B&color=3DDC97)](https://github.com/james719-code/Math-Tricks/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/james719-code/Math-Tricks?style=for-the-badge&label=Release&labelColor=0B0B0B&color=FFD43B)](https://github.com/james719-code/Math-Tricks/releases/latest)
[![Platforms](https://img.shields.io/badge/Android%20%2B%20iOS-6FB7FF?style=for-the-badge&logo=flutter&logoColor=0B0B0B&label=Flutter&labelColor=0B0B0B)](mobile)
[![No ads](https://img.shields.io/badge/No%20ads-No%20account-FF5C8A?style=for-the-badge&labelColor=0B0B0B)](#privacy)

**An ad-free mental math trainer.** 102 shortcuts, a worked solution for every problem,
<br>speed drills and progress tracking. Everything stays on your phone.

<br>

[![Download the APK](https://img.shields.io/badge/Download%20APK-Android%207%2B-FFD43B?style=for-the-badge&logo=android&logoColor=0B0B0B&labelColor=FFF6E5)](https://github.com/james719-code/Math-Tricks/releases/latest/download/math-tricks.apk)
&nbsp;
[![All releases](https://img.shields.io/badge/All%20releases-GitHub-0B0B0B?style=for-the-badge&logo=github&logoColor=FFF6E5&labelColor=0B0B0B)](https://github.com/james719-code/Math-Tricks/releases)

</div>

<br>

<div align="center">
<img src="docs/readme/screens.png" alt="Home, practice with worked steps, speed drill, trick library, progress and dark mode" width="88%">
</div>

<br>

## What's inside

- **Learn a trick.** Every trick has a one-line rule and a worked example, like *47 × 11: split 4 _ 7, put 4 + 7 in the middle, 517*.
- **Practise it.** Fresh problems every time, typed on a big keypad. Stuck? **Show how** reveals each step. Five in a row masters the trick.
- **Beat the clock.** Speed drills for + − × ÷ at three levels and 30, 60 or 120 seconds, with a best score for every setup.
- **Track it.** Day streak, daily accuracy, mastery per category and your weakest tricks, so you know what to practise next.

### 102 tricks in 6 categories

![Multiplication](https://img.shields.io/badge/×-Multiplication%20·%2037-FFD43B?style=flat-square&labelColor=0B0B0B)
![Division](https://img.shields.io/badge/÷-Division%20·%2017-6FB7FF?style=flat-square&labelColor=0B0B0B)
![Squares](https://img.shields.io/badge/x²-Squares%20·%2019-FF8FC7?style=flat-square&labelColor=0B0B0B)
![Percentages](https://img.shields.io/badge/%25-Percentages%20·%2018-7BE495?style=flat-square&labelColor=0B0B0B)
![Add and subtract](https://img.shields.io/badge/±-Add%20%26%20subtract%20·%206-FFA94D?style=flat-square&labelColor=0B0B0B)
![Powers and roots](https://img.shields.io/badge/√-Powers%20%26%20roots%20·%205-B79CFF?style=flat-square&labelColor=0B0B0B)

## Privacy

No ads, no account, no analytics, no internet permission. Progress is saved on the device and never leaves it.

## Install

- **Android:** download [`math-tricks.apk`](https://github.com/james719-code/Math-Tricks/releases/latest/download/math-tricks.apk) and open it. Your phone will ask you to allow installs from your browser once. Older 32-bit phones and x86_64 devices have their own APKs on the [releases page](https://github.com/james719-code/Math-Tricks/releases).
- **iOS:** coming to TestFlight and the App Store.

## The project

| Folder | What it is | Built with |
|---|---|---|
| [`mobile/`](mobile) | The app for Android and iOS | Flutter 3.38, `shared_preferences`, `flutter_animate`, `animations` |
| [`web/`](web) | Landing site and download page | React 19, Vite, Tailwind 4, shadcn/ui, Motion |

The trick engine exists twice and must stay in step: [`web/src/lib/tricks.ts`](web/src/lib/tricks.ts) and [`mobile/lib/engine/tricks.dart`](mobile/lib/engine/tricks.dart). Each has a test that generates 40 problems per trick (4,080 in all) and checks that the worked steps end on the right answer.

### Design

Both share one neo-brutalist look: thick ink outlines, hard offset shadows, flat colour blocks, and buttons that press into their shadow. Type is **Space Grotesk** with **JetBrains Mono** for numbers.

![Cream](https://img.shields.io/badge/background-%23FFF6E5-FFF6E5?style=flat-square&labelColor=0B0B0B)
![Ink](https://img.shields.io/badge/ink-%230B0B0B-0B0B0B?style=flat-square&labelColor=555555)
![Sunflower](https://img.shields.io/badge/primary-%23FFD43B-FFD43B?style=flat-square&labelColor=0B0B0B)
![Pink](https://img.shields.io/badge/accent-%23FF5C8A-FF5C8A?style=flat-square&labelColor=0B0B0B)
![Green](https://img.shields.io/badge/correct-%233DDC97-3DDC97?style=flat-square&labelColor=0B0B0B)

## Development

```powershell
# website: http://localhost:5173
cd web; npm install; npm run dev
npm test; npm run lint; npm run build
```

```powershell
# app
cd mobile; flutter pub get; flutter test; flutter run
```

See [`mobile/README.md`](mobile/README.md) for local release builds.

## Releases and CI/CD

| Workflow | Runs on | Does |
|---|---|---|
| [`ci.yml`](.github/workflows/ci.yml) | pull requests and pushes to `main` | Tests and builds only what changed: the app, the website, or both |
| [`release.yml`](.github/workflows/release.yml) | a `v1.2.3` tag | Signed Android and iOS builds, a GitHub Release with the APKs, then a website deploy |
| [`deploy-web.yml`](.github/workflows/deploy-web.yml) | website changes on `main` | Deploys the site to Cloudflare Pages, with preview deploys for pull requests |

To ship a new version:

```powershell
git tag v1.0.1; git push origin v1.0.1
```

[`DEPLOYMENT.md`](DEPLOYMENT.md) lists every secret and variable for Android, iOS and the website, and how to create each one.
