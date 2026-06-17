# frozen_string_literal: true

require "markdown_composer"
require_relative "example_support"

root = File.expand_path(__dir__)

# A comprehensive Ruby DSL example:
# - runtime sources: current, explicit, inherited
# - row sources: inline, previous, buffer
# - actions: set, append, prepend, insert_before, insert_after, insert_between,
#   replace, copy, move, modify, remove_buffer_target, transform_buffer_target
# - transforms: scoped text replacement, insertion, dedupe, link rewrite, levels
plan = MarkdownComposer.plan do
  output :markdown

  from :current
  select 'h2_section where title:equals("Feature Matrix")'
  include "heading_title"
  include "paragraph[first:1]"
  include "link[first:1]"
  include "table[first:1]"
  include "heading_3_section[position:1,2] { heading_title; paragraph[first:1]; code_block; table }"
  set

  from({
    type: "inline",
    markdown: "### Advanced Preface\n\nThis section is prepended first, then moved into a better reading position."
  })
  select "h3_section"
  include "all"
  prepend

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
        "options" => {
          "by" => 1
        }
      }
    ]
  )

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
        "options" => {
          "by" => 1
        }
      },
      {
        "scope" => "heading_3",
        "transform" => "replace_text",
        "mode" => "word",
        "options" => {
          "from" => "Validate",
          "to" => "Validation Snapshot"
        }
      }
    ]
  )

  transform_buffer_target(
    'h2 where title:equals("Publish")',
    transforms: [
      {
        "transform" => "heading_levels",
        "mode" => "demote",
        "options" => {
          "by" => 1
        }
      },
      {
        "scope" => "heading_3",
        "transform" => "replace_text",
        "mode" => "word",
        "options" => {
          "from" => "Publish",
          "to" => "Release Checklist"
        }
      }
    ]
  )

  from({
    type: "inline",
    markdown: "### Release Note\n\nThis inserted note shows small inline Markdown inside a larger plan."
  })
  select "h3_section"
  include "all"
  insert_before 'h3_section where title:equals("Automation")'

  from :current
  select 'h3_section where title:equals("Reporting")'
  include "heading_title"
  include "paragraph[first:1]"
  replace 'h3_section where title:equals("Automation")'

  from({
    type: "inline",
    markdown: "### Support Note\n\nThis note is inserted between two existing composed sections."
  })
  select "h3_section"
  include "all"
  insert_between 'Between h3_section where title:equals("Release Note") and h3_section where title:equals("Reporting")'

  from :current
  select 'h3_section where title:equals("Monitoring")'
  include "heading_title"
  include "paragraph[first:1]"
  insert_after 'h3_section where title:equals("Reporting")'

  from :buffer
  select 'h3_section where title:equals("Release Note")'
  include "all"
  copy "end"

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

  from :buffer
  select 'h3_section where title:equals("Advanced Preface")'
  include "all"
  move 'after h2_section where title:equals("Feature Matrix")'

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

  transform "output", "dedupe", "normalised_text"

  transform "heading_2", "replace_text", "literal", {
    "from" => "Feature Matrix",
    "to" => "Advanced Composer Walkthrough"
  }

  transform "link[first:1]", "links", "rewrite_url", {
    "from" => "/features/dashboard",
    "to" => "https://example.test/features/dashboard"
  }

  transform "heading", "heading_levels", "promote", {
    "by" => 1
  }
end

result = MarkdownComposer.compose(
  sources: MarkdownComposer.source_list do
    current File.read(File.join(root, "fixtures/current.md"))
    explicit :guide, File.read(File.join(root, "fixtures/guide.md"))
    inherited :site_intro, File.read(File.join(root, "fixtures/site_intro.md"))
  end,
  plan: plan
)

ExampleSupport.write_output(root, "advanced_composer", result)
