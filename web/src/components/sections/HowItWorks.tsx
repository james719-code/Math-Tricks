import { motion } from 'motion/react'
import { SectionHead } from '@/components/Reveal'

const STEPS = [
  { n: '1', title: 'Read the rule', body: 'One sentence and a worked example. "Split the digits and drop their sum in the middle."', color: 'var(--yellow)' },
  { n: '2', title: 'Practise it', body: 'Fresh problems every time. Stuck? "Show how" walks through each step. Five in a row without help masters it.', color: 'var(--blue)' },
  { n: '3', title: 'Make it automatic', body: 'Mix a whole category for review, then beat your best in a speed drill. Progress tracks your weak spots.', color: 'var(--green)' },
]

export default function HowItWorks() {
  return (
    <section className="bg-grid border-b-3 border-border px-4 py-24 sm:px-6">
      <SectionHead kicker="How it works" color="var(--green)" title="Rule. Practice. Reflex." />
      <ol className="mx-auto grid max-w-6xl gap-6 md:grid-cols-3">
        {STEPS.map((s, i) => (
          <motion.li
            key={s.n}
            initial={{ opacity: 0, y: 40 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-40px' }}
            transition={{ delay: i * 0.12, type: 'spring', stiffness: 200, damping: 22 }}
            className="relative rounded-xl border-brutal bg-card p-6 pt-10 shadow-brutal-md"
          >
            <span
              className="absolute -top-6 left-6 grid size-14 -rotate-6 place-items-center rounded-lg border-brutal font-mono text-3xl font-extrabold on-fill shadow-brutal"
              style={{ background: s.color }}
            >
              {s.n}
            </span>
            <h3 className="text-2xl font-bold">{s.title}</h3>
            <p className="mt-2 text-lg text-muted-foreground">{s.body}</p>
          </motion.li>
        ))}
      </ol>
    </section>
  )
}
