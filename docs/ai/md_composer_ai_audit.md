---
title: Markdown Composer AI Audit Notes
type: reference
status: current
updated: 2026-06-01
description: Maintainer and AI audit notes for caveats in public Markdown Composer docs.
---

# Markdown Composer AI Audit Notes

### References

| What | Where |
|------|-------|
| Source map | [./md_composer_ai_source_map.md](./md_composer_ai_source_map.md) |
| Capabilities reference | [../reference/md_composer_reference_capabilities.md](../reference/md_composer_reference_capabilities.md) |

---

## 1. Required Public Caveats

| Caveat | Public docs that must mention it |
|--------|----------------------------------|
| `data_record` and `data_value` are transient `data_path(...)` result node types in standalone Markdown output. | Targets, include, structured data, registries, architecture |
| `set`, `append`, and `prepend` ignore supplied custom targets. | Actions |
| `remove_buffer_target` and `transform_buffer_target` use target as the meaningful address. | Actions, buffer, buffer examples |
| `modify target: in_place` requires original `source: "buffer"`. | Actions, targets, modify example |
| Semicolon option strings are first-class, not fallback-only. | Transform options |
| HTML link attribute modes are top-level HTML-output post-processing. | Transform modes, HTML output example |
| Some optional transform metadata is ahead of standalone runner behavior. | Transform anatomy, options, capabilities |

## 2. Code Accuracy Rule

Before publishing changed examples, run focused Ruby probes and the full gem test suite.

