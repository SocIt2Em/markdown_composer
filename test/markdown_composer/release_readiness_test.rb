# frozen_string_literal: true

require "json"
require_relative "../test_helper"

class MarkdownComposerReleaseReadinessTest < Minitest::Test
  TRANSFORM_CASES = {
    [ "heading_numbers", "keep" ] => { "scope" => "heading_2", "options" => { "levels" => [ "heading_2" ] } },
    [ "heading_numbers", "strip" ] => { "scope" => "heading_2", "options" => { "levels" => [ "heading_2" ] } },
    [ "heading_numbers", "add" ] => { "scope" => "heading_2", "options" => { "levels" => [ "heading_2" ], "start" => 1 } },
    [ "heading_numbers", "rebuild" ] => { "scope" => "heading_2", "options" => { "levels" => [ "heading_2" ], "start" => 1 } },
    [ "replace_text", "literal" ] => { "scope" => "paragraph", "options" => { "from" => "Alpha", "to" => "Beta" } },
    [ "replace_text", "word" ] => { "scope" => "paragraph", "options" => { "from" => "Alpha", "to" => "Beta" } },
    [ "replace_text", "regex" ] => { "scope" => "paragraph", "options" => { "from" => "Al[a-z]+", "to" => "Beta" } },
    [ "links", "keep" ] => { "scope" => "paragraph" },
    [ "links", "unwrap" ] => { "scope" => "paragraph" },
    [ "links", "remove" ] => { "scope" => "paragraph" },
    [ "links", "rewrite_url" ] => { "scope" => "paragraph", "options" => { "from" => "old", "to" => "new" } },
    [ "links", "nofollow" ] => { "scope" => "link", "output" => "html" },
    [ "links", "target_blank" ] => { "scope" => "link", "output" => "html" },
    [ "heading_levels", "promote" ] => { "scope" => "heading_2", "options" => { "by" => 1 } },
    [ "heading_levels", "demote" ] => { "scope" => "heading_2", "options" => { "by" => 1 } },
    [ "heading_levels", "normalise" ] => { "scope" => "heading_2", "options" => { "to" => "heading_3" } },
    [ "remove_empty", "remove" ] => { "scope" => "paragraph", "options" => { "unit" => "paragraph" } },
    [ "insert_before", "insert" ] => { "scope" => "paragraph[first:1]", "options" => { "content" => "Before", "as" => "paragraph" } },
    [ "insert_after", "insert" ] => { "scope" => "paragraph[first:1]", "options" => { "content" => "After", "as" => "paragraph" } },
    [ "prepend_content", "insert" ] => { "scope" => "heading_2_section[first:1]", "options" => { "content" => "Prepended", "as" => "paragraph" } },
    [ "append_content", "insert" ] => { "scope" => "heading_2_section[first:1]", "options" => { "content" => "Appended", "as" => "paragraph" } },
    [ "replace_content", "replace" ] => { "scope" => "paragraph[first:1]", "options" => { "content" => "Replacement", "as" => "paragraph" } },
    [ "remove_content", "remove" ] => { "scope" => "paragraph[first:1]" },
    [ "dedupe", "source_node_id" ] => { "scope" => "output" },
    [ "dedupe", "normalised_text" ] => { "scope" => "output" },
    [ "order", "action_order" ] => { "scope" => "output" },
    [ "order", "source_order" ] => { "scope" => "output" }
  }.freeze

  ACTION_ROW_SENTENCES = {
    "set" => "Set (action) the output buffer from [Source] (source) using [Select] (select), including [Include] (include).",
    "append" => "Append (action) to the output buffer from [Source] (source) using [Select] (select), including [Include] (include).",
    "prepend" => "Prepend (action) to the output buffer from [Source] (source) using [Select] (select), including [Include] (include).",
    "insert_before" => "Insert before (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).",
    "insert_after" => "Insert after (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).",
    "insert_between" => "Insert between (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).",
    "replace" => "Replace (action) [Target] (target) in the output buffer with content from [Source] (source) using [Select] (select), including [Include] (include).",
    "copy" => "Copy (action) content from [Source] (source) to [Target] (target) using [Select] (select), including [Include] (include).",
    "move" => "Move (action) content within the output buffer using [Select] (select), including [Include] (include), to [Target] (target).",
    "modify" => "Modify (action) content from [Source] (source) using [Select] (select), including [Include] (include), transform it with [Transform] (transform), [Mode] (mode), using [Options] (options), then place it at [Target] (target).",
    "remove_buffer_target" => "Remove buffer target (action) [Target] (target) from the output buffer.",
    "transform_buffer_target" => "Transform buffer target (action) [Target] (target) in the output buffer with [Transform] (transform), [Mode] (mode), using [Options] (options)."
  }.freeze

  def test_gui_helper_normalise_validate_and_capabilities_are_json_ready
    normalised = MarkdownComposer.normalise([
      { "Source" => "current", "Select" => "h2_section[first:1]", "Include" => "title", "Action" => "set" }
    ])

    assert_equal "heading_2_section", normalised["compose"].first["select"]["type"]
    assert_equal "heading_title", normalised["compose"].first["include"].first["type"]

    validation = MarkdownComposer.validate(
      config: normalised,
      sources: [ source(markdown: "## Title\n\nBody") ]
    )
    assert_equal true, validation[:valid]
    assert_empty validation[:errors]
    JSON.generate(validation)

    capabilities = MarkdownComposer.capabilities
    JSON.generate(capabilities)
    assert_equal true, capabilities.fetch("headless")
    assert_equal %w[current explicit previous], capabilities.dig("fields", "source", "first_row")
    assert_includes capabilities.dig("fields", "source", "later_rows"), "inherited"
    assert_includes capabilities.dig("fields", "source", "later_rows"), "previous"
    assert_includes capabilities.dig("fields", "source", "later_rows"), "buffer"
    assert_match(/Selector token/, capabilities.dig("fields", "select", "tooltip"))
    set_action = action_token(capabilities, "set")
    assert_equal true, set_action.fetch("enabled")
    assert_equal "Set the output buffer to this content.", set_action.fetch("tooltip")
    assert_equal ACTION_ROW_SENTENCES.fetch("set"), set_action.fetch("meaning")
    assert_equal ACTION_ROW_SENTENCES.fetch("set"), set_action.fetch("row_sentence")
    assert_equal "output", set_action.dig("support", "default_target")
    assert_equal "end", action_token(capabilities, "append").dig("support", "default_target")
    assert_equal "start", action_token(capabilities, "prepend").dig("support", "default_target")
    assert_equal "end", action_token(capabilities, "modify").dig("support", "default_target")
    assert_equal "default", action_token(capabilities, "modify").dig("support", "target_rule")
    assert_equal true, action_token(capabilities, "modify").dig("support", "uses_selected_content")
    output_target = target_token(capabilities, "output")
    assert_equal true, output_target.fetch("enabled")
    assert_includes output_target.fetch("aliases"), "whole output"
    assert_includes output_target.fetch("aliases"), "whole_output"
    in_place_target = target_token(capabilities, "in_place")
    assert_equal true, in_place_target.fetch("enabled")
    assert_equal "In Place", in_place_target.fetch("label")
    assert_includes in_place_target.fetch("aliases"), "in place"
    assert_match(/source buffer/, in_place_target.fetch("tooltip"))
    assert_nil action_token(capabilities, "transform_buffer_target").dig("support", "default_target")
    assert_equal "required", action_token(capabilities, "transform_buffer_target").dig("support", "target_rule")
    assert_equal false, action_token(capabilities, "transform_buffer_target").dig("support", "uses_selected_content")
    ACTION_ROW_SENTENCES.each do |token, row_sentence|
      action = action_token(capabilities, token)
      assert_equal row_sentence, action.fetch("meaning")
      assert_equal row_sentence, action.fetch("row_sentence")
    end
    refute capabilities.fetch("actions").any? { |entry| entry.fetch("token") == "take" }
    assert_equal true, unit_token(capabilities, "data_path").fetch("enabled")
    assert_equal "include_only", unit_token(capabilities, "data_path").fetch("support_status")
    assert_equal true, unit_token(capabilities, "heading_title").fetch("enabled")
    assert_nil unit_token(capabilities, "heading_title").fetch("row_sentence")
    assert_nil capabilities.fetch("sources").find { |entry| entry.fetch("token") == "current" }.fetch("row_sentence")
    assert_nil capabilities.fetch("transforms").find { |entry| entry.fetch("token") == "replace_text" }.fetch("row_sentence")
    regex_mode = transform_mode(capabilities, "replace_text", "regex")
    assert_equal "normal", regex_mode.fetch("support_status")
    assert_equal true, regex_mode.fetch("enabled")
    assert_empty regex_mode.fetch("required_policy_options")
    assert_equal true, transform_mode(capabilities, "links", "nofollow").fetch("enabled")
    assert_equal "html", transform_mode(capabilities, "links", "nofollow").fetch("required_output")
    assert_equal true, transform_mode(capabilities, "links", "target_blank").fetch("enabled")
    assert_equal "html", transform_mode(capabilities, "links", "target_blank").fetch("required_output")
    assert_equal false, transform_mode(capabilities, "order", "target_order").fetch("enabled")
  end

  def test_validation_returns_stable_gui_diagnostic_codes
    invalid = MarkdownComposer.validate(
      config: {
        "output" => "docx",
        "steps" => [
          { "source" => { "type" => "bogus" }, "select" => "bad_selector[first:0]", "include" => [ "paragraph[frist:1]" ], "action" => "missing_action", "target" => "bad_target" },
          { "source" => { "type" => "inline" }, "select" => "paragraph where text:matches(\"Body\")", "include" => "all", "action" => "set" },
          { "select" => "paragraph", "include" => "all", "action" => "insert_between", "target" => "h2" }
        ],
        "transforms" => [
          { "scope" => "paragraph", "transform" => "unknown_transform", "mode" => "x" },
          { "scope" => "paragraph", "transform" => "replace_text", "mode" => "regex", "options" => { "from" => "a", "to" => "b" } },
          { "scope" => "paragraph", "transform" => "insert_after", "mode" => "insert", "options" => { "content" => "x", "as" => "not_a_unit" } },
          { "scope" => "output", "transform" => "sanitise", "mode" => "strict" }
        ]
      }
    )

    codes = invalid[:errors].map { |error| error[:code] }
    %w[
      output.invalid source.unknown source.inline_empty token.unknown take.invalid
      action.unknown target.between_required transform.unknown
      transform.option_invalid transform.policy_disabled
      transform.output_invalid
    ].each do |code|
      assert_includes codes, code
    end

    invalid[:errors].each do |error|
      assert error[:code]
      assert error[:message]
      assert error[:path]
      assert_equal :error, error[:severity]
    end
  end

  def test_enabled_capability_transform_modes_have_execution_coverage
    capabilities = MarkdownComposer.capabilities
    advertised = capabilities.fetch("transforms").flat_map do |transform|
      transform.fetch("modes").select { |mode| mode.fetch("enabled") }.map { |mode| [ transform.fetch("token"), mode.fetch("token") ] }
    end

    assert_equal advertised.sort, TRANSFORM_CASES.keys.sort

    TRANSFORM_CASES.each do |(transform, mode), entry|
      result = compose(
        markdown: transform_fixture,
        config: transform_config(transform, mode, entry),
        options: entry.fetch("run_options", {})
      )
      assert result.success?, "#{transform}/#{mode}: #{result.errors.map(&:to_h).inspect}"
    end
  end

  def test_gui_handoff_snapshot_filters_by_mode_enabled_status
    capabilities = MarkdownComposer.capabilities
    gui_ready_modes = capabilities.fetch("transforms").each_with_object({}) do |transform, snapshot|
      enabled_modes = transform.fetch("modes").select { |mode| mode.fetch("enabled") }.map { |mode| mode.fetch("token") }
      snapshot[transform.fetch("token")] = enabled_modes if transform.fetch("enabled") && enabled_modes.any?
    end

    assert_equal({
      "heading_numbers" => %w[keep strip add rebuild],
      "replace_text" => %w[literal word regex],
      "links" => %w[keep unwrap remove rewrite_url nofollow target_blank],
      "heading_levels" => %w[promote demote normalise],
      "remove_empty" => %w[remove],
      "insert_before" => %w[insert],
      "insert_after" => %w[insert],
      "prepend_content" => %w[insert],
      "append_content" => %w[insert],
      "replace_content" => %w[replace],
      "remove_content" => %w[remove],
      "dedupe" => %w[source_node_id normalised_text],
      "order" => %w[action_order source_order]
    }, gui_ready_modes)

    refute_includes gui_ready_modes.fetch("order"), "target_order"
    refute gui_ready_modes.key?("sanitise")
    refute gui_ready_modes.key?("adapter")
  end

  def test_markdown_and_html_conversion_matrix
    md_to_md = compose(markdown: "# Title\n\n## Alpha\n\nBody", config: basic_config("markdown"))
    assert md_to_md.success?
    assert_includes md_to_md.markdown, "## Alpha"
    assert_nil md_to_md.html

    md_to_html = compose(markdown: "# Title\n\n## Alpha\n\nBody", config: basic_config("html"))
    assert md_to_html.success?
    assert_includes md_to_html.html, "<h2"

    html_source = source(html: "<h1>Title</h1><h2>Alpha</h2><p>Body <a href=\"/x\">link</a></p>", preferred_format: :html)
    html_to_md = MarkdownComposer.compose(sources: [ html_source ], config: basic_config("markdown"))
    assert html_to_md.success?, html_to_md.errors.map(&:to_h).inspect
    assert_includes html_to_md.markdown, "## Alpha"
    assert_includes html_to_md.markdown, "[link](/x)"

    html_to_html = MarkdownComposer.compose(sources: [ html_source ], config: basic_config("html"))
    assert html_to_html.success?, html_to_html.errors.map(&:to_h).inspect
    assert_includes html_to_html.html, "<h2"
    assert_includes html_to_html.html, "Alpha"
  end

  private

  def transform_mode(capabilities, transform, mode)
    capabilities.fetch("transforms").find { |entry| entry.fetch("token") == transform }
      .fetch("modes").find { |entry| entry.fetch("token") == mode }
  end

  def unit_token(capabilities, token)
    capabilities.fetch("unit_tokens").find { |entry| entry.fetch("token") == token }
  end

  def action_token(capabilities, token)
    capabilities.fetch("actions").find { |entry| entry.fetch("token") == token }
  end

  def target_token(capabilities, token)
    capabilities.fetch("targets").find { |entry| entry.fetch("token") == token }
  end

  def transform_config(transform, mode, entry)
    {
      "steps" => [
        { "select" => "all", "include" => "all", "action" => "set" }
      ],
      "output" => entry.fetch("output", "markdown"),
      "transforms" => [
        {
          "scope" => entry.fetch("scope"),
          "transform" => transform,
          "mode" => mode,
          "options" => entry.fetch("options", {})
        }
      ]
    }
  end

  def transform_fixture
    <<~MD
      # Title

      ## Alpha

      Alpha paragraph with [old](https://old.example/path).

      ## Alpha

      Alpha paragraph with [old](https://old.example/path).
    MD
  end

  def basic_config(output)
    {
      "output" => output,
      "steps" => [
        { "select" => "heading_2_section", "include" => "all", "action" => "set" }
      ]
    }
  end
end
