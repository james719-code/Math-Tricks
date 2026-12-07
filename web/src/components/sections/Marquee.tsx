import { CAT_COLOR, CAT_GLYPH, T } from '@/lib/tricks'

function Row({ items, dir }: { items: typeof T; dir: 'left' | 'right' }) {
  const doubled = [...items, ...items]
  return (
    <div className="flex overflow-hidden">
      <ul className={`flex shrink-0 gap-3 pr-3 ${dir === 'left' ? 'marquee-left' : 'marquee-right'}`}>
        {doubled.map((t, i) => (
          <li
            key={t.id + i}
            aria-hidden={i >= items.length}
            className="inline-flex shrink-0 items-center gap-2 rounded-full border-brutal px-4 py-1.5 font-bold whitespace-nowrap on-fill"
            style={{ background: CAT_COLOR[t.cat] }}
          >
            <span className="font-mono">{CAT_GLYPH[t.cat]}</span>
            {t.name}
          </li>
        ))}
      </ul>
    </div>
  )
}

/** Every trick name, scrolling past in two rows. */
export default function Marquee() {
  const half = Math.ceil(T.length / 2)
  return (
    <section aria-label={`All ${T.length} tricks`} className="marquee space-y-3 border-b-3 border-border bg-ink py-6">
      <Row items={T.slice(0, half)} dir="left" />
      <Row items={T.slice(half)} dir="right" />
    </section>
  )
}
