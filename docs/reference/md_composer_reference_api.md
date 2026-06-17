---
title: Markdown Composer API Reference
type: contract
status: current
updated: 2026-06-01
description: Public API reference for Markdown Composer facade methods and result objects.
---

# Markdown Composer API Reference

### References

| What | Where |
|------|-------|
| Plan schema | [./md_composer_reference_plan_schema.md](./md_composer_reference_plan_schema.md) |
| Diagnostics | [./md_composer_reference_diagnostics.md](./md_composer_reference_diagnostics.md) |
| Capabilities | [./md_composer_reference_capabilities.md](./md_composer_reference_capabilities.md) |

---

## 1. Main Methods

| Method | Purpose |
|--------|---------|
| `MarkdownComposer.compose(sources:, config: nil, plan: nil, options: {})` | Execute a plan and return a `Result`. |
| `MarkdownComposer.validate(config:, sources: [], options: {})` | Validate a config or plan without composing output. |
| `MarkdownComposer.normalise(config_or_rows)` | Return canonical plan hash. Alias: `normalize`. |
| `MarkdownComposer.capabilities(options: {})` | Return JSON-compatible UI/metadata contract. |
| `MarkdownComposer.plan { ... }` | Build a plan with the Ruby DSL. |
| `MarkdownComposer.parse_yaml(string)` | Parse YAML into a `Plan`. |
| `MarkdownComposer.parse_json(string)` | Parse JSON into a `Plan`. |
| `MarkdownComposer.to_yaml(plan)` | Export a plan to YAML. |
| `MarkdownComposer.to_json(plan, pretty: true)` | Export a plan to JSON. |
| `MarkdownComposer.parse_rows(rows)` | Build a plan from row hashes. |
| `MarkdownComposer.to_rows(plan)` | Export compose rows from a plan. |

## 2. Compose Result

`compose` returns a `MarkdownComposer::Result`.

| Attribute | Meaning |
|-----------|---------|
| `success?` | True when there are no errors. |
| `markdown` | Markdown output. |
| `html` | HTML output when `output` is `html`; otherwise nil. |
| `diagnostics` | Non-error diagnostics. |
| `errors` | Error diagnostics. |
| `stages` | Optional stage snapshots when enabled. |
| `to_h` | Serializable result hash. |

## 3. Sources

Sources are hashes or source-like objects with content:

```ruby
{ "key" => "current", "type" => "current", "markdown" => "# Title\n" }
```

HTML sources are supported as best-effort/lossy input.

## 4. Validation Result

`validate` returns a hash:

| Key | Meaning |
|-----|---------|
| `:valid` | False when any errors are present. |
| `:plan` | Normalized plan hash. |
| `:diagnostics` | All diagnostics as JSON-compatible hashes. |
| `:errors` | Error diagnostics only. |

