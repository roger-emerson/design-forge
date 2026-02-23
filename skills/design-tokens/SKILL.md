---
name: Design Tokens
description: This skill activates when extracting design tokens from CSS or Tailwind, mapping tokens between systems, syncing token definitions, or discussing color palettes and spacing scales. Use when user mentions "design tokens", "CSS variables", "color palette", "Tailwind theme", "spacing scale", or needs help with token extraction and mapping.
version: 1.0.0
---

# Design Tokens — Extraction and Mapping

How to extract, organize, and sync design tokens across CSS custom properties and Tailwind configuration.

## Token Types

| Category | Examples | CSS Variable Pattern | Tailwind Pattern |
|----------|---------|---------------------|-----------------|
| Colors | Primary, background, text | `--primary: hsl(...)` | `colors.primary` |
| Spacing | Padding, margin, gap | `--spacing-*: *rem` | `spacing.*` |
| Typography | Font family, size, weight | `--font-*: ...` | `fontFamily.*`, `fontSize.*` |
| Border Radius | Card radius, button radius | `--radius: *rem` | `borderRadius.*` |
| Shadows | Card shadow, dropdown shadow | `--shadow-*: ...` | `boxShadow.*` |
| Animation | Duration, easing | `--duration-*: *ms` | `transitionDuration.*` |

## CSS Custom Property Extraction

### Where to Look

```
Priority order:
1. src/app/globals.css          — Next.js global styles
2. src/index.css                — Vite global styles
3. src/styles/globals.css       — Alternative location
4. src/theme/*.css              — Dedicated theme files
5. tailwind.config.ts           — Tailwind theme extension
```

### Parsing `:root` Blocks

```css
:root {
  /* Colors — Light Mode */
  --background: 0 0% 100%;
  --foreground: 222.2 84% 4.9%;
  --primary: 222.2 47.4% 11.2%;
  --primary-foreground: 210 40% 98%;
  --secondary: 210 40% 96.1%;
  --secondary-foreground: 222.2 47.4% 11.2%;
  --accent: 210 40% 96.1%;
  --accent-foreground: 222.2 47.4% 11.2%;
  --destructive: 0 84.2% 60.2%;
  --destructive-foreground: 210 40% 98%;
  --muted: 210 40% 96.1%;
  --muted-foreground: 215.4 16.3% 46.9%;
  --border: 214.3 31.8% 91.4%;
  --ring: 222.2 84% 4.9%;
  --radius: 0.5rem;
}

.dark {
  /* Colors — Dark Mode */
  --background: 222.2 84% 4.9%;
  --foreground: 210 40% 98%;
  /* ... */
}
```

### shadcn/ui Token Format

shadcn/ui uses HSL values without the `hsl()` wrapper:
- CSS: `--primary: 222.2 47.4% 11.2%`
- Usage: `hsl(var(--primary))`
- Tailwind: `primary: 'hsl(var(--primary))'`

## Tailwind Configuration Extraction

### Reading tailwind.config.ts

```ts
export default {
  theme: {
    extend: {
      colors: {
        border: 'hsl(var(--border))',
        background: 'hsl(var(--background))',
        foreground: 'hsl(var(--foreground))',
        primary: {
          DEFAULT: 'hsl(var(--primary))',
          foreground: 'hsl(var(--primary-foreground))',
        },
      },
      borderRadius: {
        lg: 'var(--radius)',
        md: 'calc(var(--radius) - 2px)',
        sm: 'calc(var(--radius) - 4px)',
      },
    },
  },
}
```

## Token Mapping Between Systems

### CSS Variables → Tailwind Classes

| CSS Variable | Tailwind Class |
|-------------|---------------|
| `var(--primary)` | `bg-primary`, `text-primary` |
| `var(--background)` | `bg-background` |
| `var(--foreground)` | `text-foreground` |
| `var(--border)` | `border-border` |
| `var(--ring)` | `ring-ring` |
| `var(--radius)` | `rounded-lg`, `rounded-md`, `rounded-sm` |

### Reference Tokens → Project Tokens

When mapping from a 21st.dev reference to a project:

| Reference Uses | Map To | Reasoning |
|---------------|--------|-----------|
| `blue-600` | `var(--primary)` | Primary action color |
| `gray-100` | `var(--secondary)` | Secondary/muted background |
| `gray-900` | `var(--foreground)` | Text color |
| `white` | `var(--background)` | Page background |
| `red-500` | `var(--destructive)` | Error/danger states |
| `gray-200` | `var(--border)` | Border color |
| `rounded-lg` | `rounded-lg` | Radius from `var(--radius)` |

## Token Organization Rules

1. **Semantic naming.** Use `--primary` not `--blue-600`. Tokens describe purpose, not appearance.
2. **Light/dark pairs.** Every color token should have both `:root` and `.dark` values.
3. **Foreground pairing.** Every background color has a matching `-foreground` for accessible text:
   - `--primary` + `--primary-foreground`
   - `--destructive` + `--destructive-foreground`
4. **Single source of truth.** Define in CSS, reference in Tailwind config. Don't duplicate values.
5. **Consistent units.** Use `rem` for spacing, `hsl` for colors, `ms` for animations.

## Token Audit Checklist

When reviewing a project's token system:

- [ ] All colors defined as CSS custom properties
- [ ] Every color has a light and dark mode value
- [ ] Background colors have foreground pairs
- [ ] Tailwind config references CSS variables (not hardcoded values)
- [ ] Spacing scale is consistent (4px/0.25rem base)
- [ ] Border radius uses token (not hardcoded `px`)
- [ ] Shadows defined as tokens (not inline)
- [ ] Font families defined as tokens

## References

- `/design-tokens` command — View, extract, and sync tokens
- `/design` command — Full design workflow
- `storybook-patterns` skill — Using tokens in stories
- `component-architecture` skill — Using tokens in components
