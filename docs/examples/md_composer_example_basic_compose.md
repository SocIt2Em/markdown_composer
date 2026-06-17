---
title: Markdown Composer Basic Compose Example
type: examples
status: current
updated: 2026-06-07
description: Basic example for selecting one section from a Markdown source.
---

# Markdown Composer Basic Compose Example

### References

| What | Where |
|------|-------|
| Compose anatomy | [../compose/md_composer_compose_anatomy.md](../compose/md_composer_compose_anatomy.md) |
| Select | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |

---

## 1. Goal

Select the `Overview` section from the shared current fixture and make it the whole output.

## 2. Input

Use [../../examples/fixtures/current.md](../../examples/fixtures/current.md).

## 3. Config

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

## 4. Expected Output

```markdown
## Overview

This overview section is the normal starting point for Markdown Composer examples.
```

## 5. Why It Works

`heading_2_section` selects the heading and body. `where title:equals("Overview")` filters to the desired section. `set` replaces the buffer with that selected content.

Runnable version: [../../examples/basic_compose.rb](../../examples/basic_compose.rb).
