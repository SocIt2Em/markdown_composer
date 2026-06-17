# frozen_string_literal: true

module MarkdownComposer
  module DataPath
    module_function

    def resolve(data_block, path, diagnostics:, diagnostic_path:)
      unless data_block.type == "data_block"
        diagnostics.error("data_path.scope_invalid", "data_path is only valid inside data_block include scope", path: diagnostic_path)
        return []
      end

      data = parse_data(data_block, diagnostics: diagnostics, path: diagnostic_path)
      return [] if data.nil?

      evaluated = evaluate(data, path.to_s, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
      values = evaluated.is_a?(Array) ? evaluated : [ evaluated ].compact
      diagnostics.warn("data_path.empty", "Data path matched no values", path: diagnostic_path) if values.empty?
      values.each_with_index.map { |value, index| node_for(data_block, path, value, index) }
    end

    def parse_data(data_block, diagnostics:, path:)
      format = data_block.attributes.fetch("format", "auto").to_s
      source = data_block.text.to_s
      case format
      when "json"
        JSON.parse(source)
      when "yaml", "yml"
        YAML.safe_load(source, permitted_classes: [ Symbol ], aliases: false)
      else
        parse_auto(source)
      end
    rescue JSON::ParserError, Psych::Exception => e
      diagnostics.error("data_path.invalid_data", "Invalid #{format} data: #{e.message}", path: path)
      nil
    end

    def parse_auto(source)
      JSON.parse(source)
    rescue JSON::ParserError
      YAML.safe_load(source, permitted_classes: [ Symbol ], aliases: false)
    end

    def evaluate(data, expression, diagnostics:, diagnostic_path:)
      current = data
      segments = split_path(expression)
      index = 0
      while index < segments.length
        segment = segments[index]
        if segment == "**" && segments[index + 1]
          current = recursive_project(current, segments[index + 1])
          index += 2
          next
        end

        current = apply_segment(current, segment, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
        index += 1
      end
      current
    end

    def split_path(expression)
      split_top_level(expression.to_s, ".").map(&:strip).reject(&:empty?)
    end

    def apply_segment(current, segment, diagnostics:, diagnostic_path:)
      key, filter = parse_segment(segment)
      current = project(current, key, diagnostics: diagnostics, diagnostic_path: diagnostic_path) unless key.empty?
      if filter
        current = quoted?(filter) ? project(current, unquote(filter), diagnostics: diagnostics, diagnostic_path: diagnostic_path) : apply_filter(current, filter, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
      end
      current
    end

    def parse_segment(segment)
      if segment =~ /\A([^\[]*)\[(.+)\]\z/
        [ normalize_key(Regexp.last_match(1).strip), Regexp.last_match(2).strip ]
      else
        [ normalize_key(segment.strip), nil ]
      end
    end

    def project(current, key, diagnostics:, diagnostic_path:)
      keys = split_key_list(key)
      if keys.length > 1
        return Array(current).map { |item| project_keys(item, keys, diagnostics: diagnostics, diagnostic_path: diagnostic_path) }.compact if current.is_a?(Array)
        return project_keys(current, keys, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
      end

      key = keys.first
      case current
      when Hash
        fetch_key(current, key, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
      when Array
        current.map { |item| project(item, key, diagnostics: diagnostics, diagnostic_path: diagnostic_path) }.flatten.compact
      else
        diagnostics.warn("data_path.type_mismatch", "Cannot read #{key.inspect} from #{current.class}", path: diagnostic_path)
        nil
      end
    end

    def project_keys(item, keys, diagnostics:, diagnostic_path:)
      unless item.is_a?(Hash)
        diagnostics.warn("data_path.type_mismatch", "Cannot project keys from #{item.class}", path: diagnostic_path)
        return nil
      end

      keys.each_with_object({}) do |key, hash|
        value = fetch_key(item, key, diagnostics: diagnostics, diagnostic_path: diagnostic_path)
        hash[key] = value unless value.nil?
      end
    end

    def fetch_key(hash, key, diagnostics:, diagnostic_path:)
      return hash[key] if hash.key?(key)
      return hash[key.to_sym] if hash.key?(key.to_sym)

      diagnostics.warn("data_path.missing_key", "Missing data key #{key.inspect}", path: diagnostic_path)
      nil
    end

    def apply_filter(current, filter, diagnostics:, diagnostic_path:)
      if take_filter?(filter)
        errors = Take.validate(Take.parse(filter))
        errors.each { |message| diagnostics.error("data_path.take_invalid", message, path: diagnostic_path) }
        return [] if errors.any?

        return Take.apply(Array(current), Take.parse(filter), diagnostics: diagnostics, path: diagnostic_path)
      end

      Array(current).select { |item| filter_match?(item, filter) }
    end

    def take_filter?(filter)
      filter.match?(/\A(?:all|odd|even)\z/) ||
        filter.match?(/\A(?:first|last|position|range|ranges|skip|skip_last|every|except|top_percent|bottom_percent|middle|middle_percent|alternate|random):/)
    end

    def filter_match?(item, filter)
      return false unless item.is_a?(Hash)

      split_top_level(filter, "|").any? do |or_group|
        split_top_level(or_group, ";").all? { |atom| filter_atom_match?(item, atom.strip) }
      end
    end

    def filter_atom_match?(item, atom)
      negated = atom.start_with?("!") && !atom.start_with?("!=")
      atom = atom[1..-1].to_s.strip if negated

      matched = if atom =~ /\A([^!<>=~]+)(!?=|>=|<=|>|<|~=)(.+)\z/
        key = Regexp.last_match(1).strip
        operator = Regexp.last_match(2)
        expected = cast(unquote(Regexp.last_match(3).strip))
        actual = cast(item[key] || item[key.to_sym])
        compare(actual, operator, expected)
      else
        !!(item[atom] || item[atom.to_sym])
      end
      negated ? !matched : matched
    end

    def compare(actual, operator, expected)
      case operator
      when "=" then actual.to_s == expected.to_s
      when "!=" then actual.to_s != expected.to_s
      when ">" then numeric(actual) > numeric(expected)
      when ">=" then numeric(actual) >= numeric(expected)
      when "<" then numeric(actual) < numeric(expected)
      when "<=" then numeric(actual) <= numeric(expected)
      when "~=" then actual.to_s.include?(expected.to_s)
      else false
      end
    end

    def unquote(value)
      value.sub(/\A["']/, "").sub(/["']\z/, "")
    end

    def quoted?(value)
      value.to_s.match?(/\A(["']).*\1\z/)
    end

    def normalize_key(key)
      unquote(key.to_s).gsub("\\.", ".").gsub("\\,", ",")
    end

    def split_key_list(key)
      split_top_level(key.to_s, ",").map { |part| normalize_key(part.strip) }.reject(&:empty?)
    end

    def split_top_level(text, delimiter)
      parts = []
      current = +""
      quote = nil
      bracket_depth = 0
      escaped = false
      text.to_s.each_char do |char|
        if escaped
          current << char
          escaped = false
          next
        end

        if char == "\\"
          escaped = true
          next
        end

        if quote
          quote = nil if char == quote
          current << char
          next
        end

        if char == '"' || char == "'"
          quote = char
          current << char
          next
        end

        bracket_depth += 1 if char == "["
        bracket_depth -= 1 if char == "]" && bracket_depth.positive?

        if char == delimiter && bracket_depth.zero?
          parts << current
          current = +""
        else
          current << char
        end
      end
      parts << current
      parts
    end

    def recursive_project(current, key)
      key = normalize_key(key)
      values = []
      collect_recursive_values(current, key, values)
      values
    end

    def collect_recursive_values(current, key, values)
      case current
      when Hash
        values << current[key] if current.key?(key)
        values << current[key.to_sym] if current.key?(key.to_sym)
        current.each_value { |value| collect_recursive_values(value, key, values) }
      when Array
        current.each { |value| collect_recursive_values(value, key, values) }
      end
    end

    def cast(value)
      return value if value.is_a?(Numeric) || value == true || value == false
      return value.to_i if value.to_s.match?(/\A-?\d+\z/)
      return value.to_f if value.to_s.match?(/\A-?\d+\.\d+\z/)

      value.to_s
    end

    def numeric(value)
      value.is_a?(Numeric) ? value : value.to_s.to_f
    end

    def node_for(data_block, path, value, index)
      type = value.is_a?(Hash) ? "data_record" : "data_value"
      value_text = render_value(value)
      ComposerNode.new(
        id: "#{data_block.id}:data:#{index + 1}",
        source_key: data_block.source_key,
        type: type,
        source_position: data_block.source_position * 1000 + index + 1,
        level: nil,
        text: value_text.strip,
        attributes: data_block.attributes.merge(
          "path" => path.to_s,
          "source_type" => "data_block",
          "value" => value,
          "value_type" => value_type(value)
        ),
        children: [],
        raw: value_text.end_with?("\n") ? value_text : "#{value_text}\n",
        start_line: data_block.start_line,
        end_line: data_block.end_line
      )
    end

    def render_value(value)
      case value
      when Hash
        YAML.dump(value).sub(/\A---\s*\n/, "")
      when Array
        value.map { |item| render_value(item).strip }.join("\n")
      else
        value.to_s
      end
    end

    def value_type(value)
      case value
      when Hash then "object"
      when Array then "array"
      when String then "string"
      when Integer then "integer"
      when Float then "float"
      when TrueClass, FalseClass then "boolean"
      when NilClass then "null"
      else value.class.name
      end
    end
  end
end
