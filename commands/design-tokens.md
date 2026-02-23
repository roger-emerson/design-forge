---
name: design-tokens
description: View, extract, and sync design tokens from the current project
argument-hint: "[view|extract|sync]"
allowed-tools:
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - AskUserQuestion
---

# Design Tokens

View and manage design tokens (colors, spacing, typography, shadows) across your project.

## Usage

```bash
/design-tokens           # View current tokens
/design-tokens view      # Display all tokens in a formatted table
/design-tokens extract   # Extract tokens from CSS/Tailwind config
/design-tokens sync      # Sync tokens between CSS variables and Tailwind config
```

## Implementation Steps

### Mode: View (Default)

1. **Find token sources:**
   ```
   Glob: src/**/globals.css, src/**/theme.*, tailwind.config.*, src/**/*.css
   ```

2. **Extract and display:**

   Parse CSS custom properties from `:root` blocks and Tailwind theme config. Display as:

   ```markdown
   ## Design Tokens — [Project Name]

   ### Colors
   | Token | Value | Preview |
   |-------|-------|---------|
   | --primary | hsl(222 47% 11%) | Primary brand color |
   | --secondary | hsl(210 40% 96%) | Secondary/muted |
   | --accent | hsl(210 40% 96%) | Accent highlights |
   | --destructive | hsl(0 84% 60%) | Error/danger |
   | --background | hsl(0 0% 100%) | Page background |
   | --foreground | hsl(222 47% 11%) | Default text |

   ### Spacing
   [If custom spacing tokens found]

   ### Typography
   | Token | Value | Usage |
   |-------|-------|-------|
   | --font-sans | Inter, system-ui | Body text |
   | --font-mono | JetBrains Mono | Code blocks |

   ### Shadows
   [If shadow tokens found]

   ### Border Radius
   [If radius tokens found]
   ```

### Mode: Extract

Deep extraction from multiple sources:

1. **CSS custom properties:**
   ```
   Grep: "--[a-z]" in src/**/*.css
   ```
   Parse `:root` and `:root.dark` blocks.

2. **Tailwind config:**
   Read `tailwind.config.ts` or `tailwind.config.js`. Extract `theme.extend.colors`, `theme.extend.spacing`, etc.

3. **Component library tokens:**
   If shadcn/ui detected, read `components.json` for theme configuration.

4. **Output:** Write extracted tokens to a structured format the user can review.

### Mode: Sync

Ensure CSS variables and Tailwind config are aligned:

1. Read CSS custom properties
2. Read Tailwind theme config
3. Compare and report mismatches:

   ```markdown
   ## Token Sync Report

   **In sync:** 12 tokens
   **CSS only (not in Tailwind):** --card-hover, --ring-offset
   **Tailwind only (not in CSS):** accent-foreground

   Apply sync? This will:
   - Add missing CSS variables to globals.css
   - Add missing Tailwind mappings to tailwind.config.ts
   ```

4. On approval, update both files.

## See Also

- `/design` — Full design workflow
- `design-tokens` skill — Token extraction patterns and mapping rules
