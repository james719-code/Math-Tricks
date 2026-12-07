import { useEffect, useState } from 'react'
import { Link, NavLink } from 'react-router-dom'
import { Download } from 'lucide-react'
import { cn } from 'cn'
import { Button } from '@/components/ui/button'
import { Logo } from '@/components/Logo'
import { ThemeToggle } from '@/components/ThemeToggle'

const links = [
  { to: '/#tricks', label: 'Tricks' },
  { to: '/#try', label: 'Try one' },
  { to: '/#drill', label: 'Speed drill' },
  { to: '/#faq', label: 'FAQ' },
]

export default function Navbar() {
  const [scrolled, setScrolled] = useState(false)

  useEffect(() => {
    const on = () => setScrolled(window.scrollY > 8)
    on()
    window.addEventListener('scroll', on, { passive: true })
    return () => window.removeEventListener('scroll', on)
  }, [])

  return (
    <header
      className={cn(
        'sticky top-0 z-40 border-b-3 border-border bg-background transition-shadow duration-200',
        scrolled && 'shadow-[0_4px_0_0_var(--shadow)]',
      )}
    >
      <nav className="mx-auto flex h-18 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6" aria-label="Main">
        <Link to="/" aria-label="Math Tricks home">
          <Logo />
        </Link>
        <ul className="hidden items-center gap-1 md:flex">
          {links.map(l => (
            <li key={l.to}>
              <Link
                to={l.to}
                className="rounded-md border-2 border-transparent px-3 py-1.5 font-semibold hover:border-border hover:bg-card"
              >
                {l.label}
              </Link>
            </li>
          ))}
        </ul>
        <div className="flex items-center gap-3">
          <ThemeToggle />
          <Button asChild size="default" className="hidden sm:inline-flex">
            <NavLink to="/download">
              <Download /> Get the app
            </NavLink>
          </Button>
          <Button asChild size="icon" className="sm:hidden" aria-label="Get the app">
            <NavLink to="/download">
              <Download />
            </NavLink>
          </Button>
        </div>
      </nav>
    </header>
  )
}
