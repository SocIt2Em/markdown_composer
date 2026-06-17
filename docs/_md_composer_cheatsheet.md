---
title: Markdown Composer Cheatsheet
type: cheatsheet
status: current
updated: 2026-06-01
description: Public quick-reference for Markdown Composer syntax and docs navigation.
---

# Markdown Composer Cheatsheet

### References

| What | Where |
|------|-------|
| Compose anatomy | [./compose/md_composer_compose_anatomy.md](./compose/md_composer_compose_anatomy.md) |
| Transform anatomy | [./transform/md_composer_transform_anatomy.md](./transform/md_composer_transform_anatomy.md) |
| Unit tokens | [./reference/md_composer_unit_tokens.md](./reference/md_composer_unit_tokens.md) |
| Take modifiers | [./reference/md_composer_take.md](./reference/md_composer_take.md) |
| Where conditions | [./reference/md_composer_where.md](./reference/md_composer_where.md) |
| Examples | [./examples/md_composer_examples_readme.md](./examples/md_composer_examples_readme.md) |

---

## 1. Compose Row

```text
Source -> Select -> Include -> Action -> Target
```

| Field | Common values |
|-------|---------------|
| Source | `current`, `explicit`, `previous`, `buffer`, `inline` |
| Select | `all`, `heading_2_section[first:1]`, `paragraph where text:contains("x")` |
| Include | `all`, `content`, `heading_title`, `paragraph[first:2]`, `data_path("title")` |
| Action | `set`, `append`, `prepend`, `replace`, `modify`, `remove_buffer_target`, `transform_buffer_target` |
| Target | blank, `whole output`, `start`, `end`, selector, `before ...`, `after ...`, `between ... and ...`, `in_place` |

## 2. Transform Row

```text
Scope -> Transform -> Mode -> Options
```

| Field | Common values |
|-------|---------------|
| Scope | `output`, `heading_2_section`, `paragraph where text:contains("x")` |
| Transform | `replace_text`, `heading_numbers`, `heading_levels`, `links`, `remove_empty` |
| Mode | transform-specific, such as `literal`, `rebuild`, `promote`, `rewrite_url` |
| Options | hash or string, such as `{ "from" => "Draft", "to" => "Final" }` or `from:"Draft"; to:"Final"` |

## 3. Select Syntax

| Need | Syntax |
|------|--------|
| First H2 section | `heading_2_section[first:1]` |
| H2 section by title | `heading_2_section where title:equals("API")` |
| Paragraphs containing text | `paragraph where text:contains("warning")` |
| Positions 2 and 3 | `heading_2_section[position:2,3]` |
| Range | `heading_2_section[range:2..4]` |
| Nested include | `heading_2_section { heading_title; paragraph[first:1] }` |

## 4. High-Value Docs

| Need | Read |
|------|------|
| How compose rows work | [Compose anatomy](./compose/md_composer_compose_anatomy.md) |
| Which unit tokens exist | [Unit tokens](./reference/md_composer_unit_tokens.md) |
| How `[first:1]`, `[position:2]`, and ranges work | [Take modifiers](./reference/md_composer_take.md) |
| How `where title:contains(...)` works | [Where conditions](./reference/md_composer_where.md) |
| How `modify` works | [Actions](./compose/md_composer_compose_actions.md) and [modify example](./examples/md_composer_example_modify.md) |
| How targets work | [Targets](./compose/md_composer_compose_targets.md) |
| How transform options work | [Options](./transform/md_composer_transform_options.md) |
