import { Link } from 'react-router-dom'
import { Button } from '@/components/ui/button'

export default function NotFound() {
  return (
    <section className="bg-grid grid min-h-[70vh] place-items-center px-4 py-24 text-center">
      <div>
        <p className="font-mono text-8xl font-extrabold">404 ÷ 0</p>
        <h1 className="mt-4 text-3xl font-bold">That page doesn't compute.</h1>
        <Button asChild className="mt-8" size="lg">
          <Link to="/">Back to the tricks</Link>
        </Button>
      </div>
    </section>
  )
}
