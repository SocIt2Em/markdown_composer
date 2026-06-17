---
title: Markdown Composer Compose Sources
type: guide
status: current
updated: 2026-06-01
description: Public guide to Source values in Markdown Composer compose rows.
---

# Markdown Composer Compose Sources

### References

| What | Where |
|------|-------|
| Compose anatomy | [./md_composer_compose_anatomy.md](./md_composer_compose_anatomy.md) |
| Source examples | [../examples/md_composer_example_multi_row_compose.md](../examples/md_composer_example_multi_row_compose.md) |
| Capabilities | [../reference/md_composer_reference_capabilities.md](../reference/md_composer_reference_capabilities.md) |

---

## 1. Purpose

`source` tells a compose row where to read content from.

```ruby
{ "source" => "current", "select" => "heading_2_section[first:1]" }
```

If omitted, `source` defaults to `current`.

## 2. Syntax Anatomy

`source` can be omitted, a source token string, a structured source reference, or an inline source object.

```text
source = omitted
       | source_token
       | source_reference
       | inline_source

source_token = current | explicit | inherited | previous | buffer | inline

source_reference = {
  type: source_token,
  key: source_key
}

inline_source = {
  type: inline,
  key: source_key,
  markdown: markdown_text
}
```

Common forms:

| Form | Example | Meaning |
|------|---------|---------|
| omitted | no `source` field | Use `current`. |
| string token | `"source" => "buffer"` | Use a named source behavior. |
| structured reference | `"source" => { "type" => "explicit", "key" => "guide" }` | Resolve a keyed source. |
| inline object | `"source" => { "type" => "inline", "markdown" => "..." }` | Embed small source content in the plan. |

## 3. Source Tokens

| Source | Meaning | When to use |
|--------|---------|-------------|
| `current` | The main source supplied by the caller. | Most one-document recipes. |
| `explicit` | A keyed source selected by the plan or caller. | Multi-source composition. |
| `inherited` | A caller-resolved inherited source. | Applications that provide inheritance. |
| `previous` | The effective source from the previous row. | Repeating the same source without restating it. |
| `buffer` | The current composition buffer. | Moving, modifying, removing, or transforming content already composed. |
| `inline` | Content embedded in the config. | Small generated snippets or tests. |

## 4. Current Source

```ruby
sources = [
  { "key" => "current", "type" => "current", "markdown" => "# Guide\n\n## Intro\n\nHello.\n" }
]

config = {
  "compose" => [
    { "source" => "current", "select" => "heading_2_section[first:1]", "action" => "set" }
  ]
}
```

If there is exactly one current source, you can omit `source`.

## 5. Explicit Source

Use explicit source references when a plan reads from more than one input.

```ruby
sources = [
  { "key" => "guide", "type" => "explicit", "markdown" => "# Guide\n\n## API\n\nUse it.\n" },
  { "key" => "faq", "type" => "explicit", "markdown" => "# FAQ\n\n## Install\n\nBundle it.\n" }
]

config = {
  "compose" => [
    { "source" => { "type" => "explicit", "key" => "guide" }, "select" => "heading_2_section", "action" => "set" },
    { "source" => { "type" => "explicit", "key" => "faq" }, "select" => "heading_2_section", "action" => "append" }
  ]
}
```

## 6. Previous Source

`previous` uses the effective source reference from the prior row. On the first row, it falls back to `current`.

```ruby
{
  "compose" => [
    { "source" => "current", "select" => "heading_2_section[first:1]", "action" => "set" },
    { "source" => "previous", "select" => "heading_2_section[last:1]", "action" => "append" }
  ]
}
```

## 7. Buffer Source

Use `buffer` when the row should read from composed output rather than the original source.

```ruby
{
  "source" => "buffer",
  "select" => "heading_2_section where title:contains(\"Draft\")",
  "action" => "remove_buffer_target",
  "target" => "heading_2_section where title:contains(\"Draft\")"
}
```

`buffer` is only useful after a previous row has created buffer content, unless the caller passes an initial buffer option.

## 8. Inline Source

Inline source embeds content directly in the plan.

```ruby
{
  "source" => {
    "type" => "inline",
    "key" => "notice",
    "markdown" => "## Notice\n\nGenerated content.\n"
  },
  "select" => "heading_2_section",
  "action" => "append"
}
```

Use inline sources for small generated snippets, not large documents.

## 9. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Using `buffer` in the first row. | Use `current`, or provide `initial_buffer`. |
| Using `previous` when the prior row used `buffer`. | Be explicit if the distinction matters. |
| Forgetting a key for multi-source explicit plans. | Pass `key`, `id`, or `slug` in the source reference. |
