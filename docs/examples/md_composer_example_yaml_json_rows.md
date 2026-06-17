---
title: Markdown Composer YAML JSON Rows Example
type: examples
status: current
updated: 2026-06-07
description: Example for YAML, JSON, and row import/export with Markdown Composer.
---

# Markdown Composer YAML JSON Rows Example

### References

| What | Where |
|------|-------|
| Plan schema | [../reference/md_composer_reference_plan_schema.md](../reference/md_composer_reference_plan_schema.md) |
| Diagnostics | [../reference/md_composer_reference_diagnostics.md](../reference/md_composer_reference_diagnostics.md) |

---

## 1. YAML Config

```yaml
output: markdown
compose:
  - source: current
    select: heading_2_section where title:equals("Overview")
    include: all
    action: set
```

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

config = MarkdownComposer.parse_yaml(yaml_string)
result = MarkdownComposer.compose(sources: sources, config: config)
```

## 2. JSON Config

```ruby
json = MarkdownComposer.to_json(config)
config = MarkdownComposer.parse_json(json)
```

## 3. Rows

```ruby
rows = MarkdownComposer.to_rows(MarkdownComposer::Plan.new(config))
plan = MarkdownComposer.parse_rows(rows)
```

Rows are useful for table-like UIs and import/export workflows.

Runnable version: [../../examples/yaml_plan.rb](../../examples/yaml_plan.rb). YAML file: [../../examples/plans/basic.yml](../../examples/plans/basic.yml).
