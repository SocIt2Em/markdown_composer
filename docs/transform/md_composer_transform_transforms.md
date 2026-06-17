---
title: Markdown Composer Transform Families
type: guide
status: current
updated: 2026-06-01
description: Public guide to Markdown Composer transform families.
---

# Markdown Composer Transform Families

### References

| What | Where |
|------|-------|
| Transform anatomy | [./md_composer_transform_anatomy.md](./md_composer_transform_anatomy.md) |
| Modes | [./md_composer_transform_modes.md](./md_composer_transform_modes.md) |
| Options | [./md_composer_transform_options.md](./md_composer_transform_options.md) |

---

## 1. Purpose

`transform` chooses the family of operation to run. `mode` chooses the behavior inside that family.

```ruby
{ "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "Draft", "to" => "Final" } }
```

## 2. Syntax Anatomy

The `transform` field is only the family token. It is paired with `mode` and `options` to form an executable transform row.

```text
transform_row = scope + transform_family + mode + options

transform_family = heading_numbers
                 | replace_text
                 | links
                 | heading_levels
                 | remove_empty
                 | insert_before
                 | insert_after
                 | prepend_content
                 | append_content
                 | replace_content
                 | remove_content
                 | dedupe
                 | order
                 | sanitise
                 | adapter

mode = one mode supported by that family

options = required and optional keys for that family/mode pair
```

Example anatomy:

| Field | Value | Meaning |
|-------|-------|---------|
| `scope` | `paragraph where text:contains("Draft")` | Match paragraphs in the composed buffer. |
| `transform` | `replace_text` | Use the text replacement family. |
| `mode` | `literal` | Use literal text replacement. |
| `options` | `from:"Draft"; to:"Final"` | Provide required replacement values. |

## 3. Transform Families

| Transform | Use for |
|-----------|---------|
| `heading_numbers` | Keep, strip, add, or rebuild heading numbering. |
| `replace_text` | Replace literal text, whole words, or regex matches. |
| `links` | Keep, unwrap, remove, rewrite URLs, or add HTML link attributes. |
| `heading_levels` | Promote, demote, or normalize heading levels. |
| `remove_empty` | Remove empty units. |
| `insert_before` / `insert_after` | Insert content near scoped units. |
| `prepend_content` / `append_content` | Add content inside or near scoped units. |
| `replace_content` | Replace scoped content. |
| `remove_content` | Remove scoped content. |
| `dedupe` | Remove duplicates by source node id or normalized text. |
| `order` | Preserve action/source order; target order is gated/deferred. |
| `sanitise` | Host-policy sanitizing profiles. |
| `adapter` | Host-provided transform behavior. |

## 4. Common Choices

| Need | Transform / mode |
|------|------------------|
| Rename a term | `replace_text/literal` |
| Renumber headings | `heading_numbers/rebuild` |
| Promote headings | `heading_levels/promote` |
| Insert a warning before sections | `insert_before/insert` |
| Remove empty paragraphs | `remove_empty/remove` |
| Rewrite links | `links/rewrite_url` |

## 5. Policy-Gated Families

`sanitise` and `adapter` are policy-gated. A host must explicitly enable and implement policy behavior before exposing them as ordinary user controls.

`order/target_order` is also gated/deferred in capabilities. Public docs should not present it as a normal ready-to-use transform.
