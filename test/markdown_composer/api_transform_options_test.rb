# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerApiTransformOptionsTest < Minitest::Test
  def test_generic_section_and_heading_recipes_validate_and_compose
    markdown = <<~MD
      # Prelude

      Lead paragraph.

      ### Deep Child

      Deep paragraph.

      ## Overview

      Overview paragraph.

      ### Nested Child

      Nested paragraph.

      # Later

      Later paragraph.

      ## Introduction

      Introduction paragraph.

      #### Tail

      Tail paragraph.
    MD

    plan = MarkdownComposer::Plan.new(
      "steps" => [
        { "select" => "sections[first:1]", "include" => "heading_title", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "headings[first:1]", "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "Prelude", "to" => "Start" } }
      ]
    )

    assert_equal "section", plan.steps.first["select"]["type"]
    assert_equal "heading", plan.transforms.first["scope"]["type"]

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => 'section where any(position:2; position:4; position:6..last; title:contains("Introduction"))', "include" => "heading_title", "action" => "set" },
        { "select" => "heading[first:3]", "include" => "all", "action" => "append" },
        { "select" => 'heading where text:contains("Overview")', "include" => "all", "action" => "append" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "### Deep Child"
    assert_includes result.markdown, "### Nested Child"
    assert_includes result.markdown, "## Introduction"
    assert_includes result.markdown, "# Prelude"
    assert_includes result.markdown, "## Overview"
  end

  def test_transform_options_string_normalises_section_nine_examples
    plan = MarkdownComposer::Plan.new(
      "transforms" => [
        { "scope" => "h2,h3", "transform" => "heading_numbers", "mode" => "rebuild", "options" => "levels:h2,h3" },
        { "scope" => "h2", "transform" => "replace_text", "mode" => "word", "options" => 'from:"Overview"; to:"Summary"' },
        { "scope" => 'p where text:contains("Draft")', "transform" => "replace_text", "mode" => "literal", "options" => 'from:"Draft"; to:"Final"' },
        { "scope" => "h3", "transform" => "heading_levels", "mode" => "normalise", "options" => "to:h2" },
        { "scope" => "p", "transform" => "remove_empty", "mode" => "remove", "options" => "unit:p" },
        { "scope" => "h2_section { p[position:1] }", "transform" => "insert_after", "mode" => "insert", "options" => 'content:"auto generated"; as:p' },
        { "scope" => "h2_section", "transform" => "insert_after", "mode" => "insert", "options" => 'target:p[position:1]; content:"auto generated"; as:p' },
        { "scope" => "h2_section { p[position:1] }", "transform" => "replace_text", "mode" => "literal", "options" => 'from:"yyy"; to:"and yyy\'s contribution"' },
        { "scope" => 'p where text:contains("TODO")', "transform" => "replace_content", "mode" => "replace", "options" => 'content:"Replacement paragraph"; as:p' },
        { "scope" => "output", "transform" => "sanitise", "mode" => "block_safe", "options" => "profile:block_safe" }
      ]
    )

    transforms = plan.transforms

    assert_equal %w[heading_2 heading_3], transforms[0]["scope"]["types"]
    assert_equal %w[heading_2 heading_3], transforms[0]["options"]["levels"]
    assert_equal({ "from" => "Overview", "to" => "Summary" }, transforms[1]["options"])
    assert_equal({ "from" => "Draft", "to" => "Final" }, transforms[2]["options"])
    assert_equal "heading_2", transforms[3]["options"]["to"]
    assert_equal "paragraph", transforms[4]["options"]["unit"]
    assert_equal({ "content" => "auto generated", "as" => "paragraph" }, transforms[5]["options"])
    assert_equal({ "type" => "paragraph", "take" => { "position" => [ 1 ] } }, transforms[6]["options"]["target"])
    assert_equal "and yyy's contribution", transforms[7]["options"]["to"]
    assert_equal({ "content" => "Replacement paragraph", "as" => "paragraph" }, transforms[8]["options"])
    assert_equal "block_safe", transforms[9]["options"]["profile"]
  end

  def test_section_nine_replace_content_transform_options_validate
    validation = MarkdownComposer.validate(config: {
      "output" => "markdown",
      "steps" => [],
      "transforms" => [
        {
          "scope" => 'p where text:contains("TODO")',
          "transform" => "replace_content",
          "mode" => "replace",
          "options" => 'content:"Replacement paragraph"; as:p'
        }
      ]
    }, sources: [])

    assert validation[:valid], validation[:diagnostics].map(&:to_h).inspect
    transform = validation[:plan]["transform"].first
    assert_equal "paragraph", transform["scope"]["type"]
    assert_equal "Replacement paragraph", transform["options"]["content"]
    assert_equal "paragraph", transform["options"]["as"]
  end

  def test_transform_scope_reports_malformed_where_predicate
    validation = MarkdownComposer.validate(config: {
      "output" => "markdown",
      "steps" => [],
      "transforms" => [
        {
          "scope" => 'p where text:contains("Renders")opps',
          "transform" => "replace_content",
          "mode" => "replace",
          "options" => 'content:"Replacement paragraph"; as:p'
        }
      ]
    }, sources: [])

    refute validation[:valid]
    diagnostic = validation[:diagnostics].find { |item| item[:code] == "where.predicate_malformed" || item["code"] == "where.predicate_malformed" }
    assert diagnostic
    assert_equal "transform[0].scope.where", diagnostic[:path] || diagnostic["path"]
    assert_includes diagnostic[:message] || diagnostic["message"], "text"
  end

  def test_transform_options_string_splits_only_top_level_semicolons
    plan = MarkdownComposer::Plan.new(
      "transforms" => [
        {
          "scope" => "h2_section",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => 'target:heading_2_section where any(title:contains("API"); title:contains("Docs")); content:"Hello; world"; as:p'
        }
      ]
    )

    options = plan.transforms.first["options"]

    assert_equal "heading_2_section", options["target"]["type"]
    assert_equal "any", options["target"]["where"].keys.first
    assert_equal 2, options["target"]["where"]["any"].length
    assert_equal "Hello; world", options["content"]
    assert_equal "paragraph", options["as"]
  end

  def test_transform_options_string_reports_missing_quote_before_next_option
    validation = MarkdownComposer.validate(config: {
      "output" => "markdown",
      "steps" => [],
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "replace_text",
          "mode" => "literal",
          "options" => 'from:"Renders and yyy\'s contributions; to:"Renders and xxx\'s contributions"'
        }
      ]
    }, sources: [])

    refute validation[:valid]
    diagnostic = validation[:diagnostics].find { |item| item[:code] == "transform.options_syntax" || item["code"] == "transform.options_syntax" }

    assert diagnostic
    assert_equal "transform[0].options", diagnostic[:path] || diagnostic["path"]
    assert_includes diagnostic[:message] || diagnostic["message"], "Missing closing"
  end

  def test_transform_options_string_reports_missing_final_quote
    validation = MarkdownComposer.validate(config: {
      "output" => "markdown",
      "steps" => [],
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "replace_text",
          "mode" => "literal",
          "options" => 'from:"Renders and yyy\'s contributions"; to:"Renders and xxx\'s contributions'
        }
      ]
    }, sources: [])

    refute validation[:valid]
    diagnostic = validation[:diagnostics].find { |item| item[:code] == "transform.options_syntax" || item["code"] == "transform.options_syntax" }

    assert diagnostic
    assert_equal "transform[0].options", diagnostic[:path] || diagnostic["path"]
    assert_includes diagnostic[:message] || diagnostic["message"], "Missing closing"
  end

  def test_transform_options_rejects_non_object_without_internal_error
    validation = MarkdownComposer.validate(config: {
      "output" => "markdown",
      "steps" => [],
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "replace_text",
          "mode" => "literal",
          "options" => [ "not", "an", "object" ]
        }
      ]
    }, sources: [])

    refute validation[:valid]
    diagnostic = validation[:diagnostics].find { |item| item[:code] == "transform.options_syntax" || item["code"] == "transform.options_syntax" }

    assert diagnostic
    assert_equal "transform[0].options", diagnostic[:path] || diagnostic["path"]
    assert_includes diagnostic[:message] || diagnostic["message"], "Options must be"
  end

  def test_nested_selector_accepts_compact_brace_style
    plan = MarkdownComposer::Plan.new(
      "steps" => [
        { "select" => "h2_section{p[first:1]{link[first:1]}}", "include" => "all", "action" => "set" }
      ]
    )

    select = plan.steps.first["select"]
    nested_paragraph = select["include"].first

    assert_equal "heading_2_section", select["type"]
    assert_equal "paragraph", nested_paragraph["type"]
    assert_equal({ "first" => 1 }, nested_paragraph["take"])
    assert_equal "link", nested_paragraph["include"].first["type"]
  end

end
