---
title: Markdown Composer Where Conditions
type: reference
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer where syntax, fields, predicates, groups, and shared selector usage.
---

# Markdown Composer Where Conditions

### References

| What | Where |
|------|-------|
| Unit tokens | [./md_composer_unit_tokens.md](./md_composer_unit_tokens.md) |
| Take modifiers | [./md_composer_take.md](./md_composer_take.md) |
| Select syntax | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Include syntax | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |
| Target syntax | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |
| Transform scope | [../transform/md_composer_transform_scope.md](../transform/md_composer_transform_scope.md) |
| Diagnostics | [./md_composer_reference_diagnostics.md](./md_composer_reference_diagnostics.md) |

---

## 1. Purpose

`where` filters matched units by field predicates.

```ruby
{ "select" => "heading_2_section where title:contains(\"API\")" }
```

`where` is shared selector syntax. You can use it anywhere a selector-like field accepts it:

| Field | Example |
|-------|---------|
| Compose `select` | `heading_2_section where title:equals("Install")` |
| Compose `include` | `paragraph where text:contains("warning")` |
| Compose `target` | `paragraph where text:contains("TODO")` |
| Transform `scope` | `code_block where language:equals("ruby")` |

## 2. Syntax Anatomy

Write a `where` condition after the unit token and bracketed take modifier.

```text
selector = unit_token [take] where condition

condition = field:predicate(value)
          | field:exists
          | field:equals(value)
          | field:value
          | group(condition; condition; ...)

group = all | any | none | not | xor
```

For selector-level take syntax, see [Take Modifiers](./md_composer_take.md).

Common compact forms:

```text
title:contains("API")
text:equals("Draft")
links:exists
empty:false
position:range(2..4)
any(title:contains("API"); title:contains("CLI"))
not(empty:true)
```

Syntax order and execution order are slightly different:

| Step | Meaning |
|------|---------|
| Write order | `unit_token[take] where condition` |
| Match order | Match unit token, filter with `where`, then apply take to the filtered results. |

## 3. Fields

| Field | Predicates | Use for |
|-------|------------|---------|
| `title` | `contains`, `starts_with`, `ends_with`, `equals`, `matches` | Heading or section titles. |
| `text` | `contains`, `starts_with`, `ends_with`, `equals`, `matches` | Visible text content. |
| `source_text` | `contains`, `starts_with`, `ends_with`, `equals`, `matches` | Retained source representation. |
| `position` | `equals`, `range` | 1-based position among matched units. |
| `language` | `equals` | Fenced code language. |
| `diagram_type` | `equals` | Normalized Mermaid diagram type. |
| `format` | `equals` | Structured data format, such as YAML or JSON. |
| `location` | `equals` | Structured data location metadata. |
| `links` | `exists` | Units containing links. |
| `images` | `exists` | Units containing images. |
| `code` | `exists` | Units containing code. |
| `numbers` | `exists` | Text containing digits. |
| `empty` | `equals` | Empty or non-empty units. |
| `length` | `min`, `max`, `range` | Character length. |
| `word_count` | `min`, `max`, `range` | Word count. |
| `child` | `exists` | Sections with nested child sections. |

Capability metadata currently exposes some where fields and groups with `enabled: false` even though the condition map documents usable predicates. GUI builders should consult `capabilities["where"]["condition_map"]` as the practical field-to-predicate map.

## 4. Predicates

| Predicate | Value | Example |
|-----------|-------|---------|
| `contains` | text | `text:contains("warning")` |
| `starts_with` | text | `title:starts_with("API")` |
| `ends_with` | text | `title:ends_with("Reference")` |
| `equals` | scalar | `language:equals("ruby")` |
| `range` | range | `position:range(2..4)` |
| `exists` | none | `links:exists` |
| `min` | number | `word_count:min(20)` |
| `max` | number | `length:max(280)` |
| `matches` | regex | `text:matches("^TODO")` |

`matches` is advanced regex matching. Validate regex conditions before exposing them in a public authoring UI.

## 5. Groups

Groups combine conditions. Child conditions are separated with top-level semicolons.

Group tokens are `all`, `any`, `none`, `not`, and `xor`.

| Group | Meaning | Example |
|-------|---------|---------|
| `all(...)` | Every child condition must match. | `all(title:contains("API"); links:exists)` |
| `any(...)` | At least one child condition must match. | `any(title:contains("API"); title:contains("CLI"))` |
| `none(...)` | No child condition may match. | `none(text:contains("Deprecated"); links:exists)` |
| `not(...)` | Negates one condition or group. | `not(empty:true)` |
| `xor(...)` | Exactly one child condition must match. | `xor(links:exists; images:exists)` |

Use semicolons inside groups, not commas:

```text
any(title:contains("API"); title:contains("CLI"))
```

## 6. Field-Take

Text fields can apply bracketed field-take before the predicate compares values.

```text
source_text[first:1]:contains("::-")
title[first:2]:contains("API")
```

Field-take is supported for:

| Field | Example |
|-------|---------|
| `title` | `title[first:1]:equals("Install")` |
| `text` | `text[first:5]:contains("Warning")` |
| `source_text` | `source_text[first:1]:contains("::-")` |

Use field-take when you need to test part of a text field rather than the whole field.

## 7. Shared Field Examples

### 7.1. Select

```ruby
{
  "select" => "heading_2_section where title:contains(\"API\")",
  "action" => "set"
}
```

### 7.2. Include

```ruby
{
  "select" => "heading_2_section",
  "include" => "paragraph where text:contains(\"warning\")"
}
```

The include condition runs inside each selected section.

### 7.3. Target

```ruby
{
  "select" => "paragraph where text:contains(\"New note\")",
  "action" => "replace",
  "target" => "paragraph where text:contains(\"Old note\")"
}
```

The target condition matches the current composition buffer.

### 7.4. Transform Scope

```ruby
{
  "scope" => "code_block where language:equals(\"ruby\")",
  "transform" => "replace_text",
  "mode" => "literal",
  "options" => "from:TODO; to:DONE"
}
```

The scope condition matches the composed output or row-level fragment, not the original source document.

## 8. Diagnostics

| Situation | Diagnostic family |
|-----------|-------------------|
| Unknown field | `where.field_unknown` |
| Unknown or unsupported predicate | `where.operator_unknown` |
| Malformed predicate | `where.predicate_malformed` |
| Invalid regex | `where.regex_invalid` |
| Unsupported field-take | `where.field_take_unsupported` |
| Invalid field-take | `where.field_take_invalid` |
| Position zero | `where.position_zero` |

See [Diagnostics](./md_composer_reference_diagnostics.md) for the broader validation model.

## 9. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Treating `where` as select-only syntax. | Use it anywhere selector syntax is accepted: select, include, target, and scope. |
| Writing commas inside groups. | Use semicolons between child conditions. |
| Putting `where` before the unit token. | Use `unit_token[take] where condition`. |
| Expecting target `where` to search the original source. | Target conditions search the current composition buffer. |
| Expecting transform scope `where` to search source documents. | Scope conditions search composed output or a row-level fragment. |
| Using regex without validation. | Validate `matches(...)` expressions and expose them as advanced controls. |
