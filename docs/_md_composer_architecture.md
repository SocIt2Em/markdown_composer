---
title: Markdown Composer Architecture
type: architecture
status: current
updated: 2026-06-01
description: Public architecture overview for Markdown Composer internals and host boundaries.
---

# Markdown Composer Architecture

### References

| What | Where |
|------|-------|
| Concepts | [./_md_composer_concepts.md](./_md_composer_concepts.md) |
| API reference | [./reference/md_composer_reference_api.md](./reference/md_composer_reference_api.md) |
| Registries reference | [./reference/md_composer_reference_registries.md](./reference/md_composer_reference_registries.md) |

---

## 1. Execution Pipeline

Markdown Composer runs in five broad stages:

```text
Parse config -> Validate -> Index sources -> Execute compose rows -> Run transforms
```

The result contains Markdown, optional HTML, diagnostics, errors, and optional stage snapshots.

## 2. Source Indexing

Each source is converted into a document index. The index exposes nodes and sections so selectors can match headings, sections, paragraphs, lists, tables, code blocks, data blocks, and other units.

HTML input is converted to Markdown as a best-effort/lossy source format. Markdown input is the source-fidelity format.

## 3. Composition Buffer

Compose actions write to a `CompositionBuffer`. The buffer is Markdown text plus origin metadata. Target matching runs against a fresh index of the current buffer.

This detail matters: derived `data_record` and `data_value` nodes can be produced from `data_path(...)`, but ordinary target matching reparses the serialized Markdown buffer. Treat those tokens as structured-output metadata unless a host adapter materializes them as matchable buffer nodes.

## 4. Transforms

Transforms run through `TransformRunner` against the buffer. Top-level transforms come from `config["transform"]`. Row-level transforms are used by `modify` and `transform_buffer_target`.

## 5. Host Boundary

The gem owns parsing, validation, indexing, composition, transforms, and capabilities metadata. The host owns source lookup, UI, persistence, authorization, preview shell, and any policy choices for adapter/policy-gated features.

