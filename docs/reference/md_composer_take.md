---
title: Markdown Composer Take Modifiers
type: reference
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer take syntax, operators, ordering, ranges, percentages, random selection, and field-take usage.
---

# Markdown Composer Take Modifiers

### References

| What | Where |
|------|-------|
| Unit tokens | [./md_composer_unit_tokens.md](./md_composer_unit_tokens.md) |
| Where conditions | [./md_composer_where.md](./md_composer_where.md) |
| Select syntax | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Include syntax | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |
| Target syntax | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |
| Transform scope | [../transform/md_composer_transform_scope.md](../transform/md_composer_transform_scope.md) |
| Diagnostics | [./md_composer_reference_diagnostics.md](./md_composer_reference_diagnostics.md) |

---

## 1. Purpose

`take` narrows an ordered set of matched units.

```ruby
{ "select" => "heading_2_section[first:2]" }
```

Take is shared selector syntax. You can use it anywhere selector-like fields accept a unit token:

| Field | Example |
|-------|---------|
| Compose `select` | `heading_2_section[position:2,3]` |
| Compose `include` | `paragraph[first:1]` |
| Compose `target` | `heading_2_section[last:1]` |
| Transform `scope` | `paragraph[odd]` |

## 2. Syntax Anatomy

Take lives inside square brackets immediately after the unit token.

```text
selector = unit_token [take] [where condition]

take = [operator]
     | [operator:value]
     | [operator:value,value]
     | [operator:range]

range = n..n | n..last
```

Examples:

```text
paragraph[first:2]
heading_2_section[position:2,3]
heading_2_section[range:2..4]
list_item[odd]
table_row[except:1]
```

Write order and match order:

| Step | Meaning |
|------|---------|
| Write order | `unit_token[take] where condition` |
| Match order | Match unit token, filter with `where`, then apply take to the filtered results. |

Positions are 1-based. Position `0` is invalid. Negative positions count from the end in structured take values.

## 3. Operator Table

This table is generated from the current public capabilities contract.

| Operator | Alias | Value | Support | Meaning |
|----------|-------|-------|---------|---------|
| `all` | | none | normal | Keep all matches. |
| `first` | | positive integer | normal | Keep the first N matches. |
| `last` | | positive integer | normal | Keep the last N matches. |
| `position` | | integer list | normal | Keep one or more 1-based positions. |
| `ranges` | `range` | range list | normal | Keep one or more inclusive ranges. |
| `skip` | | positive integer | normal | Ignore the first N matches. |
| `skip_last` | | positive integer | normal | Ignore the last N matches. |
| `every` | | positive integer | normal | Keep every Nth match. |
| `odd` | | none | normal | Keep odd 1-based positions. |
| `even` | | none | normal | Keep even 1-based positions. |
| `except` | | integer list | normal | Keep all except selected positions. |
| `top_percent` | | percent | advanced | Keep a percentage from the start. |
| `bottom_percent` | | percent | advanced | Keep a percentage from the end. |
| `middle` | | positive integer | advanced | Keep N matches from the middle. |
| `middle_percent` | | percent | advanced | Keep a percentage from the middle. |
| `alternate` | | positive integer | advanced | Keep alternating groups of matches. |
| `random` | | positive integer | advanced | Keep seeded random matches. |

## 4. Common Take Forms

| Need | Syntax |
|------|--------|
| First match | `paragraph[first:1]` |
| First three matches | `paragraph[first:3]` |
| Last match | `heading_2_section[last:1]` |
| Positions two and three | `heading_2_section[position:2,3]` |
| Range two through four | `heading_2_section[range:2..4]` |
| Every second item | `list_item[every:2]` |
| Odd items | `list_item[odd]` |
| Even items | `list_item[even]` |
| All except first and third | `paragraph[except:1,3]` |
| Skip the first match | `paragraph[skip:1]` |
| Skip the last match | `paragraph[skip_last:1]` |

## 5. Ranges And Positions

Use `position` for a list of exact positions:

```ruby
{ "select" => "heading_2_section[position:1,3]" }
```

Use `range` or canonical `ranges` for inclusive spans:

```ruby
{ "select" => "heading_2_section[range:2..4]" }
```

Use `last` in ranges when the end should be the final match:

```ruby
{ "select" => "heading_2_section[range:2..last]" }
```

Multiple selected indexes are de-duplicated and returned in source order.

## 6. Advanced Take Forms

Advanced operators are exposed by capabilities, but they should be presented carefully in public authoring UIs.

| Need | Syntax |
|------|--------|
| First quarter of matches | `paragraph[top_percent:25]` |
| Last quarter of matches | `paragraph[bottom_percent:25]` |
| Middle three matches | `paragraph[middle:3]` |
| Middle half of matches | `paragraph[middle_percent:50]` |
| Alternating groups of two | `list_item[alternate:2]` |
| Seeded random sample of three | `paragraph[random:3]` |

`random` is deterministic when the selection runner is given a seed. Validate random-selection plans before relying on them in reproducible docs or tests.

## 7. Include Take

In `include`, take runs inside each selected unit.

```ruby
{
  "select" => "heading_2_section[position:1,2]",
  "include" => "paragraph[first:1]"
}
```

This keeps the first paragraph from each selected section. It does not keep the first paragraph across the whole source document.

## 8. Target And Scope Take

In `target`, take matches against the current composition buffer:

```ruby
{
  "action" => "replace",
  "target" => "paragraph[first:1] where text:contains(\"TODO\")"
}
```

In transform `scope`, take matches against the composed output or row-level fragment:

```ruby
{
  "scope" => "heading_2_section[last:1]",
  "transform" => "replace_text",
  "mode" => "literal",
  "options" => "from:Draft; to:Final"
}
```

## 9. Field-Take In Where

Where conditions have a separate field-take form for text fields:

```text
source_text[first:1]:contains("::-")
text[first:5]:contains("Warning")
title[first:2]:equals("API")
```

This is not the same as selector take. Selector take chooses matched units; field-take narrows words inside a field value before comparing.

## 10. Diagnostics

| Situation | Diagnostic family |
|-----------|-------------------|
| Unknown take operator | `take.invalid` |
| Positive count operator is zero or negative | `take.invalid` |
| `position` or `except` includes zero | `take.invalid` |
| Range missing `from` or `to` | `take.invalid` |
| Range includes zero | `take.invalid` |
| Unsupported field-take in `where` | `where.field_take_unsupported` |
| Invalid field-take in `where` | `where.field_take_invalid` |

## 11. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Calling `take` an action. | Put take inside `select`, `include`, `target`, or `scope` selectors. |
| Assuming include take runs globally. | Include take runs inside each selected unit. |
| Using position zero. | Use 1-based positions. |
| Expecting target take to search source documents. | Target take searches the current buffer. |
| Expecting scope take to search source documents. | Scope take searches composed output or a row-level fragment. |
| Mixing selector take and field-take. | Use selector take for units; use field-take inside `where` text fields. |
