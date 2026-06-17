# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerModifyActionTest < Minitest::Test
  def test_modify_with_no_target_appends_transformed_source_fragment
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "select" => "h2_section[position:2]",
          "include" => "heading_title",
          "action" => "modify",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.index("## One"), :<, result.markdown.index("### Two")
    assert_includes result.markdown, "Body one."
  end

  def test_modify_target_start_prepends_transformed_source_fragment
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[position:2]", "include" => "all", "action" => "set" },
        {
          "select" => "h2_section[first:1]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "start",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/\A### One\n\n## Two/, result.markdown)
  end

  def test_modify_target_whole_output_replaces_the_buffer
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "select" => "h2_section[position:2]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "whole output",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "### Two", result.markdown.strip
  end

  def test_plan_normalizes_output_target_spellings
    targets = [
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => "whole output" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => "whole_output" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => "Whole_Output" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => "output" } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => { "position" => "whole output" } } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => { "position" => "whole_output" } } ]).steps.first.fetch("target"),
      MarkdownComposer::Plan.new("compose" => [ { "action" => "set", "target" => { "position" => "output" } } ]).steps.first.fetch("target")
    ]

    assert targets.all? { |target| target == { "position" => "output" } }
  end

  def test_modify_target_after_buffer_selector_inserts_transformed_source_fragment
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "select" => "h2_section[position:2]",
          "include" => "heading_title",
          "action" => "modify",
          "target" => "after h2",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/## One\n\n### Two\n\nBody one\./, result.markdown)
  end

  def test_modify_transform_scope_omission_defaults_to_temporary_fragment_output
    result = compose(markdown: heading_fixture, config: {
      "compose" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "select" => "h2_section[position:2]",
          "include" => "all",
          "action" => "modify",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Body", "to" => "Changed" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Body one."
    assert_includes result.markdown, "Changed two."
  end

  def test_modify_uses_target_as_transform_scope_when_nested_scope_is_missing
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[range:2..4]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 0, result.markdown.scan(/^## /).count
    assert_equal 3, result.markdown.scan(/^### /).count
    assert_includes result.markdown, "### Two"
    assert_includes result.markdown, "### Four"
  end

  def test_modify_runs_before_later_compose_rows_reselect_buffer
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[range:2..4]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        },
        {
          "source" => { "type" => "buffer" },
          "select" => 'h3_section where title:equals("Two")',
          "include" => "heading_title",
          "action" => "append"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 2, result.markdown.scan(/^### Two$/).count
    refute_match(/^## Two$/, result.markdown)
  end

  def test_modify_explicit_nested_scope_overrides_action_target
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            {
              "scope" => "p",
              "transform" => "replace_text",
              "mode" => "word",
              "options" => { "from" => "Body", "to" => "Changed" }
            }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## One"
    assert_includes result.markdown, "Changed one."
  end

  def test_modify_validates_missing_target_and_missing_definition
    missing_target = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Overview", "to" => "Summary" } }
          ]
        }
      ]
    })
    missing_definition = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        { "action" => "transform_buffer_target", "target" => "h2" }
      ]
    })

    refute missing_target.success?
    assert missing_target.errors.any? { |error| error.code == "action.target_required" }
    refute missing_definition.success?
    assert missing_definition.errors.any? { |error| error.code == "action.transform_definition_missing" }
  end

  def test_modify_supports_content_insertion_with_scoped_field_templates
    result = compose(markdown: "## Alpha\n\nLead paragraph.\n", config: {
      "steps" => [
        { "select" => "h2_section", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "p[first:1]",
          "transforms" => [
            {
              "transform" => "insert_after",
              "mode" => "insert",
              "options" => { "content" => "Echo: field[text]", "as" => "p" }
            }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/Lead paragraph\.\n\nEcho: Lead paragraph\./, result.markdown)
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
