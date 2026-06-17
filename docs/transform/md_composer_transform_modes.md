---
title: Markdown Composer Transform Modes
type: guide
status: current
updated: 2026-06-01
description: Public guide to transform modes and mode-specific behavior.
---

# Markdown Composer Transform Modes

### References

| What | Where |
|------|-------|
| Transform families | [./md_composer_transform_transforms.md](./md_composer_transform_transforms.md) |
| Options | [./md_composer_transform_options.md](./md_composer_transform_options.md) |
| Capabilities | [../reference/md_composer_reference_capabilities.md](../reference/md_composer_reference_capabilities.md) |

---

## 1. Purpose

`mode` selects behavior inside a transform family.

```ruby
{ "transform" => "heading_numbers", "mode" => "rebuild", "options" => { "levels" => [2] } }
```

Modes are transform-specific. Do not assume options from one mode work in another mode.

## 2. Syntax Anatomy

`mode` is not global. It is resolved inside the selected transform family.

```text
mode_key = transform_family "/" mode

heading_numbers/rebuild
replace_text/literal
links/rewrite_url
```

The mode key controls:

| Control | Example |
|---------|---------|
| Required options | `replace_text/literal` requires `from` and `to`. |
| Optional options | `heading_numbers/rebuild` accepts `start`, `format`, and related keys. |
| Output constraints | `links/nofollow` and `links/target_blank` are meaningful with HTML output. |
| Policy gates | `order/target_order` is not a normal ready-to-use mode. |

## 3. Mode Matrix

| Transform | Modes |
|-----------|-------|
| `heading_numbers` | `keep`, `strip`, `add`, `rebuild` |
| `replace_text` | `literal`, `word`, `regex` |
| `links` | `keep`, `unwrap`, `remove`, `rewrite_url`, `nofollow`, `target_blank` |
| `heading_levels` | `promote`, `demote`, `normalise` |
| `remove_empty` | `remove` |
| `insert_before`, `insert_after`, `prepend_content`, `append_content` | `insert` |
| `replace_content` | `replace` |
| `remove_content` | `remove` |
| `dedupe` | `source_node_id`, `normalised_text` |
| `order` | `action_order`, `source_order`, `target_order` |
| `sanitise` | `block_safe`, `text_only`, `links_unwrapped`, `strict` |

## 4. GUI Filtering Rule

If you build a UI, filter by mode-level `enabled`, not only transform-level `enabled`.

Example: `order` can be visible while `order/target_order` is gated. The mode metadata is the source of truth for whether a mode should be offered.

## 5. HTML Link Attribute Modes

`links/nofollow` and `links/target_blank` are special:

| Rule | Meaning |
|------|---------|
| Require HTML output metadata | They are useful with `output: "html"`. |
| Top-level post-processing | Final HTML link attributes are applied after Markdown rendering. |
| Global external-link behavior | The renderer walks rendered links; it skips empty links and `#anchor` links. |
| Row-level caveat | Row-level link attribute transforms do not update final HTML attributes. |
