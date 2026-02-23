---
name: design
description: Main design workflow — browse references, create stories, build components, assemble pages
argument-hint: "[reference|story|component|page]"
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - Task
  - AskUserQuestion
  - WebFetch
  - WebSearch
  - mcp__plugin_playwright_playwright__browser_navigate
  - mcp__plugin_playwright_playwright__browser_snapshot
  - mcp__plugin_playwright_playwright__browser_click
  - mcp__plugin_playwright_playwright__browser_take_screenshot
---

# Design Command

Interactive design workflow that guides UI development through four phases: Reference → Story → Component → Page.

## Usage

```bash
/design                  # Interactive menu
/design reference        # Browse 21st.dev for component inspiration
/design story            # Create Storybook stories from reference or spec
/design component        # Build production component from existing story
/design page             # Full pipeline: reference → story → component → page
```

## Implementation Steps

### If No Argument: Show Menu

Use AskUserQuestion:

```
What design workflow do you need?

Options:
- Reference — Browse 21st.dev for component patterns and inspiration
- Story — Create a Storybook story (CSF3 format with interaction tests)
- Component — Build a production component from an existing story
- Page — Full pipeline: reference → story → component → assembled page
```

### Mode: Reference

Dispatch the reference-scout agent:

```
Task with subagent_type="design-forge:reference-scout"
Description: "Browse 21st.dev for component references"
Prompt: "The user wants to find component inspiration. Ask what type of component they need (e.g., navbar, hero section, card, form, modal, sidebar). Then browse 21st.dev to find matching components, extract their patterns, and capture design tokens."
```

The agent returns:
- Component code/patterns from 21st.dev
- Design tokens (colors, spacing, typography)
- Accessibility notes
- Implementation suggestions

### Mode: Story

Dispatch the story-builder agent:

```
Task with subagent_type="design-forge:story-builder"
Description: "Create Storybook story"
Prompt: Include any reference data from a prior /design reference run, or ask the user what component to create a story for.
```

The agent creates:
- CSF3 story file with proper meta, default story, and variants
- Interaction tests using `play` functions
- Accessibility annotations
- Autodocs configuration

### Mode: Component

Dispatch the component-assembler agent:

```
Task with subagent_type="design-forge:component-assembler"
Description: "Build production component from story"
Prompt: "Read the existing Storybook story at [path] and build a production-ready React component that matches all the variants and states defined in the story."
```

The agent:
1. Reads the story file to understand all variants and props
2. Generates the production component with proper TypeScript types
3. Wires up styles using the project's styling approach (Tailwind/CSS modules)
4. Ensures accessibility (ARIA attributes, keyboard navigation, focus management)

### Mode: Page

Full orchestrated pipeline with user approval at each step:

**Step 1: Reference**
```
"What page are you building? Describe the layout and key components."
```
Dispatch reference-scout to find matching patterns.
Show results → User approves or adjusts.

**Step 2: Stories**
For each component identified in Step 1:
- Dispatch story-builder to create the story
- Show the story → User approves or adjusts

**Step 3: Components**
For each approved story:
- Dispatch component-assembler to build the production component
- Show the component → User approves or adjusts

**Step 4: Page Assembly**
Once all components are built:
- Create the page file that imports and composes all components
- Apply layout (grid/flex) based on the reference patterns
- Wire up any shared state or props
- Show the assembled page → User approves

**Step 5: Summary**
```markdown
## Page Built

**Components created:**
- Navbar (story + component)
- HeroSection (story + component)
- FeatureGrid (story + component)

**Files created:**
- src/stories/Navbar.stories.tsx
- src/components/Navbar.tsx
- src/stories/HeroSection.stories.tsx
- src/components/HeroSection.tsx
- src/stories/FeatureGrid.stories.tsx
- src/components/FeatureGrid.tsx
- src/pages/LandingPage.tsx (or src/app/page.tsx for Next.js)

**Next steps:**
1. Run Storybook: `npm run storybook`
2. Review each story for visual accuracy
3. Check the assembled page in dev: `npm run dev`
```

## Project Detection

Before any workflow, detect the project's design system setup:

```bash
# Check for Storybook
test -f .storybook/main.ts && echo "Storybook configured"

# Check styling approach
test -f tailwind.config.ts && echo "Tailwind CSS"
test -d src/styles && echo "CSS modules possible"

# Check component library
grep -q "shadcn" package.json 2>/dev/null && echo "shadcn/ui"
grep -q "radix" package.json 2>/dev/null && echo "Radix UI"

# Check framework
grep -q '"next"' package.json 2>/dev/null && echo "Next.js"
grep -q '"react"' package.json 2>/dev/null && echo "React"
```

Adapt file paths and patterns based on detected setup.

## Error Handling

**No Storybook configured:**
> Storybook is not set up in this project. Would you like to:
> 1. Set it up now (`npx storybook@latest init`)
> 2. Create components without stories
> 3. Cancel

**No component directory found:**
> No standard component directory detected. Where should components be created?

## See Also

- `/design-tokens` — View and sync design tokens
- `storybook-patterns` skill — CSF3 format reference
- `design-tokens` skill — Token extraction and mapping
- `component-architecture` skill — Composition and prop patterns
