# frozen_string_literal: true

require "minitest/autorun"

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "markdown_composer"

module MarkdownComposerTestHelper
  FIXTURE_ROOT = File.expand_path("fixtures", __dir__)

  def fixture(name)
    File.read(File.join(FIXTURE_ROOT, name))
  end

  def source(markdown: nil, html: nil, key: "current", type: "current", preferred_format: :markdown)
    {
      key: key,
      type: type,
      title: key,
      markdown: markdown,
      html: html,
      preferred_format: preferred_format,
      metadata: { "fixture" => key }
    }
  end

  def compose(markdown: fixture("md_composer_test_md_1.md"), config:, options: {})
    MarkdownComposer.compose(sources: [ source(markdown: markdown) ], config: config, options: options)
  end
end

class Minitest::Test
  include MarkdownComposerTestHelper
end
