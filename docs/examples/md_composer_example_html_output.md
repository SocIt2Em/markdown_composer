---
title: Markdown Composer HTML Output Example
type: examples
status: current
updated: 2026-06-07
description: Example for rendering Markdown Composer output as HTML.
---

# Markdown Composer HTML Output Example

### References

| What | Where |
|------|-------|
| Transform modes | [../transform/md_composer_transform_modes.md](../transform/md_composer_transform_modes.md) |
| API reference | [../reference/md_composer_reference_api.md](../reference/md_composer_reference_api.md) |

---

## 1. Goal

Render selected Markdown to HTML and add link attributes to external links.

## 2. Config

```ruby
sources = MarkdownComposer.source_list do
  current html: File.read("examples/fixtures/source.html"), preferred_format: :html
end

config = {
  "compose" => [
    { "select" => "all", "action" => "set" }
  ],
  "transform" => [
    { "scope" => "output", "transform" => "links", "mode" => "nofollow" },
    { "scope" => "output", "transform" => "links", "mode" => "target_blank" }
  ],
  "output" => "html"
}

result = MarkdownComposer.compose(sources: sources, config: config)
puts result.html
```

## 3. Important Caveat

HTML link attribute modes are top-level HTML-output post-processing. They apply to rendered external links and skip empty links and internal `#anchor` links. Row-level link attribute transforms do not update final HTML attributes.

For Markdown output from the HTML fixture, see [../../examples/html_input.rb](../../examples/html_input.rb).
