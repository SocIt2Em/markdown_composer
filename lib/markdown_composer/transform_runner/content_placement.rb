# frozen_string_literal: true

module MarkdownComposer
  class TransformRunner
    module ContentPlacement
      private

      def current_blocks
        buffer.markdown.split(/\n{2,}/).map { |block| "#{block.strip}\n" }.reject { |block| block.strip.empty? }
      end

      def duplicate_insert?(content, transform, inserted_content)
        return false unless transform.dig("options", "dedupe")

        inserted_content[content.strip] || buffer.markdown.include?(content.strip)
      end

      def insertion_index_for(transform, placement, range, unit, path:)
        target = transform.dig("options", "target")
        if target && %i[prepend append].include?(placement)
          target_range = nested_target_ranges(target, unit, path: path).yield_self { |ranges| placement == :prepend ? ranges.first : ranges.last }
          return placement == :prepend ? target_range.begin - 1 : target_range.end if target_range
        end

        case placement
        when :before then range.begin - 1
        when :after then range.end
        when :prepend then range.begin
        when :append then range.end
        end
      end

      def normalised_dedupe_key(value, case_sensitive:)
        key = value.to_s.gsub(/\s+/, " ").strip
        case_sensitive ? key : key.downcase
      end

      def spaced_insert_content(content, transform, lines, insertion_index)
        return content unless paragraph_like_insert?(content, transform)

        text = content.dup
        previous_line = lines[insertion_index - 1].to_s
        next_line = lines[insertion_index].to_s
        text = "\n#{text}" if !previous_line.empty? && !previous_line.strip.empty? && !previous_line.match?(/\A\s{0,3}\#{1,6}\s+/)
        text = "#{text}\n" if !next_line.empty? && !next_line.strip.empty?
        text
      end

      def paragraph_like_insert?(content, transform)
        as = transform.dig("options", "as").to_s
        return false if as.start_with?("heading_") || as == "comment"

        !raw_markdown_block?(content)
      end

      def ensure_block(content)
        text = content.to_s
        text = "#{text}\n" unless text.end_with?("\n")
        text
      end
    end
  end
end
