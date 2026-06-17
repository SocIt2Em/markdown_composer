---
title: Markdown Composer Compose Buffer
type: guide
status: current
updated: 2026-06-01
description: Public guide to the Markdown Composer composition buffer and buffer-oriented actions.
---

# Markdown Composer Compose Buffer

### References

| What | Where |
|------|-------|
| Compose anatomy | [./md_composer_compose_anatomy.md](./md_composer_compose_anatomy.md) |
| Actions | [./md_composer_compose_actions.md](./md_composer_compose_actions.md) |
| Targets | [./md_composer_compose_targets.md](./md_composer_compose_targets.md) |

---

## 1. Purpose

The buffer is the Markdown document being built. Compose rows write to it; target matching reads from it.

```text
row 1 -> buffer
row 2 -> buffer
row 3 -> buffer
transforms -> final output
```

## 2. Buffer Lifecycle

| Moment | What happens |
|--------|--------------|
| Before rows | Buffer starts empty, unless the caller passes an initial buffer. |
| `set` | Replaces buffer with selected content. |
| `append` / `prepend` | Adds content to buffer. |
| Targeted actions | Match target selectors against current buffer. |
| Top-level transforms | Run after all compose rows. |

If a plan has no compose rows and there is one current source, the source content can be used as initial output.

## 3. Reading From The Buffer

Use `source: "buffer"` when selection should run against composed output.

```ruby
{
  "source" => "buffer",
  "select" => "heading_2_section where title:contains(\"Draft\")",
  "include" => "all",
  "action" => "modify",
  "target" => "in_place",
  "transforms" => [
    { "transform" => "replace_text", "mode" => "literal", "options" => "from:Draft; to:Final" }
  ]
}
```

## 4. Buffer-Target Actions

These actions operate on existing buffer content:

| Action | Uses selected source content? | Main address |
|--------|-------------------------------|--------------|
| `remove_buffer_target` | no | `target` |
| `transform_buffer_target` | no | `target` |
| `modify` with `target: in_place` | yes, from buffer selection | `select` plus `target: in_place` |

## 5. Stages For Debugging

When supported by caller options, stages can show how the buffer changes after each row.

```ruby
result = MarkdownComposer.compose(sources: sources, config: config, options: { stages: true })
pp result.stages
```

Use stages when a multi-row plan is hard to reason about.

