---
title: Markdown Composer Plan Schema Reference
type: contract
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer plan shape and row schemas.
---

# Markdown Composer Plan Schema Reference

### References

| What | Where |
|------|-------|
| API reference | [./md_composer_reference_api.md](./md_composer_reference_api.md) |
| Compose anatomy | [../compose/md_composer_compose_anatomy.md](../compose/md_composer_compose_anatomy.md) |
| Transform anatomy | [../transform/md_composer_transform_anatomy.md](../transform/md_composer_transform_anatomy.md) |

---

## 1. Top-Level Shape

```ruby
{
  "version" => 1,
  "output" => "markdown",
  "compose" => [ ... ],
  "transform" => [ ... ]
}
```

| Key | Required | Default |
|-----|----------|---------|
| `version` | no | `1` |
| `output` | no | `markdown` |
| `compose` | no | empty |
| `transform` | no | empty |

## 2. Compose Row Shape

```ruby
{
  "source" => "current",
  "select" => "heading_2_section[first:1]",
  "include" => "all",
  "action" => "set",
  "target" => "end",
  "transforms" => []
}
```

`transforms` is used by `modify` and `transform_buffer_target`.

## 3. Transform Row Shape

```ruby
{
  "scope" => "output",
  "transform" => "replace_text",
  "mode" => "literal",
  "options" => { "from" => "Draft", "to" => "Final" }
}
```

## 4. Import And Export

| Need | API |
|------|-----|
| YAML to plan | `MarkdownComposer.parse_yaml(yaml)` |
| JSON to plan | `MarkdownComposer.parse_json(json)` |
| Plan to YAML | `MarkdownComposer.to_yaml(plan)` |
| Plan to JSON | `MarkdownComposer.to_json(plan)` |
| Rows to plan | `MarkdownComposer.parse_rows(rows)` |
| Plan to rows | `MarkdownComposer.to_rows(plan)` |

