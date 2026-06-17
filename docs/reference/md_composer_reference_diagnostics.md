---
title: Markdown Composer Diagnostics Reference
type: contract
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer diagnostics and validation errors.
---

# Markdown Composer Diagnostics Reference

### References

| What | Where |
|------|-------|
| API reference | [./md_composer_reference_api.md](./md_composer_reference_api.md) |
| Plan schema | [./md_composer_reference_plan_schema.md](./md_composer_reference_plan_schema.md) |

---

## 1. Purpose

Diagnostics explain validation and execution problems. Errors block successful composition; warnings report behavior such as empty selections or empty destructive targets.

## 2. Validation Example

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
validation[:valid]
validation[:errors]
validation[:diagnostics]
```

## 3. Common Codes

| Code | Meaning |
|------|---------|
| `source.missing` | A source reference cannot be resolved. |
| `selection.empty` | A selector matched no content. |
| `take.invalid` | Take syntax or values are invalid. |
| `where.invalid` | Where syntax or predicate usage is invalid. |
| `action.target_required` | Action requires a target. |
| `target.selector_required` | Action requires selector target, not positional target. |
| `target.in_place_source_invalid` | `in_place` requires original `source: "buffer"`. |
| `transform.option_missing` | Required transform option is missing. |
| `transform.option_unknown` | Transform option is not accepted for that mode. |
| `yaml.syntax` / `json.syntax` | Import parse error. |

## 4. Debugging Workflow

1. Validate first.
2. Check diagnostic `path` to find the row and field.
3. Normalize the plan to inspect canonical tokens.
4. Run focused compose examples with small input.

