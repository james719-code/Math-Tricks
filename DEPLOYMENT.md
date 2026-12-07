# Deployment

Three GitHub Actions workflows build and ship everything:

| Workflow | Runs on | Does |
|---|---|---|
| [`ci.yml`](.github/workflows/ci.yml) | every pull request and push to `main`, but each job only when its files change | `mobile/lib`, `assets`, `test`, `pubspec`: Flutter analyze + tests and Android build, plus iOS build without signing (on `main` only). `mobile/android/` only: just the Android job. `mobile/ios/` only: just the iOS job. `web/`: website tests + lint + build. Docs-only changes run nothing. Needs no secrets. |
| [`release.yml`](.github/workflows/release.yml) | pushing a tag like `v1.0.1`, or **Run workflow** in the Actions tab | Signed Android APKs + Play bundle, signed iOS IPA, optional Google Play and TestFlight uploads, a GitHub Release with the APKs, then a website deploy. |
| [`deploy-web.yml`](.github/workflows/deploy-web.yml) | push to `main` that touches `web/` (not its `.md` files), pull requests (preview URL), and after each release | Builds the site and deploys it to Cloudflare Pages. The download buttons link to the APKs on the latest GitHub Release. |

Ship a new version:

```powershell
git tag v1.0.1
git push origin v1.0.1
```

The tag sets the app's version name (`1.0.1`). The build number is the workflow run number plus 100, so it always goes up, which both stores require.

### Where downloads come from

The website doesn't host the APKs. Each release attaches them to a GitHub Release, and the download buttons use GitHub's "latest" links, which always point at the newest release:

```
https://github.com/<owner>/<repo>/releases/latest/download/math-tricks.apk         (64-bit phones)
https://github.com/<owner>/<repo>/releases/latest/download/math-tricks-armv7.apk   (older 32-bit phones)
https://github.com/<owner>/<repo>/releases/latest/download/math-tricks-x86_64.apk  (Chromebooks, emulators)
```

**The repository must be public.** Release files in a private repository can't be downloaded without a GitHub login. If the code has to stay private, publish the releases to a separate public repository instead.

Releases must be normal releases, not drafts or pre-releases, or "latest" won't pick them up. `release.yml` creates them that way.

Secrets go in **GitHub → Settings → Secrets and variables → Actions → Secrets**. Variables (not secret) go in the **Variables** tab of the same page. With the GitHub CLI you can set them from PowerShell, for example `gh secret set ANDROID_KEY_ALIAS --body upload`.

---

## Android

### Secrets

| Name | Required | What it is |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | yes | The upload keystore (`.jks`) file, base64-encoded |
| `ANDROID_KEYSTORE_PASSWORD` | yes | The keystore's password |
| `ANDROID_KEY_ALIAS` | yes | The key's alias inside the keystore (e.g. `upload`) |
| `ANDROID_KEY_PASSWORD` | yes | The key's password (often the same as the keystore password) |
| `ANDROID_PLAY_SERVICE_ACCOUNT_JSON` | no | Google Play service account key (the whole JSON). When set, each release uploads the bundle to Play. |

### Variables

| Name | Default | What it does |
|---|---|---|
| `ANDROID_PLAY_TRACK` | `internal` | Play track to upload to: `internal`, `alpha`, `beta` or `production` |
| `ANDROID_PLAY_RELEASE_STATUS` | `completed` | Set to `draft` until the app's first release has been published in Play Console |

### Setting them up

1. Create the keystore once and **back it up somewhere safe**. If you lose it you can't ship updates to the same app.

   ```powershell
   keytool -genkey -v -keystore "$env:USERPROFILE\math-tricks-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Store it as a secret:

   ```powershell
   gh secret set ANDROID_KEYSTORE_BASE64 --body ([Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\math-tricks-upload.jks")))
   ```

3. For local release builds, copy `mobile/android/key.properties.example` to `mobile/android/key.properties` and fill it in (it's gitignored).
4. Google Play (optional):
   - In Google Cloud, create a service account and a JSON key for it.
   - In Play Console, under **Users and permissions**, invite that account with release permissions for the app.
   - Upload the first `math-tricks.aab` by hand. Google requires that once; after it, CI can upload.

Builds signed with this keystore can't install over the debug-signed test builds made so far. Uninstall the old copy first.

---

## iOS

The iOS job only runs when the variable `IOS_RELEASE_ENABLED` is `true`, so releases keep working before you have an Apple Developer account.

### Secrets

| Name | Required | What it is |
|---|---|---|
| `IOS_DIST_CERT_P12_BASE64` | yes | Apple Distribution certificate with its private key, as a `.p12`, base64-encoded |
| `IOS_DIST_CERT_PASSWORD` | yes | The password you gave the `.p12` |
| `IOS_PROVISIONING_PROFILE_BASE64` | yes | App Store provisioning profile for `com.james.mathtricks`, base64-encoded |
| `IOS_TEAM_ID` | yes | Your 10-character Apple team ID (Apple Developer → Membership) |
| `APP_STORE_CONNECT_API_KEY_ID` | no | App Store Connect API key ID. With the next two, each release uploads to TestFlight. |
| `APP_STORE_CONNECT_ISSUER_ID` | no | The issuer ID shown above the API keys list |
| `APP_STORE_CONNECT_API_KEY_P8` | no | The full text of the downloaded `AuthKey_XXXX.p8` file |

### Variables

| Name | Value | What it does |
|---|---|---|
| `IOS_RELEASE_ENABLED` | `true` | Turns the iOS release job on |

### Setting them up (no Mac needed)

You need a paid Apple Developer account. The `openssl` that comes with Git for Windows works for these steps (run them in Git Bash).

1. Make a private key and a certificate signing request:

   ```bash
   openssl genrsa -out dist.key 2048
   openssl req -new -key dist.key -out dist.csr -subj "/emailAddress=you@example.com/CN=Math Tricks/C=PH"
   ```

2. In Apple Developer → **Certificates**, create an **Apple Distribution** certificate from `dist.csr` and download `distribution.cer`.
3. Combine the certificate and key into a `.p12`. The `-legacy` flag matters: macOS can't import `.p12` files that use OpenSSL 3's newer default encryption.

   ```bash
   openssl x509 -inform DER -in distribution.cer -out dist.pem
   openssl pkcs12 -export -legacy -inkey dist.key -in dist.pem -out dist.p12
   ```

4. In **Identifiers**, register the App ID `com.james.mathtricks`.
5. In **Profiles**, create an **App Store Connect** distribution profile for that App ID and certificate, and download it.
6. In App Store Connect, create the app record with the same bundle ID. TestFlight uploads need it.
7. For TestFlight (optional), open App Store Connect → **Users and Access** → **Integrations** → **App Store Connect API**. Create a team key with the **App Manager** role and download the `.p8`; Apple only lets you download it once.
8. Store the secrets (PowerShell):

   ```powershell
   gh secret set IOS_DIST_CERT_P12_BASE64 --body ([Convert]::ToBase64String([IO.File]::ReadAllBytes("dist.p12")))
   gh secret set IOS_PROVISIONING_PROFILE_BASE64 --body ([Convert]::ToBase64String([IO.File]::ReadAllBytes("Math_Tricks_App_Store.mobileprovision")))
   gh secret set APP_STORE_CONNECT_API_KEY_P8 --body (Get-Content -Raw "AuthKey_XXXX.p8")
   gh variable set IOS_RELEASE_ENABLED --body true
   ```

Delete `dist.key`, `dist.p12` and the `.p8` from your disk once they're stored, or keep them in a password manager.

CI switches the Runner target's Release build to manual signing just for that build; the Xcode project in the repo stays on automatic signing for local work. The upload uses `xcrun altool --upload-app`, which Apple still accepts but marks as deprecated, so if Apple removes it this step will need to move to `--upload-package` or Transporter.

---

## Website (Cloudflare Pages)

### Secrets

| Name | Required | What it is |
|---|---|---|
| `CLOUDFLARE_API_TOKEN` | yes | API token with the **Account → Cloudflare Pages → Edit** permission |
| `CLOUDFLARE_ACCOUNT_ID` | yes | Your Cloudflare account ID (shown on the dashboard's Workers & Pages page) |

### Variables

| Name | Default | What it does |
|---|---|---|
| `CLOUDFLARE_PAGES_PROJECT` | `math-tricks` | Name of the Pages project to deploy to |

### Build-time values

You don't set these; `deploy-web.yml` fills them from the repository and its latest GitHub Release, so the download page always matches the files it links to. Locally the fallbacks in [`web/src/config/release.ts`](web/src/config/release.ts) are used; set `VITE_GITHUB_REPO` (in your shell or there) if you want working download links from `npm run dev`.

| Name | Example |
|---|---|
| `VITE_GITHUB_REPO` | `your-user/math-tricks` (from the repository the workflow runs in) |
| `VITE_RELEASE_VERSION` | `1.0.1` |
| `VITE_RELEASE_DATE` | `2026-12-08` |
| `VITE_APK_SIZE_MB` | `17.1` |
| `VITE_APK_ARMV7_SIZE_MB` | `14.4` |
| `VITE_APK_X86_64_SIZE_MB` | `18.5` |

### Setting it up

1. Create the Pages project once, either in the dashboard (**Workers & Pages → Create → Pages → Direct Upload**) or with:

   ```powershell
   npx wrangler login
   npx wrangler pages project create math-tricks --production-branch=main
   ```

2. Create the API token under **My Profile → API Tokens → Create Token → Custom token**, with the Cloudflare Pages Edit permission.
3. Add both secrets, then run the **Release** workflow once so there's a release for the download buttons to point at.
4. To use your own domain, add it under the Pages project's **Custom domains** tab.

Notes:
- `web/public/_redirects` sends every path to `index.html`, so links like `/download` work.
- Pull requests that change `web/` get a preview at `<branch>.<project>.pages.dev`. Pull requests from forks don't, because GitHub doesn't give them secrets.
