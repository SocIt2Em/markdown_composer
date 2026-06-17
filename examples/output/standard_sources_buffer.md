# Product Knowledge Base

Welcome to the product knowledge base. This file is the main `current` source for runnable examples.

## 1.1 Standard Operations

Operations content gives the examples runbook-style Markdown.

### 1.1.1 Release Steps

Deployment notes keep release steps short, repeatable, and easy to audit.

```bash
bundle exec rake test
gem build markdown_composer.gemspec
```


## 1.2 Validate

Validate a plan before running it when user input is involved.

```ruby
validation = MarkdownComposer.validate(config: config, sources: sources)
```

| Field | Purpose |
| --- | --- |
| valid | Boolean success flag |
| errors | Blocking diagnostics |
| diagnostics | Warnings and details |
