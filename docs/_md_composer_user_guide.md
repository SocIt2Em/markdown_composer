---
title: Markdown Composer User Guide
type: user_guide
status: current
updated: 2026-06-01
description: Public user guide for learning Markdown Composer by task.
---

# Markdown Composer User Guide

### References

| What | Where |
|------|-------|
| Getting started | [./_md_composer_getting_started.md](./_md_composer_getting_started.md) |
| Compose docs | [./compose/md_composer_compose_anatomy.md](./compose/md_composer_compose_anatomy.md) |
| Transform docs | [./transform/md_composer_transform_anatomy.md](./transform/md_composer_transform_anatomy.md) |
| Unit tokens | [./reference/md_composer_unit_tokens.md](./reference/md_composer_unit_tokens.md) |
| Take modifiers | [./reference/md_composer_take.md](./reference/md_composer_take.md) |
| Where conditions | [./reference/md_composer_where.md](./reference/md_composer_where.md) |
| Examples | [./examples/md_composer_examples_readme.md](./examples/md_composer_examples_readme.md) |

---

## 1. Learning Path

1. Start with [Getting started](./_md_composer_getting_started.md).
2. Learn [compose anatomy](./compose/md_composer_compose_anatomy.md).
3. Learn [selection](./compose/md_composer_compose_select.md), then the shared [unit tokens](./reference/md_composer_unit_tokens.md), [take modifiers](./reference/md_composer_take.md), and [where conditions](./reference/md_composer_where.md).
4. Learn [actions](./compose/md_composer_compose_actions.md) and [targets](./compose/md_composer_compose_targets.md).
5. Learn [transform anatomy](./transform/md_composer_transform_anatomy.md) and [options](./transform/md_composer_transform_options.md).
6. Copy a task from [examples](./examples/md_composer_examples_readme.md).

## 2. Common Tasks

| Task | Read |
|------|------|
| Pull one section from a document | [Basic compose](./examples/md_composer_example_basic_compose.md) |
| Build output from several rows | [Multi-row compose](./examples/md_composer_example_multi_row_compose.md) |
| Rewrite selected content while composing | [Modify](./examples/md_composer_example_modify.md) |
| Remove or transform content already in the buffer | [Buffer target actions](./examples/md_composer_example_buffer_target_actions.md) |
| Extract YAML/JSON values | [Structured data](./examples/md_composer_example_structured_data.md) |
| Use Ruby plans | [Ruby plans](./examples/md_composer_example_ruby_plans.md) |

## 3. Rules Of Thumb

| Rule | Why it helps |
|------|--------------|
| Build the buffer first, then transform it. | This keeps compose and transform concerns separate. |
| Prefer `heading_2_section` over `heading_2` when you want a heading and its body. | Heading tokens select only the heading node. Section tokens select the heading and content until the next same-or-higher heading. |
| Use `include` to narrow selected content. | `select` chooses units; `include` chooses what to keep from those units. |
| Use `modify` for selected-source transformations. | It is a compose action that transforms a temporary fragment before placing it. |
| Use `transform_buffer_target` for existing buffer content. | It transforms content already in the buffer by target. |

## 4. When You Get Stuck

Run validation and inspect diagnostics before guessing:

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
pp validation[:errors]
pp validation[:diagnostics]
```

Most authoring mistakes are field-specific: unknown selector, invalid target, missing transform option, or policy-gated feature.
