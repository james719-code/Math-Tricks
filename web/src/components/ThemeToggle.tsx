import { useEffect, useState } from 'react'
import { Moon, Sun } from 'lucide-react'
import { Button } from '@/components/ui/button'

export function ThemeToggle() {
  const [dark, setDark] = useState(() => document.documentElement.classList.contains('dark'))

  useEffect(() => {
    document.documentElement.classList.toggle('dark', dark)
  }, [dark])

  const flip = () => {
    const next = !dark
    setDark(next)
    try {
      localStorage.setItem('mt-theme', next ? 'dark' : 'light')
    } catch {
      /* private mode: the choice just won't be remembered */
    }
  }

  return (
    <Button variant="outline" size="icon" onClick={flip} aria-label={dark ? 'Switch to light theme' : 'Switch to dark theme'}>
      {dark ? <Sun /> : <Moon />}
    </Button>
  )
}
