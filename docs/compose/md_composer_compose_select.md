---
title: Markdown Composer Compose Select
type: guide
status: current
updated: 2026-06-01
description: Public guide to Select syntax, unit tokens, take operators, and where conditions.
---

# Markdown Composer Compose Select

### References

| What | Where |
|------|-------|
| Compose anatomy | [./md_composer_compose_anatomy.md](./md_composer_compose_anatomy.md) |
| Include | [./md_composer_compose_include.md](./md_composer_compose_include.md) |
| Targets | [./md_composer_compose_targets.md](./md_composer_compose_targets.md) |
| Unit tokens | [../reference/md_composer_unit_tokens.md](../reference/md_composer_unit_tokens.md) |
| Take modifiers | [../reference/md_composer_take.md](../reference/md_composer_take.md) |
| Where conditions | [../reference/md_composer_where.md](../reference/md_composer_where.md) |
| Nested syntax | [../reference/md_composer_nested.md](../reference/md_composer_nested.md) |

---

## 1. Purpose

`select` chooses source units before `include` decides what to keep from each unit.

```ruby
{ "select" => "heading_2_section[first:1]" }
```

If omitted, `select` defaults to `all`.

## 2. Syntax Anatomy

`select` is a selector expression. It can be plain, filtered, narrowed by take, or paired with a nested include block.

Readable shape:

```text
heading_2_section[position:2,3] where title:contains("API") { heading_title; paragraph[first:1] }
|                |             |     |                     | |                          |
|                |             |     |                     | └── nested include rules
|                |             |     |                     └──── include block for each selected unit
|                |             |     └────────────────────────── where condition
|                |             └──────────────────────────────── take modifier
└─────────────────────────────────────────────────────────────── unit token
```

Read it as:

```text
Select H2 sections, keep positions 2 and 3 after filtering, require the title to contain "API", then keep only the heading title and first paragraph from each selected section.
```

Simple selectors can stop at any earlier part:

```text
paragraph
|       |
└───────└── unit token only

paragraph[first:2]
|        |       |
|        └───────└── take modifier
└────────────────── unit token

paragraph where text:contains("warning")
|         |     |
|         |     └── where condition
|         └──────── where keyword
└────────────────── unit token
```

### 2.1. Formal Grammar

```text
select = all | selector

selector = unit_token [take] [where condition] [nested_include]

unit_token = heading_2_section | paragraph | table | code_block | ...

take = [first:n] | [last:n] | [position:n,n] | [range:n..n] | [odd] | [even] | [every:n]

nested_include = { include_item; include_item; ... }
```

For every supported unit token and alias, see [Unit Tokens](../reference/md_composer_unit_tokens.md).
For every take operator, see [Take Modifiers](../reference/md_composer_take.md).
For every where field, predicate, and group, see [Where Conditions](../reference/md_composer_where.md).
For nested include projection, see [Nested Syntax](../reference/md_composer_nested.md).

The order matters:

```text
unit token first, take second, where third, nested include last
```

### 2.2. Selector Parts

| Part | Example | Purpose |
|------|---------|---------|
| [`unit_token`](../reference/md_composer_unit_tokens.md) | `heading_2_section` | Chooses the kind of source unit. |
| [`[take]`](../reference/md_composer_take.md) | `[position:2,3]` | Narrows by position after unit matching. |
| [`where condition`](../reference/md_composer_where.md) | `where title:contains("API")` | Filters matches by metadata or text. |
| [`{ nested include }`](../reference/md_composer_nested.md) | `{ heading_title; paragraph[first:1] }` | Keeps a shaped subset from each selected unit. |

### 2.3. Examples

| Goal | Select | Anatomy used |
|------|--------|--------------|
| All content | `all` | special selector |
| All paragraphs | `paragraph` | unit token |
| First H2 section | `heading_2_section[first:1]` | unit token + take |
| H2 section with title | `heading_2_section where title:equals("API")` | unit token + where |
| Paragraphs containing text | `paragraph where text:contains("warning")` | unit token + where |
| H2 sections 2 through 4 | `heading_2_section[range:2..4]` | unit token + take |
| H2 sections with nested include | `heading_2_section { heading_title; paragraph[first:1] }` | unit token + nested include |
| H2 sections with take, where, and include | `heading_2_section[position:2,3] where title:contains("API") { heading_title; paragraph[first:1] }` | full selector |

## 3. Section Versus Node Tokens

| Token | Selects |
|-------|---------|
| `heading_2` / `h2` | Only H2 heading nodes. |
| `heading_2_section` / `h2_section` | H2 heading plus content until the next H2 or higher heading. |
| `paragraph` / `p` | Paragraph nodes. |
| `section` | Heading-defined sections at any level. |
| `heading` | Heading nodes at any level. |

If you want a heading and its body, use a section token.

## 4. Take Operators

Take operators live inside brackets.

For full syntax anatomy, advanced operators, target/scope take, and field-take, see [Take Modifiers](../reference/md_composer_take.md).

| Goal | Select |
|------|--------|
| First two matches | `paragraph[first:2]` |
| Last match | `heading_2_section[last:1]` |
| Positions | `heading_2_section[position:2,3]` |
| Range | `heading_2_section[range:2..4]` |
| Odd positions | `list_item[odd]` |
| Every third paragraph | `paragraph[every:3]` |
| Exclude positions | `heading_2_section[except:1,3]` |

Positions are 1-based. Negative positions count from the end in structured take values.

## 5. Where Conditions

Where conditions are shared selector syntax. They work in `select`, `include`, `target`, and transform `scope`.

In `select`, where conditions filter matches after the unit token is selected and before take is applied.

```ruby
"heading_2_section where title:contains(\"Install\")"
```

For the full syntax anatomy, field list, predicates, groups, field-take, and diagnostics, see [Where Conditions](../reference/md_composer_where.md).

Common fields:

| Field | Example |
|-------|---------|
| `title` | `heading_2_section where title:equals("API")` |
| `text` | `paragraph where text:contains("warning")` |
| `position` | `section where position:range(2..4)` |
| `language` | `code_block where language:equals("ruby")` |
| `links` | `section where links:exists` |
| `empty` | `paragraph where empty:equals(false)` |

Groups combine conditions:

```ruby
"heading_2_section where any(title:contains(\"API\"); title:contains(\"CLI\"))"
```

## 6. Data Blocks

Markdown Composer can select structured YAML or JSON blocks:

```ruby
"data_block where format:equals(\"json\")"
```

Use `include: 'data_path("...")'` to extract values from selected data blocks. `data_record` and `data_value` are produced by `data_path(...)`; they are not normal `select` tokens.

## 7. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Using `h2` when you want body content. | Use `h2_section`. |
| Putting `where` before take. | Use `unit[take] where condition`. |
| Treating `data_value` as a normal selector. | Select `data_block`, then include `data_path(...)`. |
