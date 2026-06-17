# Complex Composer Walkthrough

The table below is intended for table selection and table-row experiments.


## Summary

This summary was inserted by a final transform after composition actions completed.

[Open](https://example.test/features/dashboard)

| Feature | Status | Owner | Link |
| --- | --- | --- | --- |
| Dashboard | ready | Product | [Open](/features/dashboard) |
| Automation | beta | Platform | [Open](/features/automation) |
| Reporting | draft | Data | [Open](/features/reporting) |

## Dashboard Snapshot

Dashboard Snapshot cards should keep this heading and paragraph when selected.

This paragraph was inserted by the modify action before final output transforms run.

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

## Release Note

This inserted note shows small inline Markdown inside a larger plan.

## Support Note

This note is inserted between two existing composed sections.

## Reporting

Reporting is marked draft so examples can filter it out by title or selected position.

## Monitoring

Monitor compose success rate, validation errors, and unexpected empty selections.

## Welcome

This inherited introduction can be prepended to composed output.

## Validation Snapshot

Validate a plan before running it when user input is involved.

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
```

| Field | Purpose |
| --- | --- |
| valid | Boolean success flag |
| errors | Blocking diagnostics |
| diagnostics | Warnings and details |

## Release Checklist

Build the gem package locally before release:

```bash
gem build markdown_composer.gemspec
```

## Source Type Notes

Runtime sources are passed to `compose`, while plan sources are row-level references.

## Complex Preface

This section is prepended first, then moved into the final reading order.
