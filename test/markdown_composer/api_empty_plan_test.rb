# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerApiEmptyPlanTest < Minitest::Test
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
