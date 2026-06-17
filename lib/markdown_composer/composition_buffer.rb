# frozen_string_literal: true

module MarkdownComposer
  class CompositionBuffer
    attr_reader :diagnostics, :origin_nodes

    def initialize(markdown = +"", diagnostics: Diagnostics.new)
      @markdown = markdown.dup
      @diagnostics = diagnostics
      @origin_nodes = []
    end

    def markdown
      @markdown.dup
    end

    def empty?
      @markdown.strip.empty?
    end

    def set(units)
      @markdown = units_to_markdown(units)
      @origin_nodes = origin_units(units)
      self
    end

    def append(units)
      @origin_nodes.concat(origin_units(units))
      insert_at_end(units_to_markdown(units))
    end

    def prepend(units)
      @origin_nodes = origin_units(units) + @origin_nodes
      insert_at_start(units_to_markdown(units))
    end

    def insert_before(target, units, options: {})
      insert_relative(target, units, :before, options: options)
    end

    def insert_after(target, units, options: {})
      insert_relative(target, units, :after, options: options)
    end

    def replace(target, units, options: {})
      if target && target["position"] == "output"
        return set(units)
      end

      ranges = target_ranges(target, options: options)
      return warn_empty_destructive_target("replace", path: "target") if ranges.empty?

      @origin_nodes.concat(origin_units(units))
      replace_ranges(ranges, units_to_markdown(units))
    end

    def remove(target, options: {})
      ranges = target_ranges(target, options: options)
      return warn_empty_destructive_target("remove_buffer_target", path: "target") if ranges.empty?

      replace_ranges(ranges, "")
    end

    def copy(target, units, options: {})
      placement = target&.fetch("placement", nil) || "after"
      placement == "before" ? insert_before(target, units, options: options) : insert_after(target, units, options: options)
    end

    def place_markdown(target, markdown, origin_nodes: [], options: {})
      target ||= { "position" => "end" }
      content = normalize_markdown_fragment(markdown)
      origins = Array(origin_nodes).compact

      case target["position"]
      when "output"
        @origin_nodes = origins
        @markdown = trim_outer_blank_lines(content)
        @markdown = normalize_markdown_fragment(@markdown) unless @markdown.empty?
      when "start"
        @origin_nodes = origins + @origin_nodes
        insert_at_start(content)
      when "end"
        @origin_nodes.concat(origins)
        insert_at_end(content)
      when nil
        place_markdown_relative(target, content, origins, target["placement"] == "before" ? :before : :after, options: options)
      end

      self
    end

    def insert_between(start_target, end_target, units, options: {})
      start_ranges = target_ranges(start_target, options: options)
      end_ranges = target_ranges(end_target, options: options)
      return diagnostics.warn("target.empty", "Between target matched no buffer content", path: "target") if start_ranges.empty? || end_ranges.empty?

      start_range = start_ranges.first
      end_range = end_ranges.first
      if start_range.end >= end_range.begin
        diagnostics.error("target.order_invalid", "Between start anchor must resolve before end anchor", path: "target")
        return self
      end

      @origin_nodes.concat(origin_units(units))
      buffer_lines = lines
      @markdown = join_markdown_fragments(
        buffer_lines[0...start_range.end].to_a.join,
        units_to_markdown(units),
        buffer_lines[start_range.end..].to_a.join
      )
      self
    end

    def move(selector, target, units = nil, options: {})
      ranges = units ? unit_ranges(units) : target_ranges(selector, options: options)
      return warn_empty_destructive_target("move", path: "select") if ranges.empty?
      return warn_empty_destructive_target("move", path: "target") if target_ranges(target, options: options).empty?

      moved = units ? units_to_markdown(units) : ranges.map { |range| lines[(range.begin - 1)..(range.end - 1)].join }.join("\n")
      replace_ranges(ranges, "")
      unit = ComposerNode.new(id: "buffer:moved", source_key: "buffer", type: "paragraph", source_position: 0, level: nil, text: moved, attributes: {}, children: [], raw: moved, start_line: 1, end_line: moved.lines.length)
      copy(target, [ unit ], options: options)
    end

    def index
      DocumentIndex.from_markdown(@markdown, source_key: "buffer", diagnostics: diagnostics)
    end

    def replace_markdown(markdown)
      @markdown = markdown.to_s
      self
    end

    def replace_markdown_ranges(replacements)
      buffer_lines = lines
      Array(replacements).sort_by { |replacement| replacement.fetch(:range).begin }.reverse_each do |replacement|
        range = replacement.fetch(:range)
        content = replacement.fetch(:markdown).to_s
        start = [ range.begin - 1, 0 ].max
        finish = [ range.end - 1, buffer_lines.length - 1 ].min
        replacement_lines = content.empty? ? [] : [ normalize_markdown_fragment(content) ]
        buffer_lines[start..finish] = replacement_lines
      end
      @markdown = buffer_lines.join
      sync_origins_to_current!
      self
    end

    def dedupe_by_origin!
      seen = {}
      deduped = []
      origin_nodes.each do |node|
        key = node.attributes["origin_id"] || node.id
        next if seen[key]

        seen[key] = true
        deduped << node
      end
      set(deduped)
    end

    def sync_origins_to_current!
      @origin_nodes = index.nodes
      self
    end

    def to_h
      {
        type: "composition_buffer",
        markdown: markdown,
        origins: origin_nodes.map { |node| { id: node.id, origin_id: node.attributes["origin_id"], source_key: node.source_key, source_position: node.source_position } },
        nodes: index.nodes.map(&:to_h),
        sections: index.sections.map(&:to_h)
      }
    end

    private

    def insert_relative(target, units, placement, options:)
      ranges = target_ranges(target, options: options)
      content = units_to_markdown(units)
      return diagnostics.warn("target.empty", "Target matched no buffer content", path: "target") if ranges.empty?

      range = ranges.first
      buffer_lines = lines
      insertion_index = placement == :before ? range.begin - 1 : range.end
      @markdown = join_markdown_fragments(
        buffer_lines[0...insertion_index].to_a.join,
        content,
        buffer_lines[insertion_index..].to_a.join
      )
      @origin_nodes.concat(origin_units(units))
      self
    end

    def place_markdown_relative(target, content, origins, placement, options:)
      if target["placement"] == "between"
        return place_markdown_between(target["start"], target["end"], content, origins, options: options)
      end

      ranges = target_ranges(target, options: options)
      return diagnostics.warn("target.empty", "Target matched no buffer content", path: "target") if ranges.empty?

      range = ranges.first
      buffer_lines = lines
      insertion_index = placement == :before ? range.begin - 1 : range.end
      @markdown = join_markdown_fragments(
        buffer_lines[0...insertion_index].to_a.join,
        content,
        buffer_lines[insertion_index..].to_a.join
      )
      @origin_nodes.concat(origins)
      self
    end

    def place_markdown_between(start_target, end_target, content, origins, options:)
      start_ranges = target_ranges(start_target, options: options)
      end_ranges = target_ranges(end_target, options: options)
      return diagnostics.warn("target.empty", "Between target matched no buffer content", path: "target") if start_ranges.empty? || end_ranges.empty?

      start_range = start_ranges.first
      end_range = end_ranges.first
      if start_range.end >= end_range.begin
        diagnostics.error("target.order_invalid", "Between start anchor must resolve before end anchor", path: "target")
        return self
      end

      buffer_lines = lines
      @markdown = join_markdown_fragments(
        buffer_lines[0...start_range.end].to_a.join,
        content,
        buffer_lines[start_range.end..].to_a.join
      )
      @origin_nodes.concat(origins)
      self
    end

    def insert_at_end(content)
      @markdown = join_markdown_fragments(@markdown, content)
      self
    end

    def insert_at_start(content)
      @markdown = join_markdown_fragments(content, @markdown)
      self
    end

    def target_ranges(target, options:)
      target ||= { "position" => "output" }
      return [ 1..[ lines.length, 1 ].max ] if target["position"] == "output"
      return [ 1..0 ] if target["position"] == "start"
      return [ (lines.length + 1)..lines.length ] if target["position"] == "end"

      idx = index
      resolver = SelectionResolver.new(index: idx, options: options, diagnostics: diagnostics, path: "target")
      selector = target.reject { |key, _| %w[placement start end position].include?(key) }
      resolver.resolve(selector).map { |unit| unit.start_line..unit.end_line }
    end

    def unit_ranges(units)
      Array(units).compact
        .reject { |unit| unit.respond_to?(:attributes) && unit.attributes["derived"] }
        .map { |unit| unit.start_line..unit.end_line }
        .sort_by(&:begin)
        .each_with_object([]) do |range, merged|
          if merged.any? && range.begin <= merged.last.end + 1
            merged[-1] = merged.last.begin..[ merged.last.end, range.end ].max
          else
            merged << range
          end
        end
    end

    def warn_empty_destructive_target(action, path:)
      diagnostics.warn(
        "target.empty_destructive",
        "#{action} matched no buffer content and made no destructive change",
        path: path,
        details: { action: action }
      )
      self
    end

    def replace_ranges(ranges, content)
      buffer_lines = lines
      ranges.sort_by(&:begin).reverse_each do |range|
        start = [ range.begin - 1, 0 ].max
        finish = [ range.end - 1, buffer_lines.length - 1 ].min
        replacement = content.empty? ? [] : [ normalize_markdown_fragment(content) ]
        buffer_lines[start..finish] = replacement
      end
      @markdown = buffer_lines.join
      self
    end

    def units_to_markdown(units)
      serialize_units(origin_units(units))
    end

    def origin_units(units)
      Array(units).compact.uniq(&:id).sort_by(&:source_position).map { |unit| clone_origin(unit) }
    end

    def clone_origin(unit)
      attrs = unit.attributes.merge("origin_id" => unit.attributes["origin_id"] || unit.id, "origin_source_key" => unit.attributes["origin_source_key"] || unit.source_key)
      unit.with(id: "buffer:#{unit.id}:#{object_id}:#{unit.source_position}", source_key: "buffer", attributes: attrs)
    end

    def serialize_units(units)
      result = +""
      previous = nil
      Array(units).each do |unit|
        text = normalize_markdown_fragment(unit.raw)
        next if text.strip.empty?

        if result.empty?
          result << text
        elsif tight_continuation?(previous, unit)
          result = result.sub(/\n+\z/, "\n")
          result << text.sub(/\A\n+/, "")
        else
          result = result.sub(/\n+\z/, "\n\n")
          result << text.sub(/\A\n+/, "")
        end
        previous = unit
      end
      result
    end

    def join_markdown_fragments(*fragments)
      text = fragments.map { |fragment| trim_outer_blank_lines(fragment) }
        .reject(&:empty?)
        .join("\n\n")
      text.empty? ? +"" : "#{text}\n"
    end

    def normalize_markdown_fragment(content)
      text = content.to_s
      text = "#{text}\n" unless text.end_with?("\n")
      text
    end

    def trim_outer_blank_lines(content)
      fragment_lines = normalize_markdown_fragment(content).lines
      fragment_lines.shift while fragment_lines.first&.strip&.empty?
      fragment_lines.pop while fragment_lines.last&.strip&.empty?
      fragment_lines.join.sub(/\n\z/, "")
    end

    def tight_continuation?(previous, current)
      return false unless previous && current
      return false unless previous.source_key == current.source_key

      contiguous_list_items?(previous, current) || contiguous_table_fragments?(previous, current)
    end

    def contiguous_list_items?(previous, current)
      return false unless previous.type == "list_item" && current.type == "list_item"
      return false unless previous.attributes["ordered"] == current.attributes["ordered"]

      current.start_line == previous.end_line + 1
    end

    def contiguous_table_fragments?(previous, current)
      return false unless table_fragment?(previous) && table_fragment?(current)

      current.start_line <= previous.end_line + 1
    end

    def table_fragment?(unit)
      %w[table_head table_body table_row table_header table_cell].include?(unit.type)
    end

    def lines
      @markdown.lines
    end
  end
end
