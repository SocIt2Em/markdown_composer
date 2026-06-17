---
title: Markdown Composer Compose Anatomy
type: guide
status: current
updated: 2026-06-01
description: Public anatomy guide for Markdown Composer compose rows.
---

# Markdown Composer Compose Anatomy

### References

| What | Where |
|------|-------|
| Sources | [./md_composer_compose_sources.md](./md_composer_compose_sources.md) |
| Select | [./md_composer_compose_select.md](./md_composer_compose_select.md) |
| Include | [./md_composer_compose_include.md](./md_composer_compose_include.md) |
| Actions | [./md_composer_compose_actions.md](./md_composer_compose_actions.md) |
| Targets | [./md_composer_compose_targets.md](./md_composer_compose_targets.md) |
| Buffer | [./md_composer_compose_buffer.md](./md_composer_compose_buffer.md) |

---

## 1. Row Shape

A compose row builds or edits the output buffer.

```text
Source -> Select -> Include -> Action -> Target
```

Read it as a sentence:

```text
From Source, select matching units, include the parts you want, then perform Action at Target.
```

Example:

```ruby
{
  "source" => "current",
  "select" => "heading_2_section where title:equals(\"API\")",
  "include" => "all",
  "action" => "set"
}
```

This means: from the current source, find the H2 section titled `API`, keep the whole section, and set the buffer to that content.

## 2. Field Responsibilities

| Field | Responsibility | Common mistake |
|-------|----------------|----------------|
| `source` | Chooses where the row reads from. | Using `buffer` before anything has created buffer content. |
| `select` | Chooses source units. | Selecting a heading node when you meant a whole section. |
| `include` | Chooses what to keep from each selected unit. | Expecting `include` to select across the whole document. It runs inside each selected unit. |
| `action` | Chooses how selected content changes the buffer. | Treating `take` as an action. Take belongs in `select` or `include`. |
| `target` | Chooses where in the buffer the action applies. | Using `start` or `end` with buffer-target actions that require selector targets. |

## 3. Minimal Row

If you omit fields, the plan normalizes to defaults:

| Field | Default |
|-------|---------|
| `source` | `current` |
| `select` | `all` |
| `include` | `all` |
| `action` | `set` |
| `target` | action-specific default |

Minimal config:

```ruby
config = {
  "compose" => [
    { "select" => "heading_2_section[first:1]" }
  ]
}
```

Because `action` defaults to `set`, this sets the buffer to the first H2 section.

## 4. Multi-Row Composition

Rows run in order. Later rows can use earlier buffer content.

```ruby
config = {
  "compose" => [
    { "select" => "heading_2_section where title:equals(\"Intro\")", "action" => "set" },
    { "select" => "heading_2_section where title:equals(\"API\")", "action" => "append" },
    {
      "source" => "buffer",
      "select" => "all",
      "action" => "remove_buffer_target",
      "target" => "paragraph where text:contains(\"draft\")"
    }
  ]
}
```

The first row creates the buffer, the second row appends to it, and the third row removes matching content from the buffer.

## 5. String And Hash Forms

Most author-facing fields accept compact strings or structured hashes.

```ruby
"select" => "heading_2_section[first:1] where title:contains(\"Intro\")"
```

Equivalent structured shape:

```ruby
"select" => {
  "type" => "heading_2_section",
  "take" => { "first" => 1 },
  "where" => { "field" => "title", "predicate" => "contains", "value" => "Intro" }
}
```

Use strings for hand-written docs, spreadsheets, and examples. Use hashes for GUI builders, stored presets, and generated plans.

## 6. Action Families

| Family | Actions | Reads selected source content? |
|--------|---------|--------------------------------|
| Buffer creation | `set` | yes |
| Buffer insertion | `append`, `prepend`, `insert_before`, `insert_after`, `insert_between` | yes |
| Buffer replacement | `replace` | yes |
| Buffer relocation | `copy`, `move` | `copy` yes; `move` should use buffer selection |
| Fragment transformation | `modify` | yes |
| Existing-buffer mutation | `remove_buffer_target`, `transform_buffer_target` | no |

`modify` is powerful because it lets one compose row select a source fragment, run nested transforms against that fragment, and place the result in the buffer.

## 7. Validation And Diagnostics

Run validation before saving a plan:

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
```

Common compose diagnostics:

| Diagnostic | Meaning |
|------------|---------|
| `source.missing` | The selected source cannot be resolved. |
| `selection.empty` | The selector matched no content. |
| `action.target_required` | The action needs a target. |
| `target.selector_required` | A buffer-target action needs a selector target. |
| `target.in_place_source_invalid` | `in_place` requires original `source: "buffer"`. |

