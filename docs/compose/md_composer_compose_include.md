---
title: Markdown Composer Compose Include
type: guide
status: current
updated: 2026-06-01
description: Public guide to Include syntax and examples in Markdown Composer compose rows.
---

# Markdown Composer Compose Include

### References

| What | Where |
|------|-------|
| Compose anatomy | [./md_composer_compose_anatomy.md](./md_composer_compose_anatomy.md) |
| Select | [./md_composer_compose_select.md](./md_composer_compose_select.md) |
| Unit tokens | [../reference/md_composer_unit_tokens.md](../reference/md_composer_unit_tokens.md) |
| Take modifiers | [../reference/md_composer_take.md](../reference/md_composer_take.md) |
| Where conditions | [../reference/md_composer_where.md](../reference/md_composer_where.md) |
| Nested syntax | [../reference/md_composer_nested.md](../reference/md_composer_nested.md) |
| Structured data example | [../examples/md_composer_example_structured_data.md](../examples/md_composer_example_structured_data.md) |

---

## 1. Purpose

`include` chooses what to keep from each selected unit.

```ruby
{
  "select" => "heading_2_section",
  "include" => "heading_title, paragraph[first:1]"
}
```

If omitted, `include` defaults to `all`.

## 2. Syntax Anatomy

`include` is an include expression. It runs inside each selected unit.

```text
include = all | content | include_list

include_list = include_item, include_item, ...

include_item = include_unit [take] [where condition] [except exclude_unit]
             | data_path("path.expression")
             | nested_include

nested_include = unit_token { include_item; include_item; ... }
```

For every include-capable token and alias, see [Unit Tokens](../reference/md_composer_unit_tokens.md).
For shared bracketed take syntax inside include items, see [Take Modifiers](../reference/md_composer_take.md).
For shared `where` syntax inside include items, see [Where Conditions](../reference/md_composer_where.md).
For nested include projection, recursion, and separators, see [Nested Syntax](../reference/md_composer_nested.md).

Include parts:

| Part | Example | Meaning |
|------|---------|---------|
| `all` | `all` | Keep the whole selected unit. |
| `content` | `content` | Keep the selected unit body without its heading/title wrapper. |
| `include_unit` | `paragraph`, `heading_title`, `code_block` | Keep only matching child units. |
| `[take]` | `paragraph[first:2]` | Keep positions inside each selected unit. |
| `where condition` | `paragraph where text:contains("Note")` | Filter child units. |
| `except` | `paragraph except link` | Keep the include unit while excluding nested matches. |
| `data_path(...)` | `data_path("metadata.title")` | Extract structured YAML/JSON values from `data_block`. |

Examples:

| Goal | Include |
|------|---------|
| Whole selected unit | `all` |
| Body without section heading | `content` |
| Only heading title | `heading_title` |
| First paragraph inside each selected section | `paragraph[first:1]` |
| Keep paragraphs except links | `paragraph except link` |
| Extract data value | `data_path("title")` |

## 3. Include Runs Per Selected Unit

This row selects two H2 sections and keeps the first paragraph from each section:

```ruby
{
  "select" => "heading_2_section[position:1,2]",
  "include" => "paragraph[first:1]",
  "action" => "set"
}
```

It does not keep the first paragraph across the whole document. It keeps the first paragraph inside each selected section.

## 4. Nested Include

Nested include is useful when a selection should keep a specific shape.

```ruby
{
  "select" => "heading_2_section { heading_title; paragraph[first:1] }",
  "action" => "set"
}
```

The nested include after `{ ... }` is part of the selector string and is normalized as include rules for each selected section.

## 5. Data Path Include

`data_path(...)` is only valid when the selected unit is `data_block`.

```ruby
{
  "select" => "data_block where format:equals(\"yaml\")",
  "include" => "data_path(\"metadata.title\")",
  "action" => "set"
}
```

`data_path(...)` creates derived nodes:

| Derived type | Produced when |
|--------------|---------------|
| `data_record` | The extracted value is an object/hash. |
| `data_value` | The extracted value is a scalar or array value. |

These derived node types matter for metadata and future structured-output targeting. In normal Markdown output, they are serialized back into Markdown text.

## 6. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Using `data_path(...)` outside `data_block`. | Select `data_block` first. |
| Expecting `include` to choose source sections. | Use `select` for source units; use `include` for parts inside those units. |
| Forgetting `heading_title` when rebuilding summaries. | Include it explicitly with body parts. |
