# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerExecutorActionsTest < Minitest::Test
  def test_set_replaces_the_buffer
    result = compose(markdown: <<~MD, config: {
      ## Alpha

      A

      ## Beta

      B
    MD
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        { "select" => "h2_section[last:1]", "include" => "all", "action" => "set" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    refute_includes result.markdown, "Alpha"
    assert_includes result.markdown, "Beta"
  end

  def test_append_prepend_insert_replace_and_remove
    config = {
      "steps" => [
        { "select" => { "type" => "heading_2_section", "take" => { "first" => 1 } }, "include" => "all", "action" => "set" },
        { "select" => { "type" => "heading_2_section", "take" => { "last" => 1 } }, "include" => "heading_title", "action" => "append" },
        { "select" => { "type" => "heading_2_section", "take" => { "position" => 2 } }, "include" => "heading_title", "action" => "prepend" },
        { "select" => { "type" => "heading_2_section", "take" => { "position" => 3 } }, "include" => "heading_title", "action" => "insert_after", "target" => { "type" => "heading_2_section", "take" => { "first" => 1 } } },
        { "select" => { "type" => "heading_2_section", "take" => { "position" => 4 } }, "include" => "heading_title", "action" => "replace", "target" => { "type" => "heading_2_section", "take" => { "last" => 1 } } },
        { "action" => "remove_buffer_target", "target" => { "type" => "heading_3_section" } }
      ]
    }

    result = compose(markdown: fixture("md_composer_test_md_2.md"), config: config)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.scan(/^## /).count, :>=, 2
    assert_equal 0, result.markdown.scan(/^### /).count
  end

  def test_buffer_source_reselects_previous_output
    config = {
      "steps" => [
        { "select" => "h2_section[first:3]", "include" => "all", "action" => "set" },
        { "source" => { "type" => "buffer" }, "select" => { "type" => "heading_2_section", "take" => { "last" => 1 } }, "include" => "all", "action" => "set" }
      ]
    }

    result = compose(markdown: fixture("md_composer_test_md_2.md"), config: config)

    assert result.success?
    assert_equal 1, result.markdown.scan(/^## /).count
  end

  def test_inline_source_is_executable
    result = MarkdownComposer.compose(
      sources: [],
      config: {
        "steps" => [
          {
            "source" => { "type" => "inline", "markdown" => "## Inline\n\nHello" },
            "select" => "h2_section",
            "include" => "all",
            "action" => "set"
          }
        ]
      }
    )

    assert result.success?
    assert_includes result.markdown, "Inline"
  end

  def test_target_required_actions_are_validation_errors
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "action" => "replace" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "action.target_required" }
  end

  def test_insert_between_uses_two_ordered_anchors
    result = compose(markdown: <<~MD, config: {
      ## Start

      A

      ## Middle

      B

      ## End

      C
    MD
      "steps" => [
        { "select" => "heading_2_section", "include" => "all", "action" => "set" },
        {
          "source" => { "type" => "inline", "markdown" => "## Inserted\n\nX" },
          "select" => "h2_section",
          "include" => "all",
          "action" => "insert_between",
          "target" => "Between h2_section where title:contains(\"Middle\") and h2_section where title:contains(\"End\")"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.index("## Inserted"), :>, result.markdown.index("## Middle")
    assert_operator result.markdown.index("## Inserted"), :<, result.markdown.index("## End")
  end

  def test_move_with_include_all_moves_the_full_selected_buffer_section
    result = compose(markdown: <<~MD, config: {
      # Alpha

      Alpha intro.

      ## Alpha Child

      Child body.

      # Beta

      Beta body.
    MD
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" },
        { "source" => "buffer", "select" => "h1_section[first:1]", "include" => "all", "action" => "move", "target" => "end" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.index("# Alpha"), :>, result.markdown.index("# Beta")
    assert_operator result.markdown.index("## Alpha Child"), :>, result.markdown.index("# Alpha")
    assert_includes result.markdown, "Child body."
  end

  def test_move_respects_include_when_moving_buffer_content
    result = compose(markdown: <<~MD, config: {
      # Alpha

      Alpha intro.

      ## Alpha Child

      Child body.

      # Beta

      Beta body.
    MD
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" },
        {
          "source" => "buffer",
          "select" => "h1_section[first:1]",
          "include" => "heading_title, paragraph[first:1]",
          "action" => "move",
          "target" => "end"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    alpha_index = result.markdown.match(/^# Alpha/).begin(0)
    beta_index = result.markdown.match(/^# Beta/).begin(0)

    assert_operator result.markdown.index("## Alpha Child"), :<, beta_index
    assert_operator alpha_index, :>, beta_index
    assert_operator result.markdown.index("Alpha intro."), :>, alpha_index
    assert_operator result.markdown.index("Child body."), :<, alpha_index
  end

  def test_modify_runs_targeted_transform_definition
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Overview", "to" => "Summary" } }
          ]
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Summary"
  end

  def test_invalid_modify_transform_is_validation_error
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" },
        {
          "action" => "transform_buffer_target",
          "target" => "h2",
          "transforms" => [
            { "transform" => "unknown_transform", "mode" => "nope" }
          ]
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "transform.unknown" }
  end

  def test_origin_dedupe_keeps_single_source_node
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "set" },
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "copy", "target" => "End" }
      ],
      "transforms" => [
        { "scope" => "output", "transform" => "dedupe", "mode" => "source_node_id" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 1, result.markdown.scan(/^## /).count
    assert_equal 1, result.buffer.to_h[:origins].length
  end

  def test_origin_dedupe_does_not_restore_removed_content
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:2]", "include" => "heading_title", "action" => "set" },
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "copy", "target" => "End" }
      ],
      "transforms" => [
        { "scope" => "h2 where text:contains(\"Overview\")", "transform" => "remove_content", "mode" => "remove" },
        { "scope" => "output", "transform" => "dedupe", "mode" => "source_node_id" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 1, result.markdown.scan(/^## /).count
    refute_includes result.markdown, "Overview"
  end

  def test_action_target_compatibility_errors
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "action" => "insert_before", "target" => "After h2_section[first:1]" },
        { "action" => "remove_buffer_target", "target" => "End" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "target.placement_conflict" }
    assert result.errors.any? { |error| error.code == "target.selector_required" }
  end

  def test_destructive_actions_warn_when_targets_are_empty
    result = compose(markdown: "## Alpha\n\nBody\n\n## Beta\n\nMore\n", config: {
      "steps" => [
        { "select" => "heading_2_section", "include" => "all", "action" => "set" },
        { "select" => "paragraph[first:1]", "include" => "all", "action" => "replace", "target" => "heading_3_section" },
        { "action" => "remove_buffer_target", "target" => "heading_4_section" },
        { "source" => { "type" => "buffer" }, "select" => "heading_5_section", "action" => "move", "target" => "heading_2_section[first:1]" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    destructive_warnings = result.diagnostics.select { |diagnostic| diagnostic.code == "target.empty_destructive" }
    assert_equal 3, destructive_warnings.length
    assert_equal %w[replace remove_buffer_target move], destructive_warnings.map { |diagnostic| diagnostic.details.fetch(:action) }
    assert_includes result.markdown, "## Alpha"
    assert_includes result.markdown, "## Beta"
  end
end
