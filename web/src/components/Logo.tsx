import { cn } from 'cn'

/** The ÷× brand tile used in the navbar and footer. */
export function LogoMark({ className }: { className?: string }) {
  return (
    <span
      aria-hidden
      className={cn(
        'inline-grid size-9 place-items-center rounded-md border-brutal bg-primary font-mono text-sm font-extrabold on-fill shadow-brutal-sm',
        className,
      )}
    >
      ÷×
    </span>
  )
}

export function Logo() {
  return (
    <span className="inline-flex items-center gap-2.5">
      <LogoMark />
      <span className="text-xl font-bold tracking-tight">Math Tricks</span>
    </span>
  )
}
