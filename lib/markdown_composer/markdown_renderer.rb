# frozen_string_literal: true

module MarkdownComposer
  module MarkdownRenderer
    module_function

    def to_html(markdown, diagnostics: Diagnostics.new)
      begin
        require "commonmarker"
        return render_with_commonmarker(markdown)
      rescue LoadError, StandardError
        diagnostics.warn("output.html_fallback", "CommonMarker HTML rendering unavailable; using simple fallback", path: "output")
      end

      fallback_html(markdown)
    end

    def apply_link_modes(html, modes, diagnostics: Diagnostics.new)
      modes = Array(modes).map(&:to_s)
      return html if html.to_s.empty? || modes.empty?

      require "nokogiri"
      fragment = Nokogiri::HTML5.fragment(html)
      fragment.css("a[href]").each do |link|
        href = link["href"].to_s
        next if href.empty? || href.start_with?("#")

        merge_rel(link, "nofollow") if modes.include?("nofollow")
        if modes.include?("target_blank")
          link["target"] = "_blank"
          merge_rel(link, "noopener")
          merge_rel(link, "noreferrer")
        end
      end
      fragment.to_html
    rescue LoadError, StandardError => e
      diagnostics.warn("transform.html_link_postprocess_failed", "HTML link transform skipped: #{e.message}", path: "transform")
      html
    end

    def render_with_commonmarker(markdown)
      return CommonMarker.render_html(markdown) if defined?(CommonMarker) && CommonMarker.respond_to?(:render_html)
      return Commonmarker.to_html(markdown) if defined?(Commonmarker) && Commonmarker.respond_to?(:to_html)
      return CommonMarker.render_doc(markdown).to_html if defined?(CommonMarker) && CommonMarker.respond_to?(:render_doc)

      raise "unsupported CommonMarker API"
    end

    def fallback_html(markdown)
      html = []
      list_items = []
      markdown.lines.each do |line|
        case line
        when /\A\s*[-*+]\s+(.+)/
          list_items << "<li>#{render_inline(Regexp.last_match(1).strip)}</li>"
        when /\A(\#{1,6})\s+(.+)/
          flush_list(html, list_items)
          level = Regexp.last_match(1).length
          html << "<h#{level}>#{render_inline(Regexp.last_match(2).strip)}</h#{level}>"
        when /\A\s*$/
          flush_list(html, list_items)
        else
          flush_list(html, list_items)
          html << "<p>#{render_inline(line.strip)}</p>"
        end
      end
      flush_list(html, list_items)
      html.join("\n")
    end

    def render_inline(text)
      rendered = +""
      last_index = 0
      text.to_s.to_enum(:scan, /(?<!!)\[([^\]]+)\]\(([^)\s]+)\)/).each do
        match = Regexp.last_match
        rendered << escape(text.to_s[last_index...match.begin(0)].to_s)
        rendered << "<a href=\"#{escape_attribute(match[2])}\">#{escape(match[1])}</a>"
        last_index = match.end(0)
      end
      rendered << escape(text.to_s[last_index..].to_s)
      rendered
    end

    def flush_list(html, list_items)
      return if list_items.empty?

      html << "<ul>#{list_items.join}</ul>"
      list_items.clear
    end

    def escape(text)
      text.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
    end

    def escape_attribute(text)
      escape(text.to_s).gsub('"', "&quot;")
    end

    def merge_rel(link, value)
      rel_values = link["rel"].to_s.split(/\s+/).reject(&:empty?)
      rel_values << value unless rel_values.include?(value)
      link["rel"] = rel_values.join(" ")
    end
  end
end
