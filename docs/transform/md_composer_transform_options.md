---
title: Markdown Composer Transform Options
type: guide
status: current
updated: 2026-06-01
description: Public guide to transform options, hash syntax, semicolon syntax, required keys, and validation errors.
---

# Markdown Composer Transform Options

### References

| What | Where |
|------|-------|
| Transform anatomy | [./md_composer_transform_anatomy.md](./md_composer_transform_anatomy.md) |
| Modes | [./md_composer_transform_modes.md](./md_composer_transform_modes.md) |
| Diagnostics | [../reference/md_composer_reference_diagnostics.md](../reference/md_composer_reference_diagnostics.md) |

---

## 1. Purpose

`options` provides settings for a transform mode.

```ruby
{ "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "Draft", "to" => "Final" } }
```

The field label in capabilities says `Options JSON`, but public authors can use either structured hashes or semicolon option strings.

## 2. Syntax Anatomy

`options` can be a structured hash/object or a compact semicolon string. Both forms normalize into the same option map before validation.

```text
options = option_hash | option_string

option_hash = { key => value, key => value }

option_string = key:value; key:value; key:value

value = string | number | boolean | nil | unit_token | unit_list | target_selector
```

Option names and required keys depend on the selected transform/mode pair:

```text
transform + mode -> allowed option keys
```

Some option values have their own mini-grammar:

| Option kind | Example | Notes |
|-------------|---------|-------|
| Text value | `from:"Draft"` | Quote values that contain punctuation or semicolons. |
| Boolean | `case_sensitive:false` | Normalizes to `false`. |
| Unit token | `unit:p` | Aliases normalize, for example `p` to `paragraph`. |
| Unit list | `levels:h2,h3` | Comma-separated aliases normalize where supported. |
| Target selector | `target:"heading_2_section[first:1]"` | Used by target-order style metadata and gated/deferred modes. |

## 3. Hash Syntax

Use hashes for Ruby code, JSON configs, generated plans, and GUI builders.

```ruby
"options" => {
  "from" => "Draft",
  "to" => "Final",
  "case_sensitive" => false
}
```

## 4. Semicolon String Syntax

Use semicolon strings for compact authoring.

```ruby
"options" => "from:\"Draft\"; to:\"Final\"; case_sensitive:false"
```

The parser splits only at top-level semicolons, so quoted semicolons and nested expressions can survive.

Values support:

| Value form | Example |
|------------|---------|
| String | `from:"Draft"` |
| Boolean | `case_sensitive:false` |
| Nil | `target:nil` |
| Integer | `limit:2` |
| Unit aliases | `unit:p`, `as:paragraph`, `levels:h2,h3` |

Option values normalize through unit token aliases where appropriate.

## 5. Required Options

| Transform / mode | Required |
|------------------|----------|
| `replace_text/literal` | `from`, `to` |
| `replace_text/word` | `from`, `to` |
| `replace_text/regex` | `from`, `to` |
| `links/rewrite_url` | `from`, `to` |
| `heading_numbers/add` | `levels` |
| `heading_numbers/rebuild` | `levels` |
| `heading_levels/promote` | `by` |
| `heading_levels/demote` | `by` |
| `heading_levels/normalise` | `to` |
| `remove_empty/remove` | `unit` |
| content insertion/replacement | `content`, `as` |
| `order/target_order` | `target` |

## 6. Optional Options

Examples:

| Transform / mode | Optional |
|------------------|----------|
| `heading_numbers/rebuild` | `start`, `format`, `exclude`, `restart_at` |
| `replace_text/literal` | `case_sensitive`, `limit`, `whole_node` |
| `links/rewrite_url` | `match`, `case_sensitive` |
| `heading_levels/promote` | `min_level`, `max_level` |
| `remove_empty/remove` | `trim`, `ignore_nbsp`, `ignore_comments` |
| `insert_before/insert` | `dedupe`, `parse_as` |

Some optional keys are validation metadata ahead of standalone runner behavior. Validate and test advanced options before promising them in a host UI.

## 7. Validation Errors

| Diagnostic | Meaning |
|------------|---------|
| `transform.option_missing` | A required option is absent. |
| `transform.option_unknown` | The option key is not accepted for that transform/mode. |
| `transform.options_syntax` | The options value is not a readable string or object. |
| `transform.policy_required` | The transform requires host policy. |

## 8. Common Mistakes

| Mistake | Fix |
|---------|-----|
| Treating options as JSON only. | Use either hashes or semicolon strings. |
| Copying options between modes. | Check the selected transform/mode pair. |
| Passing `levels:2,3` and expecting raw integers only. | Levels may normalize aliases like `h2,h3` to canonical tokens. |
