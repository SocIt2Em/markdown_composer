---
title: Markdown Composer Nested Syntax
type: reference
status: current
updated: 2026-06-02
description: Public reference for Markdown Composer nested include syntax, selector-embedded projections, where/take ordering, and structured equivalents.
---

# Markdown Composer Nested Syntax

### References

| What | Where |
|------|-------|
| Select syntax | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Include syntax | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |
| Unit tokens | [./md_composer_unit_tokens.md](./md_composer_unit_tokens.md) |
| Take modifiers | [./md_composer_take.md](./md_composer_take.md) |
| Where conditions | [./md_composer_where.md](./md_composer_where.md) |
| Plan normalisation | `gems/markdown_composer/lib/markdown_composer/plan.rb` |
| Selection resolver | `gems/markdown_composer/lib/markdown_composer/selection_resolver.rb` |

---

## 1. Purpose

Nested syntax lets a Composer expression select parent units, then project child units from inside each match.

Use this doc when you need the shared grammar around `unit[take] where condition { nested include }`. Use the include, take, where, and unit-token references for the full option tables.

## 2. Compact Grammar

The compact selector shape is:

```text
unit[take] where condition { nested include }
```

Each part is optional except the unit token.

| Part | Example | Meaning |
|------|---------|---------|
| `unit` | `section` | The document unit to match. |
| `[take]` | `[first:2]` | Narrows ordered matches. |
| `where condition` | `where title:contains("API")` | Filters matches before take. |
| `{ nested include }` | `{ heading_title; paragraph[first:1] }` | Projects child units from each match. |

## 3. Where And Take Ordering

Composer applies nested selector filters in this order:

```text
candidate units -> where -> take -> nested include
```

Example:

```text
section[first:2] where title:contains("Release") { heading_title; paragraph[first:1] }
```

This finds child sections whose title contains `Release`, keeps the first two matching sections, then emits each section title and first paragraph.

## 4. Nested Include Separators

Top-level include strings use commas between include items:

```text
heading_title, paragraph[first:1]
```

Nested include braces use semicolons between child include items:

```text
section[first:2] { heading_title; paragraph[first:1] }
```

This keeps nested include parsing unambiguous when child expressions contain commas, predicates, brackets, or deeper braces.

## 5. Structured Equivalent

Compact nested include:

```text
section[first:2] { heading_title; paragraph[first:1] }
```

Structured equivalent:

```ruby
{
  "type" => "section",
  "take" => { "first" => 2 },
  "include" => [
    { "type" => "heading_title" },
    { "type" => "paragraph", "take" => { "first" => 1 } }
  ]
}
```

Use structured syntax for stored configs, generated plans, and GUI builders.

## 6. Compose Row Pattern

For normal compose rows, keep parent selection in `select` and child projection in `include`:

```ruby
{
  "select" => "heading_1_section[first:1]",
  "include" => "section[first:2] { heading_title; paragraph[first:1] }",
  "action" => "set"
}
```

`select` chooses the parent unit. `include` decides what to emit from inside that parent.

## 7. Recursion

Nested include items can themselves contain nested include blocks:

```text
section[first:2] { heading_title; section[first:1] { heading_title; paragraph[first:1] } }
```

Resolution is recursive:

```text
parent match -> child matches -> child where/take -> child include -> grandchild matches
```

Keep deeply nested compact syntax for advanced cases only. Prefer structured syntax when a generated plan needs more than one nested level.

## 8. Exclusions

Nested include can combine with exclusions:

```text
all except section[first:1]
```

Structured form:

```ruby
[
  { "type" => "all" },
  { "exclude" => { "type" => "section", "take" => { "first" => 1 } } }
]
```

Exclusions are evaluated inside the current parent unit, then subtracted from included matches.

## 9. Scope Notes

| Context | Nested support | Notes |
|---------|----------------|-------|
| Row `include` | Yes | Primary place for nested projection. |
| Transform `scope` | Yes | Selector-embedded include can narrow the units transformed. |
| Target selector | Parsed | Use sparingly; target docs should define action-specific behavior. |
| Row `select` | Parsed | Prefer the separate row `include` field for normal composition. |
| `where` conditions | No | `where` supports grouped predicates and field-take, but not nested include projection. |

## 10. GUI Guidance

For UI builders:

- Build parent choice from unit tokens with `support.select`.
- Build nested include choices from unit tokens with `support.include`.
- Offer `take` and `where` controls at each nested level.
- Treat nested include and exclusions as advanced controls.
- Prefer structured config internally, even when showing compact preview text to authors.
