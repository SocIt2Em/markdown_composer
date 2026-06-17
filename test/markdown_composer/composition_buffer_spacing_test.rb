# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerCompositionBufferSpacingTest < Minitest::Test
  SPACING_MARKDOWN = <<~MD
    # Manual

    ## Alpha

    Alpha one.

    Alpha two.

    Alpha three.

    ## Beta

    Beta one.

    Beta two.

    Beta three.

    ## Gamma

    Gamma one.

    Gamma two.

    Gamma three.
  MD

  def test_compose_row_stages_keep_selected_paragraphs_as_markdown_blocks
    result = compose(markdown: SPACING_MARKDOWN, options: { stages: true }, config: {
      "steps" => [
        { "select" => "h2_section[range:2..-1]", "include" => "p[first:2]", "action" => "set" },
        { "select" => "h2_section[first:1]", "include" => "p[first:1]", "action" => "append" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.stages.fetch("step_1"), "Beta one.\n\nBeta two.\n\nGamma one.\n\nGamma two."
    refute_includes result.stages.fetch("step_1"), "Beta one.\nBeta two."
    assert_includes result.stages.fetch("step_2"), "Gamma two.\n\nAlpha one."
  end

  def test_final_markdown_and_html_render_selected_paragraphs_separately
    result = compose(markdown: SPACING_MARKDOWN, config: {
      "output" => "html",
      "steps" => [
        { "select" => "h2_section[range:2..-1]", "include" => "p[first:2]", "action" => "set" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Beta one.\n\nBeta two.\n\nGamma one.\n\nGamma two."
    refute_includes result.markdown, "Beta one.\nBeta two."
    assert_includes result.html, "<p>Beta one.</p>"
    assert_includes result.html, "<p>Beta two.</p>"
  end

  def test_replace_and_insert_actions_do_not_collapse_paragraph_blocks
    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Target\n\nOriginal one.\n\nOriginal two.", key: "current", type: "current"),
        source(markdown: "Replacement one.\n\nReplacement two.", key: "replacement", type: "explicit"),
        source(markdown: "Inserted one.\n\nInserted two.", key: "inserted", type: "explicit")
      ],
      config: {
        "steps" => [
          { "source" => { "type" => "current" }, "select" => "h2_section", "include" => "all", "action" => "set" },
          {
            "source" => { "type" => "explicit", "key" => "replacement" },
            "select" => "paragraph",
            "include" => "all",
            "action" => "replace",
            "target" => 'paragraph where text:contains("Original one")'
          },
          {
            "source" => { "type" => "explicit", "key" => "inserted" },
            "select" => "paragraph",
            "include" => "all",
            "action" => "insert_after",
            "target" => 'paragraph where text:contains("Replacement two")'
          }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Replacement one.\n\nReplacement two.\n\nInserted one.\n\nInserted two.\n\nOriginal two."
    refute_includes result.markdown, "Replacement one.\nReplacement two."
    refute_includes result.markdown, "Inserted one.\nInserted two."
  end

  def test_lists_tables_fenced_blocks_math_comments_and_html_keep_valid_boundaries
    markdown = <<~MD
      ## Mixed

      - One
      - Two
      - Three

      | Name | State |
      | --- | --- |
      | Alpha | ready |

      ```ruby
      puts "hello"
      ```

      ```yaml
      title: Example
      ```

      ```mermaid
      flowchart TD
        A --> B
      ```

      $$
      a^2 + b^2 = c^2
      $$

      > Quoted line

      <!-- composer note -->

      <div>Raw</div>
    MD

    list_result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "list_item[first:2]", "include" => "all", "action" => "set" }
      ]
    })
    assert result_successful?(list_result)
    assert_equal "- One\n- Two\n", list_result.markdown

    all_result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h2_section", "include" => "all", "action" => "set" }
      ]
    })

    assert result_successful?(all_result)
    assert_includes all_result.markdown, "- One\n- Two\n- Three"
    assert_includes all_result.markdown, "| Name | State |\n| --- | --- |\n| Alpha | ready |"
    assert_includes all_result.markdown, "```ruby\nputs \"hello\"\n```"
    assert_includes all_result.markdown, "```yaml\ntitle: Example\n```"
    assert_includes all_result.markdown, "```mermaid\nflowchart TD\n  A --> B\n```"
    assert_includes all_result.markdown, "$$\na^2 + b^2 = c^2\n$$"
    assert_includes all_result.markdown, "> Quoted line"
    assert_includes all_result.markdown, "<!-- composer note -->"
    assert_includes all_result.markdown, "<div>Raw</div>"
    assert_equal 1, all_result.markdown.scan("- One").length
    assert_equal 1, all_result.markdown.scan("| Alpha | ready |").length
  end

  private

  def result_successful?(result)
    result.success? || flunk(result.errors.map(&:to_h).inspect)
  end
end
