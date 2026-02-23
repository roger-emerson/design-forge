# design-forge

**A Claude Code plugin that streamlines UI development from reference browsing through Storybook stories to production components.**

The design workflow most developers follow — find a reference, create variants in Storybook, build the real component, assemble the page — now runs from a single command. No context-switching between 21st.dev, your IDE, and Storybook.

---

## Installation

### Step 1: Add the marketplace

```
/plugin marketplace add roger-emerson/design-forge
```

### Step 2: Install the plugin

```
/plugin install design-forge@roger-emerson-design-forge
```

### Step 3: Restart Claude Code

---

## Commands

### `/design`

Main entry point. Interactive menu with four modes:

```
/design                  # Show interactive menu
/design reference        # Browse 21st.dev for component inspiration
/design story            # Create a Storybook story (CSF3 format)
/design component        # Build production component from existing story
/design page             # Full pipeline: reference → story → component → page
```

**The full `/design page` flow:**

1. **Reference** — Describe the page, reference-scout finds matching components on 21st.dev
2. **Stories** — For each component, story-builder creates CSF3 stories with interaction tests
3. **Components** — For each story, component-assembler builds the production component
4. **Page** — Assembles all components into the final page layout

User approval at every step. You control what gets built.

### `/design-tokens`

View, extract, and sync design tokens across your project.

```
/design-tokens           # View all tokens
/design-tokens extract   # Deep extraction from CSS + Tailwind
/design-tokens sync      # Align CSS variables with Tailwind config
```

---

## Agents

### reference-scout

Browses 21st.dev to find component patterns matching your needs. Extracts code, design tokens, and accessibility notes. Maps reference tokens to your project's design system.

### story-builder

Generates Storybook stories in CSF3 format with:
- Autodocs configuration
- All visual variants
- Interactive states (disabled, loading, error)
- Interaction tests using `play` functions
- Keyboard navigation tests

### component-assembler

Reads existing stories and builds production React components with:
- Full TypeScript props interfaces
- forwardRef support
- Native element extension
- ARIA attributes and keyboard navigation
- Project-specific styling (Tailwind, CSS modules, etc.)

---

## Skills

### storybook-patterns

CSF3 format reference, meta configuration, story patterns, interaction test examples, and accessibility testing in Storybook.

### design-tokens

Token extraction from CSS custom properties and Tailwind config. Mapping rules between systems. Token organization principles and audit checklist.

### component-architecture

Component composition patterns (compound, slots, render props), variant styling approaches (object maps, cva), accessibility patterns by component type, and file organization conventions.

---

## Session Hook

At session start, design-forge detects your design system setup:
- Storybook configuration and story count
- Styling approach (Tailwind CSS, CSS modules)
- Component library (shadcn/ui, Radix UI)
- Design token count
- Component count

Only reports on frontend projects (skips API-only or non-React projects).

---

## Plugin Architecture

```
design-forge/
├── .claude-plugin/
│   ├── plugin.json                    # Plugin manifest
│   └── marketplace.json               # Distribution config
├── commands/
│   ├── design.md                      # /design — main workflow
│   └── design-tokens.md               # /design-tokens — token management
├── agents/
│   ├── reference-scout.md             # Browse 21st.dev, extract patterns
│   ├── story-builder.md               # Generate CSF3 Storybook stories
│   └── component-assembler.md         # Build production components
├── skills/
│   ├── storybook-patterns/SKILL.md    # CSF3 format reference
│   ├── design-tokens/SKILL.md         # Token extraction and mapping
│   └── component-architecture/SKILL.md # Composition and prop patterns
├── hooks/
│   ├── hooks.json                     # SessionStart hook
│   └── design-status.sh              # Design system detection
└── README.md
```

---

## The Reference → Story → Component → Page Flow

```
21st.dev reference
    ↓ reference-scout extracts patterns + tokens
Storybook story (CSF3)
    ↓ story-builder creates variants + interaction tests
Production component
    ↓ component-assembler wires types + a11y + styles
Assembled page
    ↓ /design page composes all components
Done — check in Storybook and dev server
```

---

## License

MIT
