# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)
current_markdown = File.read(File.join(root, "fixtures/current.md"))

# Select the first H2 section from the current source and emit it unchanged.
plan = MarkdownComposer.plan do
  from :current
  select "h2_section[first:1]"
  include "all"
  set
end

result = MarkdownComposer.compose(
  sources: [
    { key: "current", type: "current", markdown: current_markdown }
  ],
  plan: plan
)

ExampleSupport.write_output(root, "basic_compose", result)
