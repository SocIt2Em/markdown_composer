---
title: Markdown Composer Dev Guide
type: dev_guide
status: current
updated: 2026-06-01
description: Public developer guide for testing, validating, and maintaining Markdown Composer docs and examples.
---

# Markdown Composer Dev Guide

### References

| What | Where |
|------|-------|
| API reference | [./reference/md_composer_reference_api.md](./reference/md_composer_reference_api.md) |
| Capabilities reference | [./reference/md_composer_reference_capabilities.md](./reference/md_composer_reference_capabilities.md) |
| AI source map | [./ai/md_composer_ai_source_map.md](./ai/md_composer_ai_source_map.md) |

---

## 1. Source Of Truth

For runtime behavior, trust gem code and tests first. For prose, this public `docs/` tree is the reader-facing set. The `docs/ai/` files map back to the audited canonical source material used to create these docs.

## 2. Validate Examples

Use focused Ruby probes for every runnable snippet:

```bash
bundle exec ruby -Ilib -rmarkdown_composer -e 'puts MarkdownComposer::VERSION'
```

For broad safety:

```bash
bundle exec rake test
```

## 3. Writing Rules

Every public guide should include:

| Requirement | Reason |
|-------------|--------|
| Syntax anatomy | Readers need to see the shape before memorizing values. |
| Valid forms | Avoids guesswork between strings, hashes, YAML, and Ruby. |
| Runnable example | Keeps docs grounded. |
| Expected output | Makes behavior inspectable. |
| Common mistakes | Turns diagnostics into learning. |
| Related docs | Keeps pages focused without hiding depth. |

## 4. Public Boundary

Keep core gem docs framework-independent. Hosts can provide source pickers, persistence, policy gates, and preview UI, but Markdown Composer itself remains headless.

