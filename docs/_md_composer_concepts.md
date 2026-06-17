---
title: Markdown Composer Concepts
type: guide
status: current
updated: 2026-06-01
description: Human-facing concepts for Markdown Composer plans, rows, buffers, selectors, and transforms.
---

# Markdown Composer Concepts

### References

| What | Where |
|------|-------|
| Compose anatomy | [./compose/md_composer_compose_anatomy.md](./compose/md_composer_compose_anatomy.md) |
| Buffer guide | [./compose/md_composer_compose_buffer.md](./compose/md_composer_compose_buffer.md) |
| Transform anatomy | [./transform/md_composer_transform_anatomy.md](./transform/md_composer_transform_anatomy.md) |

---

## 1. Plans

A plan is the normalized instruction set Markdown Composer executes. Public configs usually use:

```ruby
{
  "compose" => [ ... ],
  "transform" => [ ... ],
  "output" => "markdown"
}
```

`compose` builds the buffer. `transform` reshapes the buffer. `output` is `markdown` or `html`.

## 2. Compose Rows

Compose rows answer: what content should be selected, what part of it should be kept, and where should it go?

```text
Source -> Select -> Include -> Action -> Target
```

The most common row is: select a section from the current source, include all of it, and `set` the buffer to that content.

## 3. The Buffer

The buffer is the working Markdown document being built. Early rows create it. Later rows append, prepend, replace, move, remove, or transform content already in it.

Use `source: "buffer"` when a row should select from the current buffer instead of from the original source.

## 4. Transform Rows

Transform rows answer: what part of the composed buffer should change, what transform should run, which mode should it use, and what options does it need?

```text
Scope -> Transform -> Mode -> Options
```

Use top-level transforms for whole-output cleanup. Use row-level transforms with `modify` or `transform_buffer_target` when the change belongs to a specific compose action.

## 5. Diagnostics

Markdown Composer prefers diagnostics over silent guessing. A config can be syntactically valid but still produce warnings, such as empty selections or empty destructive targets.

