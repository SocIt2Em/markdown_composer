---
title: Markdown Composer Compose Targets
type: guide
status: current
updated: 2026-06-01
description: Public guide to target syntax, placement, selector targets, and structured-output target caveats.
---

# Markdown Composer Compose Targets

### References

| What | Where |
|------|-------|
| Compose anatomy | [./md_composer_compose_anatomy.md](./md_composer_compose_anatomy.md) |
| Actions | [./md_composer_compose_actions.md](./md_composer_compose_actions.md) |
| Buffer | [./md_composer_compose_buffer.md](./md_composer_compose_buffer.md) |
| Unit tokens | [../reference/md_composer_unit_tokens.md](../reference/md_composer_unit_tokens.md) |
| Take modifiers | [../reference/md_composer_take.md](../reference/md_composer_take.md) |
| Where conditions | [../reference/md_composer_where.md](../reference/md_composer_where.md) |

---

## 1. Purpose

`target` addresses the current composition buffer. It does not address the original source unless the row explicitly uses `source: "buffer"`.

```ruby
{
  "action" => "replace",
  "target" => "heading_2_section where title:equals(\"Old\")"
}
```

## 2. Syntax Anatomy

`target` has three layers: a special buffer position, a selector that matches the current buffer, or a placement expression built from selectors.

```text
target = special_target | target_selector | placement_target

special_target = whole output | output | start | end | in_place

target_selector = unit_token [take] [where condition]

placement_target = before target_selector
                 | after target_selector
                 | between target_selector and target_selector
```

For every target-capable token and alias, see [Unit Tokens](../reference/md_composer_unit_tokens.md).
For shared target-selector take syntax, see [Take Modifiers](../reference/md_composer_take.md).
For shared target-selector `where` syntax, see [Where Conditions](../reference/md_composer_where.md).

| Layer | Example | Meaning |
|-------|---------|---------|
| `special_target` | `end` | A built-in buffer location or whole-buffer operation. |
| `target_selector` | `heading_2_section[first:1]` | A selector matched against the current composition buffer. |
| `placement_target` | `before heading_2 where text:contains("API")` | A placement instruction anchored to one or two buffer selectors. |

Target selector anatomy:

```text
unit_token[take] where condition
```

| Part | Example | Notes |
|------|---------|-------|
| `unit_token` | `heading_2_section`, `paragraph`, `table` | Uses the same token registry as `select` and transform `scope`. |
| `[take]` | `[first:1]`, `[position:2,3]`, `[range:2..4]` | Optional. Positions are 1-based. |
| `where condition` | `where title:equals("API")` | Optional. Filters buffer matches. |

Common target forms:

| Form | Example | Common actions |
|------|---------|----------------|
| `whole output` | `target: "whole output"` | `set`, `replace`, `modify` |
| `start` | `target: "start"` | `copy`, `move`, `modify` |
| `end` | `target: "end"` | `copy`, `move`, `modify` |
| selector | `target: "heading_2_section[first:1]"` | `replace`, `remove_buffer_target`, `transform_buffer_target` |
| before | `target: "before heading_2 where text:contains(\"API\")"` | `insert_before`, `copy`, `move`, `modify` |
| after | `target: "after heading_2 where text:contains(\"API\")"` | `insert_after`, `copy`, `move`, `modify` |
| between | `target: "between heading_2[first:1] and heading_2[last:1]"` | `insert_between`, `modify` |
| `in_place` | `target: "in_place"` | `modify` with `source: "buffer"` only |

## 3. Selector Targets

Selector targets reuse select syntax, but they match against the current buffer.

```ruby
{
  "action" => "replace",
  "target" => "paragraph where text:contains(\"TODO\")"
}
```

The target can use take and where:

```ruby
"heading_2_section[position:2] where title:contains(\"Draft\")"
```

That means this row replaces the first matching section already in the buffer, not the first matching section in the original source:

```ruby
{
  "select" => "heading_2_section where title:equals(\"New API\")",
  "action" => "replace",
  "target" => "heading_2_section where title:equals(\"Old API\")"
}
```

## 4. Between Targets

Between targets need a start anchor and an end anchor.

```ruby
{
  "action" => "insert_between",
  "target" => "between heading_2 where text:contains(\"Start\") and heading_2 where text:contains(\"End\")"
}
```

The start anchor must resolve before the end anchor. Otherwise validation/execution reports `target.order_invalid`.

## 5. In Place Target

`in_place` rewrites selected buffer content inline.

```ruby
{
  "source" => "buffer",
  "select" => "paragraph where text:contains(\"Draft\")",
  "action" => "modify",
  "target" => "in_place",
  "transforms" => [
    { "transform" => "replace_text", "mode" => "literal", "options" => "from:Draft; to:Final" }
  ]
}
```

Rules:

| Rule | Meaning |
|------|---------|
| Source must be `buffer`. | The row must select from the existing buffer. |
| Action must be `modify`. | Other actions reject `in_place`. |
| Selected content must be line-addressable. | Markdown Composer maps transformed fragments back to original buffer line ranges. |

## 6. Target-Supported Unit Tokens

Capabilities mark some unit tokens as valid for target matching. The common practical target tokens are the same node/section tokens used by selection:

| Token family | Example target |
|--------------|----------------|
| Sections | `heading_2_section where title:equals("API")` |
| Headings | `heading_2 where text:contains("API")` |
| Paragraphs | `paragraph where text:contains("TODO")` |
| Lists | `list`, `list_item`, `ordered_list`, `unordered_list` |
| Tables | `table`, `table_row`, `table_cell` |
| Code and diagrams | `code_block`, `mermaid`, `math_block` |
| Data blocks | `data_block where format:equals("yaml")` |

`data_record` and `data_value` are different. Capabilities mark them as advanced targets and output-only scopes because they are derived structured-output node types produced by `data_path(...)`. In the standalone Markdown buffer, `data_path(...)` values are serialized back to Markdown text, and normal target matching reparses that Markdown. Treat `data_record` and `data_value` as metadata/deferred structured-output target tokens unless a host adapter preserves them as matchable buffer nodes.

Practical structured-data recipe:

```ruby
{
  "select" => "data_block where format:equals(\"yaml\")",
  "include" => "data_path(\"fields[type=dropdown].label\")",
  "action" => "set"
}
```

Then target the serialized Markdown text if needed:

```ruby
{
  "source" => "buffer",
  "select" => "all",
  "action" => "remove_buffer_target",
  "target" => "paragraph where text:contains(\"Old label\")"
}
```

## 7. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Expecting target to match the original source. | Target matches the current buffer. |
| Using `data_record` directly as a normal target in standalone Markdown output. | Select `data_block`, include `data_path(...)`, then target the serialized output or use a host adapter that preserves structured nodes. |
| Using `start` or `end` with `remove_buffer_target`. | Use a selector target. |
| Using `in_place` without `source: "buffer"`. | Select from the buffer explicitly. |
