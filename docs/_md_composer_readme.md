---
title: Markdown Composer Readme
type: readme
status: current
updated: 2026-06-01
description: Public overview for the Markdown Composer gem documentation.
---

# Markdown Composer Readme

### References

| What | Where |
|------|-------|
| Getting started | [./_md_composer_getting_started.md](./_md_composer_getting_started.md) |
| Compose anatomy | [./compose/md_composer_compose_anatomy.md](./compose/md_composer_compose_anatomy.md) |
| Transform anatomy | [./transform/md_composer_transform_anatomy.md](./transform/md_composer_transform_anatomy.md) |
| Examples | [./examples/md_composer_examples_readme.md](./examples/md_composer_examples_readme.md) |
| API reference | [./reference/md_composer_reference_api.md](./reference/md_composer_reference_api.md) |
| Unit tokens | [./reference/md_composer_unit_tokens.md](./reference/md_composer_unit_tokens.md) |
| Take modifiers | [./reference/md_composer_take.md](./reference/md_composer_take.md) |
| Where conditions | [./reference/md_composer_where.md](./reference/md_composer_where.md) |

---

## 1. What Markdown Composer Does

Markdown Composer is a headless Ruby gem for selecting, composing, modifying, and transforming Markdown or best-effort HTML content. It is useful when an application needs to build a new Markdown document from one or more sources without hand-writing string slicing logic.

The core model has two row types:

```text
Compose:   Source -> Select -> Include -> Action -> Target
Transform: Scope  -> Transform -> Mode    -> Options
```

Compose rows build a temporary output buffer. Transform rows reshape that buffer after composition.

## 2. Sixty-Second Example

```ruby
require "markdown_composer"

sources = [
  {
    "key" => "current",
    "type" => "current",
    "markdown" => "# Guide\n\n## Intro\n\nKeep this.\n\n## Draft\n\nSkip this.\n"
  }
]

config = {
  "compose" => [
    {
      "source" => "current",
      "select" => "heading_2_section where title:equals(\"Intro\")",
      "include" => "all",
      "action" => "set"
    }
  ],
  "output" => "markdown"
}

result = MarkdownComposer.compose(sources: sources, config: config)
puts result.markdown
```

Expected output:

```markdown
## Intro

Keep this.
```

## 3. Where To Start

| If you want to... | Read |
|-------------------|------|
| Compose your first document | [Getting started](./_md_composer_getting_started.md) |
| Understand compose rows | [Compose anatomy](./compose/md_composer_compose_anatomy.md) |
| Learn each compose field | [Sources](./compose/md_composer_compose_sources.md), [Select](./compose/md_composer_compose_select.md), [Include](./compose/md_composer_compose_include.md), [Actions](./compose/md_composer_compose_actions.md), [Targets](./compose/md_composer_compose_targets.md) |
| Find every unit token | [Unit tokens](./reference/md_composer_unit_tokens.md) |
| Choose first, last, ranges, or positions | [Take modifiers](./reference/md_composer_take.md) |
| Filter selections, includes, targets, or scopes | [Where conditions](./reference/md_composer_where.md) |
| Transform composed output | [Transform anatomy](./transform/md_composer_transform_anatomy.md) |
| Use `modify` | [Modify examples](./examples/md_composer_example_modify.md) |
| Build a GUI | [Capabilities reference](./reference/md_composer_reference_capabilities.md) |
| Validate or debug configs | [Diagnostics reference](./reference/md_composer_reference_diagnostics.md) |

## 4. Public Documentation Shape

This `docs/` tree is the human-facing documentation set for GitHub and RubyGems readers. The `docs/ai/` directory is not the main reader path; it maps these public docs back to canonical audited source material.
