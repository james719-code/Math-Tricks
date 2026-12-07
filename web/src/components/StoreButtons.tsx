import { Link } from 'react-router-dom'
import { Apple, Smartphone } from 'lucide-react'
import { cn } from 'cn'
import { release } from '@/config/release'

/** Two big store-style buttons. Android downloads the APK; iOS links to the App Store once it is live. */
export function StoreButtons({ className, direct = false }: { className?: string; direct?: boolean }) {
  const androidInner = (
    <>
      <Smartphone className="size-7" />
      <span className="text-left leading-tight">
        <span className="block text-xs font-semibold uppercase">Download for</span>
        <span className="block text-lg font-bold">Android</span>
      </span>
    </>
  )
  const base = 'press inline-flex h-16 min-w-52 items-center gap-3 rounded-xl border-brutal px-5 shadow-brutal'
  return (
    <div className={cn('flex flex-wrap gap-4', className)}>
      {direct ? (
        <a href={release.apkPath} download className={cn(base, 'bg-green on-fill')}>
          {androidInner}
        </a>
      ) : (
        <Link to="/download" className={cn(base, 'bg-green on-fill')}>
          {androidInner}
        </Link>
      )}
      {release.appStoreUrl ? (
        <a href={release.appStoreUrl} className={cn(base, 'bg-ink text-paper')}>
          <Apple className="size-7" />
          <span className="text-left leading-tight">
            <span className="block text-xs font-semibold uppercase">Download on the</span>
            <span className="block text-lg font-bold">App Store</span>
          </span>
        </a>
      ) : (
        <Link to="/download#ios" className={cn(base, 'bg-card text-card-foreground')}>
          <Apple className="size-7" />
          <span className="text-left leading-tight">
            <span className="block text-xs font-semibold uppercase">iPhone and iPad</span>
            <span className="block text-lg font-bold">Coming soon</span>
          </span>
        </Link>
      )}
    </div>
  )
}
