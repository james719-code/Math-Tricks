import * as React from "react"
import { cva, type VariantProps } from "class-variance-authority"
import { cn } from "cn"
import { Slot } from "radix-ui"

// Neo-brutalist buttons: thick outline, hard shadow, and a press that sinks
// the button into its shadow.
const buttonVariants = cva(
  "group/button inline-flex shrink-0 items-center justify-center gap-2 rounded-lg border-brutal font-bold whitespace-nowrap outline-none select-none press focus-visible:ring-0 disabled:pointer-events-none disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-5",
  {
    variants: {
      variant: {
        default: "bg-primary on-fill shadow-brutal",
        secondary: "bg-secondary on-fill shadow-brutal",
        success: "bg-green on-fill shadow-brutal",
        accent: "bg-accent on-fill shadow-brutal",
        outline: "bg-card text-card-foreground shadow-brutal",
        ghost: "border-transparent shadow-none hover:border-border hover:shadow-brutal-sm",
        link: "border-0 shadow-none underline underline-offset-4 hover:transform-none hover:shadow-none active:transform-none",
      },
      size: {
        default: "h-11 px-5 text-base",
        sm: "h-9 px-3.5 text-sm [&_svg:not([class*='size-'])]:size-4",
        lg: "h-14 px-7 text-lg",
        xl: "h-16 px-8 text-xl",
        icon: "size-11",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "default",
    },
  }
)

function Button({
  className,
  variant = "default",
  size = "default",
  asChild = false,
  ...props
}: React.ComponentProps<"button"> &
  VariantProps<typeof buttonVariants> & {
    asChild?: boolean
  }) {
  const Comp = asChild ? Slot.Root : "button"

  return (
    <Comp
      data-slot="button"
      data-variant={variant}
      data-size={size}
      className={cn(buttonVariants({ variant, size, className }))}
      {...props}
    />
  )
}

export { Button, buttonVariants }
