# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)
html = File.read(File.join(root, "fixtures/source.html"))

# Read HTML input, convert it through Composer, and emit Markdown output.
plan = MarkdownComposer.plan do
  output :markdown

  from :current
  select "h2_section[first:1]"
  include "all"
  set
end

result = MarkdownComposer.compose(
  sources: [
    { key: "current", type: "current", html: html, preferred_format: :html }
  ],
  plan: plan
)

ExampleSupport.write_output(root, "html_input", result)
