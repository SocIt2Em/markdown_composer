# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerTransformRunnerFixtureTest < Minitest::Test
  def test_fixture_three_transform_can_insert_missing_top_level_overview_heading
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        {
          "select" => 'heading_2_section where none(title:equals("Table of Contents"); title:starts_with("Appendix"); title:contains("Addendum"))',
          "include" => [ "heading_title" ],
          "action" => "set"
        },
        {
          "select" => "heading_1_section[first:1]",
          "include" => [ "paragraph[first:1]" ],
          "action" => "append"
        },
        {
          "source" => { "type" => "buffer" },
          "select" => 'heading_2 where text:starts_with("1.1")',
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => 'heading_2 where text:starts_with("1.1")'
        },
        {
          "source" => { "type" => "buffer" },
          "select" => "paragraph[last:1]",
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => "paragraph[last:1]"
        },
        {
          "select" => "heading_1_section[first:1]",
          "include" => [
            "heading_title",
            'paragraph[first:1] where all(not(source_text[first:1]:contains("::-")); not(images:exists))'
          ],
          "action" => "prepend"
        }
      ],
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "Overview", "as" => "heading_1" }
        }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "# Overview", result.markdown.lines.first.strip
    assert_equal "# trunk2twig Apps System Manual v2", result.markdown.lines[1].strip
    assert_includes result.markdown, "This manual covers the trunk2twig Apps system"
    refute_includes result.markdown, "## 1.1 What Are Apps?"
    assert_includes result.stages, "transformed_markdown"
  end

  def test_fixture_three_transform_can_remove_second_top_level_heading_after_insertion
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        {
          "select" => 'heading_2_section where none(title:equals("Table of Contents"); title:starts_with("Appendix"); title:contains("Addendum"))',
          "include" => [ "heading_title" ],
          "action" => "set"
        },
        {
          "select" => "heading_1_section[first:1]",
          "include" => [ "paragraph[first:1]" ],
          "action" => "append"
        },
        {
          "source" => { "type" => "buffer" },
          "select" => 'heading_2 where text:starts_with("1.1")',
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => 'heading_2 where text:starts_with("1.1")'
        },
        {
          "source" => { "type" => "buffer" },
          "select" => "paragraph[last:1]",
          "include" => [ "all" ],
          "action" => "remove_buffer_target",
          "target" => "paragraph[last:1]"
        },
        {
          "select" => "heading_1_section[first:1]",
          "include" => [
            "heading_title",
            'paragraph[first:1] where all(not(source_text[first:1]:contains("::-")); not(images:exists))'
          ],
          "action" => "prepend"
        }
      ],
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "Overview", "as" => "heading_1" }
        },
        {
          "scope" => "heading_1[position:2]",
          "transform" => "remove_content",
          "mode" => "remove"
        }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "# Overview", result.markdown.lines.first.strip
    refute_includes result.markdown, "# trunk2twig Apps System Manual v2"
    assert_includes result.markdown, "This manual covers the trunk2twig Apps system"
    assert_includes result.markdown, "## 1.2 App Types (Critical)"
    refute_includes result.markdown, "## 1.1 What Are Apps?"
    assert_includes result.stages, "transform_2"
  end

  def test_fixture_three_transform_can_add_comment_strip_h2_numbers_and_insert_title_paragraphs
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => fixture_three_base_steps,
      "transforms" => [
        {
          "scope" => "output",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "Overview", "as" => "heading_1" }
        },
        {
          "scope" => "heading_1[position:2]",
          "transform" => "remove_content",
          "mode" => "remove"
        },
        {
          "scope" => "heading_1[first:1]",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => { "content" => "<!-- H1 added by Transform in MarkDown Composer -->", "as" => "comment" }
        },
        {
          "scope" => "heading_2",
          "transform" => "heading_numbers",
          "mode" => "strip",
          "options" => { "levels" => [ "heading_2" ] }
        },
        {
          "scope" => "heading_2",
          "transform" => "insert_after",
          "mode" => "insert",
          "options" => {
            "content" => "Hi Welecome to field[title], added by Transform from the md_composer gem",
            "as" => "paragraph"
          }
        },
        {
          "scope" => "heading_2_section[position:2,4]",
          "transform" => "append_content",
          "mode" => "insert",
          "options" => {
            "target" => "paragraph[position:1]",
            "content" => "Parent heading for field[title] is field[parent_section.title]",
            "as" => "paragraph"
          }
        }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal "<!-- H1 added by Transform in MarkDown Composer -->", result.markdown.lines[0].strip
    assert_equal "# Overview", result.markdown.lines[1].strip
    refute_includes result.markdown, "# trunk2twig Apps System Manual v2"
    refute_match(/^## \d/, result.markdown)
    assert_includes result.markdown, "## App Types (Critical)\nHi Welecome to App Types (Critical), added by Transform from the md_composer gem"
    assert_includes result.markdown, "## App Hierarchy: Root Apps & Sub-Apps\nHi Welecome to App Hierarchy: Root Apps & Sub-Apps, added by Transform from the md_composer gem\n\nParent heading for App Hierarchy: Root Apps & Sub-Apps is Overview"
    assert_includes result.markdown, "## The Four-Layer Access Control Model\nHi Welecome to The Four-Layer Access Control Model, added by Transform from the md_composer gem\n\nParent heading for The Four-Layer Access Control Model is Overview"
    assert_includes result.markdown, "## Key Files Reference\nHi Welecome to Key Files Reference, added by Transform from the md_composer gem"
    assert_equal result.markdown.scan(/^## /).count, result.markdown.scan(/^Hi Welecome to /).count
    assert_equal 2, result.markdown.scan(/^Parent heading for /).count
    assert_includes result.stages, "transform_6"
  end

  def test_fixture_three_transform_can_add_h3_for_second_paragraphs_and_mixed_numbering
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => fixture_three_base_steps,
      "transforms" => fixture_three_2_3_transforms + [
        {
          "scope" => "heading_2_section { paragraph[position:2] }",
          "transform" => "insert_before",
          "mode" => "insert",
          "options" => {
            "content" => "field[section.ancestor:heading_1.title] field[text[first:1]]",
            "as" => "heading_3"
          }
        },
        {
          "scope" => "heading_2, heading_3",
          "transform" => "heading_numbers",
          "mode" => "rebuild",
          "options" => {
            "levels" => [ "heading_2", "heading_3" ],
            "format" => "heading_1:decimal,heading_2:alpha,heading_3:roman"
          }
        }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## 1.a App Types (Critical)"
    assert_includes result.markdown, "## 1.b App Hierarchy: Root Apps & Sub-Apps"
    assert_includes result.markdown, "### 1.b.i Overview Parent\nParent heading for App Hierarchy: Root Apps & Sub-Apps is Overview"
    assert_includes result.markdown, "## 1.d The Four-Layer Access Control Model"
    assert_includes result.markdown, "### 1.d.i Overview Parent\nParent heading for The Four-Layer Access Control Model is Overview"
    assert_equal 21, result.markdown.scan(/^## 1\.[a-u] /).count
    assert_equal 2, result.markdown.scan(/^### 1\.[bd]\.i Overview Parent/).count
    assert_includes result.stages, "transform_8"
  end

  private

  def fixture_three_base_steps
    [
      {
        "select" => 'heading_2_section where none(title:equals("Table of Contents"); title:starts_with("Appendix"); title:contains("Addendum"))',
        "include" => [ "heading_title" ],
        "action" => "set"
      },
      {
        "select" => "heading_1_section[first:1]",
        "include" => [ "paragraph[first:1]" ],
        "action" => "append"
      },
      {
        "source" => { "type" => "buffer" },
        "select" => 'heading_2 where text:starts_with("1.1")',
        "include" => [ "all" ],
        "action" => "remove_buffer_target",
        "target" => 'heading_2 where text:starts_with("1.1")'
      },
      {
        "source" => { "type" => "buffer" },
        "select" => "paragraph[last:1]",
        "include" => [ "all" ],
        "action" => "remove_buffer_target",
        "target" => "paragraph[last:1]"
      },
      {
        "select" => "heading_1_section[first:1]",
        "include" => [
          "heading_title",
          'paragraph[first:1] where all(not(source_text[first:1]:contains("::-")); not(images:exists))'
        ],
        "action" => "prepend"
      }
    ]
  end

  def fixture_three_2_3_transforms
    [
      {
        "scope" => "output",
        "transform" => "insert_before",
        "mode" => "insert",
        "options" => { "content" => "Overview", "as" => "heading_1" }
      },
      {
        "scope" => "heading_1[position:2]",
        "transform" => "remove_content",
        "mode" => "remove"
      },
      {
        "scope" => "heading_1[first:1]",
        "transform" => "insert_before",
        "mode" => "insert",
        "options" => { "content" => "<!-- H1 added by Transform in MarkDown Composer -->", "as" => "comment" }
      },
      {
        "scope" => "heading_2",
        "transform" => "heading_numbers",
        "mode" => "strip",
        "options" => { "levels" => [ "heading_2" ] }
      },
      {
        "scope" => "heading_2",
        "transform" => "insert_after",
        "mode" => "insert",
        "options" => {
          "content" => "Hi Welecome to field[title], added by Transform from the md_composer gem",
          "as" => "paragraph"
        }
      },
      {
        "scope" => "heading_2_section[position:2,4]",
        "transform" => "append_content",
        "mode" => "insert",
        "options" => {
          "target" => "paragraph[position:1]",
          "content" => "Parent heading for field[title] is field[parent_section.title]",
          "as" => "paragraph"
        }
      }
    ]
  end
end
