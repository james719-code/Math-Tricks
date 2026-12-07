import { type FormEvent, useEffect, useMemo, useRef, useState } from 'react'
import { AnimatePresence, motion } from 'motion/react'
import { Lightbulb, RefreshCw, Shuffle } from 'lucide-react'
import { cn } from 'cn'
import { Button } from '@/components/ui/button'
import { SectionHead, Reveal } from '@/components/Reveal'
import { CAT_COLOR, CAT_GLYPH, CATS, fmt, pick, sameAnswer, tricksIn, type Problem, type Trick } from '@/lib/tricks'

type Result = 'idle' | 'right' | 'wrong'

export default function TryIt() {
  const [cat, setCat] = useState(CATS[0])
  const list = useMemo(() => tricksIn(cat), [cat])
  const [trick, setTrick] = useState<Trick>(() => tricksIn(CATS[0]).find(t => t.id === 'x11')!)
  const [prob, setProb] = useState<Problem>(() => trick.gen())
  const [input, setInput] = useState('')
  const [result, setResult] = useState<Result>('idle')
  const [showSteps, setShowSteps] = useState(false)
  const [streak, setStreak] = useState(0)
  const [shake, setShake] = useState(0)
  const inputRef = useRef<HTMLInputElement>(null)
  const timer = useRef<number | undefined>(undefined)

  useEffect(() => () => clearTimeout(timer.current), [])

  const fresh = (t: Trick = trick) => {
    clearTimeout(timer.current)
    let p = t.gen()
    for (let i = 0; i < 6 && p.q === prob.q; i++) p = t.gen()
    setProb(p)
    setInput('')
    setResult('idle')
    setShowSteps(false)
    // Refocus for keyboard users; on phones this would pop the keyboard up.
    if (window.matchMedia('(pointer: fine)').matches) inputRef.current?.focus({ preventScroll: true })
  }

  const choose = (t: Trick) => {
    setTrick(t)
    fresh(t)
  }

  const chooseCat = (c: string) => {
    setCat(c)
    choose(tricksIn(c)[0])
  }

  const submit = (e: FormEvent) => {
    e.preventDefault()
    if (result !== 'idle') return fresh()
    const v = parseFloat(input.replace(',', '.'))
    if (Number.isNaN(v)) return
    if (sameAnswer(v, prob.ans)) {
      setResult('right')
      setShowSteps(true)
      setStreak(s => s + 1)
      timer.current = window.setTimeout(() => fresh(), 2200)
    } else {
      setResult('wrong')
      setShowSteps(true)
      setStreak(0)
      setShake(s => s + 1)
    }
  }

  const color = CAT_COLOR[trick.cat]

  return (
    <section id="try" className="bg-grid scroll-mt-20 border-b-3 border-border px-4 py-24 sm:px-6">
      <SectionHead
        kicker="Try one now"
        color="var(--blue)"
        title="Learn a trick in 30 seconds."
        sub="Pick a trick, read the rule, answer in your head. This is the same engine the app uses."
      />

      <Reveal className="mx-auto max-w-6xl">
        <div className="mb-5 flex flex-wrap justify-center gap-2" role="tablist" aria-label="Categories">
          {CATS.map(c => (
            <button
              key={c}
              role="tab"
              aria-selected={c === cat}
              onClick={() => chooseCat(c)}
              className={cn(
                'rounded-full border-brutal px-4 py-1.5 font-bold transition-transform',
                c === cat ? 'on-fill shadow-brutal-sm -translate-y-0.5' : 'bg-card hover:-translate-y-0.5',
              )}
              style={c === cat ? { background: CAT_COLOR[c] } : undefined}
            >
              <span className="mr-1 font-mono">{CAT_GLYPH[c]}</span> {c}
            </button>
          ))}
        </div>

        <div className="grid gap-6 lg:grid-cols-[300px_1fr]">
          <div className="min-w-0 rounded-xl border-brutal bg-card p-3 shadow-brutal">
            <p className="px-2 pt-1 pb-2 text-sm font-bold tracking-widest text-muted-foreground uppercase">
              {list.length} tricks
            </p>
            <ul className="flex max-h-[420px] gap-2 overflow-x-auto pb-1 lg:flex-col lg:overflow-x-visible lg:overflow-y-auto lg:pb-0">
              {list.map(t => (
                <li key={t.id} className="shrink-0">
                  <button
                    onClick={() => choose(t)}
                    aria-current={t.id === trick.id}
                    className={cn(
                      'w-full rounded-lg border-2 px-3 py-2 text-left font-semibold whitespace-nowrap lg:whitespace-normal',
                      t.id === trick.id ? 'border-border on-fill' : 'border-transparent hover:border-border',
                    )}
                    style={t.id === trick.id ? { background: color } : undefined}
                  >
                    {t.name}
                  </button>
                </li>
              ))}
            </ul>
            <Button variant="outline" size="sm" className="mt-3 w-full" onClick={() => choose(pick(list))}>
              <Shuffle /> Random trick
            </Button>
          </div>

          <div className="grid min-w-0 gap-6 md:grid-cols-2">
            <div className="flex min-w-0 flex-col gap-5">
              <div className="rounded-xl border-brutal p-5 on-fill shadow-brutal" style={{ background: color }}>
                <p className="text-sm font-bold tracking-widest uppercase">The rule</p>
                <h3 className="mt-1 text-2xl font-bold">{trick.name}</h3>
                <p className="mt-2 text-lg font-medium">{trick.rule}</p>
              </div>

              <form onSubmit={submit} className="rounded-xl border-brutal bg-card p-5 text-center shadow-brutal">
                <div className="flex items-center justify-between text-sm font-bold text-muted-foreground">
                  <span>Solve it in your head</span>
                  <span aria-live="polite">Streak: {streak}</span>
                </div>
                <AnimatePresence mode="wait">
                  <motion.p
                    key={prob.q}
                    initial={{ opacity: 0, y: -14 }}
                    animate={{ opacity: 1, y: 0 }}
                    exit={{ opacity: 0, y: 14 }}
                    className="mt-4 font-mono text-4xl font-extrabold sm:text-5xl"
                  >
                    {prob.q}
                  </motion.p>
                </AnimatePresence>
                <motion.div
                  key={shake}
                  animate={shake ? { x: [0, -10, 10, -8, 8, 0] } : {}}
                  transition={{ duration: 0.35 }}
                  className="mx-auto mt-5 max-w-60"
                >
                  <label htmlFor="try-answer" className="sr-only">Your answer</label>
                  <input
                    id="try-answer"
                    ref={inputRef}
                    value={input}
                    onChange={e => setInput(e.target.value.replace(/[^\d.,]/g, '').slice(0, 10))}
                    inputMode="decimal"
                    autoComplete="off"
                    placeholder="?"
                    readOnly={result !== 'idle'}
                    className={cn(
                      'h-16 w-full rounded-lg border-brutal text-center font-mono text-3xl font-extrabold shadow-brutal outline-none placeholder:text-muted-foreground/60',
                      result === 'right' && 'bg-green text-ink',
                      result === 'wrong' && 'bg-pink text-ink',
                      result === 'idle' && 'bg-background',
                    )}
                  />
                </motion.div>
                <p className="mt-3 h-6 font-bold" aria-live="polite">
                  {result === 'right' && 'Correct! Next one coming…'}
                  {result === 'wrong' && `Not quite: ${prob.q} = ${fmt(prob.ans)}`}
                </p>
                <div className="mt-3 flex flex-wrap justify-center gap-3">
                  <Button type="submit" variant={result === 'idle' ? 'default' : 'accent'}>
                    {result === 'idle' ? 'Check' : 'Next problem'}
                  </Button>
                  <Button type="button" variant="outline" onClick={() => setShowSteps(true)} disabled={showSteps}>
                    <Lightbulb /> Show how
                  </Button>
                  <Button type="button" variant="ghost" size="icon" onClick={() => fresh()} aria-label="New problem">
                    <RefreshCw />
                  </Button>
                </div>
              </form>
            </div>

            <div className="min-w-0 rounded-xl border-brutal bg-card p-5 shadow-brutal">
              <p className="text-sm font-bold tracking-widest text-muted-foreground uppercase">Worked steps</p>
              {showSteps ? (
                <ol className="mt-4 space-y-3">
                  {prob.steps.map((s, i) => (
                    <motion.li
                      key={prob.q + i}
                      initial={{ opacity: 0, x: -16 }}
                      animate={{ opacity: 1, x: 0 }}
                      transition={{ delay: i * 0.12 }}
                      className="flex items-start gap-3"
                    >
                      <span
                        className="grid size-7 shrink-0 place-items-center rounded-md border-2 border-border font-mono text-sm font-extrabold on-fill"
                        style={{ background: i === prob.steps.length - 1 ? 'var(--green)' : color }}
                      >
                        {i + 1}
                      </span>
                      <span className={cn('pt-0.5 font-mono text-lg', i === prob.steps.length - 1 && 'font-extrabold')}>{s}</span>
                    </motion.li>
                  ))}
                </ol>
              ) : (
                <div className="mt-4 grid h-[calc(100%-2rem)] min-h-48 place-items-center rounded-lg border-2 border-dashed border-border p-6 text-center text-muted-foreground">
                  <p>
                    Answer first, or tap <strong className="text-foreground">Show how</strong>. Every step of the trick appears here.
                  </p>
                </div>
              )}
            </div>
          </div>
        </div>
      </Reveal>
    </section>
  )
}
