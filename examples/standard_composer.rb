# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

sources = MarkdownComposer.source_list do
  current File.read(File.join(root, "fixtures/current.md"))
end

# Select one H2 section, keep focused content, then promote the heading levels.
plan = MarkdownComposer.plan do
  output :markdown

  from :current
  select 'h2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  include "link[first:1]"
  include "table[first:1]"
  include "heading_3_section[position:1,2] { heading_title; paragraph[first:1]; code_block; table }"
  append

  transform "heading_2", "replace_text", "literal", {
    "from" => "Feature Matrix",
    "to" => "Feature Matrix Summary"
  }

  transform "heading", "heading_levels", "promote", {
    "by" => 1
  }

  transform "paragraph[first:1]", "insert_after", "insert", {
    "content" => "\n## Summary\n\nThis generated summary highlights the selected feature table and the two focused child sections.",
    "as" => "paragraph"
  }
end

result = MarkdownComposer.compose(sources: sources, plan: plan)

ExampleSupport.write_output(root, "standard_composer", result)
