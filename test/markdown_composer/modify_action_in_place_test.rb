# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerModifyActionInPlaceTest < Minitest::Test
  def test_modify_target_in_place_with_buffer_include_all_replaces_selected_buffer_range
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[range:1..3]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h2_section[position:2]",
          "include" => "all",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Body", "to" => "Changed" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/## One\n\nBody one\.\n\n## Two\n\nChanged two\.\n\n## Three\n\nBody three\./, result.markdown)
    assert_equal 1, result.markdown.scan(/^## Two$/).count
    assert_equal 0, result.markdown.scan(/^## Two\n\nBody two\./).count
  end

  def test_modify_target_in_place_with_narrow_include_replaces_only_included_buffer_units
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[range:1..2]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h2_section[position:2]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "In Place",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/## One\n\nBody one\.\n\n### Two\n\nBody two\./, result.markdown)
    assert_equal 0, result.markdown.scan(/^## Two$/).count
    assert_equal 1, result.markdown.scan(/^Body two\.$/).count
  end

  def test_modify_target_in_place_replaces_multiple_included_units_in_buffer_order
    markdown = <<~MARKDOWN
      ## One

      Alpha paragraph.

      Beta paragraph.

      ## Two

      Gamma paragraph.
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "compose" => [
        { "select" => "h2_section[range:1..2]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h2_section[first:1]",
          "include" => "paragraph",
          "action" => "modify",
          "target" => "in place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "paragraph", "to" => "unit" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/## One\n\nAlpha unit\.\n\nBeta unit\.\n\n## Two\n\nGamma paragraph\./, result.markdown)
    assert_operator result.markdown.index("Alpha unit."), :<, result.markdown.index("Beta unit.")
    assert_operator result.markdown.index("Beta unit."), :<, result.markdown.index("## Two")
  end

  def test_modify_target_in_place_runs_transforms_once_across_multiple_ranges
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[range:1..3]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h2_section[position:1,2]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "heading_numbers", "mode" => "rebuild", "options" => { "levels" => [ "h2" ] } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/^## 1\. One$/, result.markdown)
    assert_match(/^## 2\. Two$/, result.markdown)
    refute_match(/^## 1\. Two$/, result.markdown)
  end

  def test_modify_target_in_place_handles_line_addressable_derived_units
    markdown = <<~MARKDOWN
      ## List

      - Alpha item
      - Beta item
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "compose" => [
        { "select" => "all", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "list_item[first:1]",
          "include" => "all",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "Alpha", "to" => "Changed" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "- Changed item"
    assert_includes result.markdown, "- Beta item"
    refute_includes result.markdown, "- Alpha item"
  end

  def test_modify_target_in_place_rejects_non_buffer_source
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        {
          "source" => "current",
          "select" => "h2_section[first:1]",
          "include" => "all",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Body", "to" => "Changed" } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "target.in_place_source_invalid" && error.path == "compose[0].source" }
  end

  def test_modify_target_in_place_rejects_previous_source_even_when_effective_source_is_buffer
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        { "source" => "buffer", "select" => "h2_section[first:1]", "include" => "all", "action" => "append" },
        {
          "source" => "previous",
          "select" => "h2_section[first:1]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "target.in_place_source_invalid" && error.path == "compose[2].source" }
  end

  def test_in_place_target_rejects_non_modify_actions
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h2_section[first:1]",
          "include" => "all",
          "action" => "append",
          "target" => "in_place"
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "target.in_place_action_invalid" && error.path == "compose[1].target" }
  end

  def test_modify_target_in_place_first_row_buffer_reports_clear_diagnostic
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        {
          "source" => "buffer",
          "select" => "h2_section[first:1]",
          "include" => "all",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Body", "to" => "Changed" } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "source.buffer_unavailable" && error.path == "compose[0].source" }
  end

  def test_modify_target_in_place_empty_buffer_selection_reports_clear_diagnostic
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => 'h2_section where title:equals("Missing")',
          "include" => "all",
          "action" => "modify",
          "target" => "in_place",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Body", "to" => "Changed" } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "target.in_place_selection_empty" && error.path == "compose[1]" }
  end

  def test_plan_normalizes_in_place_target_spellings
    targets = [
      MarkdownComposer::Plan.new("compose" => [ { "action" => "modify", "target" => "in_place" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "modify", "target" => "in place" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "modify", "target" => "In Place" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "modify", "target" => { "position" => "In Place" } } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "modify", "target" => { "type" => "in_place" } } ]).steps.first.fetch("target")
    ]

    assert targets.all? { |target| target == { "position" => "in_place" } }
  end

  private

  def heading_fixture
    <<~MD
      # Root

      ## One

      Body one.

      ## Two

      Body two.

      ## Three

      Body three.

      ## Four

      Body four.
    MD
  end
end
