import { type MouseEvent, useRef } from 'react'
import { Link } from 'react-router-dom'
import { motion, useMotionValue, useReducedMotion, useSpring, useTransform, type MotionValue } from 'motion/react'
import { ArrowDown, Download, ShieldCheck, WifiOff, BadgeX } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { PhoneMockup } from '@/components/PhoneMockup'
import { CATS, T } from '@/lib/tricks'

const STICKERS = [
  { text: '×11', bg: 'var(--yellow)', pos: 'left-[-6%] top-[10%]', depth: 30, rot: -10 },
  { text: '√', bg: 'var(--violet)', pos: 'right-[-4%] top-[4%]', depth: -26, rot: 8 },
  { text: '25²', bg: 'var(--rose)', pos: 'left-[-10%] bottom-[22%]', depth: -34, rot: 6 },
  { text: '15%', bg: 'var(--mint)', pos: 'right-[-8%] bottom-[30%]', depth: 40, rot: -6 },
  { text: 'No ads!', bg: 'var(--pink)', pos: 'right-[2%] bottom-[4%]', depth: 22, rot: 10 },
]

function Sticker({ s, mx, my, i }: { s: (typeof STICKERS)[number]; mx: MotionValue<number>; my: MotionValue<number>; i: number }) {
  const x = useTransform(mx, v => v * s.depth)
  const y = useTransform(my, v => v * s.depth)
  return (
    <motion.div style={{ x, y }} className={`absolute z-10 ${s.pos}`} aria-hidden>
      <motion.span
        initial={{ scale: 0, rotate: s.rot - 30 }}
        animate={{ scale: 1, rotate: s.rot, y: [0, -8, 0] }}
        transition={{
          scale: { delay: 0.6 + i * 0.12, type: 'spring', stiffness: 260, damping: 14 },
          rotate: { delay: 0.6 + i * 0.12, type: 'spring', stiffness: 260, damping: 14 },
          y: { duration: 3 + i * 0.4, repeat: Infinity, ease: 'easeInOut', delay: i * 0.3 },
        }}
        className="block rounded-lg border-brutal px-3.5 py-1.5 font-mono text-xl font-extrabold on-fill shadow-brutal sm:text-2xl"
        style={{ background: s.bg }}
      >
        {s.text}
      </motion.span>
    </motion.div>
  )
}

const LINE1 = ['Do', 'math', 'in', 'your', 'head.']

export default function Hero() {
  const reduce = useReducedMotion()
  const ref = useRef<HTMLDivElement>(null)
  const rawX = useMotionValue(0)
  const rawY = useMotionValue(0)
  const mx = useSpring(rawX, { stiffness: 120, damping: 18 })
  const my = useSpring(rawY, { stiffness: 120, damping: 18 })
  const tiltY = useTransform(mx, v => v * 8)
  const tiltX = useTransform(my, v => v * -8)

  const onMove = (e: MouseEvent) => {
    if (reduce || !ref.current) return
    const r = ref.current.getBoundingClientRect()
    rawX.set((e.clientX - r.left) / r.width - 0.5)
    rawY.set((e.clientY - r.top) / r.height - 0.5)
  }
  const onLeave = () => {
    rawX.set(0)
    rawY.set(0)
  }

  return (
    <section className="bg-grid relative overflow-hidden border-b-3 border-border" onMouseMove={onMove} onMouseLeave={onLeave}>
      <div className="mx-auto grid max-w-6xl items-center gap-14 px-4 pt-10 pb-20 sm:px-6 lg:grid-cols-[1.1fr_1fr] lg:pt-16 lg:pb-28">
        <div>
          <motion.p
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            className="inline-flex flex-wrap items-center gap-x-3 gap-y-1 rounded-full border-brutal bg-card px-4 py-1.5 text-sm font-bold shadow-brutal-sm"
          >
            <span className="inline-flex items-center gap-1"><BadgeX className="size-4" /> No ads</span>
            <span className="inline-flex items-center gap-1"><ShieldCheck className="size-4" /> No account</span>
            <span className="inline-flex items-center gap-1"><WifiOff className="size-4" /> Works offline</span>
          </motion.p>

          <h1 aria-label="Do math in your head. Beat the calculator." className="mt-7 text-5xl leading-[0.98] font-bold tracking-tight sm:text-6xl lg:text-7xl">
            <span className="block" aria-hidden>
              {LINE1.map((w, i) => (
                <motion.span
                  key={w}
                  className="mr-[0.22em] inline-block"
                  initial={{ opacity: 0, y: 40, rotate: 4 }}
                  animate={{ opacity: 1, y: 0, rotate: 0 }}
                  transition={{ delay: 0.08 * i, type: 'spring', stiffness: 300, damping: 22 }}
                >
                  {w}
                </motion.span>
              ))}
            </span>
            <motion.span
              className="relative isolate mt-3 inline-block px-[0.12em] on-fill"
              initial={{ opacity: 0, y: 30 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.5, type: 'spring', stiffness: 260, damping: 22 }}
            >
              <motion.span
                aria-hidden
                className="absolute inset-x-0 inset-y-[0.04em] -z-10 origin-left -rotate-1 rounded-md border-brutal bg-yellow shadow-brutal"
                initial={{ scaleX: 0 }}
                animate={{ scaleX: 1 }}
                transition={{ delay: 0.9, duration: 0.5, ease: 'easeOut' }}
              />
              <span aria-hidden>Beat the calculator.</span>
            </motion.span>
          </h1>

          <motion.p
            className="mt-6 max-w-xl text-lg text-pretty text-muted-foreground sm:text-xl"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.7 }}
          >
            {T.length} shortcuts for multiplying, dividing, squaring, roots and percentages. Each comes with a short rule,
            worked steps and endless practice, plus speed drills to make it stick.
          </motion.p>

          <motion.div
            className="mt-8 flex flex-wrap gap-4"
            initial={{ opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.85 }}
          >
            <Button asChild size="lg">
              <Link to="/download">
                <Download /> Download free
              </Link>
            </Button>
            <Button asChild size="lg" variant="outline">
              <a href="#try">
                Try a trick now <ArrowDown />
              </a>
            </Button>
          </motion.div>

          <motion.dl
            className="mt-10 grid max-w-md grid-cols-3 gap-3"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 1 }}
          >
            {[
              [String(T.length), 'tricks'],
              [String(CATS.length), 'categories'],
              ['0', 'ads, ever'],
            ].map(([v, l]) => (
              <div key={l} className="rounded-lg border-brutal bg-card px-3 py-2.5 shadow-brutal-sm">
                <dt className="sr-only">{l}</dt>
                <dd className="font-mono text-3xl font-extrabold">{v}</dd>
                <dd className="text-sm font-semibold text-muted-foreground">{l}</dd>
              </div>
            ))}
          </motion.dl>
        </div>

        <div ref={ref} className="relative [perspective:1200px]">
          {STICKERS.map((s, i) => (
            <Sticker key={s.text} s={s} mx={mx} my={my} i={i} />
          ))}
          <motion.div
            style={{ rotateX: tiltX, rotateY: tiltY }}
            initial={{ opacity: 0, y: 60, rotate: 6 }}
            animate={{ opacity: 1, y: 0, rotate: 3 }}
            transition={{ delay: 0.3, type: 'spring', stiffness: 120, damping: 16 }}
          >
            <PhoneMockup />
          </motion.div>
        </div>
      </div>
    </section>
  )
}
