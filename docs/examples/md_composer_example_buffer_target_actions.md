---
title: Markdown Composer Buffer Target Actions Example
type: examples
status: current
updated: 2026-06-07
description: Example for remove_buffer_target and transform_buffer_target.
---

# Markdown Composer Buffer Target Actions Example

### References

| What | Where |
|------|-------|
| Actions | [../compose/md_composer_compose_actions.md](../compose/md_composer_compose_actions.md) |
| Targets | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |

---

## 1. Goal

Create a buffer from shared fixtures, remove one temporary section, then transform existing buffer headings.

## 2. Config

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
  inherited :site_intro, File.read("examples/fixtures/site_intro.md")
end

plan = MarkdownComposer.plan do
  from :current
  select 'heading_2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  set

  from({ type: "inherited", key: "site_intro" })
  select 'heading_2_section where title:equals("Welcome")'
  include "all"
  append

  from({
    type: "inline",
    markdown: "## Cleanup Marker\n\nRemove this temporary section."
  })
  select "heading_2_section"
  include "all"
  append

  from :buffer
  select 'heading_2_section where title:equals("Cleanup Marker")'
  remove_buffer_target

  transform_buffer_target(
    'heading_2 where title:equals("Welcome")',
    transforms: [
      { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
    ]
  )
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

## 3. Expected Output

```markdown
## Feature Matrix

The table below is intended for table selection and table-row experiments.

### Welcome

This inherited introduction can be prepended to composed output.
```

## 4. Why It Works

`remove_buffer_target` and `transform_buffer_target` use `target` as the meaningful address. The selected source content is not inserted into the buffer by those actions.

Runnable versions: [../../examples/advanced_composer.rb](../../examples/advanced_composer.rb) and [../../examples/complex_composer.rb](../../examples/complex_composer.rb).
