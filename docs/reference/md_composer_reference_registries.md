---
title: Markdown Composer Registries Reference
type: contract
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer registry families and metadata.
---

# Markdown Composer Registries Reference

### References

| What | Where |
|------|-------|
| Capabilities | [./md_composer_reference_capabilities.md](./md_composer_reference_capabilities.md) |
| Unit tokens | [./md_composer_unit_tokens.md](./md_composer_unit_tokens.md) |
| Take modifiers | [./md_composer_take.md](./md_composer_take.md) |
| Where conditions | [./md_composer_where.md](./md_composer_where.md) |
| Compose select | [../compose/md_composer_compose_select.md](../compose/md_composer_compose_select.md) |
| Transform families | [../transform/md_composer_transform_transforms.md](../transform/md_composer_transform_transforms.md) |

---

## 1. Purpose

Registries define canonical tokens, aliases, labels, tooltips, meanings, support metadata, and capability entries.

Public plans should store canonical tokens after normalization.

## 2. Registry Families

| Family | Used by |
|--------|---------|
| Sources | Compose `source` |
| Actions | Compose `action` |
| Targets | Compose `target` |
| Unit tokens | Select, include, target, and transform scope |
| Take | Bracketed take syntax |
| Where | Field/predicate/group filtering |
| Transforms | Transform family and mode metadata |

See [Unit Tokens](./md_composer_unit_tokens.md) for the full public unit-token table with aliases and per-context support.
See [Take Modifiers](./md_composer_take.md) for bracketed positional narrowing syntax.
See [Where Conditions](./md_composer_where.md) for the shared field/predicate syntax used by select, include, target, and scope.

## 3. Aliases

Common aliases:

| Alias | Canonical |
|-------|-----------|
| `h2_section` | `heading_2_section` |
| `h2` | `heading_2` |
| `p` | `paragraph` |
| `a` | `link` |
| `img` | `image` |
| `li` | `list_item` |
| `whole output` | `output` target position |
| `in place` | `in_place` target position |

## 4. Structured Data Tokens

`data_block` is a normal selectable structured-data block. `data_path` is include-only. `data_record` and `data_value` are transient derived output node types produced by `data_path(...)`; do not treat them as ordinary post-compose selectors in standalone Markdown output.
