---
name: Component Architecture
description: This skill activates when designing component APIs, choosing composition patterns, structuring prop interfaces, or implementing accessibility in React components. Use when user mentions "component design", "prop types", "composition", "accessibility", "a11y", "forwardRef", or needs help with component architecture decisions.
version: 1.0.0
---

# Component Architecture Patterns

Principles and patterns for building production-quality React components with proper TypeScript types, composition, and accessibility.

## Component Anatomy

Every production component has these layers:

```
Types → Props interface with JSDoc
Component → forwardRef wrapper with default props
Styles → Variant maps or className utilities
Subcomponents → Compound components (if needed)
Export → Named export + type export
```

## Prop Design Patterns

### Extending Native Elements

```tsx
// Extends all native button attributes
interface ButtonProps extends ComponentPropsWithoutRef<'button'> {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost'
  size?: 'sm' | 'md' | 'lg'
  loading?: boolean
}
```

**Rules:**
- Use `ComponentPropsWithoutRef` (not `ComponentPropsWithRef`) when using `forwardRef`
- Choose the correct base element: `'button'`, `'a'`, `'input'`, `'div'`
- Override native props only when necessary

### Polymorphic Components

```tsx
// Component that can render as different elements
interface BoxProps<T extends ElementType = 'div'> {
  as?: T
  children: ReactNode
}

type PolymorphicProps<T extends ElementType> = BoxProps<T> &
  Omit<ComponentPropsWithoutRef<T>, keyof BoxProps<T>>
```

### Compound Components

```tsx
// Parent provides context, children consume it
const Card = ({ children }: CardProps) => (
  <div className="rounded-lg border bg-card">{children}</div>
)

Card.Header = ({ children }: { children: ReactNode }) => (
  <div className="p-6 pb-0">{children}</div>
)

Card.Content = ({ children }: { children: ReactNode }) => (
  <div className="p-6">{children}</div>
)

Card.Footer = ({ children }: { children: ReactNode }) => (
  <div className="p-6 pt-0 flex justify-end gap-2">{children}</div>
)

// Usage:
<Card>
  <Card.Header>Title</Card.Header>
  <Card.Content>Body</Card.Content>
  <Card.Footer><Button>Save</Button></Card.Footer>
</Card>
```

### Slot Pattern

```tsx
interface AlertProps {
  icon?: ReactNode
  title: string
  description?: string
  action?: ReactNode
}
```

Use slots when:
- Multiple content areas need filling
- The caller controls what renders in each area
- Layout is fixed but content varies

### Render Prop Pattern

```tsx
interface DataListProps<T> {
  items: T[]
  renderItem: (item: T, index: number) => ReactNode
  renderEmpty?: () => ReactNode
}
```

Use render props when:
- The component manages logic (fetching, sorting, pagination)
- The caller controls how items look

## Variant Styling Patterns

### Object Map (Simple)

```tsx
const variants = {
  primary: 'bg-primary text-primary-foreground',
  secondary: 'bg-secondary text-secondary-foreground',
  outline: 'border border-input bg-background',
  ghost: 'hover:bg-accent',
} as const

const sizes = {
  sm: 'h-8 px-3 text-sm',
  md: 'h-10 px-4',
  lg: 'h-12 px-6 text-lg',
} as const

// Usage: cn(variants[variant], sizes[size], className)
```

### cva (Class Variance Authority)

```tsx
import { cva, type VariantProps } from 'class-variance-authority'

const buttonVariants = cva(
  'inline-flex items-center justify-center rounded-md font-medium transition-colors',
  {
    variants: {
      variant: {
        primary: 'bg-primary text-primary-foreground hover:bg-primary/90',
        secondary: 'bg-secondary text-secondary-foreground hover:bg-secondary/80',
      },
      size: {
        sm: 'h-8 px-3 text-sm',
        md: 'h-10 px-4',
        lg: 'h-12 px-6 text-lg',
      },
    },
    defaultVariants: {
      variant: 'primary',
      size: 'md',
    },
  },
)

type ButtonProps = ComponentPropsWithoutRef<'button'> &
  VariantProps<typeof buttonVariants>
```

Use cva when:
- Multiple variant axes (variant + size + color)
- Want TypeScript inference for variant props
- Project already uses cva or shadcn/ui

## Accessibility Patterns

### Focus Management

```tsx
// Visible focus ring (Tailwind)
'focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2'

// Focus trap for modals
import { FocusTrap } from '@radix-ui/react-focus-scope'
```

### ARIA Patterns by Component

| Component | Key ARIA | Keyboard |
|-----------|----------|----------|
| Button | `aria-disabled`, `aria-busy` | Enter, Space |
| Link | `aria-current="page"` | Enter |
| Toggle | `aria-pressed` | Enter, Space |
| Modal | `aria-modal`, `aria-labelledby` | Escape to close, focus trap |
| Dropdown | `aria-expanded`, `aria-haspopup` | Arrow keys, Escape |
| Tab | `role="tablist"`, `aria-selected` | Arrow keys, Home, End |
| Accordion | `aria-expanded`, `aria-controls` | Enter, Space |
| Alert | `role="alert"`, `aria-live` | None (auto-announced) |
| Tooltip | `aria-describedby` | Escape to dismiss |

### Screen Reader Only Text

```tsx
// For icon-only buttons
<button aria-label="Close dialog">
  <XIcon className="h-4 w-4" />
</button>

// For decorative content
<span className="sr-only">Loading, please wait</span>
```

### Reduced Motion

```tsx
// Tailwind
'motion-safe:transition-all motion-reduce:transition-none'

// CSS
@media (prefers-reduced-motion: reduce) {
  .animated { animation: none; }
}
```

## Component Composition Rules

1. **Single responsibility.** Each component does one thing. A `Button` doesn't fetch data.
2. **Props down, events up.** Data flows down via props, actions flow up via callbacks.
3. **Composition over configuration.** Prefer `<Card><Card.Header />` over `<Card header="..." />` for complex content.
4. **Sensible defaults.** Every optional prop has a useful default value.
5. **Forward refs.** Production components use `forwardRef` for DOM access.
6. **Spread remaining props.** `{...props}` passes through native attributes.
7. **Named exports.** Use `export const Button` not `export default Button`.
8. **Co-export types.** Export the props interface alongside the component.

## File Organization

### Flat (Simple Components)

```
src/components/
├── Button.tsx
├── Input.tsx
├── Card.tsx
└── index.ts          # barrel export
```

### Directory (Complex Components)

```
src/components/
├── Button/
│   ├── Button.tsx
│   ├── Button.test.tsx
│   └── index.ts
├── Card/
│   ├── Card.tsx
│   ├── CardHeader.tsx
│   ├── CardContent.tsx
│   └── index.ts
```

Use directory structure when a component has:
- Subcomponents
- Test files
- Helper utilities
- Multiple related files

## References

- `/design` command — Full design workflow
- `storybook-patterns` skill — Writing stories for these patterns
- `design-tokens` skill — Token usage in components
