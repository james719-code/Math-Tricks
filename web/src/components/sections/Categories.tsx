import { useEffect, useRef, useState } from 'react'
import { animate, motion, useInView, useReducedMotion } from 'motion/react'
import { SectionHead } from '@/components/Reveal'
import { CAT_COLOR, CAT_GLYPH, CATS, T, tricksIn } from '@/lib/tricks'

const BLURBS: Record<string, string> = {
  Multiplication: 'From ×2 to ×999, numbers near 100, and any 2-digit pair.',
  Division: 'Halving chains, ÷25 and ÷125 shortcuts, and short division.',
  Squares: 'Every range from 10² to 109², plus numbers ending in 5, 25, 75…',
  'Powers and roots': 'Square, cube and fifth roots in your head. Cubes and powers of 2.',
  Percentages: '1% to 750%, percent of hundreds, and the swap trick.',
  'Add and subtract': 'Round-and-fix, left-to-right adding, and subtracting from 1000.',
}

function CountUp({ to }: { to: number }) {
  const ref = useRef<HTMLSpanElement>(null)
  const inView = useInView(ref, { once: true })
  const reduce = useReducedMotion()
  const [v, setV] = useState(reduce ? to : 0)
  useEffect(() => {
    if (!inView || reduce) return
    const c = animate(0, to, { duration: 1.1, ease: 'easeOut', onUpdate: x => setV(Math.round(x)) })
    return () => c.stop()
  }, [inView, to, reduce])
  return <span ref={ref}>{v}</span>
}

export default function Categories() {
  return (
    <section id="tricks" className="scroll-mt-20 border-b-3 border-border px-4 py-24 sm:px-6">
      <SectionHead
        kicker={`${T.length} tricks`}
        title="Six kinds of shortcut. One habit."
        sub="Each trick is a small rule you can say in one breath. Learn it, practise it until it's automatic, then mix it with the rest."
      />
      <div className="mx-auto grid max-w-6xl gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {CATS.map((cat, i) => {
          const items = tricksIn(cat)
          return (
            <motion.article
              key={cat}
              initial={{ opacity: 0, y: 40, rotate: i % 2 ? 2 : -2 }}
              whileInView={{ opacity: 1, y: 0, rotate: 0 }}
              viewport={{ once: true, margin: '-40px' }}
              transition={{ delay: (i % 3) * 0.08, type: 'spring', stiffness: 200, damping: 20 }}
              whileHover={{ rotate: i % 2 ? 1.5 : -1.5, y: -6 }}
              className="flex flex-col rounded-xl border-brutal p-6 on-fill shadow-brutal-md"
              style={{ background: CAT_COLOR[cat] }}
            >
              <div className="flex items-start justify-between">
                <span className="grid size-14 place-items-center rounded-lg border-brutal bg-white font-mono text-2xl font-extrabold">
                  {CAT_GLYPH[cat]}
                </span>
                <span className="text-right">
                  <span className="block font-mono text-4xl leading-none font-extrabold">
                    <CountUp to={items.length} />
                  </span>
                  <span className="text-sm font-bold">tricks</span>
                </span>
              </div>
              <h3 className="mt-6 text-2xl font-bold">{cat}</h3>
              <p className="mt-1.5 font-medium">{BLURBS[cat]}</p>
              <ul className="mt-5 flex flex-wrap gap-2">
                {items.slice(0, 4).map(t => (
                  <li key={t.id} className="rounded-md border-2 border-ink bg-white/70 px-2 py-0.5 text-sm font-semibold">
                    {t.name}
                  </li>
                ))}
                {items.length > 4 && (
                  <li className="rounded-md border-2 border-ink bg-ink px-2 py-0.5 text-sm font-semibold text-paper">
                    +{items.length - 4} more
                  </li>
                )}
              </ul>
            </motion.article>
          )
        })}
      </div>
    </section>
  )
}
