---
title: Markdown Composer Ruby Plans Example
type: examples
status: current
updated: 2026-06-07
description: Example for authoring Markdown Composer plans with Ruby DSL and structured hashes.
---

# Markdown Composer Ruby Plans Example

### References

| What | Where |
|------|-------|
| Plan schema | [../reference/md_composer_reference_plan_schema.md](../reference/md_composer_reference_plan_schema.md) |
| API reference | [../reference/md_composer_reference_api.md](../reference/md_composer_reference_api.md) |

---

## 1. Block DSL

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

plan = MarkdownComposer.plan do
  from :current
  select 'heading_2_section where title:equals("Overview")'
  include "all"
  set
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

Use the DSL for hand-authored Ruby code and tests.

## 2. Structured Hash

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

config = {
  "compose" => [
    {
      "source" => "current",
      "select" => 'heading_2_section where title:equals("Overview")',
      "include" => "all",
      "action" => "set"
    }
  ]
}

result = MarkdownComposer.compose(sources: sources, config: config)
```

Use structured hashes for storage, APIs, GUI builders, YAML, JSON, and row import/export.

For source-list syntax, see [Source Ruby DSL](./md_composer_source_ruby_dsl.md). Runnable versions: [../../examples/basic_compose.rb](../../examples/basic_compose.rb) and [../../examples/source_list_dsl.rb](../../examples/source_list_dsl.rb).
