# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

sources = MarkdownComposer.source_list do
  current File.read(File.join(root, "fixtures/current.md"))
  explicit :guide, File.read(File.join(root, "fixtures/guide.md"))
end

# Compose from current, reuse the explicit source with previous, then trim via buffer.
plan = MarkdownComposer.plan do
  output :markdown

  from :current
  select "heading_1_section[first:1]"
  include "heading_title"
  include "paragraph[first:1]"
  set

  from :current
  select 'h2_section where title:equals("Operations")'
  include "heading_title"
  include "paragraph[first:1]"
  include "heading_3_section[first:1] { heading_title; paragraph[first:1]; code_block }"
  append

  from({ type: "explicit", key: "guide" })
  select 'h2_section where title:equals("Install")'
  include "all"
  append

  from :previous
  select 'h2_section where title:equals("Validate")'
  include "all"
  append

  from :buffer
  select 'h2_section where title:equals("Install")'
  remove_buffer_target

  transform "heading_2", "replace_text", "literal", {
    "from" => "Operations",
    "to" => "Standard Operations"
  }

  transform "heading_3", "replace_text", "literal", {
    "from" => "Deployment",
    "to" => "Release Steps"
  }

  transform "output", "heading_numbers", "rebuild", {
    "levels" => [ "h2", "h3" ],
    "start" => 1
  }
end

result = MarkdownComposer.compose(sources: sources, plan: plan)

ExampleSupport.write_output(root, "standard_sources_buffer", result)
