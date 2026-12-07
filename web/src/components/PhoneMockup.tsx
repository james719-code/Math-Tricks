import { useEffect, useMemo, useState } from 'react'
import { AnimatePresence, motion, useReducedMotion } from 'motion/react'
import { cn } from 'cn'
import { CAT_COLOR, CAT_GLYPH, fmt, trickById, type Problem, type Trick } from '@/lib/tricks'

const DEMO_IDS = ['x11', 'sq5', 'p15', 'same10', 'd25', 'near100', 'sqrt', 'x25']

type Demo = { trick: Trick; prob: Problem; answer: string }
type Phase = 'question' | 'typing' | 'right' | 'steps' | 'hold'

function makeDemo(i: number): Demo {
  const trick = trickById(DEMO_IDS[i % DEMO_IDS.length])
  let prob = trick.gen()
  // Keep the answer short enough to "type" on the small screen.
  for (let k = 0; k < 10 && fmt(prob.ans).length > 6; k++) prob = trick.gen()
  return { trick, prob, answer: fmt(prob.ans) }
}

const KEYS = ['7', '8', '9', '⌫', '4', '5', '6', '.', '1', '2', '3', '0']

/** A phone that solves real tricks from the engine on a loop. */
export function PhoneMockup({ className }: { className?: string }) {
  const reduce = useReducedMotion()
  const [n, setN] = useState(0)
  const demo = useMemo(() => makeDemo(n), [n])
  const [phase, setPhase] = useState<Phase>(reduce ? 'hold' : 'question')
  const [typed, setTyped] = useState(reduce ? demo.answer : '')
  const [shown, setShown] = useState(reduce ? demo.prob.steps.length : 0)

  useEffect(() => {
    if (reduce) return
    let t: number
    if (phase === 'question') t = window.setTimeout(() => setPhase('typing'), 900)
    else if (phase === 'typing') {
      if (typed.length < demo.answer.length) t = window.setTimeout(() => setTyped(demo.answer.slice(0, typed.length + 1)), 230)
      else t = window.setTimeout(() => setPhase('right'), 350)
    } else if (phase === 'right') t = window.setTimeout(() => setPhase('steps'), 550)
    else if (phase === 'steps') {
      if (shown < demo.prob.steps.length) t = window.setTimeout(() => setShown(s => s + 1), 520)
      else t = window.setTimeout(() => setPhase('hold'), 200)
    } else {
      t = window.setTimeout(() => {
        setN(x => x + 1)
        setTyped('')
        setShown(0)
        setPhase('question')
      }, 2600)
    }
    return () => clearTimeout(t)
  }, [phase, typed, shown, demo, reduce])

  const lastKey = phase === 'typing' && typed ? typed.at(-1) : null
  const solved = phase === 'right' || phase === 'steps' || phase === 'hold'
  const color = CAT_COLOR[demo.trick.cat]

  return (
    <div className={cn('relative mx-auto w-[300px] sm:w-[320px]', className)} aria-label="Animated preview of the app solving a trick" role="img">
      <div className="relative rounded-[2.6rem] border-brutal bg-ink p-2.5 shadow-brutal-lg">
        <div className="relative flex h-[600px] flex-col overflow-hidden rounded-[2rem] bg-cream text-ink sm:h-[640px]">
          {/* status bar + notch */}
          <div className="flex items-center justify-between px-6 pt-3 text-[11px] font-bold">
            <span>9:41</span>
            <span className="h-5 w-24 rounded-full bg-ink" />
            <span>100%</span>
          </div>

          <div className="mx-4 mt-3 rounded-lg border-[2.5px] border-ink p-3" style={{ background: color }}>
            <span className="rounded border-2 border-ink bg-white/60 px-1.5 py-0.5 text-[10px] font-bold tracking-wide uppercase">
              {CAT_GLYPH[demo.trick.cat]} {demo.trick.cat}
            </span>
            <AnimatePresence mode="wait">
              <motion.p
                key={demo.trick.id + n}
                initial={{ opacity: 0, y: 6 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -6 }}
                className="mt-2 text-lg leading-tight font-bold"
              >
                {demo.trick.name}
              </motion.p>
            </AnimatePresence>
          </div>

          <div className="mx-4 mt-3 rounded-lg border-[2.5px] border-ink bg-white p-3 text-center shadow-[3px_3px_0_0_#0b0b0b]">
            <AnimatePresence mode="wait">
              <motion.p
                key={demo.prob.q + n}
                initial={{ opacity: 0, y: -10 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0 }}
                className="font-mono text-3xl font-extrabold"
              >
                {demo.prob.q}
              </motion.p>
            </AnimatePresence>
            <motion.div
              animate={solved ? { scale: [1, 1.08, 1] } : { scale: 1 }}
              transition={{ duration: 0.3 }}
              className={cn(
                'mx-auto mt-2.5 flex h-12 w-40 items-center justify-center rounded-md border-[2.5px] border-ink font-mono text-2xl font-extrabold transition-colors',
                solved ? 'bg-green' : 'bg-white',
              )}
            >
              {typed}
              {!solved && <span className="caret ml-0.5 inline-block h-6 w-[3px] bg-ink" />}
            </motion.div>
            <p className="mt-1.5 h-4 text-xs font-bold">{solved ? 'Correct!' : ''}</p>
          </div>

          <ol className="mx-4 mt-3 min-h-0 flex-1 space-y-1.5 overflow-hidden">
            {demo.prob.steps.slice(0, shown).map((s, i) => (
              <motion.li
                key={i + s}
                initial={{ opacity: 0, x: -12 }}
                animate={{ opacity: 1, x: 0 }}
                className="flex items-start gap-2 font-mono text-[12.5px] leading-snug"
              >
                <span
                  className="mt-px grid size-5 shrink-0 place-items-center rounded border-2 border-ink text-[10px] font-extrabold"
                  style={{ background: i === demo.prob.steps.length - 1 ? 'var(--green)' : color }}
                >
                  {i + 1}
                </span>
                <span className={i === demo.prob.steps.length - 1 ? 'font-extrabold' : ''}>{s}</span>
              </motion.li>
            ))}
          </ol>

          <div className="grid grid-cols-4 gap-1.5 border-t-[2.5px] border-ink bg-cream p-2.5">
            {KEYS.map(k => (
              <span
                key={k}
                className={cn(
                  'grid h-9 place-items-center rounded-md border-2 border-ink font-mono text-base font-bold transition-all duration-100',
                  lastKey === k ? 'translate-x-[2px] translate-y-[2px] bg-yellow shadow-none' : 'bg-white shadow-[2px_2px_0_0_#0b0b0b]',
                )}
              >
                {k}
              </span>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}
