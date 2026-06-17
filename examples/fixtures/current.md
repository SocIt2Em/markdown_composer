# Product Knowledge Base

Welcome to the product knowledge base. This file is the main `current` source for runnable examples.

It intentionally contains several Markdown structures so you can experiment with selectors such as `h2_section`, `h3_section`, `paragraph[first:2]`, `table`, `code_block`, `mermaid`, and `math_block`.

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

## Feature Matrix

The table below is intended for table selection and table-row experiments.

| Feature | Status | Owner | Link |
| --- | --- | --- | --- |
| Dashboard | ready | Product | [Open](/features/dashboard) |
| Automation | beta | Platform | [Open](/features/automation) |
| Reporting | draft | Data | [Open](/features/reporting) |

### Dashboard

Dashboard cards should keep this heading and paragraph when selected.

| Card | Visible |
| --- | --- |
| Summary | yes |
| Activity | yes |

```ruby
class DashboardCard
  def visible?
    status == "ready"
  end
end
```

#### Dashboard Deep Dive

This H4 is nested under Dashboard and can be used to test deeper section boundaries.

### Automation

Automation has two paragraphs so examples can select first or last content.

The second paragraph mentions API triggers, webhooks, retries, and scheduled jobs.

| Trigger | Retry |
| --- | --- |
| webhook | yes |
| schedule | yes |

```bash
bundle exec ruby automation_rule.rb
```

```json
{
  "feature": "automation",
  "status": "beta",
  "retries": 3
}
```

### Reporting

Reporting is marked draft so examples can filter it out by title or selected position.

## Operations

Operations content gives the examples runbook-style Markdown.

### Deployment

Deployment notes keep release steps short, repeatable, and easy to audit.

1. Build the package.
2. Run the test suite.
3. Publish the generated gem.

```bash
bundle exec rake test
gem build markdown_composer.gemspec
```

#### Rollback

Rollback should happen only after the published package or integration has been verified.

### Monitoring

Monitor compose success rate, validation errors, and unexpected empty selections.

## Diagrams And Math

This section includes Mermaid and math examples.

### Composition Flow

The composition flow diagram shows the order used by the examples.

```mermaid
flowchart LR
  Source --> Select
  Select --> Include
  Include --> Action
  Action --> Buffer
  Buffer --> Transform
```

### Score Formula

Inline math can appear in prose as `$score = selected / total$`.

Display math can appear as its own block:

```math
precision = true_positive / (true_positive + false_positive)
```

#### Formula Notes

Math blocks and inline math are useful for testing token preservation.

## Draft Notes

This section is deliberately named Draft so examples can remove or filter it.

### Cleanup Target

Use this nested section to test `where title:contains("Cleanup")` or `h3_section[last:1]`.

<!-- composer: removable draft comment -->

## Appendix

The appendix gives the main fixture a fifth H2 section.

### Source Types

Source type rows describe where content comes from during composition.

| Source | Meaning |
| --- | --- |
| current | Main runtime source |
| explicit | Keyed runtime source |
| inherited | Host-resolved runtime source |
| inline | Plan-row source content |

### Copy-Paste Checklist

Use this checklist when adapting the examples to a local script.

- Read files with `File.read`.
- Build sources with `MarkdownComposer.source_list`.
- Build plans with `MarkdownComposer.plan` or `MarkdownComposer.parse_yaml`.
- Run `MarkdownComposer.compose`.
