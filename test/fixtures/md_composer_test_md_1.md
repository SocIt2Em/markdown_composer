---
title: Composer Fixture One - Product Knowledge Base
slug: composer-fixture-one
fixture_id: md_composer_test_md_1
category: product
audience: admins
status: published
priority: high
tags:
  - composer
  - fixtures
  - product
feature_flags:
  show_beta: true
  show_private_notes: false
hero_image: https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=1200&h=640&fit=crop
cards:
  - title: Dashboard
    icon: layout-dashboard
    status: ready
  - title: Automation
    icon: workflow
    status: beta
---

# {{ tenant.name | default: "Acme Platform" }} Knowledge Base

Badge::-Published.success(role:badge)
Icon::-book-open(role:icon)
Status::-online.success(role:status)

Welcome {{ user.firstName | default: "Editor" }}. This fixture tests headings, sections, links, images, tables, inline elements, frontmatter, Liquid variables, Liquid control flow, structured data, and code blocks.

![Knowledge base hero]({{ hero_image }})

{% if feature_flags.show_beta %}
Alert::-Beta features are visible for this fixture.warning(role:alert)
{% endif %}

## Overview

This overview section is the normal starting point for composer examples. It includes [a product link](/features/dashboard), inline code `composer.preview`, and a visible Badge::-Overview.primary badge without metadata.

Tooltip::-Hover for context|Composer keeps tooltip text together.info(role:tooltip)

### What Composer Should See

Directive::-include-first-paragraph(role:directive target:composer)
Icon::-scan-line(role:icon)
Badge::-Primary.success(role:badge)

Composer should index this H3 section under Overview and keep the first paragraph when requested.

- The first bullet has a [relative link](/docs/getting-started).
- The second bullet has an external [support link](https://support.example.test).
- The third bullet includes Kbd::-⌘K(role:kbd) as inline keyboard help.

Inline math appears here as `$score = clicks / impressions$` so tests can check inline math token handling.

#### Nested Selection Notes

This H4 exists under an H3 so `heading_4_section` tests can verify nested section boundaries.

##### Deep Leaf Note

This H5 leaf is intentionally short and should remain inside the H4 parent unless selected directly.

### Draft Notes

Directive::-exclude-drafts(role:directive target:cleanup)
Badge::-Draft.warning(role:badge)

This section is deliberately named Draft so tests can remove or filter it.

<!-- composer: removeable draft comment -->

## Feature Matrix

The table below is intended for table selection, table row selection, and structured extraction tests.

| Feature | Status | Owner | Link |
|---------|--------|-------|------|
| Dashboard | ready | Product | [Open](/features/dashboard) |
| Automation | beta | Platform | [Open](/features/automation) |
| Reporting | draft | Data | [Open](/features/reporting) |

### Dashboard

Directive::-card-source(role:directive target:cards)
Icon::-layout-dashboard(role:icon)
Badge::-Ready.success(role:badge)
Status::-online.success(role:status)

Dashboard cards should keep this heading, first paragraph, image, and CTA link when selected.

![Dashboard card](https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=640&h=360&fit=crop)

[View dashboard](/features/dashboard)

#### Dashboard Details

The dashboard detail section includes inline math `$latency_p99 < 100ms$` and should be available to H4 selectors.

##### Dashboard Microcopy

Use this H5 for exact-position tests below a selected H4.

### Automation

Directive::-card-source(role:directive target:cards)
Icon::-workflow(role:icon)
Badge::-Beta.warning(role:badge)
Status::-degraded.warning(role:status)

Automation has two paragraphs so Include tests can take `paragraph[first:1]` or `paragraph[last:1]`.

The second paragraph mentions API triggers, webhooks, retries, and scheduled jobs.

```ruby
class AutomationRule
  def enabled?
    status == "active"
  end
end
```

#### Automation Lifecycle

Automation moves through draft, active, paused, and archived states.

```mermaid
stateDiagram-v2
  [*] --> Draft
  Draft --> Active: publish
  Active --> Paused: disable
  Paused --> Active: enable
  Active --> Archived: retire
  Archived --> [*]
```

$$
retry\_budget = max\_attempts - failed\_attempts
$$

##### Automation Retry Detail

Nested H5 content for tests that take `heading_5_section[first:1]`.

## Integrations

{% assign integration_count = 3 %}
There are {{ integration_count }} highlighted integrations for {{ tenant.name | default: "the tenant" }}.

### Slack

Directive::-integration-item(role:directive target:megamenu)
Icon::-message-square(role:icon)
Badge::-Popular.success(role:badge)

Slack sends daily digests and incident alerts.

[Connect Slack](/integrations/slack)

### GitHub

Directive::-integration-item(role:directive target:megamenu)
Icon::-git-branch(role:icon)
Badge::-Featured.primary(tag:featured)

GitHub syncs pull requests, releases, and deployment events.

![GitHub integration](https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=640&h=360&fit=crop)

[Connect GitHub](/integrations/github)

### Custom API

Directive::-integration-item(role:directive target:megamenu)
Icon::-code(role:icon)
Badge::-External.ghost(role:badge)

Custom API access supports REST, webhooks, and signed callbacks.

```json
{
  "endpoint": "/v1/events",
  "method": "POST",
  "retry": true
}
```

## Mermaid Diagram

```mermaid
flowchart TD
  A[Source MdDoc] --> B[Select]
  B --> C[Include]
  C --> D[Action]
  D --> E[Transform]
```

```mermaid
stateDiagram-v2
  [*] --> SourceResolved
  SourceResolved --> Indexed
  Indexed --> Selected
  Selected --> Included
  Included --> Composed
  Composed --> Transformed
  Transformed --> [*]
```

## Math Coverage

Inline math should be indexed as text or `inline_math` depending on parser support: `$conversion = signups / visits$`.

$$
weighted\_score = (quality * 0.5) + (freshness * 0.3) + (coverage * 0.2)
$$

### Formula Notes

Directive::-math-example(role:directive target:math)

This H3 has a directive and a display formula for transform scope tests.

$$
normalised = \frac{x - min}{max - min}
$$

## Structured Data

```yaml
component: knowledge_base
records:
  - id: dashboard
    status: ready
    owner: product
  - id: automation
    status: beta
    owner: platform
  - id: reporting
    status: draft
    owner: data
```

## Private Appendix

{% if feature_flags.show_private_notes %}
This private note should only render when the host app enables it.
{% else %}
This public fallback paragraph should be available to Composer.
{% endif %}

Caption::-Fixture one exercises Markdown-first source input with Liquid-expanded Markdown.(role:caption)
