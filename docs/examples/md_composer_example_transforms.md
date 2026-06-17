---
title: Markdown Composer Transform Example
type: examples
status: current
updated: 2026-06-07
description: Example for top-level transform rows.
---

# Markdown Composer Transform Example

### References

| What | Where |
|------|-------|
| Transform anatomy | [../transform/md_composer_transform_anatomy.md](../transform/md_composer_transform_anatomy.md) |
| Options | [../transform/md_composer_transform_options.md](../transform/md_composer_transform_options.md) |

---

## 1. Goal

Compose selected sections from the shared current fixture, rename a heading, promote heading levels, and insert a generated Summary section.

## 2. Config

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

plan = MarkdownComposer.plan do
  from :current
  select 'h2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  set

  transform "heading_2", "replace_text", "literal", {
    "from" => "Feature Matrix",
    "to" => "Feature Matrix Summary"
  }

  transform "heading", "heading_levels", "promote", {
    "by" => 1
  }

  transform "paragraph[first:1]", "insert_after", "insert", {
    "content" => "\n## Summary\n\nGenerated summary text.",
    "as" => "paragraph"
  }
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

## 3. Expected Output

```markdown
# Feature Matrix Summary

The table below is intended for table selection and table-row experiments.

## Summary

Generated summary text.
```

Runnable versions: [../../examples/standard_composer.rb](../../examples/standard_composer.rb) and [../../examples/complex_composer.rb](../../examples/complex_composer.rb).
