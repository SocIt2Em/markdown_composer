# Installation Guide

This guide is an `explicit` source selected by key.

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
