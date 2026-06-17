---
title: Markdown Composer AI Source Map
type: reference
status: current
updated: 2026-06-01
description: Maintainer and AI source map for public Markdown Composer docs.
---

# Markdown Composer AI Source Map

### References

| What | Where |
|------|-------|
| AI audit | [./md_composer_ai_audit.md](./md_composer_ai_audit.md) |
| Canonical docs map | [./md_composer_ai_canonical_docs.md](./md_composer_ai_canonical_docs.md) |
| Public readme | [../_md_composer_readme.md](../_md_composer_readme.md) |

---

## 1. Purpose

This directory is for maintainers and AI agents. It is not the main public reader path.

Use it to trace public docs back to canonical audited source material under `_docs/gems/markdown_composer/` and gem code/tests.

## 2. Public-To-Canonical Map

| Public doc area | Canonical source material |
|-----------------|---------------------------|
| Root overview docs | `_docs/gems/markdown_composer/_markdown_composer_readme.md`, user guide, cheatsheet, architecture, dev guide |
| `compose/` | canonical compose, sources, selection, include, actions, targets, take, where docs |
| `transform/` | canonical transforms, capabilities, actions, targets docs |
| `examples/` | canonical examples plus focused tests |
| `reference/` | canonical API, plan schema, diagnostics, capabilities, registries, unit-token, take, and where-condition docs |

## 3. Update Rule

When code changes, update canonical source material and these public docs together. Do not let `docs/ai/` become a second public docs set.
