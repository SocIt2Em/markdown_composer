---
title: Markdown Composer Transform Anatomy
type: guide
status: current
updated: 2026-06-01
description: Public anatomy guide for Markdown Composer transform rows.
---

# Markdown Composer Transform Anatomy

### References

| What | Where |
|------|-------|
| Scope | [./md_composer_transform_scope.md](./md_composer_transform_scope.md) |
| Transforms | [./md_composer_transform_transforms.md](./md_composer_transform_transforms.md) |
| Modes | [./md_composer_transform_modes.md](./md_composer_transform_modes.md) |
| Options | [./md_composer_transform_options.md](./md_composer_transform_options.md) |
| Transform examples | [./md_composer_transform_examples.md](./md_composer_transform_examples.md) |

---

## 1. Row Shape

A transform row reshapes composed output.

```text
Scope -> Transform -> Mode -> Options
```

Full row anatomy:

```text
transform_row = {
  scope: scope_selector | output,
  transform: transform_family,
  mode: family_mode,
  options: option_hash | option_string
}
```

Read it as a sentence:

```text
Inside this Scope, run this Transform in this Mode with these Options.
```

Example:

```ruby
{
  "scope" => "output",
  "transform" => "replace_text",
  "mode" => "literal",
  "options" => { "from" => "Draft", "to" => "Final" }
}
```

## 2. Top-Level Transforms

Top-level transforms run after all compose rows have finished building the buffer.

```ruby
config = {
  "compose" => [
    { "select" => "heading_2_section", "action" => "set" }
  ],
  "transform" => [
    { "scope" => "output", "transform" => "heading_numbers", "mode" => "rebuild", "options" => { "levels" => [2] } }
  ]
}
```

If `scope` is omitted, it defaults to `output`.

## 3. Row-Level Transforms

Row-level transforms are used by actions that explicitly support nested transforms:

| Action | What nested transforms affect |
|--------|-------------------------------|
| `modify` | A temporary fragment made from selected source content. |
| `transform_buffer_target` | Existing buffer content matched by the action target, unless an explicit nested scope is supplied. |

Row-level transforms are not a separate global pipeline. They belong to the compose row that declares them.

## 4. Field Responsibilities

| Field | Responsibility | Common mistake |
|-------|----------------|----------------|
| `scope` | Chooses which buffer units the transform changes. | Forgetting that top-level scope matches composed output, not original source. |
| `transform` | Chooses the transform family. | Picking a transform without checking its modes. |
| `mode` | Chooses behavior inside the transform family. | Assuming modes share the same required options. |
| `options` | Provides transform-specific settings. | Treating options as JSON only; hashes and semicolon strings both work. |

## 5. Validation

Validation checks transform tokens, modes, required options, unknown option keys, option value types, and policy-gated transforms.

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
```

Missing options produce `transform.option_missing`. Unknown options produce `transform.option_unknown`.

## 6. Important Caveats

| Caveat | Meaning |
|--------|---------|
| Optional options are validation metadata. | Some accepted optional keys are ahead of standalone runner behavior. |
| HTML link attribute modes are special. | `links/nofollow` and `links/target_blank` apply during final HTML rendering for top-level transforms. |
| Policy-gated modes are not ordinary features. | `adapter`, `sanitise`, and `order/target_order` need host policy or are deferred. |
