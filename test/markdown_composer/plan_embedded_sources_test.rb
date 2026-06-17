# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerPlanEmbeddedSourcesTest < Minitest::Test
  def test_inline_source_embedded_in_ruby_dsl_plan_executes_without_runtime_sources
    plan = MarkdownComposer.plan do
      from({
        type: "inline",
        key: "notice",
        markdown: <<~MD
          # Inline Manual

          ## Notice

          Inline body.
        MD
      })
      select "h2_section"
      include "all"
      set
    end

    result = MarkdownComposer.compose(sources: [], plan: plan)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Notice"
    assert_includes result.markdown, "Inline body."
  end

  def test_inline_source_embedded_in_yaml_plan_executes_without_runtime_sources
    plan = MarkdownComposer.parse_yaml(<<~YAML)
      output: markdown
      compose:
        - source:
            type: inline
            key: notice
            markdown: |
              # Inline Manual

              ## Notice

              Inline body.
          select: h2_section
          include: all
          action: set
    YAML

    result = MarkdownComposer.compose(sources: [], plan: plan)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Notice"
    assert_includes result.markdown, "Inline body."
  end

  def test_compose_requires_sources_keyword_even_when_plan_contains_only_inline_sources
    plan = MarkdownComposer.plan do
      from({ type: "inline", markdown: "## Notice\n\nInline body.\n" })
      select "h2_section"
      include "all"
      set
    end

    error = assert_raises(ArgumentError) do
      MarkdownComposer.compose(plan: plan)
    end

    assert_match(/missing keyword: :sources/, error.message)
  end

  def test_top_level_sources_in_yaml_plan_are_not_used_as_runtime_sources
    plan = MarkdownComposer.parse_yaml(<<~YAML)
      output: markdown
      sources:
        - key: current
          type: current
          markdown: |
            # Current Manual

            ## Intro

            Current body.
      compose:
        - source: current
          select: h2_section
          include: all
          action: set
    YAML

    result = MarkdownComposer.compose(sources: [], plan: plan)

    refute result.success?
    assert_empty result.markdown
    assert result.errors.any? { |error| error.code == "source.missing" }
  end

  def test_embedded_markdown_on_current_source_ref_is_not_used_as_runtime_source
    config = {
      "compose" => [
        {
          "source" => {
            "type" => "current",
            "key" => "current",
            "markdown" => "## Intro\n\nCurrent body.\n"
          },
          "select" => "h2_section",
          "include" => "all",
          "action" => "set"
        }
      ]
    }

    result = MarkdownComposer.compose(sources: [], config: config)

    refute result.success?
    assert_empty result.markdown
    assert result.errors.any? { |error| error.code == "source.missing" }
  end

  def test_embedded_markdown_on_explicit_source_ref_is_not_used_as_runtime_source
    config = {
      "compose" => [
        {
          "source" => {
            "type" => "explicit",
            "key" => "guide",
            "markdown" => "## Guide\n\nGuide body.\n"
          },
          "select" => "h2_section",
          "include" => "all",
          "action" => "set"
        }
      ]
    }

    result = MarkdownComposer.compose(sources: [], config: config)

    refute result.success?
    assert_empty result.markdown
    assert result.errors.any? { |error| error.code == "source.missing" }
  end

  def test_embedded_markdown_on_inherited_source_ref_is_not_used_as_runtime_source
    config = {
      "compose" => [
        {
          "source" => {
            "type" => "inherited",
            "key" => "site_intro",
            "markdown" => "## Site Intro\n\nInherited body.\n"
          },
          "select" => "h2_section",
          "include" => "all",
          "action" => "set"
        }
      ]
    }

    result = MarkdownComposer.compose(sources: [], config: config)

    refute result.success?
    assert_empty result.markdown
    assert result.errors.any? { |error| error.code == "source.missing" }
  end

  def test_runtime_sources_feed_current_explicit_and_inherited_plan_refs
    config = {
      "compose" => [
        { "source" => "current", "select" => "h2_section", "include" => "all", "action" => "set" },
        { "source" => { "type" => "explicit", "key" => "guide" }, "select" => "h2_section", "include" => "all", "action" => "append" },
        { "source" => { "type" => "inherited", "key" => "site_intro" }, "select" => "h2_section", "include" => "all", "action" => "append" }
      ]
    }

    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Current\n\nCurrent body.\n", key: "current", type: "current"),
        source(markdown: "## Guide\n\nGuide body.\n", key: "guide", type: "explicit"),
        source(markdown: "## Site Intro\n\nInherited body.\n", key: "site_intro", type: "inherited")
      ],
      config: config
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Current"
    assert_includes result.markdown, "## Guide"
    assert_includes result.markdown, "## Site Intro"
  end

  def test_yaml_plan_uses_one_current_source_and_previous_to_reuse_it
    yaml = <<~YAML
      output: markdown
      compose:
        - source: current
          select: h2_section[first:1]
          include: all
          action: set
        - source: previous
          select: h2_section[last:1]
          include: all
          action: append
        - source:
            type: explicit
            key: guide
          select: h2_section
          include: all
          action: append
        - source:
            type: inherited
            key: site_intro
          select: h2_section
          include: all
          action: append
        - source:
            type: inline
            key: notice
            markdown: |
              ## Inline Notice

              Inline body.
          select: h2_section
          include: all
          action: append
    YAML
    plan = MarkdownComposer.parse_yaml(yaml)

    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Current First\n\nCurrent first body.\n\n## Current Last\n\nCurrent last body.\n", key: "current", type: "current"),
        source(markdown: "## Guide\n\nGuide body.\n", key: "guide", type: "explicit"),
        source(markdown: "## Site Intro\n\nInherited body.\n", key: "site_intro", type: "inherited")
      ],
      plan: plan
    )

    assert_equal 1, yaml.scan(/source: current/).length
    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Current First"
    assert_includes result.markdown, "## Current Last"
    assert_includes result.markdown, "## Guide"
    assert_includes result.markdown, "## Site Intro"
    assert_includes result.markdown, "## Inline Notice"
  end

  def test_yaml_plan_can_refer_to_current_twice_with_other_source_steps_between
    yaml = <<~YAML
      output: markdown
      compose:
        - source: current
          select: h2_section[first:1]
          include: all
          action: set
        - source:
            type: explicit
            key: guide
          select: h2_section[first:1]
          include: all
          action: append
        - source: previous
          select: h2_section[last:1]
          include: all
          action: append
        - source:
            type: inline
            key: notice
            markdown: |
              ## Inline Notice

              Inline body.
          select: h2_section
          include: all
          action: append
        - source:
            type: inherited
            key: site_intro
          select: h2_section
          include: all
          action: append
        - source: current
          select: h2_section[last:1]
          include: all
          action: append
    YAML
    plan = MarkdownComposer.parse_yaml(yaml)

    result = MarkdownComposer.compose(
      sources: [
        source(markdown: "## Current First\n\nCurrent first body.\n\n## Current Last\n\nCurrent last body.\n", key: "current", type: "current"),
        source(markdown: "## Guide First\n\nGuide first body.\n\n## Guide Last\n\nGuide last body.\n", key: "guide", type: "explicit"),
        source(markdown: "## Site Intro\n\nInherited body.\n", key: "site_intro", type: "inherited")
      ],
      plan: plan
    )

    assert_equal 2, yaml.scan(/source: current/).length
    assert_equal %w[current explicit previous inline inherited current], plan.steps.map { |step| step.dig("source", "type") }
    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Current First"
    assert_includes result.markdown, "## Guide First"
    assert_includes result.markdown, "## Guide Last"
    assert_includes result.markdown, "## Inline Notice"
    assert_includes result.markdown, "## Site Intro"
    assert_includes result.markdown, "## Current Last"
  end

  def test_yaml_plan_can_define_all_source_content_inline_and_compose_with_empty_sources
    plan = MarkdownComposer.parse_yaml(<<~YAML)
      output: markdown
      compose:
        - source:
            type: inline
            key: current_doc
            markdown: |
              ## Current First

              Current first body.

              ## Current Last

              Current last body.
          select: h2_section[first:1]
          include: all
          action: set
        - source: previous
          select: h2_section[last:1]
          include: all
          action: append
        - source:
            type: inline
            key: guide_doc
            markdown: |
              ## Guide

              Guide body.
          select: h2_section
          include: all
          action: append
        - source:
            type: inline
            key: inherited_doc
            markdown: |
              ## Site Intro

              Inherited body.
          select: h2_section
          include: all
          action: append
    YAML

    result = MarkdownComposer.compose(sources: [], plan: plan)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Current First"
    assert_includes result.markdown, "## Guide"
    assert_includes result.markdown, "## Site Intro"
    assert_includes result.markdown, "## Current Last"
  end
end
