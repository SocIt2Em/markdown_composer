# frozen_string_literal: true

require_relative "lib/markdown_composer/version"

Gem::Specification.new do |spec|
  spec.name = "markdown_composer"
  spec.version = MarkdownComposer::VERSION
  spec.authors = [ "trunk2twig" ]
  spec.summary = "Headless Markdown composer for selecting and transforming document fragments"
  spec.description = "A pure Ruby, headless composition engine for Markdown-first workflows with best-effort HTML input and HTML output support."
  spec.homepage = "https://github.com/trunk2twig/markdown_composer"
  spec.metadata = {
    "source_code_uri" => "https://github.com/trunk2twig/markdown_composer",
    "documentation_uri" => "https://github.com/trunk2twig/markdown_composer#readme",
    "changelog_uri" => "https://github.com/trunk2twig/markdown_composer/blob/main/CHANGELOG.md",
    "bug_tracker_uri" => "https://github.com/trunk2twig/markdown_composer/issues",
    "github_repo" => "ssh://github.com/trunk2twig/markdown_composer",
    "allowed_push_host" => "https://rubygems.org",
    "rubygems_mfa_required" => "true"
  }
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir.chdir(__dir__) do
    Dir["lib/**/*.rb", "_docs/**/*.md", "docs/**/*.md", "examples/**/*", "README.md", "CHANGELOG.md", "ROADMAP.md", "LICENSE.txt"]
  end
  spec.require_paths = [ "lib" ]

  spec.add_dependency "commonmarker", ">= 0.23.10", "< 3"
  spec.add_dependency "nokogiri", ">= 1.13.10", "< 2"

  spec.add_development_dependency "benchmark", ">= 0.4", "< 1"
  spec.add_development_dependency "minitest", ">= 5.15", "< 6"
  spec.add_development_dependency "rake", ">= 13.0", "< 14"
end
