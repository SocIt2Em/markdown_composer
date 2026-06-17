# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerSelectionTakeWhereTest < Minitest::Test
  def setup
    @index = MarkdownComposer::DocumentIndex.build(source(markdown: fixture("md_composer_test_md_3.md")))
    @resolver = MarkdownComposer::SelectionResolver.new(index: @index)
  end

  def test_select_heading_sections_and_heading_nodes_are_distinct
    sections = @resolver.resolve({ "type" => "heading_2_section", "take" => { "first" => 2 } })
    headings = @resolver.resolve({ "type" => "heading_2", "take" => { "first" => 2 } })

    assert_equal 2, sections.length
    assert_equal 2, headings.length
    assert sections.all? { |unit| unit.respond_to?(:heading_node) }
    assert headings.all? { |unit| unit.is_a?(MarkdownComposer::ComposerNode) }
  end

  def test_generic_section_and_heading_selectors_are_source_ordered
    markdown = <<~MARKDOWN
      # Prelude

      Lead paragraph.

      ### Deep Child

      Deep paragraph.

      ## Overview

      Overview paragraph.

      ### Nested Child

      Nested paragraph.

      # Later

      Later paragraph.

      ## Introduction

      Introduction paragraph.

      #### Tail

      Tail paragraph.
    MARKDOWN
    resolver = MarkdownComposer::SelectionResolver.new(index: MarkdownComposer::DocumentIndex.build(source(markdown: markdown)))

    sections = resolver.resolve({ "type" => "section" })
    headings = resolver.resolve({ "type" => "heading" })

    assert_equal [ "Prelude", "Deep Child", "Overview", "Nested Child", "Later", "Introduction", "Tail" ], sections.map(&:title_text)
    assert_equal sections.map(&:title_text), headings.map(&:text)
    assert_equal "Prelude", resolver.resolve({ "type" => "section", "take" => { "first" => 1 } }).first.title_text
    assert_equal "Deep Child", resolver.resolve({ "type" => "section", "take" => { "position" => 2 } }).first.title_text
    assert_equal [ "Deep Child", "Overview", "Nested Child", "Later", "Introduction", "Tail" ], resolver.resolve({ "type" => "section", "take" => { "ranges" => [ { "from" => 2, "to" => -1 } ] } }).map(&:title_text)
    assert_equal [ "Deep Child", "Overview", "Nested Child", "Later", "Introduction", "Tail" ], resolver.resolve({ "type" => "section", "take" => { "except" => [ 1 ] } }).map(&:title_text)
    assert_equal "Prelude", resolver.resolve({ "type" => "heading", "take" => { "first" => 1 } }).first.text
    assert_equal "Deep Child", resolver.resolve({ "type" => "heading", "take" => { "position" => 2 } }).first.text
    assert_equal [ "Deep Child", "Overview", "Nested Child", "Later", "Introduction", "Tail" ], resolver.resolve({ "type" => "heading", "take" => { "ranges" => [ { "from" => 2, "to" => -1 } ] } }).map(&:text)
  end

  def test_generic_section_where_runs_before_take
    markdown = <<~MARKDOWN
      # Prelude

      Lead paragraph.

      ### Deep Child

      Deep paragraph.

      ## Overview

      Overview paragraph.

      ### Nested Child

      Nested paragraph.

      # Later

      Later paragraph.

      ## Introduction

      Introduction paragraph.

      #### Tail

      Tail paragraph.
    MARKDOWN
    resolver = MarkdownComposer::SelectionResolver.new(index: MarkdownComposer::DocumentIndex.build(source(markdown: markdown)))

    matches = resolver.resolve({
      "type" => "section",
      "where" => { "any" => [
        { "field" => "position", "operator" => "equals", "value" => 2 },
        { "field" => "position", "operator" => "equals", "value" => 4 },
        { "field" => "position", "operator" => "range", "from" => 6, "to" => -1 },
        { "field" => "title", "operator" => "contains", "value" => "Introduction" }
      ] },
      "take" => { "first" => 2 }
    })

    assert_equal [ "Deep Child", "Nested Child" ], matches.map(&:title_text)
  end

  def test_where_predicates_and_groups_filter_sections
    matches = @resolver.resolve({
      "type" => "heading_2_section",
      "where" => { "any" => [
        { "field" => "title", "operator" => "contains", "value" => "App" },
        { "field" => "links", "operator" => "exists" }
      ] }
    })

    assert_operator matches.length, :>, 0
  end

  def test_where_matches_regex_runs_by_default
    result = compose(markdown: "## API\n\nGET /docs\n\nPOST /docs\n", config: {
      "steps" => [
        {
          "select" => 'paragraph where text:matches("^GET")',
          "include" => "all",
          "action" => "set"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "GET /docs"
    refute_includes result.markdown, "POST /docs"
  end

  def test_invalid_where_regex_is_validation_error
    result = compose(markdown: "## API\n\nGET /docs\n", config: {
      "steps" => [
        {
          "select" => 'paragraph where text:matches("[")',
          "include" => "all",
          "action" => "set"
        }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "where.regex_invalid" }
  end

  def test_bracketed_source_text_where_can_exclude_first_token_before_take
    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: {
      "steps" => [
        {
          "select" => { "type" => "heading_1_section", "take" => { "first" => 1 } },
          "include" => [
            { "type" => "heading_title" },
            {
              "type" => "paragraph",
              "where" => { "all" => [
                { "not" => { "field" => "source_text", "field_take" => { "first" => 1 }, "operator" => "contains", "value" => "::-" } },
                { "not" => { "field" => "images", "operator" => "exists" } }
              ] },
              "take" => { "first" => 1 }
            }
          ],
          "action" => "set"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "# trunk2twig Apps System Manual v2"
    assert_includes result.markdown, "This manual covers the trunk2twig Apps system"
    refute_includes result.markdown, "Badge::-Apps Manual"
  end

  def test_bracketed_source_text_where_allows_later_inline_marker
    markdown = <<~MARKDOWN
      # Manual

      Badge::-inline-first(role:badge)

      This paragraph mentions Badge::-later after the first token.
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "steps" => [
        {
          "select" => { "type" => "heading_1_section", "take" => { "first" => 1 } },
          "include" => [
            { "type" => "paragraph", "where" => "not(source_text[first:1]:contains(\"::-\"))", "take" => { "first" => 1 } }
          ],
          "action" => "set"
        }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "This paragraph mentions Badge::-later"
    refute_includes result.markdown, "Badge::-inline-first"
  end

  def test_take_modes_are_1_based_and_ordered
    all = @resolver.resolve({ "type" => "heading_2_section" })
    selected = @resolver.resolve({ "type" => "heading_2_section", "take" => { "position" => [ 1, -1 ], "ranges" => [ { "from" => 2, "to" => 3 } ] } })

    assert_equal all.first.id, selected.first.id
    assert_includes selected.map(&:id), all.last.id
    assert_equal selected.map(&:source_position).sort, selected.map(&:source_position)
  end

  def test_include_is_evaluated_per_selected_section
    config = {
      "steps" => [
        {
          "select" => { "type" => "heading_2_section", "take" => { "first" => 2 } },
          "include" => [
            { "type" => "heading_title" },
            { "type" => "paragraph", "take" => { "first" => 1 } },
            { "type" => "heading_3_section", "include" => [ { "type" => "heading_title" }, { "type" => "paragraph", "take" => { "first" => 1 } } ] }
          ],
          "action" => "set"
        }
      ]
    }

    result = compose(markdown: fixture("md_composer_test_md_3.md"), config: config)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.scan(/^## /).count, :>=, 1
    assert_operator result.markdown.scan(/^### /).count, :>=, 1
  end

  def test_include_all_emits_container_blocks_once_without_derived_query_nodes
    markdown = <<~MARKDOWN
      ## Data

      - Alpha
      - Beta

      1. One
      2. Two

      | Name | Status |
      | --- | --- |
      | Alpha | Ready |

      ### Child

      Child paragraph.
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "heading_2_section", "include" => "all", "action" => "set" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_equal 1, result.markdown.scan(/^- Alpha$/).count
    assert_equal 1, result.markdown.scan(/^- Beta$/).count
    assert_equal 1, result.markdown.scan(/^1\. One$/).count
    assert_equal 1, result.markdown.scan(/^2\. Two$/).count
    assert_equal 1, result.markdown.scan(/^\| Name \| Status \|$/).count
    assert_equal 1, result.markdown.scan(/^\| Alpha \| Ready \|$/).count
    refute_includes result.markdown, "Name\nStatus"
    refute_includes result.markdown, "Alpha\nReady"
  end

  def test_generic_section_exclusion_removes_child_sections_at_any_heading_level
    markdown = <<~MARKDOWN
      # Parent

      Parent lead.

      ### Direct Deep Child

      Direct child content.

      ## Later Child

      Later child content.
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h1_section[first:1]", "include" => "all except section", "action" => "set" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "# Parent"
    assert_includes result.markdown, "Parent lead."
    refute_includes result.markdown, "### Direct Deep Child"
    refute_includes result.markdown, "Direct child content."
    refute_includes result.markdown, "## Later Child"
    refute_includes result.markdown, "Later child content."
  end

  def test_generic_section_exclusion_take_and_nested_include
    markdown = <<~MARKDOWN
      # Parent

      Parent lead.

      ## First Child

      First child content.

      ### Grandchild

      Grandchild content.

      ## Second Child

      Second child content.
    MARKDOWN

    except_result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h1_section[first:1]", "include" => "all except section[first:1]", "action" => "set" }
      ]
    })

    assert except_result.success?, except_result.errors.map(&:to_h).inspect
    refute_includes except_result.markdown, "## First Child"
    refute_includes except_result.markdown, "First child content."
    refute_includes except_result.markdown, "### Grandchild"
    assert_includes except_result.markdown, "## Second Child"
    assert_includes except_result.markdown, "Second child content."

    nested_result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h1_section[first:1]", "include" => "section[first:2] { heading_title; paragraph[first:1] }", "action" => "set" }
      ]
    })

    assert nested_result.success?, nested_result.errors.map(&:to_h).inspect
    assert_includes nested_result.markdown, "## First Child"
    assert_includes nested_result.markdown, "First child content."
    assert_includes nested_result.markdown, "### Grandchild"
    assert_includes nested_result.markdown, "Grandchild content."
    refute_includes nested_result.markdown, "## Second Child"
  end

  def test_derived_list_items_and_table_cells_remain_explicitly_selectable
    markdown = <<~MARKDOWN
      ## Data

      - Alpha
      - Beta

      | Name | Status |
      | --- | --- |
      | Alpha | Ready |
    MARKDOWN

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "list_item[first:1]", "include" => "all", "action" => "set" },
        { "select" => "table_cell where text:equals(\"Ready\")", "include" => "all", "action" => "append" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "- Alpha"
    assert_includes result.markdown, "Ready"
  end

  def test_empty_selection_is_diagnostic_not_hard_error
    result = compose(config: {
      "steps" => [
        { "select" => { "type" => "heading_2_section", "where" => { "field" => "title", "operator" => "contains", "value" => "No Such Section" } }, "action" => "set" }
      ]
    })

    assert result.success?
    assert result.diagnostics.any? { |diagnostic| diagnostic.code == "selection.empty" }
  end
end
