---
title: Markdown Composer Getting Started
type: guide
status: current
updated: 2026-06-01
description: First practical steps for composing Markdown with Markdown Composer.
---

# Markdown Composer Getting Started

### References

| What | Where |
|------|-------|
| Readme | [./_md_composer_readme.md](./_md_composer_readme.md) |
| Compose anatomy | [./compose/md_composer_compose_anatomy.md](./compose/md_composer_compose_anatomy.md) |
| Transform anatomy | [./transform/md_composer_transform_anatomy.md](./transform/md_composer_transform_anatomy.md) |
| Basic compose example | [./examples/md_composer_example_basic_compose.md](./examples/md_composer_example_basic_compose.md) |

---

## 1. Install And Require

```ruby
require "markdown_composer"
```

The gem is headless. You provide sources and a plan; it returns Markdown, optional HTML, diagnostics, and errors.

## 2. Create A Source

A source is a hash with content and a source identity.

```ruby
sources = [
  {
    "key" => "guide",
    "type" => "current",
    "markdown" => "# Guide\n\n## Intro\n\nWelcome.\n\n## API\n\nUse it.\n"
  }
]
```

Use `current` for the main source. Use explicit keys when a plan needs more than one source.

## 3. Write A Compose Row

A compose row reads like this:

```text
From this Source, Select these units, Include these parts, then perform this Action at this Target.
```

Minimal config:

```ruby
config = {
  "compose" => [
    {
      "source" => "current",
      "select" => "heading_2_section[first:1]",
      "include" => "all",
      "action" => "set"
    }
  ]
}
```

Expected output:

```markdown
## Intro

Welcome.
```

## 4. Validate Before Saving

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
abort validation[:errors].inspect unless validation[:valid]
```

Validation catches unknown tokens, bad targets, missing transform options, YAML/JSON errors, and policy-gated features.

## 5. Add A Transform

Top-level transforms run after all compose rows have built the buffer.

```ruby
config = {
  "compose" => [
    { "select" => "heading_2_section", "action" => "set" }
  ],
  "transform" => [
    {
      "scope" => "output",
      "transform" => "replace_text",
      "mode" => "literal",
      "options" => { "from" => "Welcome", "to" => "Hello" }
    }
  ]
}
```

## 6. Next Steps

| Need | Read |
|------|------|
| Learn row anatomy | [Compose anatomy](./compose/md_composer_compose_anatomy.md) |
| Learn transforms | [Transform anatomy](./transform/md_composer_transform_anatomy.md) |
| See complete examples | [Examples](./examples/md_composer_examples_readme.md) |
| Use Ruby DSL plans | [Ruby plans example](./examples/md_composer_example_ruby_plans.md) |

