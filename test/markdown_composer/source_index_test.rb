# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerSourceIndexTest < Minitest::Test
  def test_source_prefers_markdown_by_default_and_preserves_metadata
    src = MarkdownComposer::Source.new(key: "current", markdown: "# Markdown", html: "<h1>HTML</h1>", metadata: { "id" => 42 })

    assert_equal :markdown, src.format
    assert_equal "# Markdown", src.content
    assert_equal({ "id" => 42 }, src.metadata)
  end

  def test_source_uses_html_when_preferred
    src = MarkdownComposer::Source.new(key: "current", markdown: "# Markdown", html: "<h1>HTML</h1>", preferred_format: :html)

    assert_equal :html, src.format
    assert_equal "<h1>HTML</h1>", src.content
  end

  def test_markdown_index_builds_nodes_sections_root_and_inline_nodes
    index = MarkdownComposer::DocumentIndex.build(source(markdown: fixture("md_composer_test_md_1.md")))

    assert_operator index.nodes.count, :>, 20
    assert_operator index.sections.count, :>, 5
    assert index.root.level.zero?
    assert index.nodes.any? { |node| node.type == "paragraph" }
    assert index.nodes.any? { |node| node.type == "table" }
    assert index.nodes.any? { |node| node.type == "code_block" || node.type == "mermaid" }
    assert index.nodes.flat_map(&:children).any? { |node| node.type == "link" }
    assert index.nodes.flat_map(&:children).any? { |node| node.type == "image" }
  end

  def test_html_index_builds_equivalent_markdown_index
    index = MarkdownComposer::DocumentIndex.build(source(html: fixture("md_composer_test_html_1.html"), preferred_format: :html))

    assert_operator index.sections.count, :>, 1
    assert index.nodes.any? { |node| node.type.start_with?("heading_") }
    assert index.nodes.any? { |node| node.type == "paragraph" }
  end

  def test_all_fixtures_are_indexable
    Dir[File.join(FIXTURE_ROOT, "*")].each do |path|
      format = File.extname(path) == ".html" ? :html : :markdown
      src = format == :html ? source(html: File.read(path), preferred_format: :html, key: File.basename(path)) : source(markdown: File.read(path), key: File.basename(path))
      index = MarkdownComposer::DocumentIndex.build(src)

      assert_operator index.nodes.count, :>, 0, "expected nodes for #{path}"
    end
  end

  def test_explicit_and_inherited_sources_require_identifiers_and_execute_when_resolved
    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Explicit\n\nBody", key: "external", type: "explicit"),
        source(markdown: "## Inherited\n\nBody", key: "cascade", type: "inherited")
      ],
      config: {
        "steps" => [
          { "source" => { "type" => "explicit", "key" => "external" }, "select" => "h2_section", "include" => "all", "action" => "set" },
          { "source" => { "type" => "inherited", "key" => "cascade" }, "select" => "h2_section", "include" => "heading_title", "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Explicit"
    assert_includes result.markdown, "Inherited"

    invalid = MarkdownComposer.compose(sources: [], config: {
      "steps" => [
        { "source" => { "type" => "explicit" }, "select" => "all", "action" => "set" },
        { "source" => { "type" => "inherited" }, "select" => "all", "action" => "append" }
      ]
    })

    refute invalid.success?
    assert invalid.errors.any? { |error| error.code == "source.identifier_missing" }
    assert invalid.errors.any? { |error| error.code == "source.inherited_key_missing" }
  end

  def test_previous_source_uses_effective_source_from_previous_row
    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Current\n\nCurrent body", key: "current", type: "current"),
        source(markdown: "## Explicit\n\nExplicit first.\n\nExplicit second.", key: "external", type: "explicit")
      ],
      config: {
        "steps" => [
          { "source" => { "type" => "explicit", "key" => "external" }, "select" => "paragraph[first:1]", "include" => "all", "action" => "set" },
          { "source" => "previous", "select" => "paragraph[last:1]", "include" => "all", "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Explicit first."
    assert_includes result.markdown, "Explicit second."
    refute_includes result.markdown, "Current body"
  end

  def test_previous_source_on_first_row_falls_back_to_current_source
    result = MarkdownComposer.compose(
      sources: [ source(markdown: "## Current\n\nCurrent body", key: "current", type: "current") ],
      config: {
        "steps" => [
          { "source" => "previous", "select" => "paragraph", "include" => "all", "action" => "set" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Current body"
  end

  def test_previous_source_on_first_row_errors_without_current_source
    result = MarkdownComposer.compose(
      sources: [ source(markdown: "## Explicit\n\nBody", key: "external", type: "explicit") ],
      config: {
        "steps" => [
          { "source" => "previous", "select" => "all", "action" => "set" }
        ]
      }
    )

    refute result.success?
    assert result.errors.any? { |error| error.code == "source.previous_current_missing" }
  end

  def test_current_source_ambiguity_and_inline_empty_are_errors
    ambiguous = MarkdownComposer.compose(
      sources: [ source(markdown: "## One", key: "one"), source(markdown: "## Two", key: "two") ],
      config: { "steps" => [ { "source" => "current", "select" => "all", "action" => "set" } ] }
    )
    refute ambiguous.success?
    assert ambiguous.errors.any? { |error| error.code == "source.current_ambiguous" }

    inline = MarkdownComposer.compose(
      sources: [],
      config: { "steps" => [ { "source" => { "type" => "inline" }, "select" => "all", "action" => "set" } ] }
    )
    refute inline.success?
    assert inline.errors.any? { |error| error.code == "source.inline_empty" }
  end

  def test_advanced_table_parts_and_optional_math_are_indexed_when_enabled
    markdown = <<~MD
      ## Data

      | Name | Status |
      | --- | --- |
      | Alpha | Ready |

      $$
      x = y + 1
      $$

      Inline math $a+b$ appears here.
    MD
    result = MarkdownComposer.compose(
      sources: [ source(markdown: markdown) ],
      config: {
        "steps" => [
          { "select" => "table_row", "include" => "all", "action" => "set" },
          { "select" => "math_block", "include" => "all", "action" => "append" },
          { "select" => "inline_math", "include" => "all", "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Alpha"
    assert_includes result.markdown, "x = y + 1"
    assert_includes result.markdown, "$a+b$"
  end

  def test_data_path_extracts_frontmatter_and_fenced_data
    markdown = <<~MD
      ---
      title: Data Page
      tags:
        - alpha
        - beta
      ---

      ```yaml
      fields:
        - name: team
          type: dropdown
          label: Team
          points: 15
        - name: title
          type: text
          label: Title
          points: 5
      ```

      ```json
      {
        "fields": [
          { "name": "score", "type": "dropdown", "label": "Score", "points": 20 }
        ]
      }
      ```
    MD

    result = MarkdownComposer.compose(
      sources: [ source(markdown: markdown) ],
      config: {
        "steps" => [
          { "select" => "data_block where location:frontmatter", "include" => 'data_path("title,tags")', "action" => "set" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("fields[type=dropdown].label")', "action" => "append" },
          { "select" => "data_block where format:json", "include" => 'data_path("fields[points>=15].name,label")', "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "title: Data Page"
    assert_includes result.markdown, "Team"
    assert_includes result.markdown, "name: score"
    assert_includes result.markdown, "label: Score"
  end

  def test_data_path_supports_advanced_current_release_syntax
    markdown = <<~MD
      ```yaml
      metadata:
        app.name: Composer
        dotted:
          key.with.dot: Dotted Value
      sections:
        - title: Intro
          type: page
          points: 10
          enabled: true
        - title: Advanced
          type: guide
          points: 25
          enabled: false
      nested:
        groups:
          - label: Admin
          - children:
              - label: Member
      ```
    MD

    result = MarkdownComposer.compose(
      sources: [ source(markdown: markdown) ],
      config: {
        "steps" => [
          { "select" => "data_block where format:yaml", "include" => 'data_path("metadata.app\\.name")', "action" => "set" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("metadata.dotted[\'key.with.dot\']")', "action" => "append" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("sections[type=page;points>=10].title")', "action" => "append" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("sections[type=page|points>=20].title")', "action" => "append" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("sections[!enabled].title")', "action" => "append" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("sections[first:1].title")', "action" => "append" },
          { "select" => "data_block where format:yaml", "include" => 'data_path("**.label")', "action" => "append" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "Composer"
    assert_includes result.markdown, "Dotted Value"
    assert_includes result.markdown, "Intro"
    assert_includes result.markdown, "Advanced"
    assert_includes result.markdown, "Admin"
    assert_includes result.markdown, "Member"
  end

  def test_data_path_reports_invalid_data_missing_keys_and_invalid_take
    invalid_data = compose(markdown: <<~MD, config: {
      ```yaml
      fields:
        - name: team
          label: Team
          bad:
      - broken
      ```
    MD
      "steps" => [
        { "select" => "data_block where format:yaml", "include" => 'data_path("fields")', "action" => "set" }
      ]
    })

    refute invalid_data.success?
    assert invalid_data.errors.any? { |error| error.code == "data_path.invalid_data" }

    invalid_take = compose(markdown: <<~MD, config: {
      ```json
      { "fields": [ { "name": "team" } ] }
      ```
    MD
      "steps" => [
        { "select" => "data_block where format:json", "include" => 'data_path("fields[first:0]")', "action" => "set" }
      ]
    })

    refute invalid_take.success?
    assert invalid_take.errors.any? { |error| error.code == "data_path.take_invalid" }

    missing_key = compose(markdown: <<~MD, config: {
      ```json
      { "fields": [ { "name": "team" } ] }
      ```
    MD
      "steps" => [
        { "select" => "data_block where format:json", "include" => 'data_path("fields.label")', "action" => "set" }
      ]
    })

    assert missing_key.success?
    assert missing_key.diagnostics.any? { |diagnostic| diagnostic.code == "data_path.missing_key" }
    assert missing_key.diagnostics.any? { |diagnostic| diagnostic.code == "data_path.empty" }
  end

  def test_data_path_outside_data_block_is_validation_error
    result = compose(config: {
      "steps" => [
        { "select" => "paragraph[first:1]", "include" => 'data_path("title")', "action" => "set" }
      ]
    })

    refute result.success?
    assert result.errors.any? { |error| error.code == "data_path.scope_invalid" }
  end
end
