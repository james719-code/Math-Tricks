import { useEffect, useState } from 'react'
import { AnimatePresence, motion, useReducedMotion } from 'motion/react'
import { Timer, Trophy, Zap } from 'lucide-react'
import { SectionHead, Reveal } from '@/components/Reveal'
import { G, OPS, pick } from '@/lib/tricks'

/** A fake drill that runs on a loop: problems fly by while the timer drains. */
function DrillDemo() {
  const reduce = useReducedMotion()
  const [p, setP] = useState(() => G['×']('Medium'))
  const [op, setOp] = useState<(typeof OPS)[number]>('×')
  const [score, setScore] = useState(17)

  useEffect(() => {
    if (reduce) return
    const id = window.setInterval(() => {
      const o = pick([...OPS])
      setOp(o)
      setP(G[o]('Medium'))
      setScore(s => (s >= 42 ? 17 : s + 1))
    }, 1300)
    return () => clearInterval(id)
  }, [reduce])

  return (
    <div className="rounded-2xl border-brutal bg-card p-6 shadow-brutal-lg">
      <div className="h-5 overflow-hidden rounded-full border-brutal bg-background">
        <div className={`h-full bg-yellow ${reduce ? 'w-2/3' : 'animate-[drain_14s_linear_infinite]'}`} />
      </div>
      <div className="mt-4 flex items-center justify-between font-mono font-bold">
        <span className="inline-flex items-center gap-1.5"><Timer className="size-5" /> 60 s</span>
        <span className="inline-flex items-center gap-1.5"><Zap className="size-5" /> {score} correct</span>
      </div>
      <div className="mt-8 mb-6 grid h-28 place-items-center">
        <AnimatePresence mode="popLayout">
          <motion.p
            key={`${p[0]}${op}${p[1]}`}
            initial={{ opacity: 0, y: -30, scale: 0.9 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 30, scale: 0.9 }}
            transition={{ type: 'spring', stiffness: 400, damping: 28 }}
            className="font-mono text-5xl font-extrabold sm:text-6xl"
          >
            {p[0]} {op} {p[1]}
          </motion.p>
        </AnimatePresence>
      </div>
      <div className="grid grid-cols-3 gap-3 text-center text-sm font-bold">
        {['+ − × ÷', 'Easy · Medium · Hard', '30 · 60 · 120 s'].map(t => (
          <span key={t} className="rounded-lg border-2 border-border bg-background px-2 py-2">{t}</span>
        ))}
      </div>
    </div>
  )
}

export default function Drill() {
  return (
    <section id="drill" className="scroll-mt-20 border-b-3 border-border px-4 py-24 sm:px-6">
      <SectionHead
        kicker="Speed drill"
        color="var(--pink)"
        title="Then race the clock."
        sub="Pick the operations, a level and a time limit. Wrong answers show the right one and move on. Your best score for every setting is saved."
      />
      <div className="mx-auto grid max-w-5xl items-center gap-12 md:grid-cols-2">
        <Reveal>
          <DrillDemo />
        </Reveal>
        <Reveal delay={0.1} className="space-y-5">
          {[
            { icon: Zap, title: 'Instant feedback', body: 'Right answers flash green and the next one appears straight away. Misses are listed at the end.' },
            { icon: Trophy, title: 'Beat your best', body: 'Every mix of operations, level and time has its own best score. Share it with a friend.' },
            { icon: Timer, title: 'Short sessions', body: 'Thirty seconds on the bus or two minutes before school. Every right answer counts toward your day streak.' },
          ].map(({ icon: Icon, title, body }) => (
            <div key={title} className="flex gap-4 rounded-xl border-brutal bg-card p-5 shadow-brutal">
              <span className="grid size-12 shrink-0 place-items-center rounded-lg border-brutal bg-pink on-fill">
                <Icon className="size-6" />
              </span>
              <div>
                <h3 className="text-xl font-bold">{title}</h3>
                <p className="mt-1 text-muted-foreground">{body}</p>
              </div>
            </div>
          ))}
        </Reveal>
      </div>
    </section>
  )
}
