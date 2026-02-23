---
name: Storybook Patterns
description: This skill activates when writing Storybook stories, configuring Storybook, or discussing CSF3 format and interaction testing. Use when user mentions "Storybook", "stories", "CSF3", "story file", "interaction test", "play function", or needs help with component documentation in Storybook.
version: 1.0.0
---

# Storybook Patterns — CSF3 Reference

Comprehensive reference for writing Storybook stories in Component Story Format 3 (CSF3) with interaction tests, autodocs, and accessibility.

## CSF3 File Structure

Every story file follows this structure:

```tsx
// 1. Imports
import type { Meta, StoryObj } from '@storybook/react'
import { expect, fn, userEvent, within } from '@storybook/test'
import { Component } from './Component'

// 2. Meta (component configuration)
const meta = { ... } satisfies Meta<typeof Component>
export default meta
type Story = StoryObj<typeof meta>

// 3. Stories (one export per variant)
export const Default: Story = { ... }
export const Variant: Story = { ... }
```

## Meta Configuration

```tsx
const meta = {
  // Title determines sidebar position: Category/Component
  title: 'Components/Button',

  // The actual React component
  component: Button,

  // Enable auto-generated documentation
  tags: ['autodocs'],

  // Layout: 'centered' | 'fullscreen' | 'padded'
  parameters: {
    layout: 'centered',
    docs: {
      description: {
        component: 'A versatile button component supporting multiple variants and sizes.',
      },
    },
  },

  // Prop controls for the Storybook UI
  argTypes: {
    variant: {
      control: 'select',
      options: ['primary', 'secondary', 'outline', 'ghost', 'destructive'],
      description: 'Visual style variant',
      table: {
        type: { summary: 'string' },
        defaultValue: { summary: 'primary' },
      },
    },
    size: {
      control: 'select',
      options: ['sm', 'md', 'lg'],
    },
    disabled: { control: 'boolean' },
    onClick: { action: 'clicked' },
  },

  // Default args shared by all stories
  args: {
    onClick: fn(),
  },

  // Decorators wrap every story (e.g., providers, layout wrappers)
  decorators: [
    (Story) => (
      <div className="p-4">
        <Story />
      </div>
    ),
  ],
} satisfies Meta<typeof Button>
```

## Story Patterns

### Basic Story

```tsx
export const Default: Story = {
  args: {
    children: 'Click me',
    variant: 'primary',
    size: 'md',
  },
}
```

### Story with Custom Render

```tsx
export const WithIcon: Story = {
  args: {
    children: 'Save',
  },
  render: (args) => (
    <Button {...args}>
      <IconSave className="mr-2 h-4 w-4" />
      {args.children}
    </Button>
  ),
}
```

### Composition Story (multiple components together)

```tsx
export const ButtonGroup: Story = {
  render: () => (
    <div className="flex gap-2">
      <Button variant="primary">Save</Button>
      <Button variant="outline">Cancel</Button>
      <Button variant="ghost">Reset</Button>
    </div>
  ),
}
```

### Dark Mode Story

```tsx
export const DarkMode: Story = {
  args: { children: 'Dark Button' },
  decorators: [
    (Story) => (
      <div className="dark bg-background p-4 rounded">
        <Story />
      </div>
    ),
  ],
}
```

## Interaction Tests

### Click Test

```tsx
export const ClickTest: Story = {
  args: { children: 'Click me' },
  play: async ({ canvasElement, args }) => {
    const canvas = within(canvasElement)
    const button = canvas.getByRole('button')

    await userEvent.click(button)
    await expect(args.onClick).toHaveBeenCalledOnce()
  },
}
```

### Keyboard Navigation Test

```tsx
export const KeyboardTest: Story = {
  args: { children: 'Focus me' },
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement)
    const button = canvas.getByRole('button')

    // Tab to focus
    await userEvent.tab()
    await expect(button).toHaveFocus()

    // Enter activates
    await userEvent.keyboard('{Enter}')

    // Space also activates
    await userEvent.keyboard(' ')
  },
}
```

### Form Interaction Test

```tsx
export const FormSubmit: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement)

    // Fill in form fields
    await userEvent.type(canvas.getByLabelText('Email'), 'user@example.com')
    await userEvent.type(canvas.getByLabelText('Password'), 'password123')

    // Submit
    await userEvent.click(canvas.getByRole('button', { name: 'Sign in' }))

    // Verify result
    await expect(canvas.getByText('Welcome')).toBeInTheDocument()
  },
}
```

### Toggle/Expand Test

```tsx
export const ToggleTest: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement)
    const trigger = canvas.getByRole('button', { name: 'Toggle menu' })

    // Initially closed
    await expect(canvas.queryByRole('menu')).not.toBeInTheDocument()

    // Open
    await userEvent.click(trigger)
    await expect(canvas.getByRole('menu')).toBeInTheDocument()

    // Close
    await userEvent.click(trigger)
    await expect(canvas.queryByRole('menu')).not.toBeInTheDocument()
  },
}
```

## Story Organization

### Title Hierarchy

```
Components/        → Core UI components
  Button
  Input
  Card
Patterns/          → Multi-component compositions
  Forms/LoginForm
  Navigation/Sidebar
Pages/             → Full page layouts
  Landing
  Dashboard
```

### Naming Conventions

| Story Name | Purpose |
|-----------|---------|
| `Default` | Base rendering with default props |
| `[VariantName]` | Visual variants (Primary, Secondary, etc.) |
| `Disabled` | Disabled state |
| `Loading` | Loading state |
| `Error` | Error state |
| `Empty` | Empty/no-data state |
| `WithIcon` | With icon slot filled |
| `[Interaction]Test` | Interaction test stories |
| `Mobile` | Mobile viewport story |
| `DarkMode` | Dark theme story |

## Accessibility in Stories

### A11y Addon Parameters

```tsx
export const AccessibleButton: Story = {
  args: { children: 'Accessible' },
  parameters: {
    a11y: {
      config: {
        rules: [
          { id: 'color-contrast', enabled: true },
          { id: 'button-name', enabled: true },
        ],
      },
    },
  },
}
```

### Testing ARIA

```tsx
export const AriaTest: Story = {
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement)
    const button = canvas.getByRole('button')

    await expect(button).toHaveAccessibleName('Submit form')
    await expect(button).not.toHaveAttribute('aria-disabled')
  },
}
```

## Common Patterns by Component Type

### Button Stories
Default, variants (primary/secondary/outline/ghost/destructive), sizes (sm/md/lg), disabled, loading, with icon, icon-only, as link

### Input Stories
Default, with label, with placeholder, with error, disabled, with helper text, password, search, with icon

### Card Stories
Default, with image, with actions, with badge, interactive (clickable), loading skeleton

### Modal/Dialog Stories
Default (closed), open, with form, with scroll, responsive, keyboard close (Escape)

### Navigation Stories
Desktop, mobile (hamburger), with active state, with dropdown, with search, responsive breakpoint

## References

- `/design` command — Full design workflow
- `/design-tokens` command — Token management
- `design-tokens` skill — Token extraction patterns
- `component-architecture` skill — Component composition patterns
