#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# design-forge — Session Start Design System Status
# Detects Storybook configuration, component library, and styling approach.
# Reports design system readiness at session start.
# Non-blocking (informational only).
#
# Exit code: always 0 (never blocks)
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

PROJECT_DIR="${PWD}"
FEATURES=()
MISSING=()

# ─────────────────────────────────────────────────────────────────────────────
# Check for Storybook
# ─────────────────────────────────────────────────────────────────────────────
if [ -d "$PROJECT_DIR/.storybook" ]; then
  FEATURES+=("Storybook configured")

  # Count stories
  STORY_COUNT=$(find "$PROJECT_DIR/src" -name "*.stories.tsx" -o -name "*.stories.ts" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$STORY_COUNT" -gt 0 ]; then
    FEATURES+=("${STORY_COUNT} stories found")
  else
    MISSING+=("No stories found (create with /design story)")
  fi
else
  # Only report Storybook missing if this looks like a frontend project
  if [ -f "$PROJECT_DIR/package.json" ]; then
    HAS_REACT=$(grep -c '"react"' "$PROJECT_DIR/package.json" 2>/dev/null || true)
    if [ "$HAS_REACT" -gt 0 ]; then
      MISSING+=("No Storybook config (.storybook/)")
    fi
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check styling approach
# ─────────────────────────────────────────────────────────────────────────────
if [ -f "$PROJECT_DIR/tailwind.config.ts" ] || [ -f "$PROJECT_DIR/tailwind.config.js" ]; then
  FEATURES+=("Tailwind CSS")
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check component library
# ─────────────────────────────────────────────────────────────────────────────
if [ -f "$PROJECT_DIR/components.json" ]; then
  FEATURES+=("shadcn/ui")
elif [ -f "$PROJECT_DIR/package.json" ]; then
  HAS_RADIX=$(grep -c '"@radix-ui' "$PROJECT_DIR/package.json" 2>/dev/null || true)
  if [ "$HAS_RADIX" -gt 0 ]; then
    FEATURES+=("Radix UI primitives")
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check for design tokens
# ─────────────────────────────────────────────────────────────────────────────
GLOBALS_CSS=$(find "$PROJECT_DIR/src" -name "globals.css" -o -name "index.css" 2>/dev/null | head -1)
if [ -n "$GLOBALS_CSS" ]; then
  TOKEN_COUNT=$(grep -c -- '--' "$GLOBALS_CSS" 2>/dev/null || true)
  if [ "$TOKEN_COUNT" -gt 0 ]; then
    FEATURES+=("${TOKEN_COUNT} design tokens")
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Count components
# ─────────────────────────────────────────────────────────────────────────────
if [ -d "$PROJECT_DIR/src/components" ]; then
  COMPONENT_COUNT=$(find "$PROJECT_DIR/src/components" -name "*.tsx" -not -name "*.stories.tsx" -not -name "*.test.tsx" 2>/dev/null | wc -l | tr -d ' ')
  if [ "$COMPONENT_COUNT" -gt 0 ]; then
    FEATURES+=("${COMPONENT_COUNT} components in src/components/")
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Build output (only if we found relevant project signals)
# ─────────────────────────────────────────────────────────────────────────────
if [ ${#FEATURES[@]} -eq 0 ] && [ ${#MISSING[@]} -eq 0 ]; then
  # Not a frontend project — stay silent
  exit 0
fi

DETAILS=""
for item in "${FEATURES[@]+"${FEATURES[@]}"}"; do
  DETAILS="${DETAILS}\n  + ${item}"
done
for item in "${MISSING[@]+"${MISSING[@]}"}"; do
  DETAILS="${DETAILS}\n  - ${item}"
done

cat <<EOF
{
  "additionalContext": "Design System Status${DETAILS}\n\nUse /design to start the UI workflow."
}
EOF

exit 0
