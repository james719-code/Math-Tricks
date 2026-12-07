import { useEffect, useState } from 'react'
import { motion } from 'motion/react'
import { QRCodeSVG } from 'qrcode.react'
import { toast } from 'sonner'
import { Apple, Check, Download as DownloadIcon, FileDown, MonitorSmartphone, ShieldCheck, Smartphone, ToggleRight } from 'lucide-react'
import { cn } from 'cn'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Reveal } from '@/components/Reveal'
import { release } from '@/config/release'
import { detectPlatform, type Platform } from '@/lib/platform'

const INSTALL_STEPS = [
  {
    icon: FileDown,
    title: 'Download the APK',
    body: `Tap the button above. The file is about ${Math.round(release.apkSizeMb)} MB.`,
  },
  {
    icon: ToggleRight,
    title: 'Allow the install',
    body: 'Open the file from your notifications or Downloads. The first time, Android asks you to allow installs from your browser: tap Settings, turn on "Allow from this source", then go back.',
  },
  {
    icon: Check,
    title: 'Install and open',
    body: 'Tap Install, then Open. Math Tricks has no ads and asks for no permissions.',
  },
]

function PlatformPill({ platform }: { platform: Platform }) {
  const label = platform === 'android' ? 'Android phone' : platform === 'ios' ? 'iPhone or iPad' : 'computer'
  return (
    <Badge variant="outline" className="h-8 px-3 text-sm normal-case">
      <MonitorSmartphone className="size-4!" /> Looks like you're on {platform === 'desktop' ? 'a' : 'an'} {label}
    </Badge>
  )
}

export default function Download() {
  const [platform] = useState<Platform>(detectPlatform)

  useEffect(() => {
    document.title = 'Download Math Tricks for Android and iOS'
    return () => {
      document.title = 'Math Tricks: mental math, no ads'
    }
  }, [])

  const androidCard = (
    <motion.div key="android" initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.2, type: 'spring', stiffness: 160, damping: 20 }}>
      <article
        id="android"
        className={cn(
          'scroll-mt-24 rounded-2xl border-brutal bg-green p-6 on-fill sm:p-8',
          platform === 'android' ? 'shadow-brutal-lg' : 'shadow-brutal-md',
        )}
      >
        <div className="flex flex-wrap items-center justify-between gap-3">
          <span className="inline-flex items-center gap-3">
            <span className="grid size-14 place-items-center rounded-xl border-brutal bg-white">
              <Smartphone className="size-7" />
            </span>
            <span>
              <span className="block text-sm font-bold tracking-widest uppercase">Android</span>
              <span className="block text-2xl font-bold">Ready to install</span>
            </span>
          </span>
          {platform === 'android' && <Badge className="bg-white">Your device</Badge>}
        </div>

        <div className="mt-6 grid gap-6 md:grid-cols-[1fr_auto]">
          <div>
            <a
              href={release.apkUrl}
              onClick={() => toast.success('Download started. Open the file when it finishes.')}
              className="press inline-flex h-16 items-center gap-3 rounded-xl border-brutal bg-ink px-7 text-xl font-bold text-paper shadow-brutal"
            >
              <DownloadIcon className="size-6" /> Download APK
            </a>
            <dl className="mt-5 grid grid-cols-3 gap-3 text-sm">
              {[
                ['Version', release.version],
                ['Size', `${release.apkSizeMb} MB`],
                ['Needs', 'Android 7+'],
              ].map(([k, v]) => (
                <div key={k} className="rounded-lg border-2 border-ink bg-white/70 px-3 py-2">
                  <dt className="font-semibold">{k}</dt>
                  <dd className="font-mono text-base font-extrabold">{v}</dd>
                </div>
              ))}
            </dl>
            <p className="mt-4 inline-flex items-center gap-2 text-sm font-semibold">
              <ShieldCheck className="size-4" /> No ads, no tracking, no permissions requested.
            </p>
            <p className="mt-3 text-sm">
              <span className="font-semibold">Other builds: </span>
              {release.otherApks.map((a, i) => (
                <span key={a.url}>
                  {i > 0 && ' · '}
                  <a href={a.url} className="font-semibold underline underline-offset-2 hover:no-underline">
                    {a.label}
                  </a>{' '}
                  <span className="font-mono">({a.sizeMb} MB)</span>
                </span>
              ))}
              {' · '}
              <a href={release.releasesUrl} target="_blank" rel="noreferrer" className="font-semibold underline underline-offset-2 hover:no-underline">
                All versions on GitHub
              </a>
            </p>
          </div>
          {platform !== 'android' && (
            <div className="hidden text-center md:block">
              <div className="rounded-xl border-brutal bg-white p-3 shadow-brutal">
                <QRCodeSVG value={release.apkUrl} size={148} bgColor="#ffffff" fgColor="#0b0b0b" level="M" title="QR code for the Android APK" />
              </div>
              <p className="mt-2 text-sm font-bold">Scan with your phone</p>
            </div>
          )}
        </div>

        <ol className="mt-8 grid gap-4 md:grid-cols-3">
          {INSTALL_STEPS.map(({ icon: Icon, title, body }, i) => (
            <motion.li
              key={title}
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.1 + i * 0.12 }}
              className="rounded-xl border-brutal bg-white p-4"
            >
              <span className="flex items-center gap-2">
                <span className="grid size-8 place-items-center rounded-md border-2 border-ink bg-yellow font-mono font-extrabold">{i + 1}</span>
                <Icon className="size-5" />
              </span>
              <h3 className="mt-3 text-lg font-bold">{title}</h3>
              <p className="mt-1 text-sm">{body}</p>
            </motion.li>
          ))}
        </ol>
      </article>
    </motion.div>
  )

  const iosCard = (
    <motion.div key="ios" initial={{ opacity: 0, y: 30 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: 0.32, type: 'spring', stiffness: 160, damping: 20 }}>
      <article
        id="ios"
        className={cn(
          'scroll-mt-24 rounded-2xl border-brutal bg-card p-6 sm:p-8',
          platform === 'ios' ? 'shadow-brutal-lg' : 'shadow-brutal-md',
        )}
      >
        <div className="flex flex-wrap items-center justify-between gap-3">
          <span className="inline-flex items-center gap-3">
            <span className="grid size-14 place-items-center rounded-xl border-brutal bg-violet on-fill">
              <Apple className="size-7" />
            </span>
            <span>
              <span className="block text-sm font-bold tracking-widest text-muted-foreground uppercase">iPhone and iPad</span>
              <span className="block text-2xl font-bold">{release.appStoreUrl ? 'On the App Store' : 'Coming soon'}</span>
            </span>
          </span>
          {platform === 'ios' && <Badge>Your device</Badge>}
        </div>
        {release.appStoreUrl ? (
          <Button asChild size="lg" className="mt-6">
            <a href={release.appStoreUrl}>
              <Apple /> Download on the App Store
            </a>
          </Button>
        ) : (
          <div className="mt-6 space-y-4 text-lg">
            <p>
              The iOS app is built from the same code as the Android one, with the same {''}
              tricks, drills and design. It is being prepared for the App Store and needs {release.minIos}.
            </p>
            <p className="text-muted-foreground">
              Apple only allows installs from the App Store or TestFlight, so there is no file to download yet. This
              page will link straight to it once it is live.
            </p>
            <p className="text-base text-muted-foreground">
              Developers: the Xcode project is in <code className="rounded border-2 border-border bg-muted px-1.5 font-mono">mobile/ios</code>.
              Run <code className="rounded border-2 border-border bg-muted px-1.5 font-mono">flutter build ipa</code> on a Mac.
            </p>
          </div>
        )}
      </article>
    </motion.div>
  )

  return (
    <>
      <section className="bg-grid border-b-3 border-border px-4 pt-14 pb-16 sm:px-6">
        <div className="mx-auto max-w-4xl text-center">
          <motion.div initial={{ opacity: 0, y: -10 }} animate={{ opacity: 1, y: 0 }}>
            <PlatformPill platform={platform} />
          </motion.div>
          <motion.h1
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.1, type: 'spring', stiffness: 220, damping: 22 }}
            className="mt-6 text-5xl leading-[1] font-bold tracking-tight sm:text-7xl"
          >
            Get Math Tricks
          </motion.h1>
          <motion.p
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.25 }}
            className="mx-auto mt-5 max-w-xl text-lg text-muted-foreground sm:text-xl"
          >
            Free. No ads, no account, no internet needed. Version {release.version}.
          </motion.p>
        </div>
      </section>

      <section className="px-4 py-16 sm:px-6">
        <div className="mx-auto grid max-w-5xl gap-10">{platform === 'ios' ? [iosCard, androidCard] : [androidCard, iosCard]}</div>
      </section>

      <section id="changelog" className="scroll-mt-24 border-t-3 border-border px-4 py-16 sm:px-6">
        <div className="mx-auto grid max-w-5xl gap-8 md:grid-cols-[1.4fr_1fr]">
          <Reveal>
            <h2 className="text-3xl font-bold">What's in {release.version}</h2>
            <p className="mt-1 text-muted-foreground">Released {new Date(release.date + 'T00:00:00').toLocaleDateString(undefined, { dateStyle: 'long' })}</p>
            <ul className="mt-6 space-y-3">
              {release.changelog.map(c => (
                <li key={c} className="flex gap-3 text-lg">
                  <span className="mt-1 grid size-6 shrink-0 place-items-center rounded-md border-2 border-border bg-green on-fill">
                    <Check className="size-4" />
                  </span>
                  {c}
                </li>
              ))}
            </ul>
          </Reveal>
          <Reveal delay={0.1}>
            <div className="rounded-xl border-brutal bg-yellow p-6 on-fill shadow-brutal">
              <h2 className="text-xl font-bold">Requirements</h2>
              <dl className="mt-4 space-y-3">
                <div>
                  <dt className="text-sm font-bold uppercase">Android</dt>
                  <dd className="font-medium">{release.minAndroid}</dd>
                </div>
                <div>
                  <dt className="text-sm font-bold uppercase">iOS</dt>
                  <dd className="font-medium">{release.minIos}</dd>
                </div>
                <div>
                  <dt className="text-sm font-bold uppercase">Permissions</dt>
                  <dd className="font-medium">None. No internet, location, camera or contacts.</dd>
                </div>
              </dl>
            </div>
          </Reveal>
        </div>
      </section>
    </>
  )
}
