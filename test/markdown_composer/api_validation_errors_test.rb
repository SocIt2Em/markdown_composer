# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerApiValidationErrorsTest < Minitest::Test
  def test_validation_rejects_disabled_context_and_invalid_take
    result = compose(config: {
      "steps" => [
        { "select" => { "type" => "content", "take" => { "position" => 0 } }, "action" => "set" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "token.unsupported" }
    assert result.errors.any? { |error| error.code == "take.invalid" }
  end

  def test_validation_rejects_old_take_action
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "take" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "action.unknown" }
  end

  def test_validation_rejects_retired_buffer_action_names
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "remove", "target" => "h2" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "action.unknown" }
  end

  def test_validation_messages_include_row_field_and_spelling_hints
    result = compose(config: {
      "steps" => [
        { "select" => "heading_2_section[first:1]", "include" => "heading_title", "action" => "set" },
        { "select" => "heading_1_secton[first:1]", "include" => "paragraph[frist:1]", "action" => "append" },
        { "select" => "heading_1_section[first:1]", "include" => 'paragraph[first:1] wher not(source_text[first:1]:contains("::-"))', "action" => "prepend" }
      ]
    })

    refute result.success?
    assert_empty result.markdown

    messages = result.errors.map(&:message)
    assert messages.any? { |message| message.include?("Row 2 select") && message.include?("heading_1_section") }
    assert messages.any? { |message| message.include?("Row 2 include[0].take") && message.include?('"first"') }
    assert messages.any? { |message| message.include?("Row 3 include[0]") && message.include?("where") && message.include?("misspelled") }
  end

  def test_mermaid_math_inline_math_and_comments_are_enabled_by_default
    result = compose(markdown: <<~MD, config: {
      ## Tokens

      ```mermaid
      flowchart TD
        A --> B
      ```

      $$
      x = y + 1
      $$

      Inline math $a+b$ appears here.

      <!-- preserved comment -->
    MD
      "steps" => [
        { "select" => "mermaid", "include" => "all", "action" => "set" },
        { "select" => "math_block", "include" => "all", "action" => "append" },
        { "select" => "inline_math", "include" => "all", "action" => "append" },
        { "select" => "comment", "include" => "all", "action" => "append" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "flowchart TD"
    assert_includes result.markdown, "x = y + 1"
    assert_includes result.markdown, "$a+b$"
    assert_includes result.markdown, "<!-- preserved comment -->"

    capabilities = MarkdownComposer.capabilities
    %w[mermaid math_block inline_math comment].each do |token|
      entry = capabilities.fetch("unit_tokens").find { |candidate| candidate.fetch("token") == token }
      assert_equal true, entry.fetch("enabled")
      assert_equal "normal", entry.fetch("support_status")
    end

    %w[section heading].each do |token|
      entry = capabilities.fetch("unit_tokens").find { |candidate| candidate.fetch("token") == token }
      assert_equal true, entry.fetch("enabled")
      assert_equal "normal", entry.fetch("support_status")
    end
  end

  def test_validation_gates_adapter_policy_tokens
    adapter_result = compose(config: {
      "steps" => [
        { "select" => "raw_html", "action" => "set" }
      ]
    })
    refute adapter_result.success?
    assert adapter_result.errors.any? { |error| error.code == "token.unsupported" }
  end

  def test_first_row_buffer_source_requires_existing_output
    result = MarkdownComposer.compose(
      sources: [],
      config: {
        "steps" => [
          { "source" => "buffer", "select" => "all", "include" => "all", "action" => "set" }
        ]
      }
    )

    refute result.success?
    assert result.errors.any? { |error| error.code == "source.buffer_unavailable" }
  end

  def test_initial_buffer_allows_first_row_buffer_source
    result = MarkdownComposer.compose(
      sources: [],
      config: {
        "steps" => [
          { "source" => "buffer", "select" => "h2_section", "include" => "heading_title", "action" => "set" }
        ]
      },
      options: { initial_buffer: "## Existing\n\nBody\n" }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Existing"
  end
end
