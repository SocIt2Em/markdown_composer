# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerTransformRunnerTest < Minitest::Test
  def test_replace_text_links_and_heading_levels_run_in_order
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "h2", "transform" => "replace_text", "mode" => "word", "options" => { "from" => "Overview", "to" => "Summary" } },
        { "scope" => "a", "transform" => "links", "mode" => "unwrap" },
        { "scope" => "h2", "transform" => "heading_levels", "mode" => "normalise", "options" => { "to" => "h3" } }
      ]
    }, options: { stages: true })

    assert result.success?, result.errors.map(&:to_h).inspect
    refute_includes result.markdown, "](http"
    assert_includes result.markdown, "###"
    assert result.stages.key?("composed")
    assert result.stages.key?("transformed_markdown")
  end

  def test_heading_numbers_rebuild_and_strip
    numbered = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:2]", "include" => "heading_title", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "output", "transform" => "heading_numbers", "mode" => "rebuild", "options" => { "levels" => [ "h2" ] } }
      ]
    })

    assert_match(/^## 1\. /, numbered.markdown)

    stripped = MarkdownComposer.compose(
      sources: [ source(markdown: numbered.markdown) ],
      config: {
        "steps" => [ { "select" => "all", "include" => "all", "action" => "set" } ],
        "transforms" => [
          { "scope" => "h2", "transform" => "heading_numbers", "mode" => "strip" }
        ]
      }
    )

    refute_match(/^## 1\. /, stripped.markdown)
  end

  def test_insert_replace_remove_content_and_dedupe
    result = compose(config: {
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "heading_title, paragraph[first:1]", "action" => "set" },
        { "select" => "h2_section[first:1]", "include" => "heading_title", "action" => "append" }
      ],
      "transforms" => [
        { "scope" => "p[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Inserted paragraph", "as" => "p" } },
        { "scope" => "p where text:contains(\"Inserted\")", "transform" => "replace_content", "mode" => "replace", "options" => { "content" => "Replacement paragraph", "as" => "p" } },
        { "scope" => "h3_section", "transform" => "remove_content", "mode" => "remove" },
        { "scope" => "output", "transform" => "dedupe", "mode" => "normalised_text" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Replacement paragraph"
    refute_includes result.markdown, "Inserted paragraph"
  end

  def test_regex_runs_by_default_and_adapter_policy_is_gated
    regex_result = compose(markdown: "## Overview\n\nAlpha paragraph.\n", config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" } ],
      "transforms" => [
        { "scope" => "p", "transform" => "replace_text", "mode" => "regex", "options" => { "from" => "Al[a-z]+", "to" => "Beta" } }
      ]
    })

    assert regex_result.success?, regex_result.errors.map(&:to_h).inspect
    assert_includes regex_result.markdown, "Beta paragraph."

    adapter_result = compose(config: {
      "steps" => [ { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" } ],
      "transforms" => [
        { "scope" => "output", "transform" => "sanitise", "mode" => "block_safe" }
      ]
    })

    refute adapter_result.success?
    assert adapter_result.errors.any? { |error| error.code == "transform.policy_disabled" }
  end

  def test_explicit_html_output_is_populated
    result = compose(markdown: "## List\n\n- One\n- Two\n", config: {
      "output" => "html",
      "steps" => [
        { "select" => "h2_section[first:1]", "include" => "all", "action" => "set" }
      ]
    })

    assert result.success?
    assert_equal "html", result.output
    assert_includes result.html, "<h2>"
    assert_includes result.html, "<ul>"
  end

  def test_html_link_attribute_modes_run_in_standalone_gem
    result = compose(markdown: <<~MD, config: {
      # Links

      [External](https://example.test/path) and [Internal](#local).
    MD
      "output" => "html",
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "link", "transform" => "links", "mode" => "nofollow" },
        { "scope" => "link", "transform" => "links", "mode" => "target_blank" }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_match(/<a href="https:\/\/example\.test\/path"[^>]*rel="[^"]*nofollow[^"]*noopener[^"]*noreferrer[^"]*"[^>]*target="_blank"[^>]*>External<\/a>/, result.html)
    refute_match(/<a href="#links"[^>]*target="_blank"/, result.html)
    refute_match(/<a href="#local"[^>]*target="_blank"[^>]*>Internal<\/a>/, result.html)
  end

  def test_nested_scope_and_container_insert_transforms
    markdown = <<~MD
      ## Overview

      First paragraph.

      Second paragraph.
    MD
    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "h2_section", "include" => "all", "action" => "set" }
      ],
      "transforms" => [
        { "scope" => "h2_section { p[position:1] }", "transform" => "replace_text", "mode" => "literal", "options" => { "from" => "First", "to" => "Lead" } },
        { "scope" => "h2_section", "transform" => "prepend_content", "mode" => "insert", "options" => { "content" => "Prepended paragraph.", "as" => "p" } },
        { "scope" => "h2_section", "transform" => "append_content", "mode" => "insert", "options" => { "content" => "Appended paragraph.", "as" => "p" } }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.index("Prepended paragraph."), :>, result.markdown.index("## Overview")
    assert_operator result.markdown.index("Lead paragraph."), :>, result.markdown.index("Prepended paragraph.")
    assert_operator result.markdown.index("Appended paragraph."), :>, result.markdown.index("Second paragraph.")
  end

  def test_generic_section_target_and_transform_scopes
    markdown = <<~MD
      # One

      One paragraph.

      ## Two

      Two paragraph.

      ### Three

      Three paragraph.
    MD

    result = compose(markdown: markdown, config: {
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" },
        {
          "source" => { "type" => "inline", "markdown" => "Inserted before first section.\n" },
          "select" => "paragraph[first:1]",
          "include" => "all",
          "action" => "insert_before",
          "target" => "before section[first:1]"
        }
      ],
      "transforms" => [
        { "scope" => "section[range:2..last]", "transform" => "append_content", "mode" => "insert", "options" => { "content" => "Scoped field[title]", "as" => "paragraph" } },
        { "scope" => "heading[first:1]", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "Heading node field[title]", "as" => "paragraph" } }
      ]
    })

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_operator result.markdown.index("Inserted before first section."), :<, result.markdown.index("# One")
    assert_includes result.markdown, "Heading node One"
    refute_includes result.markdown, "Scoped One"
    assert_includes result.markdown, "Scoped Two"
    assert_includes result.markdown, "Scoped Three"
  end

end
