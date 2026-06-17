## Welcome

This inherited introduction can be prepended to composed output.

### Audience

Use inherited sources for defaults supplied by a host application, tenant, site, or workspace.

#### Tenant Context

The gem does not enforce tenant rules itself. The host application resolves and authorizes inherited content before calling Composer.

## Navigation

Navigation content demonstrates inherited tables in composed output.

| Item | Path |
| --- | --- |
| Overview | /docs/overview |
| API | /docs/api |
| Support | /support |

### Footer Note

This section gives examples another nested H3 to select.

## Overview

This overview section is the normal starting point for Markdown Composer examples.

It includes [a product link](/features/dashboard), inline code `composer.preview`, and a second paragraph so include rules can choose content.

### What Composer Should See

Composer should index nested sections under Overview and keep selected content in source order.

- The first bullet links to [getting started](/docs/getting-started).
- The second bullet mentions `source_list`.
- The third bullet is plain text for list-item selection.

#### Selector Notes

Use `h2_section[first:1]` to select the whole Overview section, including this H4.

Use `paragraph[first:1]` inside an include rule to keep only the first paragraph.

### What Composer Should Ignore

This H3 gives you a second nested section to filter by title or position.

> Blockquotes are useful for testing paragraph and block-level extraction.

## Install

Add the gem to your Gemfile:

```ruby
gem "markdown_composer"
```

Then run `bundle install`.

### Standalone Script

For a standalone Ruby script, install the gem directly:

```bash
gem install markdown_composer
```

## Configure

Pass plain Markdown or HTML sources into `MarkdownComposer.compose`.

### Source List DSL

The source list DSL returns the same source hashes accepted by `compose`.

```ruby
sources = MarkdownComposer.source_list do
  current File.read("source_current.md")
  explicit :guide, File.read("guide.md")
end
```

#### Key Matching

The key in `explicit :guide` matches `from({ type: "explicit", key: "guide" })` in a plan.

## Validate

Validate a plan before running it when user input is involved.

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
```

| Field | Purpose |
| --- | --- |
| valid | Boolean success flag |
| errors | Blocking diagnostics |
| diagnostics | Warnings and details |

## Publish

Build the gem package locally before release:

```bash
gem build markdown_composer.gemspec
```

## Can I use this outside Rails?

Yes. Markdown Composer is a headless Ruby gem and works in plain Ruby scripts.

## Can plans be YAML?

Yes. Use `MarkdownComposer.parse_yaml` to load a YAML plan.

## What source types exist?

Runtime sources are passed to `compose`, while plan sources are row-level references.

## Can I transform output?

Yes. Add a transform section to the plan.
