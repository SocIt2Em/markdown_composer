# Feature Matrix Summary

The table below is intended for table selection and table-row experiments.


## Summary

This generated summary highlights the selected feature table and the two focused child sections.

[Open](/features/dashboard)

| Feature | Status | Owner | Link |
| --- | --- | --- | --- |
| Dashboard | ready | Product | [Open](/features/dashboard) |
| Automation | beta | Platform | [Open](/features/automation) |
| Reporting | draft | Data | [Open](/features/reporting) |

## Dashboard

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

## Automation

Automation has two paragraphs so examples can select first or last content.

| Trigger | Retry |
| --- | --- |
| webhook | yes |
| schedule | yes |

```bash
bundle exec ruby automation_rule.rb
```
