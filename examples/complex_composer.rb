# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

# The complex example is intentionally broad but still readable.
# Sources live in the compose call at the bottom, so the plan stays focused.
plan = MarkdownComposer.plan do
  output :markdown

  # Start with a focused current-source feature section.
  from :current
  select 'h2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  include "link[first:1]"
  include "table[first:1]"
  include "heading_3_section[position:1,2] { heading_title; paragraph[first:1]; code_block; table }"
  set

  # Prepend an inline section, then move it later to demonstrate both actions.
  from({
    type: "inline",
    markdown: "### Complex Preface\n\nThis section is prepended first, then moved into the final reading order."
  })
  select "h3_section"
  include "all"
  prepend

  # Append inherited site copy and demote it while it is still in the buffer.
  from({ type: "inherited", key: "site_intro" })
  select 'h2_section where title:equals("Welcome")'
  include "heading_title"
  include "paragraph[first:1]"
  append

  transform_buffer_target(
    'h2 where title:equals("Welcome")',
    transforms: [
      {
        "transform" => "heading_levels",
        "mode" => "demote",
        "options" => { "by" => 1 }
      }
    ]
  )

  # Append explicit guide content, then use previous to keep working in guide.
  from({ type: "explicit", key: "guide" })
  select 'h2_section where title:equals("Validate")'
  include "all"
  append

  from :previous
  select 'h2_section where title:equals("Publish")'
  include "all"
  append

  transform_buffer_target(
    'h2 where title:equals("Validate")',
    transforms: [
      {
        "transform" => "heading_levels",
        "mode" => "demote",
        "options" => { "by" => 1 }
      },
      {
        "scope" => "heading_3",
        "transform" => "replace_text",
        "mode" => "word",
        "options" => { "from" => "Validate", "to" => "Validation Snapshot" }
      }
    ]
  )

  transform_buffer_target(
    'h2 where title:equals("Publish")',
    transforms: [
      {
        "transform" => "heading_levels",
        "mode" => "demote",
        "options" => { "by" => 1 }
      },
      {
        "scope" => "heading_3",
        "transform" => "replace_text",
        "mode" => "word",
        "options" => { "from" => "Publish", "to" => "Release Checklist" }
      }
    ]
  )

  # Add an explicit FAQ section and keep only the useful summary pieces.
  from({ type: "explicit", key: "faq" })
  select 'h2_section where title:equals("What source types exist?")'
  include "heading_title"
  include "paragraph[first:1]"
  append

  transform_buffer_target(
    'h2 where title:equals("What source types exist?")',
    transforms: [
      {
        "transform" => "heading_levels",
        "mode" => "demote",
        "options" => { "by" => 1 }
      },
      {
        "scope" => "heading_3",
        "transform" => "replace_text",
        "mode" => "literal",
        "options" => {
          "from" => "What source types exist?",
          "to" => "Source Type Notes"
        }
      }
    ]
  )

  # Use inline source content with insert_before and insert_between.
  from({
    type: "inline",
    markdown: "### Release Note\n\nThis inserted note shows small inline Markdown inside a larger plan."
  })
  select "h3_section"
  include "all"
  insert_before 'h3_section where title:equals("Automation")'

  from({
    type: "inline",
    markdown: "### Support Note\n\nThis note is inserted between two existing composed sections."
  })
  select "h3_section"
  include "all"
  insert_between 'Between h3_section where title:equals("Release Note") and h3_section where title:equals("Automation")'

  # Replace Automation with Reporting, then insert Monitoring after Reporting.
  from :current
  select 'h3_section where title:equals("Reporting")'
  include "heading_title"
  include "paragraph[first:1]"
  replace 'h3_section where title:equals("Automation")'

  from :current
  select 'h3_section where title:equals("Monitoring")'
  include "heading_title"
  include "paragraph[first:1]"
  insert_after 'h3_section where title:equals("Reporting")'

  # Copy a section, then let final dedupe remove the duplicate content.
  from :buffer
  select 'h3_section where title:equals("Release Note")'
  include "all"
  copy "end"

  # Modify an existing buffer section in place with two nested transforms.
  from :buffer
  select 'h3_section where title:equals("Dashboard")'
  include "all"
  modify "in_place", transforms: [
    {
      "scope" => "heading_3, paragraph",
      "transform" => "replace_text",
      "mode" => "literal",
      "options" => {
        "from" => "Dashboard",
        "to" => "Dashboard Snapshot"
      }
    },
    {
      "scope" => "paragraph[first:1]",
      "transform" => "insert_after",
      "mode" => "insert",
      "options" => {
        "content" => "This paragraph was inserted by the modify action before final output transforms run.",
        "as" => "paragraph"
      }
    }
  ]

  # Move the preface into the document body.
  from :buffer
  select 'h3_section where title:equals("Complex Preface")'
  include "all"
  move 'after h2_section where title:equals("Feature Matrix")'

  # Add and remove temporary content to demonstrate remove_buffer_target.
  from({
    type: "inline",
    markdown: "### Cleanup Marker\n\nThis temporary marker exists only to demonstrate remove_buffer_target."
  })
  select "h3_section"
  include "all"
  append

  from :buffer
  select 'h3_section where title:equals("Cleanup Marker")'
  remove_buffer_target

  # Final output transforms shape the composed Markdown.
  transform "output", "dedupe", "normalised_text"

  transform "heading_2", "replace_text", "literal", {
    "from" => "Feature Matrix",
    "to" => "Complex Composer Walkthrough"
  }

  transform "link[first:1]", "links", "rewrite_url", {
    "from" => "/features/dashboard",
    "to" => "https://example.test/features/dashboard"
  }

  transform "heading", "heading_levels", "promote", {
    "by" => 1
  }

  transform "paragraph[first:1]", "insert_after", "insert", {
    "content" => "\n## Summary\n\nThis summary was inserted by a final transform after composition actions completed.",
    "as" => "paragraph"
  }
end

result = MarkdownComposer.compose(
  sources: MarkdownComposer.source_list do
    current File.read(File.join(root, "fixtures/current.md"))
    explicit :guide, File.read(File.join(root, "fixtures/guide.md"))
    explicit :faq, File.read(File.join(root, "fixtures/faq.md"))
    inherited :site_intro, File.read(File.join(root, "fixtures/site_intro.md"))
  end,
  plan: plan
)

ExampleSupport.write_output(root, "complex_composer", result)
