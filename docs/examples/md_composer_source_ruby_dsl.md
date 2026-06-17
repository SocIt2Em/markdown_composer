---
title: Markdown Composer Source Ruby DSL Example
type: examples
status: current
updated: 2026-06-07
description: Example for defining Markdown Composer runtime sources with the Ruby source_list DSL.
---

# Markdown Composer Source Ruby DSL Example

### References

| What | Where |
|------|-------|
| Source guide | [../compose/md_composer_compose_sources.md](../compose/md_composer_compose_sources.md) |
| Fixture map | [./md_composer_example_fixtures.md](./md_composer_example_fixtures.md) |
| Runnable examples | [./md_composer_runnable_examples.md](./md_composer_runnable_examples.md) |

---

## 1. Goal

Define readable runtime sources in Ruby without hand-writing array-of-hash source records.

## 2. Source List DSL

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
  explicit :guide, File.read("examples/fixtures/guide.md")
  explicit :faq, File.read("examples/fixtures/faq.md")
  inherited :site_intro, File.read("examples/fixtures/site_intro.md")
end
```

This returns the same source shape accepted by `MarkdownComposer.compose`.

## 3. Use The Sources In A Plan

```ruby
plan = MarkdownComposer.plan do
  from :current
  select 'h2_section where title:equals("Overview")'
  include "all"
  set

  from({ type: "explicit", key: "guide" })
  select 'h2_section where title:equals("Validate")'
  include "all"
  append

  from({ type: "inherited", key: "site_intro" })
  select 'h2_section where title:equals("Welcome")'
  include "heading_title"
  include "paragraph[first:1]"
  prepend
end

result = MarkdownComposer.compose(sources: sources, plan: plan)
```

## 4. Key Matching

The key in a source definition is the key used by the plan:

| Source definition | Plan reference |
|-------------------|----------------|
| `explicit :guide, ...` | `from({ type: "explicit", key: "guide" })` |
| `explicit :faq, ...` | `from({ type: "explicit", key: "faq" })` |
| `inherited :site_intro, ...` | `from({ type: "inherited", key: "site_intro" })` |

`current` defaults to key `"current"`. If a plan has more than one current source, use keyed source references instead of ambiguous `from :current`.

## 5. What Does Not Go In `source_list`

`previous`, `buffer`, and `inline` are plan-row source references, not runtime source records:

```ruby
from :previous
from :buffer
from({ type: "inline", markdown: "## Note\n\nInline body." })
```

Runnable examples using this pattern:

- [../../examples/source_list_dsl.rb](../../examples/source_list_dsl.rb)
- [../../examples/advanced_composer.rb](../../examples/advanced_composer.rb)
- [../../examples/complex_composer.rb](../../examples/complex_composer.rb)
