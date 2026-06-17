# frozen_string_literal: true

module MarkdownComposer
  class TransformRunner
    module HeadingNumbering
      private

      def heading_levels(value)
        Array(value).map { |item| heading_level(item) }.compact
      end

      def heading_level(value)
        token = Registries.default.unit_tokens.normalise(value.to_s) || value.to_s
        token[/heading_(\d)/, 1]&.to_i
      end

      def heading_number_candidates(scope, path:)
        return buffer.index.nodes.select(&:heading?).to_h { |node| [ node.id, true ] } if output_scope?(scope)

        resolver = SelectionResolver.new(index: buffer.index, options: options, diagnostics: diagnostics, path: path)
        matches = scope["include"] ? resolver.resolve_with_includes(scope, scope["include"]) : resolver.resolve(scope)
        matches.select { |unit| unit.is_a?(ComposerNode) && unit.heading? }.to_h { |node| [ node.id, true ] }
      end

      def heading_title_from_line(line)
        line.to_s.sub(/\A\#{1,6}\s+/, "").strip.sub(/\A(?:\d+(?:\.[[:alnum:]]+)*\.?|[[:alpha:]]+\.)(?:\s+)/, "")
      end

      def heading_number(counters, level, formats)
        (1..level).map do |counter_level|
          next unless counters[counter_level].positive?

          format_number(counters[counter_level], formats.fetch(counter_level, "decimal"))
        end.compact.join(".")
      end

      def heading_number_title_separator(number)
        number.include?(".") ? " " : ". "
      end

      def heading_number_formats(value)
        default = Hash.new("decimal")
        case value
        when Hash
          value.each_with_object(default.dup) do |(level, format), formats|
            heading_level_value = heading_level(level)
            formats[heading_level_value] = format.to_s if heading_level_value
          end
        when Array
          value.each_with_index.with_object(default.dup) do |(format, index), formats|
            formats[index + 1] = format.to_s
          end
        else
          text = value.to_s.strip
          return default if text.empty?

          text.split(",").each_with_object(default.dup) do |part, formats|
            level, format = part.split(":", 2).map(&:strip)
            if format
              heading_level_value = heading_level(level)
              formats[heading_level_value] = format if heading_level_value
            else
              formats[formats.length + 1] = level
            end
          end
        end
      end

      def format_number(number, format)
        case format.to_s
        when "alpha", "letter" then alpha_number(number)
        when "roman" then roman_number(number)
        when "upper_alpha" then alpha_number(number).upcase
        when "upper_roman" then roman_number(number).upcase
        else number.to_s
        end
      end

      def alpha_number(number)
        value = number.to_i
        result = +""
        while value.positive?
          value -= 1
          result.prepend((97 + (value % 26)).chr)
          value /= 26
        end
        result
      end

      def roman_number(number)
        value = number.to_i
        numerals = [
          [ 1000, "m" ], [ 900, "cm" ], [ 500, "d" ], [ 400, "cd" ],
          [ 100, "c" ], [ 90, "xc" ], [ 50, "l" ], [ 40, "xl" ],
          [ 10, "x" ], [ 9, "ix" ], [ 5, "v" ], [ 4, "iv" ], [ 1, "i" ]
        ]
        numerals.each_with_object(+"") do |(amount, numeral), result|
          while value >= amount
            result << numeral
            value -= amount
          end
        end
      end
    end
  end
end
