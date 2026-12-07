import type { ReactNode } from 'react'
import { motion } from 'motion/react'

/** Slides and fades its content in the first time it scrolls into view. */
export function Reveal({
  children,
  delay = 0,
  y = 28,
  className,
}: {
  children: ReactNode
  delay?: number
  y?: number
  className?: string
}) {
  return (
    <motion.div
      className={className}
      initial={{ opacity: 0, y }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, margin: '-60px' }}
      transition={{ duration: 0.5, delay, ease: [0.2, 0.8, 0.2, 1] }}
    >
      {children}
    </motion.div>
  )
}

/** Section heading with a small coloured kicker above it. */
export function SectionHead({
  kicker,
  title,
  sub,
  color = 'var(--yellow)',
}: {
  kicker: string
  title: ReactNode
  sub?: ReactNode
  color?: string
}) {
  return (
    <Reveal className="mx-auto mb-12 max-w-2xl text-center">
      <span
        className="inline-block -rotate-2 rounded-md border-brutal px-3 py-1 text-sm font-bold tracking-widest uppercase on-fill shadow-brutal-sm"
        style={{ background: color }}
      >
        {kicker}
      </span>
      <h2 className="mt-5 text-4xl leading-[1.05] font-bold tracking-tight text-balance sm:text-5xl">{title}</h2>
      {sub && <p className="mt-4 text-lg text-pretty text-muted-foreground">{sub}</p>}
    </Reveal>
  )
}
