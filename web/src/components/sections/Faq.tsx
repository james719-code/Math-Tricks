import { Link } from 'react-router-dom'
import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from '@/components/ui/accordion'
import { SectionHead, Reveal } from '@/components/Reveal'
import { release } from '@/config/release'

const FAQS = [
  {
    q: 'Is it really free with no ads?',
    a: 'Yes. There are no ads, no in-app purchases and no "premium" tier. Every trick and every drill is included.',
  },
  {
    q: 'Do I need an account or internet?',
    a: 'No. Open the app and start. Everything runs on your phone and works in airplane mode. Your progress is saved on your device only.',
  },
  {
    q: 'Who is it for?',
    a: 'Students preparing for tests and competitions, adults who want a sharper head for numbers, and anyone who likes a quick brain workout. Tricks start simple (×5, ×11) and build up to roots and cubes.',
  },
  {
    q: 'How do I install the Android app?',
    a: (
      <>
        Go to the <Link to="/download">download page</Link>, tap <strong>Download APK</strong>, then open the file. Android asks you
        to allow installs from your browser the first time. The page walks you through it. It needs {release.minAndroid}.
      </>
    ),
  },
  {
    q: 'When is the iPhone version coming?',
    a: (
      <>
        The iPhone and iPad version ({release.minIos}) is built from the same code and is being prepared for the App Store. The{' '}
        <Link to="/download#ios">download page</Link> will link to it as soon as it is live.
      </>
    ),
  },
  {
    q: 'How are tricks "mastered"?',
    a: 'Answer five in a row without using "Show how". The dots next to each trick fill up as you go, and the Progress tab shows your weakest tricks so you know what to review.',
  },
]

export default function Faq() {
  return (
    <section id="faq" className="scroll-mt-20 border-b-3 border-border px-4 py-24 sm:px-6">
      <SectionHead kicker="FAQ" color="var(--violet)" title="Questions, answered." />
      <Reveal className="mx-auto max-w-3xl">
        <Accordion type="single" collapsible className="gap-4">
          {FAQS.map((f, i) => (
            <AccordionItem key={f.q} value={`q${i}`}>
              <AccordionTrigger>{f.q}</AccordionTrigger>
              <AccordionContent>{f.a}</AccordionContent>
            </AccordionItem>
          ))}
        </Accordion>
      </Reveal>
    </section>
  )
}
