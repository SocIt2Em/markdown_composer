# Markdown Composer Examples

These examples are runnable Ruby scripts for learning the gem from a normal Ruby project.

Run them from the gem root:

```bash
ruby examples/basic_compose.rb
ruby examples/source_list_dsl.rb
ruby examples/yaml_plan.rb
ruby examples/html_input.rb
ruby examples/standard_composer.rb
ruby examples/standard_sources_buffer.rb
ruby examples/advanced_composer.rb
ruby examples/complex_composer.rb
```

Each script prints Markdown and writes the same result to `examples/output/*.md`.

The examples use small Markdown and HTML fixtures in `examples/fixtures/`. They are user-facing sample inputs, separate from `test/fixtures/`, which are larger test-only fixtures used by the automated suite.
