# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

sources = MarkdownComposer.source_list do
  current File.read(File.join(root, "fixtures/current.md"))
  explicit :guide, File.read(File.join(root, "fixtures/guide.md"))
  explicit :faq, File.read(File.join(root, "fixtures/faq.md"))
  inherited :site_intro, File.read(File.join(root, "fixtures/site_intro.md"))
end

# Compose from current, explicit, and inherited sources using the source_list DSL.
plan = MarkdownComposer.plan do
  from :current
  select "h2_section[first:1]"
  include "all"
  set

  from({ type: "explicit", key: "guide" })
  select "h2_section"
  include "all"
  append

  from({ type: "explicit", key: "faq" })
  select "h2_section"
  include "heading_title"
  include "paragraph[first:1]"
  append

  from({ type: "inherited", key: "site_intro" })
  select "h2_section"
  include "all"
  prepend
end

result = MarkdownComposer.compose(sources: sources, plan: plan)

ExampleSupport.write_output(root, "source_list_dsl", result)
