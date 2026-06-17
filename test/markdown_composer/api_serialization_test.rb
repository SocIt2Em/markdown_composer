# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerApiSerializationTest < Minitest::Test
  def test_yaml_round_trip_normalises_aliases
    plan = MarkdownComposer.parse_yaml(<<~YAML)
      output: markdown
      compose:
        - source: current
          select: h2_section[first:1]
          include: title, p[first:1]
          action: append
      transform:
        - scope: h2
          transform: replace_text
          mode: word
          options:
            from: Overview
            to: Summary
    YAML

    assert_equal "heading_2_section", plan.steps.first["select"]["type"]
    assert_equal "heading_title", plan.steps.first["include"].first["type"]
    assert_equal "paragraph", plan.steps.first["include"].last["type"]
    assert_equal "heading_2", plan.transforms.first["scope"]["type"]
    assert_includes MarkdownComposer.to_yaml(plan), "heading_2_section"
    assert_includes MarkdownComposer.to_yaml(plan), "compose:"
    assert_includes MarkdownComposer.to_yaml(plan), "transform:"
  end

  def test_legacy_steps_and_transforms_are_accepted_but_not_emitted
    normalized = MarkdownComposer.normalise(
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "output", "transform" => "dedupe", "mode" => "normalised_text", "options" => {} }
      ]
    )

    assert normalized.key?("compose")
    assert normalized.key?("transform")
    refute normalized.key?("steps")
    refute normalized.key?("transforms")
  end

  def test_json_round_trip_normalises_aliases
    plan = MarkdownComposer.parse_rows([
      { source: :current, select: "h2_section[first:1]", include: "p[first:1]", action: :set }
    ])

    json = MarkdownComposer.to_json(plan)
    parsed = MarkdownComposer.parse_json(json)

    assert_includes json, "heading_2_section"
    assert_equal "heading_2_section", parsed.steps.first["select"]["type"]
    assert_equal "paragraph", parsed.steps.first["include"].first["type"]
    assert_equal "set", parsed.steps.first["action"]
    assert_includes MarkdownComposer.to_yaml(plan), "action: set"
  end

  def test_json_parse_errors_return_invalid_plan_diagnostics
    plan = MarkdownComposer.parse_json("{not valid")

    assert plan.diagnostics.any_errors?
    assert_equal "json.syntax", plan.diagnostics.errors.first.code
  end

  def test_parse_rows_builds_normalised_plan
    plan = MarkdownComposer.parse_rows([
      { "Source" => "current", "Select" => "h2[first:1]", "Action" => "set" }
    ])

    assert_equal "current", plan.steps.first["source"]["type"]
    assert_equal "heading_2", plan.steps.first["select"]["type"]
    assert_equal "set", plan.steps.first["action"]
  end

  def test_omitted_action_defaults_to_set
    plan = MarkdownComposer::Plan.new(
      "steps" => [
        { "source" => "current", "select" => "h2[first:1]", "include" => "all" }
      ]
    )

    assert_equal "set", plan.steps.first["action"]
  end

  def test_block_plan_dsl_builds_and_executes_plan
    markdown = <<~MD
      # Manual

      Intro paragraph.

      ## Table of Contents

      TOC

      ## 1.1 First

      Body

      ## 1.2 Second

      Body
    MD

    plan = MarkdownComposer.plan do
      from :current
      select 'heading_2_section where none(title:equals("Table of Contents"))'
      include 'heading_title'
      set

      from :current
      select 'heading_1_section[first:1]'
      include 'paragraph[first:1]'
      append

      from :buffer
      select 'heading_2 where text:starts_with("1.1")'
      remove_buffer_target
    end

    assert_equal "heading_2_section", plan.steps.first["select"]["type"]
    assert_equal "buffer", plan.steps.last["source"]["type"]
    assert_equal "remove_buffer_target", plan.steps.last["action"]
    assert_includes MarkdownComposer.to_yaml(plan), "heading_1_section"

    result = MarkdownComposer.compose(
      sources: [ { key: "current", type: "current", markdown: markdown } ],
      plan: plan
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    refute_includes result.markdown, "1.1 First"
    assert_includes result.markdown, "## 1.2 Second"
    assert_includes result.markdown, "Intro paragraph."
  end

  def test_compose_requires_config_or_plan
    error = assert_raises(ArgumentError) do
      MarkdownComposer.compose(sources: [])
    end

    assert_equal "provide config: or plan:", error.message
  end

end
