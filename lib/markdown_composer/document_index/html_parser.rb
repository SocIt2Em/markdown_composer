# frozen_string_literal: true

begin
  require "nokogiri"
rescue LoadError
  nil
end

module MarkdownComposer
  class DocumentIndex
    class HtmlParser
      attr_reader :source, :diagnostics

      def initialize(source, diagnostics:)
        @source = source
        @diagnostics = diagnostics
      end

      def index
        fragment = Nokogiri::HTML5.fragment(source.html.to_s)
        markdown = html_to_markdown(fragment)
        DocumentIndex.from_markdown(markdown, source_key: source.key, diagnostics: diagnostics)
      end

      private

      def html_to_markdown(fragment)
        fragment.children.map { |node| node_to_markdown(node) }.join.lines.map(&:lstrip).join
      end

      def node_to_markdown(node)
        return node.text if node.text?

        case node.name
        when /^h([1-6])$/
          "#{"#" * Regexp.last_match(1).to_i} #{node.text.strip}\n\n"
        when "p"
          "#{inline_html(node).strip}\n\n"
        when "a"
          "[#{node.text.strip}](#{node["href"]})"
        when "img"
          "![#{node["alt"]}](#{node["src"]})\n\n"
        when "ul"
          node.css("> li").map { |li| "- #{inline_html(li).strip}\n" }.join + "\n"
        when "ol"
          node.css("> li").each_with_index.map { |li, index| "#{index + 1}. #{inline_html(li).strip}\n" }.join + "\n"
        when "blockquote"
          node.text.lines.map { |line| "> #{line.strip}\n" }.join + "\n"
        when "pre"
          code = node.at_css("code")
          language = code&.classes&.find { |klass| klass.start_with?("language-") }&.sub("language-", "")
          "```#{language}\n#{code&.text || node.text}\n```\n\n"
        when "table"
          rows = node.css("tr").map { |tr| tr.css("th,td").map { |cell| cell.text.strip } }
          return "" if rows.empty?

          header = "| #{rows.first.join(" | ")} |\n"
          separator = "| #{rows.first.map { "---" }.join(" | ")} |\n"
          body = rows[1..].to_a.map { |row| "| #{row.join(" | ")} |\n" }.join
          "#{header}#{separator}#{body}\n"
        else
          children = node.children.map { |child| node_to_markdown(child) }.join
          children.empty? ? "#{node.to_html}\n" : children
        end
      end

      def inline_html(node)
        node.children.map do |child|
          if child.text?
            child.text
          elsif child.name == "a"
            "[#{child.text.strip}](#{child["href"]})"
          elsif child.name == "img"
            "![#{child["alt"]}](#{child["src"]})"
          elsif child.name == "code"
            "`#{child.text}`"
          else
            inline_html(child)
          end
        end.join
      end
    end
  end
end
