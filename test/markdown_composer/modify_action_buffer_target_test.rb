# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerModifyActionBufferTargetTest < Minitest::Test
  def test_modify_validates_nested_transform_options_at_compose_transform_path
    result = compose(config: {
      "compose" => [
        {
          "select" => "h2_section[first:1]",
          "include" => "heading_title",
          "action" => "modify",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 0 } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "transform.option_invalid" && error.path == "compose[0].transforms[0].options.by" }
  end

  def test_modify_runs_multiple_nested_transforms_in_order
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "One", "to" => "Summary" } },
            { "transform" => "heading_levels", "mode" => "normalise", "options" => { "to" => "h3" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "### Summary", result.markdown.strip
  end

  def test_transform_buffer_target_accepts_single_transform_hash_shape
    plan = MarkdownComposer::Plan.new(
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => {
            "transform" => "heading_levels",
            "mode" => "normalise",
            "options" => { "to" => "h3" }
          }
        }
      ]
    )

    transforms = plan.steps.last.fetch("transforms")

    assert_equal 1, transforms.length
    assert_equal "heading_levels", transforms.first.fetch("transform")
    assert transforms.first.fetch("_scope_missing")
  end

  def test_transform_buffer_target_accepts_array_transform_shape
    plan = MarkdownComposer::Plan.new(
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "One", "to" => "Two" } },
            { "transform" => "heading_levels", "mode" => "normalise", "options" => { "to" => "h3" } }
          ]
        }
      ]
    )

    transforms = plan.steps.last.fetch("transforms")

    assert_equal 2, transforms.length
    assert_equal %w[replace_text heading_levels], transforms.map { |transform| transform.fetch("transform") }
    assert transforms.all? { |transform| transform.fetch("_scope_missing") }
  end

  def test_transform_buffer_target_rejects_retired_modify_payload
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "modify" => {
            "transforms" => [
              { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Overview", "to" => "Summary" } }
            ]
          }
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "action.transform_definition_missing" && error.path == "compose[1].transforms" }
  end

  def test_modify_validates_nested_transform_options_at_step_path
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 0 } }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "transform.option_invalid" && error.path == "compose[1].transforms[0].options.by" }
  end

  def test_modify_can_run_explicit_output_scope_transform
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "copy", "target" => "End" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "scope" => "output", "transform" => "dedupe", "mode" => "source_node_id" }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 1, result.markdown.scan(/^## One$/).count
  end

  def test_modify_stages_are_recorded_inline_with_step_sequence
    result = compose(markdown: heading_fixture, config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "heading_levels", "mode" => "demote", "options" => { "by" => 1 } }
          ]
        }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "## One\n", result.stages.fetch("step_1")
    assert_equal "### One\n", result.stages.fetch("step_2")
    assert_equal "### One\n", result.stages.fetch("transform_1")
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
