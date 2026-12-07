import { Link } from 'react-router-dom'
import { Logo } from '@/components/Logo'
import { release } from '@/config/release'

export default function Footer() {
  return (
    <footer className="border-t-3 border-border bg-card">
      <div className="mx-auto grid max-w-6xl gap-8 px-4 py-12 sm:px-6 md:grid-cols-[1.4fr_1fr_1fr]">
        <div className="space-y-3">
          <Logo />
          <p className="max-w-sm text-muted-foreground">
            Mental math tricks with worked steps and speed drills. No ads, no account, and it all works offline.
          </p>
        </div>
        <div>
          <h2 className="mb-3 text-sm font-bold tracking-widest text-muted-foreground uppercase">App</h2>
          <ul className="space-y-2 font-semibold">
            <li><Link className="hover:underline" to="/download">Download for Android</Link></li>
            <li><Link className="hover:underline" to="/download#ios">iPhone and iPad</Link></li>
            <li><Link className="hover:underline" to="/download#changelog">What's new in {release.version}</Link></li>
          </ul>
        </div>
        <div>
          <h2 className="mb-3 text-sm font-bold tracking-widest text-muted-foreground uppercase">Learn</h2>
          <ul className="space-y-2 font-semibold">
            <li><Link className="hover:underline" to="/#tricks">All categories</Link></li>
            <li><Link className="hover:underline" to="/#try">Try a trick in your browser</Link></li>
            <li><Link className="hover:underline" to="/#faq">FAQ</Link></li>
          </ul>
        </div>
      </div>
      <div className="border-t-3 border-border">
        <p className="mx-auto max-w-6xl px-4 py-5 text-sm text-muted-foreground sm:px-6">
          © {release.date.slice(0, 4)} Math Tricks · Version {release.version} · Made for people who like doing it in their head.
        </p>
      </div>
    </footer>
  )
}
