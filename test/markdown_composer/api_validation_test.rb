# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerApiValidationTest < Minitest::Test
  def test_public_compose_api_returns_contract_shape
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" }
      ]
    })

    assert result.success?
    assert_equal "markdown", result.output
    assert_kind_of MarkdownComposer::CompositionBuffer, result.buffer
    assert_includes result.markdown, "##"
    assert_nil result.html
    assert_equal [], result.errors
    assert_kind_of Hash, result.stages
  end

def test_empty_plan_without_sources_outputs_empty_buffer
  result = MarkdownComposer.compose(sources: [], config: {})

  assert result.success?
  assert_equal "", result.markdown
  assert_empty result.errors
  assert_empty result.diagnostics
end

def test_empty_plan_passes_current_source_through
  markdown = "# Source\n\nBody\n"

  result = compose(markdown: markdown, config: {})

  assert result.success?
  assert_equal markdown, result.markdown
  assert_empty result.errors
end

def test_empty_compose_array_passes_current_source_through
  markdown = "# Source\n\nBody\n"

  result = compose(markdown: markdown, config: { "compose" => [] })

  assert result.success?
  assert_equal markdown, result.markdown
  assert_empty result.errors
end

def test_empty_compose_array_does_not_auto_select_explicit_source
  result = MarkdownComposer.compose(
    sources: [
      source(markdown: "# Explicit\n\nBody\n", key: "explicit-source", type: "explicit")
    ],
    config: { "compose" => [] }
  )

  assert result.success?
  assert_equal "", result.markdown
  assert_empty result.errors
end

def test_transform_only_plan_runs_against_current_source
  result = compose(
    markdown: "# Draft\n\nDraft body.\n",
    config: {
      "compose" => [],
      "transform" => [
        {
          "scope" => "output",
          "transform" => "replace_text",
          "mode" => "literal",
          "options" => { "from" => "Draft", "to" => "Final" }
        }
      ]
    }
  )

  assert result.success?, result.errors.map(&:to_h).inspect
  assert_equal "# Final\n\nFinal body.\n", result.markdown
end

def test_initial_buffer_still_wins_for_empty_plan
  result = compose(
    markdown: "# Source\n\nBody\n",
    config: {},
    options: { initial_buffer: "# Buffer\n\nBody\n" }
  )

  assert result.success?
  assert_equal "# Buffer\n\nBody\n", result.markdown
end

def test_normal_compose_rows_still_drive_output
  markdown = <<~MD
    # Full Source

    Intro.

    ## Selected

    Selected body.

    ## Ignored

    Ignored body.
  MD

  result = compose(
    markdown: markdown,
    config: {
      "compose" => [
        { "source" => "current", "select" => "h2_section[first:1]", "include" => "all", "action" => "set" }
      ]
    }
  )

  assert result.success?, result.errors.map(&:to_h).inspect
  assert_includes result.markdown, "## Selected"
  assert_includes result.markdown, "Selected body."
  refute_includes result.markdown, "# Full Source"
  refute_includes result.markdown, "## Ignored"
end

def test_empty_plan_reports_ambiguous_current_sources
  result = MarkdownComposer.compose(
    sources: [
      source(markdown: "# First\n", key: "first", type: "current"),
      source(markdown: "# Second\n", key: "second", type: "current")
    ],
    config: {}
  )

  refute result.success?
  assert_equal "", result.markdown
  assert result.errors.any? { |error| error.code == "source.current_ambiguous" }
end

  def test_registries_expose_contract_metadata
    registries = MarkdownComposer.registries

    assert registries.unit_tokens["heading_2_section"].supports?(:select)
    assert registries.unit_tokens["heading_2_section"].supports?(:include)
    assert registries.unit_tokens["section"].supports?(:select)
    assert registries.unit_tokens["section"].supports?(:include)
    assert registries.unit_tokens["section"].supports?(:target)
    assert registries.unit_tokens["section"].supports?(:scope)
    assert registries.unit_tokens["heading"].supports?(:select)
    assert registries.unit_tokens["heading"].supports?(:include)
    assert registries.unit_tokens["heading"].supports?(:target)
    assert registries.unit_tokens["heading"].supports?(:scope)
    refute registries.unit_tokens["body"]
    refute registries.unit_tokens["section_body"]
    assert_equal "section", registries.unit_tokens.normalise("sections")
    assert_equal "heading", registries.unit_tokens.normalise("headings")
    assert_equal "heading_2_section", registries.unit_tokens.normalise("h2_section")
    assert_equal "heading_2", registries.unit_tokens.normalise("h2")
    assert_equal "paragraph", registries.unit_tokens.normalise("p")
    assert_equal "link", registries.unit_tokens.normalise("a")
    assert_equal "image", registries.unit_tokens.normalise("img")
    assert_equal "list_item", registries.unit_tokens.normalise("li")
    assert registries.actions["replace"].support[:target_rule]
    assert_includes registries.transforms["replace_text"].support[:modes], "word"
    assert_equal :positive_integer, registries.take["first"].value_type
    assert_equal true, registries.take["random"].deterministic
    assert_equal "ranges", registries.take.normalise("range")
    assert_equal %w[contains starts_with ends_with equals matches], registries.where.predicates_for("text")
    assert registries.condition_fields["source_text"].field_take
    assert_equal :regex, registries.predicates["matches"].value_type
    assert_equal :many, registries.where_groups["all"].arity
    assert_equal registries.conditions, registries.where.condition_map
  end

end
