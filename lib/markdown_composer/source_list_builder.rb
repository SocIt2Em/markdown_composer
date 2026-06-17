# frozen_string_literal: true

module MarkdownComposer
  class SourceListBuilder
    def initialize
      @sources = []
    end

    def current(markdown = nil, key: "current", html: nil, title: nil, preferred_format: :markdown, metadata: {})
      add(type: "current", key: key, markdown: markdown, html: html, title: title, preferred_format: preferred_format, metadata: metadata)
    end

    def explicit(key, markdown = nil, html: nil, title: nil, preferred_format: :markdown, metadata: {})
      add(type: "explicit", key: key, markdown: markdown, html: html, title: title, preferred_format: preferred_format, metadata: metadata)
    end

    def inherited(key, markdown = nil, html: nil, title: nil, preferred_format: :markdown, metadata: {})
      add(type: "inherited", key: key, markdown: markdown, html: html, title: title, preferred_format: preferred_format, metadata: metadata)
    end

    def to_a
      @sources.map(&:dup)
    end

    private

    def add(type:, key:, markdown:, html:, title:, preferred_format:, metadata:)
      normalized_key = normalize_key(key, type)
      @sources << {
        "key" => normalized_key,
        "type" => type.to_s,
        "title" => title,
        "markdown" => markdown,
        "html" => html,
        "preferred_format" => preferred_format,
        "metadata" => metadata
      }.compact
    end

    def normalize_key(key, type)
      normalized = key.to_s
      raise ArgumentError, "#{type} source requires a key" if normalized.empty?

      normalized
    end
  end
end
