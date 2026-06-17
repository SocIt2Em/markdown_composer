## 1. Overview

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

## 2. Install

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
