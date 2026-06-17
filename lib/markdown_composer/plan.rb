# frozen_string_literal: true

module MarkdownComposer
  class Plan
    attr_reader :config, :diagnostics

    def self.invalid(code, message)
      plan = new({})
      plan.diagnostics.error(code, message)
      plan
    end

    def self.from_rows(row_hashes)
      new("compose" => Array(row_hashes).map { |row| normalize_hash(row) })
    end

    def self.normalize_hash(value)
      value.to_h.transform_keys { |key| key.to_s.downcase.tr(" ", "_") }
    end

    def initialize(config)
      @diagnostics = Diagnostics.new
      @config = normalize(config || {})
    end

    def version
      config.fetch("version", 1)
    end

    def output
      config.fetch("output", "markdown").to_s
    end

    def steps
      Array(compose_config).map { |step| normalize_step(step) }
    end

    def transforms
      Array(transform_config).map.with_index { |transform, index| normalize_transform(transform, path: "transform[#{index}]") }
    end

    def to_h
      canonical = config.reject { |key, _value| %w[steps transforms compose transform].include?(key) }
      canonical.merge("compose" => steps, "transform" => transforms, "output" => output)
    end

    private

    def compose_config
      config.key?("compose") ? config["compose"] : config["steps"]
    end

    def transform_config
      config.key?("transform") ? config["transform"] : config["transforms"]
    end

    def normalize(value)
      case value
      when Hash
        value.each_with_object({}) { |(key, child), hash| hash[key.to_s] = normalize(child) }
      when Array
        value.map { |child| normalize(child) }
      else
        value
      end
    end

    def normalize_step(step)
      step = normalize(step)
      step["source"] = normalize_source_ref(step["source"])
      step["select"] = normalize_selector(step["select"] || step["selector"] || { "type" => "all" }, :select)
      step["include"] = normalize_include(step["include"])
      step["action"] = normalize_action(step["action"] || "set")
      step["target"] = normalize_target(step["target"]) if step.key?("target")
      step["transforms"] = normalize_row_transforms(step["transforms"]) if step.key?("transforms")
      step
    end

    def normalize_transform(transform, path: nil)
      transform = normalize(transform)
      transform["scope"] = normalize_selector(transform["scope"] || { "type" => "output" }, :scope)
      transform["transform"] = normalize_token(transform["transform"], :transform)
      transform["options"] = normalize_options(transform["options"] || {}, path: path && "#{path}.options")
      transform
    end

    def normalize_source_ref(source)
      source = { "type" => "current" } if source.nil?
      source = { "type" => source } if source.is_a?(String) || source.is_a?(Symbol)
      source = normalize(source)
      type = Registries.default.sources.normalise(source["type"] || "current") || source["type"].to_s
      source.merge("type" => type)
    end

    def normalize_action(action)
      Registries.default.actions.normalise(action.to_s.tr(" ", "_").downcase) || action.to_s
    end

    def normalize_token(token, consumer)
      registry = consumer == :transform ? Registries.default.transforms : Registries.default.unit_tokens
      registry.normalise(token.to_s) || token.to_s
    end

    def normalize_selector(selector, consumer)
      return parse_selector(selector, consumer) if selector.is_a?(String)

      selector = normalize(selector || {})
      if selector["types"]
        selector["types"] = Array(selector["types"]).map { |type| normalize_token(type, consumer) }
      else
        selector["type"] = normalize_token(selector["type"] || "all", consumer)
      end
      selector["take"] = normalize_take(selector["take"]) if selector.key?("take")
      selector["where"] = normalize_where(selector["where"]) if selector.key?("where")
      selector["include"] = normalize_include(selector["include"]) if selector.key?("include")
      selector
    end

    def normalize_include(include_config)
      include_config = [ { "type" => "all" } ] if include_config.nil? || include_config == ""
      include_config = [ include_config ] unless include_config.is_a?(Array)
      include_config.flat_map { |item| normalize_include_item(item) }
    end

    def normalize_include_item(item)
      return parse_data_path(item) if item.is_a?(String) && data_path_syntax?(item)
      return parse_include(item) if item.is_a?(String)

      item = normalize(item)
      if item.key?("exclude")
        excluded = normalize_include_item(item["exclude"]).first
        return [ { "exclude" => excluded } ]
      end

      item["type"] = normalize_token(item["type"] || "all", :include)
      item["take"] = normalize_take(item["take"]) if item.key?("take")
      item["where"] = normalize_where(item["where"]) if item.key?("where")
      item["include"] = normalize_include(item["include"]) if item.key?("include")
      [ item ]
    end

    def normalize_target(target)
      return parse_target(target) if target.is_a?(String)

      target = normalize(target || {})
      target["position"] = normalize_target_position(target["position"]) if target["position"]
      if target["type"].to_s.match?(/\Ain[_ ]place\z/i)
        target["position"] = normalize_target_position(target.delete("type"))
      end
      target["type"] = normalize_token(target["type"], :target) if target["type"]
      target["take"] = normalize_take(target["take"]) if target.key?("take")
      target["where"] = normalize_where(target["where"]) if target.key?("where")
      target["start"] = normalize_target(target["start"]) if target["start"]
      target["end"] = normalize_target(target["end"]) if target["end"]
      target
    end

    def normalize_options(options, path: nil)
      options = parse_options(options, path: path) if options.is_a?(String)
      options = normalize(options)
      unless options.respond_to?(:transform_values)
        diagnostics.error(
          "transform.options_syntax",
          "Options must be a readable options string or object",
          path: path
        )
        return {}
      end

      options.transform_values do |value|
        case value
        when Array
          value.map { |item| normalize_option_value(item) }
        else
          normalize_option_value(value)
        end
      end
        .tap do |hash|
          hash["target"] = normalize_target(hash["target"]) if hash["target"].is_a?(String) || hash["target"].is_a?(Hash)
        end
    end

    def parse_options(string, path: nil)
      split_option_parts(string, ";", path: path).each_with_object({}) do |part, hash|
        key, value = split_option_pair(part)
        hash[key] = parse_option_value(key, value) unless key.empty?
      end
    end

    def split_option_parts(text, separator, path: nil)
      parts = []
      current = +""
      depth = 0
      bracket_depth = 0
      brace_depth = 0
      quote = nil
      chars = text.to_s.each_char.to_a

      chars.each do |char|
        quote = next_quote_state(quote, char)
        if quote.nil?
          depth += 1 if char == "("
          depth -= 1 if char == ")"
          bracket_depth += 1 if char == "["
          bracket_depth -= 1 if char == "]"
          brace_depth += 1 if char == "{"
          brace_depth -= 1 if char == "}"
        end

        if char == separator && quote.nil? && depth.zero? && bracket_depth.zero? && brace_depth.zero?
          parts << current.strip unless current.strip.empty?
          current = +""
        else
          current << char
        end
      end

      diagnostics.error("transform.options_syntax", "Missing closing #{quote} quote in options", path: path) if quote
      parts << current.strip unless current.strip.empty?
      parts
    end

    def split_option_pair(part)
      text = part.to_s.strip
      index = top_level_separator_index(text, ":")
      return [ text.downcase.tr(" ", "_"), true ] unless index

      [
        text[0...index].strip.downcase.tr(" ", "_"),
        text[(index + 1)..].to_s.strip
      ]
    end

    def parse_option_value(key, value)
      text = value.to_s.strip
      return "" if text.empty?
      return unquote(text) if quoted?(text)
      return true if text == "true"
      return false if text == "false"
      return nil if text == "null" || text == "nil"
      return text.to_i if text.match?(/\A-?\d+\z/)

      if key == "levels" && text.include?(",")
        return split_include_parts(text, ",").map { |item| parse_option_value(key, item) }
      end

      text
    end

    def top_level_separator_index(text, separator)
      depth = 0
      bracket_depth = 0
      brace_depth = 0
      quote = nil
      text.to_s.each_char.with_index do |char, index|
        quote = next_quote_state(quote, char)
        if quote.nil?
          depth += 1 if char == "("
          depth -= 1 if char == ")"
          bracket_depth += 1 if char == "["
          bracket_depth -= 1 if char == "]"
          brace_depth += 1 if char == "{"
          brace_depth -= 1 if char == "}"
        end

        return index if char == separator && depth.zero? && bracket_depth.zero? && brace_depth.zero? && quote.nil?
      end
      nil
    end

    def quoted?(value)
      text = value.to_s
      (text.start_with?('"') && text.end_with?('"')) || (text.start_with?("'") && text.end_with?("'"))
    end

    def unquote(value)
      value.to_s[1..-2]
    end

    def normalize_option_value(value)
      token = Registries.default.unit_tokens.normalise(value.to_s)
      token || value
    end

    def normalize_take(take)
      return Take.parse(take) if take.is_a?(String) || take.is_a?(Symbol)

      take = normalize(take || {})
      take["position"] = Array(take["position"]).map(&:to_i) if take.key?("position")
      take
    end

    def normalize_where(where)
      Where.normalize(where)
    end

    def parse_selector(string, consumer)
      text = string.strip
      nested = nil
      if text =~ /\{(.+)\}\s*\z/
        nested = Regexp.last_match(1)
        text = text.sub(/\{.+\}\s*\z/, "").strip
      end

      where = nil
      if text =~ /\s+where\s+(.+)\z/i
        where = Regexp.last_match(1).strip
        text = text.sub(/\s+where\s+.+\z/i, "").strip
      end

      take = nil
      if text =~ /\[(.+)\]\s*\z/
        take = Regexp.last_match(1)
        text = text.sub(/\[(.+)\]\s*\z/, "").strip
      end

      if text.include?(",")
        selector = { "types" => text.split(",").map { |part| normalize_token(part.strip, consumer) } }
      else
        selector = { "type" => normalize_token(text, consumer) }
      end
      selector["take"] = normalize_take(take) if take
      selector["where"] = normalize_where(where) if where
      selector["include"] = parse_include(nested, separator: ";") if nested
      selector
    end

    def parse_include(string, separator: ",")
      parts = split_include_parts(string, separator)
      parts.flat_map do |part|
        if data_path_syntax?(part)
          [ parse_data_path(part) ]
        elsif part =~ /\A(.+)\s+except\s+(.+)\z/i
          [ normalize_selector(Regexp.last_match(1), :include), { "exclude" => normalize_selector(Regexp.last_match(2), :include) } ]
        else
          [ normalize_selector(part, :include) ]
        end
      end
    end

    def parse_target(string)
      text = string.strip
      return { "position" => "output" } if text.match?(/\A(?:whole[_ ]output|output)\z/i)
      return { "position" => "start" } if text.match?(/\Astart\z/i)
      return { "position" => "end" } if text.match?(/\Aend\z/i)
      return { "position" => "in_place" } if text.match?(/\Ain[_ ]place\z/i)

      if text =~ /\Abefore\s+(.+)\z/i
        return parse_selector(Regexp.last_match(1), :target).merge("placement" => "before")
      end
      if text =~ /\Aafter\s+(.+)\z/i
        return parse_selector(Regexp.last_match(1), :target).merge("placement" => "after")
      end
      if text =~ /\Abetween\s+(.+)\s+and\s+(.+)\z/i
        return {
          "placement" => "between",
          "start" => parse_selector(Regexp.last_match(1), :target),
          "end" => parse_selector(Regexp.last_match(2), :target)
        }
      end

      parse_selector(text, :target)
    end

    def normalize_target_position(position)
      text = position.to_s.strip.downcase.tr(" ", "_")
      return "output" if text == "whole_output"
      return "in_place" if text == "in_place"

      text
    end

    def normalize_row_transforms(transforms)
      transforms = normalize(transforms)
      items = transforms.is_a?(Array) ? transforms : [ transforms ]
      items.map { |transform| normalize_row_transform(transform) }
    end

    def normalize_row_transform(transform)
      raw_transform = normalize(transform)
      scope_missing = !raw_transform.key?("scope")
      normalized = normalize_transform(raw_transform)
      normalized["_scope_missing"] = true if scope_missing
      normalized
    end

    def data_path_syntax?(text)
      text.to_s.strip.match?(/\Adata_path\((["']).*\1\)\z/)
    end

    def parse_data_path(text)
      if text.to_s.strip =~ /\Adata_path\((["'])(.*)\1\)\z/
        { "type" => "data_path", "path" => Regexp.last_match(2) }
      else
        { "type" => "data_path", "path" => "" }
      end
    end

    def split_include_parts(text, separator)
      depth = 0
      bracket_depth = 0
      brace_depth = 0
      quote = nil
      current = +""
      parts = []
      text.to_s.each_char do |char|
        quote = next_quote_state(quote, char)
        if quote.nil?
          depth += 1 if char == "("
          depth -= 1 if char == ")"
          bracket_depth += 1 if char == "["
          bracket_depth -= 1 if char == "]"
          brace_depth += 1 if char == "{"
          brace_depth -= 1 if char == "}"
        end

        if char == separator && depth.zero? && bracket_depth.zero? && brace_depth.zero? && quote.nil?
          parts << current.strip unless current.strip.empty?
          current = +""
        else
          current << char
        end
      end
      parts << current.strip unless current.strip.empty?
      parts
    end

    def next_quote_state(quote, char)
      return quote unless %w[" '].include?(char)
      return nil if quote == char
      return char if quote.nil?

      quote
    end
  end
end
