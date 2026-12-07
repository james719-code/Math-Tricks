import { describe, expect, it } from 'vitest'
import { CATS, G, LV, OPS, T, fmt, sameAnswer } from './tricks'

describe('trick engine', () => {
  it('has 102 tricks in 6 categories with unique ids', () => {
    expect(T).toHaveLength(102)
    expect(CATS).toHaveLength(6)
    expect(new Set(T.map(t => t.id)).size).toBe(T.length)
  })

  it('every trick produces 40 problems whose steps end on the answer', () => {
    let checked = 0
    for (const t of T) {
      for (let i = 0; i < 40; i++) {
        const p = t.gen()
        expect(Number.isFinite(p.ans), `${t.id}: ${p.q}`).toBe(true)
        expect(p.steps.length, t.id).toBeGreaterThan(0)
        expect(p.steps.at(-1)!.endsWith(fmt(p.ans)), `${t.id}: ${p.q} -> ${p.steps.at(-1)}`).toBe(true)
        checked++
      }
    }
    expect(checked).toBe(4080)
  })

  it('answers match direct arithmetic where the question is a plain sum', () => {
    for (const t of T) {
      for (let i = 0; i < 20; i++) {
        const p = t.gen()
        const m = /^([\d.]+) ([×÷+−]) ([\d.]+)$/.exec(p.q)
        if (!m) continue
        const a = +m[1], b = +m[3]
        const v = m[2] === '×' ? a * b : m[2] === '÷' ? a / b : m[2] === '+' ? a + b : a - b
        expect(sameAnswer(p.ans, v), `${t.id}: ${p.q}`).toBe(true)
      }
    }
  })

  it('drill generators give whole, non-negative answers', () => {
    for (const op of OPS) for (const l of LV) for (let i = 0; i < 50; i++) {
      const [, , ans] = G[op](l)
      expect(Number.isInteger(ans)).toBe(true)
      expect(ans).toBeGreaterThanOrEqual(0)
    }
  })
})
