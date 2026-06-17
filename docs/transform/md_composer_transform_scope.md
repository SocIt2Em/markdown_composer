---
title: Markdown Composer Transform Scope
type: guide
status: current
updated: 2026-06-01
description: Public guide to transform scope syntax and behavior.
---

# Markdown Composer Transform Scope

### References

| What | Where |
|------|-------|
| Transform anatomy | [./md_composer_transform_anatomy.md](./md_composer_transform_anatomy.md) |
| Compose targets | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |
| Select syntax | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Unit tokens | [../reference/md_composer_unit_tokens.md](../reference/md_composer_unit_tokens.md) |
| Take modifiers | [../reference/md_composer_take.md](../reference/md_composer_take.md) |
| Where conditions | [../reference/md_composer_where.md](../reference/md_composer_where.md) |

---

## 1. Purpose

`scope` chooses which units in the composed buffer a transform should affect.

```ruby
{ "scope" => "heading_2_section[first:1]", "transform" => "replace_text", "mode" => "literal", "options" => "from:Draft; to:Final" }
```

If omitted, scope defaults to `output`.

## 2. Syntax Anatomy

Scope reuses selector syntax:

```text
scope = output | scope_selector

scope_selector = unit_token [take] [where condition]
```

For every scope-capable token and alias, see [Unit Tokens](../reference/md_composer_unit_tokens.md).
For shared scope-selector take syntax, see [Take Modifiers](../reference/md_composer_take.md).
For shared scope-selector `where` syntax, see [Where Conditions](../reference/md_composer_where.md).

Scope selector parts:

| Part | Example | Meaning |
|------|---------|---------|
| `output` | `output` | The whole composed buffer or row fragment. |
| `unit_token` | `heading_2_section`, `paragraph`, `link` | A unit matched inside the current transform input. |
| `[take]` | `[first:1]`, `[position:2]` | Optional positional narrowing. |
| `where condition` | `where text:contains("Draft")` | Optional filtering. |

Examples:

| Goal | Scope |
|------|-------|
| Whole composed output | `output` |
| First H2 section in buffer | `heading_2_section[first:1]` |
| Paragraphs with text | `paragraph where text:contains("Draft")` |
| Code blocks | `code_block` |
| Data blocks | `data_block where format:equals("yaml")` |

## 3. Top-Level Scope

Top-level transform scope matches the composed buffer after all compose rows have run. It does not search the original sources.

```ruby
{
  "transform" => [
    { "scope" => "output", "transform" => "replace_text", "mode" => "literal", "options" => "from:Draft; to:Final" }
  ]
}
```

## 4. Row-Level Scope

For `modify`, omitted nested scope means the temporary fragment output.

For `transform_buffer_target`, omitted nested scope means the action `target`. An explicit nested scope overrides the action target.

## 5. Data Record And Data Value Scope

Capabilities mark `data_record` and `data_value` as output-only scopes. In the standalone Markdown buffer, they are transient derived nodes produced by `data_path(...)` and then serialized back to Markdown. Do not rely on `scope: "data_record"` or `scope: "data_value"` after ordinary composition unless a host adapter preserves structured nodes.

Use `data_block` scope for source-like structured blocks, or target the serialized Markdown text after extraction.

## 6. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Expecting scope to search source documents. | Scope searches the composed buffer or row fragment. |
| Omitting scope without understanding defaults. | Top-level transforms default to `output`; row-level defaults depend on action. |
| Using `data_value` as a reliable standalone scope. | Treat it as transient structured-output metadata unless preserved by a host. |
