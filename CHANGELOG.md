# Changelog

## 0.7.1 - 2026-06-18

- Improved RubyGems metadata to foreground Markdown filtering, composition, transforms, multi-source docs, non-destructive source handling, and human-readable multi-row plans.

## 0.7.0 - 2026-05-14

- Moved test fixtures into the gem so the public test suite is self-contained.
- Added `bundle exec rake test` as the standard test entry point.
- Added GitHub Actions CI for Ruby 3.1, 3.2, 3.3, and 3.4.
- Updated public gem metadata for the standalone `SocIt2Em/markdown_composer` repository.
- Raised declared Ruby support to `>= 3.1` so the public support claim matches the CI matrix.
- Documented the validation boundary between the core gem and host frameworks such as Rails.
- Documented regex policy expectations for hosts exposing Composer configs to untrusted users.
- Added focused edge-case tests that raise gem library line coverage above 95%.

## 0.6.5.1 - 2026-05-14

- Added the standalone `markdown_composer` gem package.
- Added public APIs for composition, normalization, validation, capabilities, YAML/JSON import/export, row import/export, and the Ruby plan DSL.
- Added Markdown-first source indexing, selection, include, take, where, action, target, transform, data-path, and diagnostics support.
- Added HTML output support and best-effort HTML input conversion.
- Enabled regex matching, regex text replacement, deterministic random take, Mermaid/math/comment tokens, and HTML link attribute transforms.
- Kept raw HTML, sanitise transforms, host adapter transforms, and target-order behavior behind host policy or roadmap boundaries.
- Added fixture-backed UAT, release-readiness coverage, and coupling tests for app independence.
- Kept public capability metadata host-generic so GUI builders do not depend on application-specific document models.
