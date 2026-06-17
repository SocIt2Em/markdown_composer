# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

sources = MarkdownComposer.source_list do
  current File.read(File.join(root, "fixtures/current.md"))
  explicit :guide, File.read(File.join(root, "fixtures/guide.md"))
end

# Load the compose and transform plan from YAML instead of the Ruby DSL.
plan = MarkdownComposer.parse_yaml(File.read(File.join(root, "plans/basic.yml")))
result = MarkdownComposer.compose(sources: sources, plan: plan)

ExampleSupport.write_output(root, "yaml_plan", result)
