# frozen_string_literal: true

module MarkdownComposer
  class TransformRunner
    module FieldInterpolator
      private

      def content_for(transform, unit: nil, index: nil)
        content = render_content_template(transform.dig("options", "content").to_s, unit, index: index)
        as = transform.dig("options", "as").to_s
        parse_as = transform.dig("options", "parse_as").to_s
        parse_as = "markdown" if parse_as.empty?
        content = escape_text_content(content) if parse_as == "text"
        return content if parse_as == "markdown" && raw_markdown_block?(content)
        return "#{content}\n" unless as.start_with?("heading_")

        level = as[/heading_(\d)/, 1].to_i
        "#{"#" * level} #{content}\n"
      end

      def raw_markdown_block?(content)
        content.start_with?("#", "-", ">", "|", "```", "<!--")
      end

      def escape_text_content(content)
        content.to_s.lines.map do |line|
          line.sub(/\A(\s*)([#>\-|]|```)/, "\\1\\\\\\2")
        end.join
      end

      def render_content_template(content, unit, index: nil)
        return content unless unit

        content.gsub(/field\[([a-z_][a-z0-9_]*(?::[a-z0-9_]+)?(?:\.[a-z_][a-z0-9_]*(?::[a-z0-9_]+)?)*(?:\[[^\]]+\])?)\]/) do
          field_value(Regexp.last_match(1), unit, index: index).to_s
        end
      end

      def template_title(unit)
        raw = unit.respond_to?(:raw) ? unit.raw.to_s.lines.first.to_s : ""
        if raw.match?(/\A\#{1,6}\s+/)
          return raw.sub(/\A\#{1,6}\s+/, "").strip.sub(/\A\d+(?:\.\d+)*\.?\s+/, "")
        end

        unit.respond_to?(:title_text) ? unit.title_text.to_s : unit.text.to_s
      end

      def field_value(reference, unit, index: nil)
        reference, take = split_field_take(reference)
        parts = reference.to_s.split(".")
        value = if parts.length == 1
          unit_field(unit, parts.first, index: index)
        else
          scoped_unit_field(parts, unit, index: index)
        end
        take ? apply_field_take(value, take) : value
      end

      def split_field_take(reference)
        text = reference.to_s
        return [ text, nil ] unless text =~ /\A(.+)\[([^\]]+)\]\z/

        [ Regexp.last_match(1), Regexp.last_match(2) ]
      end

      def apply_field_take(value, take)
        words = value.to_s.scan(/\S+/)
        Take.apply(words, Take.parse(take), diagnostics: diagnostics, path: "field").join(" ")
      end

      def scoped_unit_field(parts, unit, index: nil)
        case parts.first
        when "current"
          unit_field(unit, parts[1], index: index)
        when "section"
          section = section_reference(parts[1..], unit)
          unit_field(section, parts.last, index: index)
        when "parent_section"
          section = containing_section(unit)
          unit_field(parent_section(section), parts[1], index: index)
        else
          ""
        end
      end

      def section_reference(parts, unit)
        section = containing_section(unit)
        return section if parts.empty? || !parts.first

        remaining = parts.dup
        while remaining.first == "parent"
          section = parent_section(section)
          remaining.shift
        end
        if remaining.first&.start_with?("ancestor:")
          heading_token = remaining.first.split(":", 2).last
          section = ancestor_section(section, heading_token)
        end
        section
      end

      def unit_field(unit, field, index: nil)
        return "" unless unit

        case field.to_s
        when "title"
          return unit.attributes["title"].to_s if unit.respond_to?(:attributes) && unit.attributes["title"]

          template_title(unit)
        when "text"
          unit.is_a?(ComposerSection) && unit.level.to_i.positive? ? unit.title_text.to_s : unit.text.to_s
        when "source_text"
          unit.respond_to?(:raw) ? unit.raw.to_s : unit_field(unit, "text", index: index)
        when "type"
          unit.respond_to?(:type) ? unit.type.to_s : section_type(unit)
        when "index", "item_index"
          attribute = attribute_field(unit, field.to_s)
          attribute.empty? ? index.to_s : attribute
        when "start_line"
          unit.respond_to?(:start_line) ? unit.start_line.to_s : ""
        when "end_line"
          unit.respond_to?(:end_line) ? unit.end_line.to_s : ""
        when "level"
          unit.respond_to?(:level) ? unit.level.to_s : ""
        when "number"
          visible_heading_number(unit)
        when "item_count"
          attribute = attribute_field(unit, "item_count")
          attribute.empty? ? item_count(unit).to_s : attribute
        when "ordered"
          value = attribute_field(unit, "ordered")
          value == "" ? (unit.respond_to?(:type) && unit.type == "ordered_list").to_s : value.to_s
        when "row_count"
          attribute = attribute_field(unit, "row_count")
          attribute.empty? ? table_row_count(unit).to_s : attribute
        when "column_count"
          attribute = attribute_field(unit, "column_count")
          attribute.empty? ? table_column_count(unit).to_s : attribute
        when "row_index", "column_index"
          unit.respond_to?(:attributes) ? unit.attributes[field.to_s].to_s : ""
        when "section"
          unit.respond_to?(:attributes) ? unit.attributes["section"].to_s : ""
        else
          unit.respond_to?(:attributes) ? unit.attributes[field.to_s].to_s : ""
        end
      end

      def attribute_field(unit, field)
        unit.respond_to?(:attributes) ? unit.attributes[field].to_s : ""
      end

      def containing_section(unit)
        return unit if unit.is_a?(ComposerSection)
        return nil unless unit.respond_to?(:start_line)

        buffer.index.sections.select { |section| section.start_line <= unit.start_line && section.end_line >= unit.end_line }
          .max_by(&:level)
      end

      def parent_section(section)
        return nil unless section&.parent_section_id

        buffer.index.sections.find { |candidate| candidate.id == section.parent_section_id }
      end

      def ancestor_section(section, heading_token)
        level = heading_level(heading_token)
        current = section
        while current
          return current if current.level == level

          current = parent_section(current)
        end
        nil
      end

      def section_type(section)
        return "" unless section.respond_to?(:level)

        section.level.to_i.positive? ? "heading_#{section.level}_section" : "output"
      end

      def visible_heading_number(unit)
        return "" unless unit.respond_to?(:raw)

        unit.raw.to_s.lines.first.to_s.sub(/\A\#{1,6}\s+/, "")[/\A\d+(?:\.\d+)*\.?/].to_s
      end

      def item_count(unit)
        return 0 unless unit.respond_to?(:raw)

        unit.raw.to_s.lines.count { |line| line.match?(/\A\s*(?:[-*+]|\d+\.)\s+/) }
      end

      def table_row_count(unit)
        return 0 unless unit.respond_to?(:raw)

        unit.raw.to_s.lines.count do |line|
          line.match?(/\A\|.*\|\s*$/) && !line.match?(/\A\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)+\|?\s*$/)
        end
      end

      def table_column_count(unit)
        return 0 unless unit.respond_to?(:raw)

        row = unit.raw.to_s.lines.find { |line| line.match?(/\A\|.*\|\s*$/) }
        return 0 unless row

        row.strip.sub(/\A\|/, "").sub(/\|\z/, "").split("|").length
      end
    end
  end
end
