---
title: Markdown Composer Multi-Row Compose Example
type: examples
status: current
updated: 2026-06-07
description: Example for building output from multiple compose rows.
---

# Markdown Composer Multi-Row Compose Example

### References

| What | Where |
|------|-------|
| Compose anatomy | [../compose/md_composer_compose_anatomy.md](../compose/md_composer_compose_anatomy.md) |
| Buffer | [../compose/md_composer_compose_buffer.md](../compose/md_composer_compose_buffer.md) |

---

## 1. Goal

Build a new document from multiple sections in the shared current fixture and remove draft-only content from the buffer.

## 2. Config

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
end

plan = MarkdownComposer.plan do
  from :current
  select 'heading_2_section where title:equals("Overview")'
  include "all"
  set

  from :current
  select 'heading_2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  append

  from :buffer
  select 'paragraph where text:contains("draft")'
  remove_buffer_target
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

## 3. Expected Output

```markdown
## Overview

This overview section is the normal starting point for Markdown Composer examples.

## Feature Matrix

The table below is intended for table selection and table-row experiments.
```

## 4. Why It Works

The first row creates the buffer. The second appends another section. The third uses `source: "buffer"` and a target selector to remove the draft paragraph from composed output.

Runnable versions: [../../examples/source_list_dsl.rb](../../examples/source_list_dsl.rb) and [../../examples/standard_sources_buffer.rb](../../examples/standard_sources_buffer.rb).
