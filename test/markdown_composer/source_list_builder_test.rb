# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerSourceListBuilderTest < Minitest::Test
  def test_source_list_returns_runtime_source_hashes
    sources = MarkdownComposer.source_list do
      current "## Current\n\nBody.\n"
      explicit :guide, "## Guide\n\nBody.\n"
      explicit :faq, "## FAQ\n\nBody.\n"
      inherited :site_intro, "## Intro\n\nBody.\n"
      inherited :tenant_footer, "## Footer\n\nBody.\n"
    end

    assert_equal [
      { "key" => "current", "type" => "current", "markdown" => "## Current\n\nBody.\n", "preferred_format" => :markdown, "metadata" => {} },
      { "key" => "guide", "type" => "explicit", "markdown" => "## Guide\n\nBody.\n", "preferred_format" => :markdown, "metadata" => {} },
      { "key" => "faq", "type" => "explicit", "markdown" => "## FAQ\n\nBody.\n", "preferred_format" => :markdown, "metadata" => {} },
      { "key" => "site_intro", "type" => "inherited", "markdown" => "## Intro\n\nBody.\n", "preferred_format" => :markdown, "metadata" => {} },
      { "key" => "tenant_footer", "type" => "inherited", "markdown" => "## Footer\n\nBody.\n", "preferred_format" => :markdown, "metadata" => {} }
    ], sources
  end

  def test_source_list_preserves_html_title_preferred_format_and_metadata
    sources = MarkdownComposer.source_list do
      current nil,
        html: "<h2>Current</h2><p>HTML body.</p>",
        title: "Current HTML",
        preferred_format: :html,
        metadata: { "source" => "fixture" }
    end

    assert_equal [
      {
        "key" => "current",
        "type" => "current",
        "title" => "Current HTML",
        "html" => "<h2>Current</h2><p>HTML body.</p>",
        "preferred_format" => :html,
        "metadata" => { "source" => "fixture" }
      }
    ], sources
  end

  def test_source_list_composes_with_current_explicit_previous_inline_inherited_and_current
    sources = MarkdownComposer.source_list do
      current "## Current First\n\nCurrent first body.\n\n## Current Last\n\nCurrent last body.\n"
      explicit :guide, "## Guide First\n\nGuide first body.\n\n## Guide Last\n\nGuide last body.\n"
      explicit :faq, "## FAQ\n\nFAQ body.\n"
      inherited :site_intro, "## Site Intro\n\nInherited body.\n"
      inherited :tenant_footer, "## Tenant Footer\n\nFooter body.\n"
    end

    plan = MarkdownComposer.plan do
      from :current
      select "h2_section[first:1]"
      include "all"
      set

      from({ type: "explicit", key: "guide" })
      select "h2_section[first:1]"
      include "all"
      append

      from :previous
      select "h2_section[last:1]"
      include "all"
      append

      from({
        type: "inline",
        key: "notice",
        markdown: "## Inline Notice\n\nInline body.\n"
      })
      select "h2_section"
      include "all"
      append

      from({ type: "inherited", key: "site_intro" })
      select "h2_section"
      include "all"
      append

      from :current
      select "h2_section[last:1]"
      include "all"
      append

      from({ type: "explicit", key: "faq" })
      select "h2_section"
      include "all"
      append

      from({ type: "inherited", key: "tenant_footer" })
      select "h2_section"
      include "all"
      append
    end

    result = MarkdownComposer.compose(sources: sources, plan: plan)

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Current First"
    assert_includes result.markdown, "## Guide First"
    assert_includes result.markdown, "## Guide Last"
    assert_includes result.markdown, "## Inline Notice"
    assert_includes result.markdown, "## Site Intro"
    assert_includes result.markdown, "## Current Last"
    assert_includes result.markdown, "## FAQ"
    assert_includes result.markdown, "## Tenant Footer"
  end

  def test_source_list_works_with_validate
    sources = MarkdownComposer.source_list do
      current "## Current\n\nBody.\n"
      explicit :guide, "## Guide\n\nBody.\n"
    end

    validation = MarkdownComposer.validate(
      sources: sources,
      config: {
        "compose" => [
          { "source" => "current", "select" => "h2_section", "include" => "all", "action" => "set" },
          { "source" => { "type" => "explicit", "key" => "guide" }, "select" => "h2_section", "include" => "all", "action" => "append" }
        ]
      }
    )

    assert_equal true, validation[:valid]
    assert_empty validation[:errors]
  end

  def test_multiple_current_sources_remain_ambiguous_for_unkeyed_current_plan_ref
    sources = MarkdownComposer.source_list do
      current "## Main\n\nBody.\n"
      current "## Alternate\n\nBody.\n", key: :alternate
    end

    result = MarkdownComposer.compose(
      sources: sources,
      config: {
        "compose" => [
          { "source" => "current", "select" => "h2_section", "include" => "all", "action" => "set" }
        ]
      }
    )

    refute result.success?
    assert result.errors.any? { |error| error.code == "source.current_ambiguous" }
  end

  def test_keyed_current_refs_work_with_multiple_current_sources
    sources = MarkdownComposer.source_list do
      current "## Main\n\nMain body.\n", key: :main
      current "## Alternate\n\nAlternate body.\n", key: :alternate
    end

    result = MarkdownComposer.compose(
      sources: sources,
      config: {
        "compose" => [
          { "source" => { "type" => "current", "key" => "alternate" }, "select" => "h2_section", "include" => "all", "action" => "set" }
        ]
      }
    )

    assert result.success?, result.errors.map(&:to_h).inspect
    assert_includes result.markdown, "## Alternate"
    refute_includes result.markdown, "## Main"
  end

  def test_explicit_and_inherited_keys_are_required
    explicit_error = assert_raises(ArgumentError) do
      MarkdownComposer.source_list { explicit nil, "## Guide\n" }
    end
    inherited_error = assert_raises(ArgumentError) do
      MarkdownComposer.source_list { inherited "", "## Intro\n" }
    end

    assert_equal "explicit source requires a key", explicit_error.message
    assert_equal "inherited source requires a key", inherited_error.message
  end
end
