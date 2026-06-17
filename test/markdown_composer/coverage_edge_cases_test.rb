# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerCoverageEdgeCasesTest < Minitest::Test
  def test_markdown_renderer_fallback_and_link_modes
    html = MarkdownComposer::MarkdownRenderer.fallback_html(<<~MD)
      ## Title

      - One
      - Two

      A <tag> & value
    MD

    assert_includes html, "<h2>Title</h2>"
    assert_includes html, "<ul><li>One</li><li>Two</li></ul>"
    assert_includes html, "A &lt;tag&gt; &amp; value"

    rewritten = MarkdownComposer::MarkdownRenderer.apply_link_modes(
      '<p><a href="https://example.test" rel="author">External</a> <a href="#local">Local</a></p>',
      %w[nofollow target_blank]
    )

    assert_includes rewritten, 'href="https://example.test"'
    assert_includes rewritten, 'target="_blank"'
    assert_includes rewritten, "author"
    assert_includes rewritten, "nofollow"
    assert_includes rewritten, "noopener"
    refute_match(/href="#local"[^>]+target="_blank"/, rewritten)
  end

  def test_source_fallback_format_and_public_parse_helpers
    html_only = MarkdownComposer::Source.new(key: "html", html: "<h1>Only HTML</h1>")
    assert_equal :html, html_only.format
    assert_equal "<h1>Only HTML</h1>", html_only.content
    assert_equal "html", html_only.to_h.fetch(:key)

    empty = MarkdownComposer::Source.new(key: "empty", preferred_format: :html)
    assert_equal :html, empty.format

    plan = MarkdownComposer.plan { select "h2"; set }
    assert_equal plan.to_h, MarkdownComposer.normalise(plan)
    assert_equal "heading_2", MarkdownComposer.normalise([ { "Select" => "h2" } ]).fetch("compose").first.fetch("select").fetch("type")
    assert MarkdownComposer.parse_yaml("compose: [").diagnostics.any_errors?
    assert_includes MarkdownComposer.to_json(plan, pretty: false), '"compose"'
  end

  def test_plan_builder_covers_all_action_helpers
    plan = MarkdownComposer.plan do
      from :current
      output :html
      select "h2"
      include "title", [ "paragraph" ], nil
      target "End"
      append

      from :current
      select "h2"
      prepend "Start"

      from :current
      select "h2"
      insert_before "h1"

      from :current
      select "h2"
      insert_after "h1"

      from :current
      select "h2"
      insert_between "Between h1[first:1] and h1[last:1]"

      from :current
      select "h2"
      replace "h1"

      from :current
      select "h2"
      copy "End"

      from :current
      select "h2"
      move "End"

      from :current
      select "h2"
      modify "End", transforms: [ { transform: "heading_levels", mode: "demote", options: { by: 1 } } ]

      from :current
      select "h2"
      transform_buffer_target "h2", transforms: [ { transform: "replace_text", mode: "word", options: { from: "A", to: "B" } } ]

      transform "output", "dedupe", "normalised_text"
    end

    actions = plan.steps.map { |step| step.fetch("action") }
    assert_equal %w[append prepend insert_before insert_after insert_between replace copy move modify transform_buffer_target], actions
    assert_equal "html", plan.output
    assert_equal %w[heading_title paragraph], plan.steps.first.fetch("include").map { |item| item.fetch("type") }
    assert_equal "dedupe", plan.transforms.first.fetch("transform")
  end

  def test_take_parsing_and_operators_cover_non_default_paths
    parsed = MarkdownComposer::Take.parse("[odd;even;2..last;range:1..3;position:1,-1;except:2;custom_flag]")

    assert_equal true, parsed.fetch("odd")
    assert_equal true, parsed.fetch("even")
    assert_equal [ { "from" => 2, "to" => -1 }, { "from" => 1, "to" => 3 } ], parsed.fetch("ranges")
    assert_equal [ 1, -1 ], parsed.fetch("position")
    assert_equal [ 2 ], parsed.fetch("except")
    assert_equal true, parsed.fetch("custom_flag")

    items = %w[a b c d e f]
    assert_equal %w[c d e f], MarkdownComposer::Take.apply(items, { "skip" => 2 })
    assert_equal %w[a b c d], MarkdownComposer::Take.apply(items, { "skip_last" => 2 })
    assert_equal %w[a b c], MarkdownComposer::Take.apply(items, { "top_percent" => 50 })
    assert_equal %w[d e f], MarkdownComposer::Take.apply(items, { "bottom_percent" => 50 })
    assert_equal %w[c d], MarkdownComposer::Take.apply(items, { "middle" => 2 })
    assert_equal %w[b c d], MarkdownComposer::Take.apply(items, { "middle_percent" => 34 })
    assert_equal %w[a b e f], MarkdownComposer::Take.apply(items, { "alternate" => 2 })
    assert_equal MarkdownComposer::Take.apply(items, { "random" => 2 }, seed: 7), MarkdownComposer::Take.apply(items, { "random" => 2 }, seed: 7)
  end

  def test_where_parsing_fields_groups_and_comparisons
    node = MarkdownComposer::ComposerNode.new(
      id: "n1",
      source_key: "current",
      type: "code_block",
      source_position: 1,
      level: nil,
      text: "alpha beta 123",
      attributes: { "language" => "ruby", "diagram_type" => "flowchart", "format" => "json", "location" => "body" },
      children: [
        MarkdownComposer::ComposerNode.new(id: "n1:c1", source_key: "current", type: "link", source_position: 2, level: nil, text: "link", attributes: {}, children: [], raw: "[link](https://example.test)\n", start_line: 1, end_line: 1)
      ],
      raw: "```ruby\nalpha beta 123\n```\n",
      start_line: 1,
      end_line: 3
    )

    assert_equal({ "field" => "language", "operator" => "equals", "value" => "ruby" }, MarkdownComposer::Where.parse("language:ruby"))
    assert_equal({ "field" => "position", "operator" => "range", "from" => 1, "to" => -1 }, MarkdownComposer::Where.parse("position:1..last"))
    assert_equal({ "field" => "text", "operator" => "contains", "value" => "plain text" }, MarkdownComposer::Where.parse("plain text"))
    assert MarkdownComposer::Where.match?(node, "language:equals(\"ruby\")", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "diagram_type:flowchart", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "format:json", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "location:body", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "links:exists", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "numbers:true", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "length:min(5)", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, "word_count:max(3)", position: 2, total: 4)
    assert MarkdownComposer::Where.match?(node, { "xor" => [ "text:contains(\"alpha\")", "text:contains(\"missing\")" ] }, position: 2, total: 4)
    refute MarkdownComposer::Where.match?(node, "text:matches(\"[\")", position: 2, total: 4)

    empty = node.with(text: "", children: [], raw: "\n")
    assert MarkdownComposer::Where.match?(empty, "empty:true", position: 1, total: 1)
  end

  def test_data_path_edge_cases_and_value_rendering
    diagnostics = MarkdownComposer::Diagnostics.new
    non_data = MarkdownComposer::ComposerNode.new(
      id: "p1",
      source_key: "current",
      type: "paragraph",
      source_position: 1,
      level: nil,
      text: "Not data",
      attributes: {},
      children: [],
      raw: "Not data\n",
      start_line: 1,
      end_line: 1
    )

    assert_equal [], MarkdownComposer::DataPath.resolve(non_data, "title", diagnostics: diagnostics, diagnostic_path: "include[0]")
    assert diagnostics.to_a.any? { |diagnostic| diagnostic.code == "data_path.scope_invalid" }

    data_block = non_data.with(
      id: "data1",
      type: "data_block",
      text: <<~YAML,
        items:
          - name: Alpha
            score: 10
            enabled: true
          - name: Beta
            score: 2.5
            enabled: false
        nested:
          values:
            - label: First
            - label: Second
      YAML
      attributes: { "format" => "auto" }
    )

    values = MarkdownComposer::DataPath.resolve(data_block, "items.name,score", diagnostics: diagnostics, diagnostic_path: "include[1]")
    assert_equal 2, values.length
    assert_includes values.first.raw, "name: Alpha"
    assert_equal "object", values.first.attributes.fetch("value_type")

    labels = MarkdownComposer::DataPath.resolve(data_block, "**.label", diagnostics: diagnostics, diagnostic_path: "include[2]")
    assert_equal %w[First Second], labels.map(&:text)
    assert_equal "string", labels.first.attributes.fetch("value_type")

    array_node = MarkdownComposer::DataPath.resolve(data_block, "items", diagnostics: diagnostics, diagnostic_path: "include[3]").first
    assert_includes array_node.raw, "Alpha"
    assert_equal "object", array_node.attributes.fetch("value_type")
    assert_equal "Alpha\nBeta", MarkdownComposer::DataPath.render_value(%w[Alpha Beta])
    assert_equal "array", MarkdownComposer::DataPath.value_type(%w[Alpha Beta])
    assert_equal "float", MarkdownComposer::DataPath.value_type(2.5)
    assert_equal "boolean", MarkdownComposer::DataPath.value_type(false)

    MarkdownComposer::DataPath.evaluate("scalar", "missing", diagnostics: diagnostics, diagnostic_path: "include[4]")
    MarkdownComposer::DataPath.evaluate([ "scalar" ], "name,score", diagnostics: diagnostics, diagnostic_path: "include[5]")
    assert diagnostics.to_a.any? { |diagnostic| diagnostic.code == "data_path.type_mismatch" }

    filtered = MarkdownComposer::DataPath.evaluate(
      { "items" => [ { "score" => 10 }, { "score" => 2.5 }, { "score" => 1 } ] },
      "items[score!=1;score>=2;score<11]",
      diagnostics: diagnostics,
      diagnostic_path: "include[6]"
    )
    assert_equal [ { "score" => 10 }, { "score" => 2.5 } ], filtered
  end

  def test_composition_buffer_direct_operations_and_serialization
    index = MarkdownComposer::DocumentIndex.from_markdown("## Alpha\n\nA\n\n## Beta\n\nB\n", source_key: "current")
    first_section = index.sections.find { |section| section.title_text == "Alpha" }
    second_section = index.sections.find { |section| section.title_text == "Beta" }
    buffer = MarkdownComposer::CompositionBuffer.new

    assert buffer.empty?
    first_node = first_section.heading_node
    second_node = second_section.heading_node

    buffer.set([ first_node ])
    refute buffer.empty?
    buffer.append([ first_node ])
    assert_equal 2, buffer.origin_nodes.length
    buffer.dedupe_by_origin!
    assert_equal 1, buffer.origin_nodes.length

    buffer.replace({ "position" => "output" }, [ second_node ])
    assert_includes buffer.markdown, "## Beta"
    buffer.prepend([ first_node ])
    buffer.sync_origins_to_current!
    snapshot = buffer.to_h
    assert_equal "composition_buffer", snapshot.fetch(:type)
    assert_operator snapshot.fetch(:nodes).length, :>, 0
    assert_operator snapshot.fetch(:sections).length, :>, 0

    reversed = MarkdownComposer::CompositionBuffer.new("## Alpha\n\nA\n\n## Beta\n\nB\n")
    reversed.insert_between(
      { "type" => "heading_2_section", "where" => { "field" => "title", "operator" => "contains", "value" => "Beta" } },
      { "type" => "heading_2_section", "where" => { "field" => "title", "operator" => "contains", "value" => "Alpha" } },
      [ first_node ]
    )
    assert reversed.diagnostics.to_a.any? { |diagnostic| diagnostic.code == "target.order_invalid" }

    moved = MarkdownComposer::CompositionBuffer.new("## Alpha\n\nA\n\n## Beta\n\nB\n")
    moved.move(
      { "type" => "heading_2_section", "where" => { "field" => "title", "operator" => "contains", "value" => "Alpha" } },
      { "type" => "heading_2_section", "where" => { "field" => "title", "operator" => "contains", "value" => "Beta" }, "placement" => "after" }
    )
    assert_operator moved.markdown.index("## Alpha"), :>, moved.markdown.index("## Beta")
  end
end
