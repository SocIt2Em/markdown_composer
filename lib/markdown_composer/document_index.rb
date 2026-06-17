# frozen_string_literal: true

module MarkdownComposer
  ComposerNode = MarkdownComposer.value_object(:id, :source_key, :type, :source_position, :level, :text, :attributes, :children, :raw, :start_line, :end_line) do
    def heading?
      type.start_with?("heading_")
    end

    def to_h
      {
        id: id,
        source_key: source_key,
        type: type,
        source_position: source_position,
        level: level,
        text: text,
        attributes: attributes,
        children: children.map(&:to_h),
        raw: raw,
        start_line: start_line,
        end_line: end_line
      }
    end
  end

  ComposerSection = MarkdownComposer.value_object(:id, :source_key, :heading_node, :level, :title_text, :body_nodes, :child_sections, :all_nodes, :source_position, :parent_section_id, :start_line, :end_line) do
    def text
      [ title_text, *all_nodes.map(&:text) ].compact.join("\n")
    end

    def raw
      [ heading_node, *all_nodes.reject { |node| node.attributes["derived"] } ].compact.uniq(&:id).sort_by(&:source_position).map(&:raw).join
    end

    def to_h
      {
        id: id,
        source_key: source_key,
        heading_node: heading_node&.to_h,
        level: level,
        title_text: title_text,
        body_nodes: body_nodes.map(&:to_h),
        child_sections: child_sections.map(&:id),
        all_nodes: all_nodes.map(&:id),
        source_position: source_position,
        parent_section_id: parent_section_id,
        start_line: start_line,
        end_line: end_line
      }
    end
  end

  class DocumentIndex
    attr_reader :source_key, :root, :nodes, :sections, :diagnostics, :lines

    def self.build(source, diagnostics: Diagnostics.new)
      source = Source.build(source)
      if source.format == :html
        from_html(source, diagnostics: diagnostics)
      else
        from_markdown(source.markdown.to_s, source_key: source.key, diagnostics: diagnostics)
      end
    end

    def self.from_markdown(markdown, source_key: "buffer", diagnostics: Diagnostics.new)
      MarkdownParser.new(markdown.to_s, source_key: source_key, diagnostics: diagnostics).index
    end

    def self.from_html(source, diagnostics:)
      if defined?(Nokogiri)
        HtmlParser.new(source, diagnostics: diagnostics).index
      else
        diagnostics.error("source.html_parser_missing", "HTML input requires nokogiri", path: "sources.#{source.key}")
        from_markdown(source.html.to_s, source_key: source.key, diagnostics: diagnostics)
      end
    end

    def initialize(source_key:, root:, nodes:, sections:, diagnostics:, lines:)
      @source_key = source_key
      @root = root
      @nodes = nodes
      @sections = sections
      @diagnostics = diagnostics
      @lines = lines
    end

    def markdown_for_range(start_line, end_line)
      lines[(start_line - 1)..(end_line - 1)].join
    end
  end
end

require_relative "document_index/markdown_parser"
require_relative "document_index/html_parser"
