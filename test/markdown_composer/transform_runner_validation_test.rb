# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerTransformRunnerValidationTest < Minitest::Test
  def test_source_node_dedupe_preserves_distinct_sources_with_same_text
    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Same\n\nA\n", key: "a", type: "explicit"),
        source(markdown: "## Same\n\nB\n", key: "b", type: "explicit")
      ],
      config: {
        "steps" => [
          { "source" => { "type" => "explicit", "key" => "a" }, "select" => "h2_section", "include" => "heading_title", "action" => "set" },
          { "source" => { "type" => "explicit", "key" => "b" }, "select" => "h2_section", "include" => "heading_title", "action" => "append" }
        ],
        "transforms" => [
          { "scope" => "output", "transform" => "dedupe", "mode" => "source_node_id" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 2, result.markdown.scan(/^## Same$/).count
  end

  def test_transform_validation_rejects_unknown_options_bad_numbers_and_markdown_sanitise
    result = compose(config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" } ],
      "transforms" => [
        { "scope" => "p", "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "a", "to" => "b", "surprise" => true } },
        { "scope" => "h2", "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 0 } },
        { "scope" => "output", "transform" => "sanitise", "mode" => "block_safe" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "transform.option_unknown" }
    assert result.errors.any? { |error| error.code == "transform.option_invalid" }
    assert result.errors.any? { |error| error.code == "transform.output_invalid" }
  end

  def test_transform_validation_rejects_liquid_style_content_tokens
    result = compose(config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" } ],
      "transforms" => [
        {
          "scope" => "h2",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Hi {{ title }}", "as" => "paragraph" }
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.message.include?("template braces") }
  end

  def test_transform_validation_rejects_unknown_scoped_content_fields
    result = compose(config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" } ],
      "transforms" => [
        {
          "scope" => "h2",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Hi field[current.nope]", "as" => "paragraph" }
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.message.include?("field[current.nope]") }
  end

  def test_transform_validation_rejects_invalid_content_options_and_ancestor_fields
    result = compose(config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" } ],
      "transforms" => [
        {
          "scope" => "h2",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Bad parse", "as" => "paragraph", "parse_as" => "docx" }
        },
        {
          "scope" => "h2",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Bad field[section.ancestor:nope.title]", "as" => "paragraph" }
        },
        {
          "scope" => "h2",
          "transform" => "replace_content",
          "mode" => "replace",
          "options" => { "content" => "No dedupe here", "as" => "paragraph", "dedupe" => true }
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.message.include?("parse_as") }
    assert result.errors.any? { |error| error.message.include?("field[section.ancestor:nope.title]") }
    assert result.errors.any? { |error| error.code == "transform.option_unknown" && error.path.end_with?(".options.dedupe") }
  end

end
