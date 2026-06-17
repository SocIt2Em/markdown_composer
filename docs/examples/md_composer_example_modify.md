---
title: Markdown Composer Modify Example
type: examples
status: current
updated: 2026-06-07
description: Example for using the modify action to transform selected source content while composing.
---

# Markdown Composer Modify Example

### References

| What | Where |
|------|-------|
| Actions | [../compose/md_composer_compose_actions.md](../compose/md_composer_compose_actions.md) |
| Transform anatomy | [../transform/md_composer_transform_anatomy.md](../transform/md_composer_transform_anatomy.md) |

---

## 1. Goal

Select a section from the shared current fixture, transform selected content while composing, and append the transformed fragment.

## 2. Config

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

plan = MarkdownComposer.plan do
  from :current
  select 'heading_2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  set

  from :current
  select 'heading_3_section where title:equals("Dashboard")'
  include "all"
  modify "end", transforms: [
    {
      "scope" => "heading_3, paragraph",
      "transform" => "replace_text",
      "mode" => "literal",
      "options" => {
        "from" => "Dashboard",
        "to" => "Dashboard Snapshot"
      }
    }
  ]
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

## 3. Expected Output

```markdown
## Feature Matrix

The table below is intended for table selection and table-row experiments.

### Dashboard Snapshot

Dashboard Snapshot cards should keep this heading and paragraph when selected.
```

## 4. Why It Works

`modify` creates a temporary fragment from selected source content, runs nested transforms against that fragment, then places the transformed fragment at the target.

## 5. Variation: In Place

To rewrite existing buffer content inline, use a later row with `source: "buffer"` and `target: "in_place"`.

Runnable versions: [../../examples/advanced_composer.rb](../../examples/advanced_composer.rb) and [../../examples/complex_composer.rb](../../examples/complex_composer.rb).
