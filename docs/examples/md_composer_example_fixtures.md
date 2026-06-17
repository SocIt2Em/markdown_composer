---
title: Markdown Composer Example Fixtures
type: examples
status: current
updated: 2026-06-07
description: Map of the shared Markdown and HTML fixtures used by runnable Markdown Composer examples.
---

# Markdown Composer Example Fixtures

### References

| What | Where |
|------|-------|
| Runnable examples | [./md_composer_runnable_examples.md](./md_composer_runnable_examples.md) |
| Source guide | [../compose/md_composer_compose_sources.md](../compose/md_composer_compose_sources.md) |
| Include guide | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |

---

## 1. Fixture Directory

User-facing example fixtures live in [../../examples/fixtures](../../examples/fixtures). They are separate from `test/fixtures`, which are larger automated-test inputs.

## 2. Fixture Map

| Fixture | Source role | Useful sections |
|---------|-------------|-----------------|
| [current.md](../../examples/fixtures/current.md) | Main `current` source. | `Overview`, `Feature Matrix`, `Operations`, `Diagrams And Math`, `Draft Notes`, `Appendix`. |
| [guide.md](../../examples/fixtures/guide.md) | Keyed `explicit :guide` source. | `Install`, `Configure`, `Validate`, `Publish`. |
| [faq.md](../../examples/fixtures/faq.md) | Keyed `explicit :faq` source. | `Can I use this outside Rails?`, `Can plans be YAML?`, `What source types exist?`, `Can I transform output?`. |
| [site_intro.md](../../examples/fixtures/site_intro.md) | Keyed `inherited :site_intro` source. | `Welcome`, `Navigation`, inherited audience/context text. |
| [source.html](../../examples/fixtures/source.html) | HTML source fixture. | HTML `Overview` content for best-effort HTML-to-Markdown examples. |

## 3. Notable Current Source Sections

`current.md` is intentionally broad:

- `Feature Matrix` includes a first paragraph, link, table, H3 sections, fenced code, and nested H4 content.
- `Operations` includes runbook-style sections, ordered steps, fenced shell code, and monitoring content.
- `Diagrams And Math` includes Mermaid and math examples.
- `Appendix` includes source-type and copy-paste checklist material.

## 4. Loading Fixtures

Use the source list DSL in runnable Ruby examples:

```ruby
sources = MarkdownComposer.source_list do
  current File.read("examples/fixtures/current.md")
  explicit :guide, File.read("examples/fixtures/guide.md")
  explicit :faq, File.read("examples/fixtures/faq.md")
  inherited :site_intro, File.read("examples/fixtures/site_intro.md")
end
```

The `key` in `explicit :guide` or `inherited :site_intro` is the key used by compose rows such as:

```ruby
from({ type: "explicit", key: "guide" })
from({ type: "inherited", key: "site_intro" })
```
