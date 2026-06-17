# frozen_string_literal: true

module MarkdownComposer
  class Source
    attr_reader :key, :type, :title, :markdown, :html, :preferred_format, :metadata

    def self.build(value)
      value.is_a?(Source) ? value : new(**symbolize(value))
    end

    def self.symbolize(value)
      value.to_h.transform_keys(&:to_sym)
    end

    def initialize(key:, type: "explicit", title: nil, markdown: nil, html: nil, preferred_format: :markdown, metadata: {})
      @key = key.to_s
      @type = type.to_s
      @title = title
      @markdown = markdown
      @html = html
      @preferred_format = preferred_format.to_sym
      @metadata = metadata || {}
    end

    def format
      return :html if preferred_format == :html && html_present?
      return :markdown if markdown_present?
      return :html if html_present?

      preferred_format
    end

    def content
      format == :html ? html.to_s : markdown.to_s
    end

    def markdown_present?
      !markdown.to_s.empty?
    end

    def html_present?
      !html.to_s.empty?
    end

    def to_h
      {
        key: key,
        type: type,
        title: title,
        markdown: markdown,
        html: html,
        preferred_format: preferred_format,
        metadata: metadata
      }.compact
    end
  end
end
