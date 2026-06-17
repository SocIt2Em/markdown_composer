# Contributing

Thank you for improving Markdown Composer.

## Development Setup

```bash
bundle install
bundle exec rake test
```

The gem is intentionally headless. Do not add framework dependencies such as Rails, Active Record, ViewComponent, or application-specific authorization code to the core gem.

## Before Opening A Pull Request

Run:

```bash
bundle exec rake test
gem build markdown_composer.gemspec --output pkg/markdown_composer-local.gem
```

Keep runtime dependencies small. New runtime dependencies should be justified by core Markdown composition behavior, not by a host application's adapter or UI.

## Host Frameworks

Framework integrations should wrap the gem rather than live inside it. Host adapters own source lookup, authorization, user/tenant policy, sanitization, asset handling, and untrusted-user controls.
