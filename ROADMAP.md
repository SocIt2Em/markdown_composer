# Roadmap

This roadmap tracks planned improvements for Markdown Composer after the `0.7.0` standalone gem release. It is intentionally focused on the gem's portable contract: syntax, normalization, validation, diagnostics, composition, and framework-independent helper APIs.

## 1. Canonical Field Syntax Printer

**Status:** Planned

Add a helper that converts normalized selector/config hashes back into canonical field syntax strings.

Example target API:

```ruby
MarkdownComposer.to_field_syntax(selector_hash)
# => 'heading_2_section where none(title:equals("Table of Contents"))'
```

This belongs in the gem because the gem owns the field syntax contract.

Expected behavior:

- Produce deterministic, valid field syntax from normalized hashes.
- Prefer canonical formatting over preserving original spacing or quote style.
- Support imports, YAML-to-field workflows, examples, migrations, and normalized presets.
- Include focused tests for selectors, `where` clauses, predicates, grouping, and invalid input diagnostics.

Non-goal:

- Restoring the exact user-entered text after normalization. Typos, spacing, quote choices, aliases, and partially invalid syntax cannot be reconstructed from a normalized hash.

## 2. Extension Registry API

**Status:** Planned

Add a supported extension API for adding Composer vocabulary and behavior without changing the core row syntax.

Target extension areas:

- Unit tokens, such as custom blocks, callouts, figures, or inline elements.
- `where` fields, predicates, and groups.
- Take operators, such as custom windowing or proximity rules.
- Sources, targets, transforms, and field interpolation providers.

Expected behavior:

- Extensions register metadata for validation, diagnostics, and GUI capability discovery.
- Runtime behavior is registered explicitly through handlers or callables.
- Unknown or disabled extension tokens fail validation instead of being accepted silently.
- Host-specific behavior stays in host apps or separate extension gems, not in the core gem.

## 3. Authored Field Preservation Guidance

**Status:** Planned

Document and support the expected editing workflow for host applications:

- Preserve authored field strings when exact edit-screen fidelity matters.
- Normalize field strings, YAML, JSON, and row input for validation and execution.
- Use future canonical pretty-printer helpers when generated syntax is acceptable.

For Rails and other host frameworks, this means the application should keep the user's authored field string while editing, then pass normalized data to the gem for validation and composition.

Expected outcome:

- Clear README examples showing authored string preservation alongside normalized configs.
- Validation guidance explaining what the gem can verify and what the host framework must verify.
- Tests proving canonical output is stable without implying exact round-trip text restoration.

## 4. Maintenance And Bug Fixes

**Status:** Ongoing

Maintain the gem through focused bug fixes, compatibility updates, and regression tests.

Priorities:

- Fix parser, normalization, validation, diagnostics, composition, and transform bugs.
- Add regression tests for confirmed bugs.
- Keep supported Ruby versions and runtime dependencies current.
- Avoid breaking stored configs or public APIs without a planned migration note.
