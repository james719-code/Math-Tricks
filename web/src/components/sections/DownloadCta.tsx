import { motion } from 'motion/react'
import { StoreButtons } from '@/components/StoreButtons'
import { release } from '@/config/release'

export default function DownloadCta() {
  return (
    <section className="border-b-3 border-border px-4 py-24 sm:px-6">
      <motion.div
        initial={{ opacity: 0, y: 40, rotate: -1 }}
        whileInView={{ opacity: 1, y: 0, rotate: 0 }}
        viewport={{ once: true, margin: '-60px' }}
        transition={{ type: 'spring', stiffness: 160, damping: 18 }}
        className="relative mx-auto max-w-5xl overflow-hidden rounded-2xl border-brutal bg-pink p-8 on-fill shadow-brutal-lg sm:p-12"
      >
        <span aria-hidden className="absolute -top-6 -right-4 rotate-12 font-mono text-[9rem] leading-none font-extrabold opacity-15 select-none">
          ÷×
        </span>
        <p className="font-bold tracking-widest uppercase">Free · Version {release.version}</p>
        <h2 className="mt-3 max-w-2xl text-4xl leading-[1.05] font-bold tracking-tight sm:text-6xl">
          Put {'102'} tricks in your pocket.
        </h2>
        <p className="mt-4 max-w-xl text-lg font-medium">
          Download the Android app now. The iPhone and iPad version is on its way.
        </p>
        <StoreButtons className="mt-8" />
      </motion.div>
    </section>
  )
}
