---
title: Markdown Composer Unit Tokens
type: reference
status: current
updated: 2026-06-01
description: Public reference for every Markdown Composer unit token, alias, and supported use context.
---

# Markdown Composer Unit Tokens

### References

| What | Where |
|------|-------|
| Select syntax | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Include syntax | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |
| Target syntax | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |
| Transform scope | [../transform/md_composer_transform_scope.md](../transform/md_composer_transform_scope.md) |
| Registries | [./md_composer_reference_registries.md](./md_composer_reference_registries.md) |
| Capabilities | [./md_composer_reference_capabilities.md](./md_composer_reference_capabilities.md) |
| Take modifiers | [./md_composer_take.md](./md_composer_take.md) |
| Where conditions | [./md_composer_where.md](./md_composer_where.md) |

---

## 1. Purpose

Unit tokens name the Markdown Composer units that can be selected, included, targeted, or transformed.

```ruby
{ "select" => "heading_2_section[first:1]" }
{ "include" => "heading_title, paragraph[first:1]" }
{ "target" => "paragraph where text:contains(\"TODO\")" }
{ "scope" => "heading_2_section where title:equals(\"API\")" }
```

Use canonical tokens in saved plans. Aliases are accepted for authoring convenience and normalize to canonical tokens.

## 2. Syntax Anatomy

Unit tokens appear inside selector-like fields.

```text
selector = unit_token [take] [where condition]

include_item = unit_token [take] [where condition]

target_selector = unit_token [take] [where condition]

scope_selector = unit_token [take] [where condition]
```

For bracketed take syntax, see [Take Modifiers](./md_composer_take.md).
For `where` field, predicate, and group syntax, see [Where Conditions](./md_composer_where.md).

Context support matters:

| Support value | Meaning |
|---------------|---------|
| `normal` | Supported for ordinary use in that context. |
| `include_only` | Only valid as an include item. |
| `output_only` | Only meaningful against composed/structured output. |
| `advanced` | Exposed as an advanced token; validate against the exact plan behavior. |
| `adapter_policy` | Requires host policy. |
| `disabled` | Do not use in that context. |

## 3. Full Token List

This table is generated from the current public capabilities contract.

| Token | Alias | Select | Include | Target | Scope | Meaning |
|-------|-------|--------|---------|--------|-------|---------|
| `all` | | normal | normal | disabled | disabled | Whole available content. |
| `output` | | disabled | disabled | normal | output_only | Whole composed output. |
| `content` | | disabled | include_only | disabled | advanced | Content inside the selected unit. |
| `heading_title` | `title` | disabled | include_only | advanced | advanced | Section heading title. |
| `section` | `sections` | normal | normal | normal | normal | Heading-defined section at any level. |
| `heading` | `headings` | normal | normal | normal | normal | Heading node at any level. |
| `paragraph` | `p` | normal | normal | normal | normal | Paragraph node. |
| `link` | `a` | normal | normal | normal | normal | Link node. |
| `image` | `img` | normal | normal | normal | normal | Image node. |
| `list` | | normal | normal | normal | normal | Any list node. |
| `unordered_list` | `ul` | normal | normal | normal | normal | Bullet list. |
| `ordered_list` | `ol` | normal | normal | normal | normal | Numbered list. |
| `list_item` | `li` | normal | normal | normal | normal | List item. |
| `blockquote` | | normal | normal | normal | normal | Blockquote. |
| `table` | | normal | normal | normal | normal | Whole table. |
| `table_head` | `thead` | advanced | advanced | advanced | advanced | Table header group. |
| `table_body` | `tbody` | advanced | advanced | advanced | advanced | Table body group. |
| `table_row` | `tr` | advanced | advanced | advanced | advanced | Table row. |
| `table_header` | `th` | advanced | advanced | advanced | advanced | Header cell. |
| `table_cell` | `td` | advanced | advanced | advanced | advanced | Table cell. |
| `code_block` | | normal | normal | normal | normal | Fenced or block code. |
| `inline_code` | | normal | normal | normal | normal | Inline code span. |
| `data_block` | | normal | normal | advanced | advanced | Structured YAML/JSON block. |
| `data_path` | | disabled | include_only | disabled | advanced | Structured data path extraction. |
| `data_record` | | disabled | disabled | advanced | output_only | Derived structured data record. |
| `data_value` | | disabled | disabled | advanced | output_only | Derived structured data value. |
| `mermaid` | | normal | normal | normal | normal | Mermaid diagram block. |
| `math_block` | | normal | normal | normal | normal | Display math block. |
| `inline_math` | | normal | normal | normal | normal | Inline math span. |
| `comment` | | normal | normal | normal | normal | Comment node. |
| `raw_html` | | adapter_policy | adapter_policy | adapter_policy | adapter_policy | Raw HTML node. |
| `heading_1_section` | `h1_section` | normal | normal | normal | normal | H1 section. |
| `heading_1` | `h1` | normal | normal | normal | normal | H1 heading node. |
| `heading_2_section` | `h2_section` | normal | normal | normal | normal | H2 section. |
| `heading_2` | `h2` | normal | normal | normal | normal | H2 heading node. |
| `heading_3_section` | `h3_section` | normal | normal | normal | normal | H3 section. |
| `heading_3` | `h3` | normal | normal | normal | normal | H3 heading node. |
| `heading_4_section` | `h4_section` | normal | normal | normal | normal | H4 section. |
| `heading_4` | `h4` | normal | normal | normal | normal | H4 heading node. |
| `heading_5_section` | `h5_section` | normal | normal | normal | normal | H5 section. |
| `heading_5` | `h5` | normal | normal | normal | normal | H5 heading node. |
| `heading_6_section` | `h6_section` | normal | normal | normal | normal | H6 section. |
| `heading_6` | `h6` | normal | normal | normal | normal | H6 heading node. |

## 4. Section And Heading Tokens

Use section tokens when you want a heading and its body.

```ruby
{ "select" => "heading_2_section where title:equals(\"Install\")" }
```

Use heading tokens when you only want the heading node.

```ruby
{ "select" => "heading_2 where text:contains(\"Install\")" }
```

Generic section and heading tokens are useful when the exact heading level does not matter:

```ruby
{ "select" => "section where title:contains(\"API\")" }
{ "scope" => "heading" }
```

## 5. Include-Only Tokens

`content`, `heading_title`, and `data_path` are include-oriented tokens.

```ruby
{
  "select" => "heading_2_section[first:1]",
  "include" => "heading_title, paragraph[first:1]"
}
```

`content` keeps the body content inside the selected unit:

```ruby
{
  "select" => "heading_2_section where title:equals(\"Intro\")",
  "include" => "content"
}
```

`data_path(...)` extracts values from selected structured data blocks:

```ruby
{
  "select" => "data_block where format:equals(\"yaml\")",
  "include" => "data_path(\"metadata.title\")"
}
```

## 6. Structured Data Tokens

`data_block` is the normal token for selecting YAML or JSON blocks.

```ruby
{ "select" => "data_block where format:equals(\"json\")" }
```

`data_record` and `data_value` are derived node types produced by `data_path(...)`.

In standalone Markdown output, extracted data is serialized back to Markdown text, and later target/scope matching reparses that Markdown. Treat `data_record` and `data_value` as structured-output metadata unless a host adapter preserves them as matchable buffer nodes.

## 7. Table Tokens

`table` is the practical token for most table work.

```ruby
{ "select" => "table[first:1]" }
```

Table substructure tokens are available as advanced tokens:

```ruby
{ "select" => "table_row[position:2]" }
{ "include" => "table_cell" }
```

Validate table substructure plans carefully because Markdown table parsing can depend on the source shape.

## 8. Policy-Gated Tokens

`raw_html` requires host policy.

```ruby
{ "select" => "raw_html" }
```

Do not expose `raw_html` as an ordinary public control unless the host explicitly enables adapter-policy tokens and accepts the security boundary.

## 9. Common Recipes

| Need | Token syntax |
|------|--------------|
| First H2 section | `heading_2_section[first:1]` |
| H2 section by title | `heading_2_section where title:equals("API")` |
| Paragraphs containing text | `paragraph where text:contains("warning")` |
| First Ruby code block | `code_block[first:1] where language:equals("ruby")` |
| Any image | `image` |
| List items two and three | `list_item[position:2,3]` |
| Structured data block | `data_block where format:equals("yaml")` |
| Whole table | `table` |
| All headings | `heading` |

## 10. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Using `heading_2` when you need the section body. | Use `heading_2_section`. |
| Using `heading_title` as a top-level `select`. | Select a section, then include `heading_title`. |
| Using `data_path` outside `include`. | Select `data_block`, then use `include: "data_path(...)"`. |
| Treating `data_value` as a normal post-compose selector. | Target serialized Markdown text or use a host that preserves structured nodes. |
| Offering `raw_html` in a public UI without policy. | Gate it behind explicit host policy. |
