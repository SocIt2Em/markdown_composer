# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerTransformRunnerFieldsTest < Minitest::Test
  def test_scoped_content_fields_cover_current_section_parent_code_and_mermaid
    markdown = <<~MD
      # Manual

      ## Diagrams

      Intro paragraph.

      ```ruby
      puts "hello"
      ```

      ### Flow

      ```mermaid
      flowchart TD
        A --> B
      ```

      ### Sequence

      ```mermaid
      sequenceDiagram
        Alice->>Bob: Hi
      ```
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        {
          "scope" => "paragraph[first:1]",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Section field[section.title], parent field[parent_section.title], text field[text]", "as" => "paragraph" }
        },
        {
          "scope" => "code_block[first:1]",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "Code field[language]: field[text]", "as" => "paragraph" }
        },
        {
          "scope" => 'mermaid where diagram_type:equals("flowchart")',
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "Mermaid field[diagram_type] in field[parent_section.title]", "as" => "paragraph" }
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Section Diagrams, parent Manual, text Intro paragraph."
    assert_includes result.markdown, "Code ruby: puts \"hello\""
    assert_includes result.markdown, "Mermaid flowchart in Diagrams"
    refute_includes result.markdown, "Mermaid sequence"
  end

  def test_scoped_content_fields_cover_universal_hierarchy_and_output_scope
    markdown = <<~MD
      # Manual

      ## Chapter

      ### Detail

      First detail paragraph.
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        {
          "scope" => "heading_3[first:1]",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => {
            "content" => "Current field[current.title]/field[current.text] type field[type] index field[index] lines field[start_line]-field[end_line] section field[section.title] level field[section.level] parent field[parent_section.title] alias field[section.parent.title] top field[section.parent.parent.title] h1 field[section.ancestor:heading_1.title] h2 field[section.ancestor:heading_2.title]",
            "as" => "paragraph"
          }
        },
        {
          "scope" => "output",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => { "content" => "Output field[type] has field[text]", "as" => "paragraph" }
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/Current Detail\/Detail type heading_3 index 1 lines \d+-\d+ section Detail level 3 parent Chapter alias Chapter top Manual h1 Manual h2 Chapter/, result.markdown)
    assert_includes result.markdown, "Output output has Manual"
  end

  def test_scoped_content_fields_cover_token_specific_fields
    markdown = <<~MD
      ---
      status: draft
      ---
      # Fields

      Paragraph with [Docs](https://example.test "Docs Title"), ![Logo](logo.png "Logo Title"), `inline_code`, and $a+b$.

      1. First item
      2. Second item

      | Name | Value |
      | --- | --- |
      | Alpha | One |

      ```Mermaid
      stateDiagram-v2
        [*] --> Ready
      ```
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "data_block[first:1]", "include" => "all", "action" => "set" },
        { "select" => "paragraph[first:1]", "include" => "all", "action" => "append" },
        { "select" => "ordered_list[first:1]", "include" => "all", "action" => "append" },
        { "select" => "table[first:1]", "include" => "all", "action" => "append" },
        { "select" => "mermaid[first:1]", "include" => "all", "action" => "append" }
      ],
      "transforms" => [
        { "scope" => "data_block[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Data field[format] field[location]: field[text]", "as" => "paragraph" } },
        { "scope" => "link[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Link field[text] field[href] field[title]", "as" => "paragraph" } },
        { "scope" => "image[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Image field[alt] field[src] field[title]", "as" => "paragraph" } },
        { "scope" => "ordered_list[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "List field[item_count] ordered field[ordered]", "as" => "paragraph" } },
        { "scope" => "list_item[position:2]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Item field[item_index]: field[text]", "as" => "paragraph" } },
        { "scope" => "table[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Table field[row_count]xfield[column_count]", "as" => "paragraph" } },
        { "scope" => "table_cell where text:equals(\"Alpha\")", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Cell field[row_index],field[column_index] field[section]: field[text]", "as" => "paragraph" } },
        { "scope" => "inline_code[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Inline field[text]", "as" => "paragraph" } },
        { "scope" => "inline_math[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Math field[text]", "as" => "paragraph" } },
        { "scope" => "mermaid[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Mermaid field[language] field[diagram_type]: field[text]", "as" => "paragraph" } }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Data yaml frontmatter: status: draft"
    assert_includes result.markdown, "Link Docs https://example.test Docs Title"
    assert_includes result.markdown, "Image Logo logo.png Logo Title"
    assert_includes result.markdown, "List 2 ordered true"
    assert_includes result.markdown, "Item 2: Second item"
    assert_includes result.markdown, "Table 2x2"
    assert_includes result.markdown, "Cell 2,1 table_body: Alpha"
    assert_includes result.markdown, "Inline inline_code"
    assert_includes result.markdown, "Math a+b"
    assert_includes result.markdown, "Mermaid mermaid state: stateDiagram-v2"
  end

  def test_content_options_parse_as_target_dedupe_and_skip_if_present
    markdown = <<~MD
      ## Overview

      First paragraph.

      Second paragraph.

      ## 7. Existing
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h2_section", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "output", "transform" => "insert_before", "mode" => "insert", "options" => { "content" => "# Literal text", "as" => "paragraph", "parse_as" => "text" } },
        { "scope" => "heading_2_section[first:1]", "transform" => "prepend_content", "mode" => "insert", "options" => { "target" => "paragraph[position:1]", "content" => "Before first paragraph", "as" => "paragraph" } },
        { "scope" => "heading_2", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Unique generated note", "as" => "paragraph", "dedupe" => true } },
        { "scope" => "heading_2", "transform" => "heading_numbers", "mode" => "add", "options" => { "levels" => [ "heading_2" ], "skip_if_present" => true, "start" => 3 } }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "\\# Literal text", result.markdown.lines.first.strip
    assert_operator result.markdown.index("Before first paragraph"), :<, result.markdown.index("First paragraph.")
    assert_equal 1, result.markdown.scan(/^Unique generated note$/).count
    assert_includes result.markdown, "## 3. Overview"
    assert_includes result.markdown, "## 7. Existing"
  end

  def test_multiline_transform_content_interpolates_scoped_fields
    markdown = <<~MD
      # Manual

      ## Alpha Section

      Intro paragraph with [Docs Link](/docs).

      ### Child Section

      Child paragraph.

      ```ruby
      puts "hello"
      ```
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        {
          "scope" => 'paragraph where text:contains("Intro paragraph")',
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => {
            "content" => "This is inserted field[text[first:2]]\n\nSection: field[section.title]\nParent: field[parent_section.title]\nTop: field[section.ancestor:heading_1.title]",
            "as" => "paragraph"
          }
        },
        {
          "scope" => "link[first:1]",
          "transform" => "replace_content",
          "mode" => "replace",
          "options" => {
            "content" => "This is inserted link field[text] -> field[href]\n\nInside field[section.title]",
            "as" => "paragraph"
          }
        },
        {
          "scope" => "code_block[first:1]",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => {
            "content" => "This is inserted code field[language]\n\n```ruby\nfield[text]\n```",
            "as" => "paragraph"
          }
        },
        {
          "scope" => "heading_3[first:1]",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => {
            "content" => "# This is inserted field[title]",
            "as" => "paragraph",
            "parse_as" => "text"
          }
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "This is inserted Intro paragraph"
    assert_includes result.markdown, "Section: Alpha Section"
    assert_includes result.markdown, "Parent: Manual"
    assert_includes result.markdown, "Top: Manual"
    assert_includes result.markdown, "This is inserted link Docs Link -> /docs"
    assert_includes result.markdown, "Inside Alpha Section"
    assert_includes result.markdown, "This is inserted code ruby"
    assert_includes result.markdown, "```ruby\nputs \"hello\"\n```"
    assert_includes result.markdown, "\\# This is inserted Child Section"
    refute_includes result.markdown, "field["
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
