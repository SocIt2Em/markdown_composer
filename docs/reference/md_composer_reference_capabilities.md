---
title: Markdown Composer Capabilities Reference
type: contract
status: current
updated: 2026-06-01
description: Public reference for Markdown Composer capabilities metadata used by host UIs.
---

# Markdown Composer Capabilities Reference

### References

| What | Where |
|------|-------|
| GUI-oriented source material | [../ai/md_composer_ai_canonical_docs.md](../ai/md_composer_ai_canonical_docs.md) |
| Registries | [./md_composer_reference_registries.md](./md_composer_reference_registries.md) |
| Unit tokens | [./md_composer_unit_tokens.md](./md_composer_unit_tokens.md) |
| Take modifiers | [./md_composer_take.md](./md_composer_take.md) |
| Where conditions | [./md_composer_where.md](./md_composer_where.md) |

---

## 1. Purpose

`MarkdownComposer.capabilities` returns a JSON-compatible metadata contract for GUI builders and host integrations.

```ruby
capabilities = MarkdownComposer.capabilities
```

## 2. Top-Level Keys

```text
version, headless, fields, formats, sources, actions, targets,
unit_tokens, take, where, transforms, outputs,
diagnostic_code_families, policy_options
```

## 3. Entry Metadata

Registry entries expose labels, tooltips, aliases, meanings, support metadata, `support_status`, and `enabled`.

Use this metadata for UI controls instead of hard-coding token lists.

For the human-facing unit-token table, see [Unit Tokens](./md_composer_unit_tokens.md).
For the human-facing take table, see [Take Modifiers](./md_composer_take.md).
For the human-facing field/predicate table, see [Where Conditions](./md_composer_where.md).

## 4. GUI Rules

| Rule | Reason |
|------|--------|
| Inspect per-consumer unit token support. | A token can be valid for `include` but not `select`. |
| Filter transform modes by mode-level `enabled`. | A transform can be visible while a mode is gated. |
| Treat policy-gated entries separately. | Host policy must opt in. |
| Do not hide where fields only because `enabled` is false. | Specialized where entries currently expose a misleading enabled flag. |

## 5. Policy Options

| Option | Unlocks |
|--------|---------|
| `adapter_policy_tokens` | Token families such as `raw_html`. |
| `adapter_transforms` | Host-policy transforms such as `adapter` and `sanitise`. |
