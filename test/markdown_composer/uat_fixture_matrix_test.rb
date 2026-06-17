# frozen_string_literal: true

require "json"
require_relative "../test_helper"

class MarkdownComposerUatFixtureMatrixTest < Minitest::Test
  MD_FIXTURES = %w[
    md_composer_test_md_1.md
    md_composer_test_md_2.md
    md_composer_test_md_3.md
  ].freeze

  HTML_FIXTURES = %w[
    md_composer_test_html_1.html
    md_composer_test_html_2.html
    md_composer_test_html_3.html
  ].freeze

  def test_all_markdown_and_html_fixtures_support_basic_md_and_html_outputs
    all_fixture_sources.each do |fixture_name, fixture_source|
      md_result = MarkdownComposer.compose(
        sources: [ fixture_source ],
        config: {
          "output" => "markdown",
          "steps" => [
            { "select" => "heading_1_section[first:1]", "include" => "heading_title", "action" => "set" },
            { "select" => "heading_2_section[first:1]", "include" => "heading_title", "action" => "append" }
          ]
        }
      )

      assert md_result.success?, "#{fixture_name}: #{md_result.errors.map(&:to_h).inspect}"
      assert_match(/^# /, md_result.markdown, fixture_name)
      assert_match(/^## /, md_result.markdown, fixture_name)

      html_result = MarkdownComposer.compose(
        sources: [ fixture_source ],
        config: {
          "output" => "html",
          "steps" => [
            { "select" => "heading_2_section[first:1]", "include" => "all", "action" => "set" }
          ]
        }
      )

      assert html_result.success?, "#{fixture_name}: #{html_result.errors.map(&:to_h).inspect}"
      assert_includes html_result.html, "<h2"
    end
  end

  def test_source_matrix_covers_current_explicit_inherited_previous_inline_and_buffer
    sources = [
      source(markdown: fixture("md_composer_test_md_1.md"), key: "current", type: "current"),
      source(markdown: fixture("md_composer_test_md_2.md"), key: "ops", type: "explicit"),
      source(markdown: fixture("md_composer_test_md_3.md"), key: "page_default", type: "inherited")
    ]

    rows = [
      { "Source" => "current", "Select" => 'h2_section where title:equals("Overview")', "Include" => "heading_title", "Action" => "set" },
      { "Source" => { "type" => "explicit", "key" => "ops" }, "Select" => 'h2_section where title:equals("Escalation Matrix")', "Include" => "heading_title", "Action" => "append" },
      { "Source" => "previous", "Select" => 'paragraph where text:contains("table, list, and link")', "Include" => "all", "Action" => "append" },
      { "Source" => { "type" => "inherited", "key" => "page_default" }, "Select" => 'h2_section where title:starts_with("1.2")', "Include" => "heading_title", "Action" => "append" },
      { "Source" => { "type" => "inline", "markdown" => "## Inline UAT\n\nInline body." }, "Select" => "h2_section", "Include" => "all", "Action" => "prepend" },
      { "Source" => "buffer", "Select" => 'paragraph where text:contains("Inline body")', "Include" => "all", "Action" => "remove_buffer_target", "Target" => 'paragraph where text:contains("Inline body")' }
    ]

    config = MarkdownComposer.normalise(rows)
    assert_equal config, MarkdownComposer.normalize(rows)

    validation = MarkdownComposer.validate(config: config, sources: sources)
    assert_equal true, validation[:valid], validation[:errors].inspect
    JSON.generate(validation)

    result = MarkdownComposer.compose(sources: sources, config: config)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Inline UAT"
    refute_includes result.markdown, "Inline body."
    assert_includes result.markdown, "## Overview"
    assert_includes result.markdown, "## Escalation Matrix"
    assert_includes result.markdown, "Use this section for table, list, and link extraction tests."
    assert_includes result.markdown, "## 1.2 App Types (Critical)"
  end

  def test_select_include_where_take_and_data_configurations_against_fixtures
    config = {
      "steps" => [
        {
          "select" => 'heading_2_section where title:equals("Feature Matrix")',
          "include" => [ "heading_title", "table", 'table_cell where text:equals("ready")' ],
          "action" => "set"
        },
        {
          "select" => 'heading_2_section where title:equals("Overview")',
          "include" => 'content except heading_3_section where title:equals("Draft Notes")',
          "action" => "append"
        },
        {
          "select" => 'data_block where format:equals("json")',
          "include" => "all",
          "action" => "append"
        },
        {
          "select" => 'mermaid where diagram_type:equals("flowchart")',
          "include" => "all",
          "action" => "append"
        }
      ]
    }

    result = compose(markdown: fixture("md_composer_test_md_1.md"), config: config)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Feature Matrix"
    assert_includes result.markdown, "| Dashboard | ready | Product |"
    assert_includes result.markdown, "ready"
    assert_includes result.markdown, "This overview section is the normal starting point"
    refute_includes result.markdown, "This section is deliberately named Draft"
    assert_includes result.markdown, '"endpoint": "/v1/events"'
    assert_includes result.markdown, "flowchart TD"
  end

  def test_brace_nested_include_reaches_existing_fixture_h5_sections
    result = compose(markdown: fixture("md_composer_test_md_1.md"), config: {
      "steps" => [
        {
          "select" => 'heading_2_section where title:equals("Overview")',
          "include" => 'heading_3_section where title:contains("What Composer") { heading_title; heading_4_section { heading_title; heading_5_section { heading_title } } }',
          "action" => "set"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "### What Composer Should See"
    assert_includes result.markdown, "#### Nested Selection Notes"
    assert_includes result.markdown, "##### Deep Leaf Note"
    refute_includes result.markdown, "Composer should index this H3 section"
  end

  def test_brace_nested_include_reaches_markdown_heading_depth_limit
    markdown = <<~MD
      # Manual

      ## Level Two

      Two intro.

      ### Level Three

      Three intro.

      #### Level Four

      Four intro.

      ##### Level Five

      Five intro.

      ###### Level Six

      Deep leaf paragraph with [deep link](/deep).
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        {
          "select" => "heading_2_section",
          "include" => "heading_3_section { heading_title; heading_4_section { heading_title; heading_5_section { heading_title; heading_6_section { heading_title; paragraph[first:1] { link[first:1] } } } } }",
          "action" => "set"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "### Level Three"
    assert_includes result.markdown, "#### Level Four"
    assert_includes result.markdown, "##### Level Five"
    assert_includes result.markdown, "###### Level Six"
    assert_includes result.markdown, "[deep link](/deep)"
    refute_includes result.markdown, "Two intro."
    refute_includes result.markdown, "Three intro."
    refute_includes result.markdown, "Four intro."
    refute_includes result.markdown, "Five intro."
  end

  def test_where_groups_and_predicates_cover_none_any_all_not_xor_range_and_regex
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        {
          "select" => 'heading_2_section where none(title:equals("Table of Contents"); title:starts_with("Appendix"); title:contains("Addendum"))',
          "include" => "heading_title",
          "action" => "set"
        },
        {
          "select" => 'heading_2_section where xor(title:contains("1.2"); title:contains("2.1"))',
          "include" => "heading_title",
          "action" => "append"
        },
        {
          "select" => 'heading_2_section where any(title:contains("3.3"); title:contains("4.6"))',
          "include" => "heading_title",
          "action" => "append"
        },
        {
          "select" => "heading_1_section[first:1]",
          "include" => [
            "heading_title",
            'paragraph[first:1] where all(not(source_text[first:1]:contains("::-")); not(images:exists))'
          ],
          "action" => "prepend"
        },
        {
          "select" => "heading_2_section where position:2..3",
          "include" => "heading_title",
          "action" => "append"
        },
        {
          "select" => 'heading_2_section where title:matches("^4\\.[0-9]")',
          "include" => "heading_title",
          "action" => "append"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "# trunk2twig Apps System Manual v2"
    assert_includes result.markdown, "This manual covers the trunk2twig Apps system"
    refute_includes result.markdown, "Badge::-Apps Manual.primary"
    refute_includes result.markdown, "## Table of Contents"
    refute_includes result.markdown, "## Appendix A"
    assert_includes result.markdown, "## 1.2 App Types (Critical)"
    assert_includes result.markdown, "## 2.1 Managing Apps (Superuser)"
    assert_includes result.markdown, "## 3.3 Games (Interactive)"
    assert_includes result.markdown, "## 4.6 Key Files Reference"
  end

  def test_html_fixture_uat_covers_best_effort_html_input_and_table_link_image_selectors
    result = MarkdownComposer.compose(
      sources: [ source(html: fixture("md_composer_test_html_2.html"), key: "html_ops", type: "current", preferred_format: :html) ],
      config: {
        "output" => "markdown",
        "steps" => [
          { "select" => 'heading_2_section where title:equals("Status Summary")', "include" => [ "heading_title", "table", "link[first:2]" ], "action" => "set" },
          { "select" => 'heading_3_section where title:equals("Storage CDN")', "include" => [ "heading_title", "image", "link" ], "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Status Summary"
    assert_includes result.markdown, "| API Gateway | online | success | Gateway |"
    assert_includes result.markdown, "[status](/status)"
    assert_includes result.markdown, "### Storage CDN"
    assert_includes result.markdown, "![Storage incident map]"
    assert_includes result.markdown, "[Open storage dashboard](/runbooks/storage-cdn)"
  end

  def test_documented_md_3_uat_flow_runs_as_executable_contract
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        {
          "source" => { "type" => "current" },
          "select" => 'heading_2_section where none(title:equals("Table of Contents"); title:starts_with("Appendix"); title:contains("Addendum"))',
          "include" => [ "heading_title" ],
          "action" => "set"
        },
        {
          "source" => { "type" => "current" },
          "select" => "heading_1_section[first:1]",
          "include" => [ "paragraph[first:1]" ],
          "action" => "append"
        },
        {
          "source" => { "type" => "buffer" },
          "select" => 'heading_2 where text:starts_with("1.1")',
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => 'heading_2 where text:starts_with("1.1")'
        },
        {
          "source" => { "type" => "buffer" },
          "select" => "paragraph[last:1]",
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => "paragraph[last:1]"
        },
        {
          "source" => { "type" => "current" },
          "select" => "heading_1_section[first:1]",
          "include" => [
            "heading_title",
            'paragraph[first:1] where all(not(source_text[first:1]:contains("::-")); not(images:exists))'
          ],
          "action" => "prepend"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert result.markdown.start_with?("# trunk2twig Apps System Manual v2")
    assert_includes result.markdown, "This manual covers the trunk2twig Apps system"
    refute_includes result.markdown, "## 1.1 What Are Apps?"
    assert_includes result.markdown, "## 1.2 App Types (Critical)"
    refute_includes result.markdown, "Badge::-Apps Manual.primary"
    refute_includes result.markdown, "Tooltip::-Composer fixture based"
  end

  def test_uat_negative_diagnostics_are_gui_ready
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        { "select" => "heading_2_section[first:1]", "include" => "heading_title", "action" => "set" },
        { "select" => "heading_1_secton[first:1]", "include" => "paragraph[frist:1]", "action" => "append" },
        { "select" => "heading_1_section[first:1]", "include" => 'paragraph[first:1] wher not(source_text[first:1]:contains("::-"))', "action" => "prepend" }
      ]
    })

    refute result.success?
    assert_empty result.markdown
    codes = result.errors.map(&:code)
    assert_includes codes, "token.unknown"
    assert_includes codes, "take.invalid"
    result.errors.each do |error|
      hash = error.to_h
      assert hash[:code]
      assert hash[:message]
      assert hash[:path]
      assert_equal :error, hash[:severity]
    end
  end

  def test_capabilities_expose_gui_helpers_and_policy_gated_controls
    capabilities = MarkdownComposer.capabilities
    JSON.generate(capabilities)

    assert_equal true, capabilities.fetch("headless")
    assert capabilities.fetch("sources").any? { |entry| entry.fetch("token") == "current" }
    assert capabilities.fetch("sources").any? { |entry| entry.fetch("token") == "buffer" }
    assert capabilities.fetch("unit_tokens").any? { |entry| entry.fetch("token") == "data_block" && entry.fetch("enabled") }
    assert capabilities.fetch("take").any? { |entry| entry.fetch("token") == "first" }
    assert capabilities.fetch("where").fetch("groups").any? { |entry| entry.fetch("token") == "none" }
    regex_mode = capabilities.fetch("transforms")
      .find { |entry| entry.fetch("token") == "replace_text" }
      .fetch("modes")
      .find { |entry| entry.fetch("token") == "regex" }

    assert_equal true, regex_mode.fetch("enabled")
    assert_equal "normal", regex_mode.fetch("support_status")
    assert_empty regex_mode.fetch("required_policy_options")
  end

  private

  def all_fixture_sources
    MD_FIXTURES.map do |fixture_name|
      [ fixture_name, source(markdown: fixture(fixture_name), key: fixture_name, type: "current") ]
    end + HTML_FIXTURES.map do |fixture_name|
      [ fixture_name, source(html: fixture(fixture_name), key: fixture_name, type: "current", preferred_format: :html) ]
    end
  end
end
