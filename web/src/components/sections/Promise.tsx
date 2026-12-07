import { motion } from 'motion/react'
import { BadgeX, ShieldCheck, WifiOff, HardDrive } from 'lucide-react'

const ITEMS = [
  { icon: BadgeX, text: 'No ads. Not now, not later.' },
  { icon: ShieldCheck, text: 'No account, no sign-up, no tracking.' },
  { icon: WifiOff, text: 'Works fully offline.' },
  { icon: HardDrive, text: 'Your progress stays on your phone.' },
]

export default function Promise() {
  return (
    <section className="overflow-hidden border-b-3 border-border bg-yellow px-4 py-20 on-fill sm:px-6">
      <div className="mx-auto max-w-6xl">
        <motion.h2
          initial={{ opacity: 0, scale: 0.92 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true }}
          transition={{ type: 'spring', stiffness: 200, damping: 18 }}
          className="text-center text-5xl leading-none font-bold tracking-tight text-balance sm:text-7xl"
        >
          Just you and the numbers.
        </motion.h2>
        <ul className="mt-12 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {ITEMS.map(({ icon: Icon, text }, i) => (
            <motion.li
              key={text}
              initial={{ opacity: 0, y: 24 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.1 + i * 0.08 }}
              className="flex items-center gap-3 rounded-xl border-[3px] border-ink bg-white p-4 text-lg font-bold shadow-[4px_4px_0_0_#0b0b0b]"
            >
              <Icon className="size-7 shrink-0" />
              {text}
            </motion.li>
          ))}
        </ul>
      </div>
    </section>
  )
}
