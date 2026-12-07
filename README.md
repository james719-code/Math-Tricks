# Math Tricks

An ad-free mental math trainer: **102 tricks** in 6 categories, worked steps for every problem, speed drills and progress tracking. No ads, no account, works offline.

| Folder | What it is |
|---|---|
| [`mobile/`](mobile) | Flutter app for Android and iOS |
| [`web/`](web) | Landing site and download page (React + Vite + shadcn/ui + Motion) |

Both share one neo-brutalist design: cream `#FFF6E5` background, ink `#0B0B0B` 3 px outlines, hard offset shadows, sunflower `#FFD43B` primary, hot pink `#FF5C8A` accent, and one colour per category. Type is Space Grotesk plus JetBrains Mono.

The trick engine exists twice and must stay in step:
- `web/src/lib/tricks.ts` (TypeScript)
- `mobile/lib/engine/tricks.dart` (Dart)

Each has a test that generates 40 problems per trick (4,080 in total) and checks that the worked steps end on the right answer.

## Quick start

```powershell
# website
cd web; npm install; npm run dev        # http://localhost:5173
npm test; npm run build

# app
cd mobile; flutter pub get; flutter test; flutter run
```

See [`mobile/README.md`](mobile/README.md) for local release builds.

## CI/CD

- `ci.yml` checks every pull request and push to `main`.
- Push a `v1.2.3` tag to run `release.yml`: it builds signed Android and iOS apps, creates a GitHub Release and deploys the website to Cloudflare Pages.

[`DEPLOYMENT.md`](DEPLOYMENT.md) lists the secrets and variables needed for Android, iOS and the website, and how to create each one.
