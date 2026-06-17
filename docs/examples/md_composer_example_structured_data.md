---
title: Markdown Composer Structured Data Example
type: examples
status: current
updated: 2026-06-07
description: Example for selecting YAML or JSON data blocks and extracting values with data_path.
---

# Markdown Composer Structured Data Example

### References

| What | Where |
|------|-------|
| Include | [../compose/md_composer_compose_include.md](../compose/md_composer_compose_include.md) |
| Targets | [../compose/md_composer_compose_targets.md](../compose/md_composer_compose_targets.md) |

---

## 1. Goal

Extract selected values from a YAML data block.

The shared fixtures focus on Markdown, HTML, tables, code, Mermaid, math, and source composition. This structured-data example stays self-contained because the fixture set does not include a YAML data block.

## 2. Input

````markdown
```yaml
fields:
  - type: dropdown
    label: Plan
  - type: text
    label: Name
```
````

## 3. Config

```ruby
sources = [
  {
    "key" => "current",
    "type" => "current",
    "markdown" => "```yaml\nfields:\n  - type: dropdown\n    label: Plan\n  - type: text\n    label: Name\n```\n"
  }
]

config = {
  "compose" => [
    {
      "select" => "data_block where format:equals(\"yaml\")",
      "include" => "data_path(\"fields[type=dropdown].label\")",
      "action" => "set"
    }
  ]
}
```

## 4. Expected Output

```markdown
Plan
```

## 5. Data Record And Data Value Note

`data_path(...)` creates transient derived nodes called `data_record` or `data_value` depending on the extracted value. In ordinary Markdown output they serialize to Markdown text, so target the serialized text unless a host adapter preserves structured nodes.
