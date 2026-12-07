import Hero from '@/components/sections/Hero'
import Marquee from '@/components/sections/Marquee'
import Categories from '@/components/sections/Categories'
import TryIt from '@/components/sections/TryIt'
import Drill from '@/components/sections/Drill'
import HowItWorks from '@/components/sections/HowItWorks'
import Promise from '@/components/sections/Promise'
import DownloadCta from '@/components/sections/DownloadCta'
import Faq from '@/components/sections/Faq'

export default function Home() {
  return (
    <>
      <Hero />
      <Marquee />
      <Categories />
      <TryIt />
      <HowItWorks />
      <Drill />
      <Promise />
      <Faq />
      <DownloadCta />
    </>
  )
}
