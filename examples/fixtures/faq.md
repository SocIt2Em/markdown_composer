# FAQ

This FAQ is another `explicit` source.

## Can I use this outside Rails?

Yes. Markdown Composer is a headless Ruby gem and works in plain Ruby scripts.

### Plain Ruby Example

This minimal script shape is enough for a standalone Ruby project.

```ruby
require "markdown_composer"
```

You provide Markdown or HTML directly through the `sources:` keyword.

## Can plans be YAML?

Yes. Use `MarkdownComposer.parse_yaml` to load a YAML plan.

### YAML Shape

The YAML shape mirrors the Ruby plan rows used in the examples.

```yaml
output: markdown
compose:
  - source: current
    select: h2_section[first:1]
    include: all
    action: set
```

## What source types exist?

Runtime sources are passed to `compose`, while plan sources are row-level references.

| Source | Runtime or Plan | Notes |
| --- | --- | --- |
| current | runtime | Main source |
| explicit | runtime | Keyed source |
| inherited | runtime | Host-resolved source |
| previous | plan | Reuses previous row source |
| buffer | plan | Reads composed output |
| inline | plan | Embeds small content |

## Can I transform output?

Yes. Add a transform section to the plan.

```ruby
transform "output", "heading_numbers", "rebuild", {
  "levels" => ["h2"],
  "start" => 1
}
```
