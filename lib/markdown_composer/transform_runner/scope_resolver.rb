# frozen_string_literal: true

module MarkdownComposer
  class TransformRunner
    module ScopeResolver
      private

      def replace_in_scope(scope, path:)
        ranges = scope_ranges(scope, path: path)
        lines = buffer.markdown.lines
        ranges.sort_by(&:begin).reverse_each do |range|
          text = lines[(range.begin - 1)..(range.end - 1)].join
          lines[(range.begin - 1)..(range.end - 1)] = [ yield(text) ]
        end
        set_markdown(lines.join)
      end

      def rewrite_matching_lines(scope)
        idx = buffer.index
        matches = if output_scope?(scope)
          idx.nodes
        else
          resolver = SelectionResolver.new(index: idx, options: options, diagnostics: diagnostics, path: "scope")
          scope["include"] ? resolver.resolve_with_includes(scope, scope["include"]) : resolver.resolve(scope)
        end
        counters = Hash.new(0)
        lines = buffer.markdown.lines
        matches.each do |unit|
          next unless unit.is_a?(ComposerNode)

          line_index = unit.start_line - 1
          lines[line_index] = yield(lines[line_index], unit, counters)
        end
        set_markdown(lines.join)
      end

      def scope_ranges(scope, path:)
        scope_matches(scope, path: path).map(&:first)
      end

      def scope_matches(scope, path:)
        return [ [ 1..buffer.markdown.lines.length, buffer.index.root, 1 ] ] if output_scope?(scope)

        idx = buffer.index
        scope_path = "#{path}.scope"
        resolver = SelectionResolver.new(index: idx, options: options, diagnostics: diagnostics, path: scope_path)
        matches = scope["include"] ? resolver.resolve_with_includes(scope, scope["include"]) : resolver.resolve(scope)
        diagnostics.warn("transform.scope_empty", "Transform scope matched no content", path: scope_path) if matches.empty?
        matches.each_with_index.map { |unit, index| [ unit.start_line..unit.end_line, unit, index + 1 ] }
      end

      def output_scope?(scope)
        scope && scope["type"] == "output"
      end

      def replace_ranges(ranges, content)
        lines = buffer.markdown.lines
        ranges.sort_by(&:begin).reverse_each do |range|
          lines[(range.begin - 1)..(range.end - 1)] = content.empty? ? [] : [ ensure_block(content) ]
        end
        set_markdown(lines.join)
      end

      def replace_matches(matches, transform)
        lines = buffer.markdown.lines
        matches.sort_by { |range, _unit, _index| range.begin }.reverse_each do |range, unit, index|
          content = content_for(transform, unit: unit, index: index)
          lines[(range.begin - 1)..(range.end - 1)] = content.empty? ? [] : [ ensure_block(content) ]
        end
        set_markdown(lines.join)
      end

      def nested_target_ranges(target, unit, path:)
        return [] unless unit
        return [ unit.start_line..unit.start_line ] if target["position"] == "start"
        return [ unit.end_line..unit.end_line ] if target["position"] == "end"

        selector = target.reject { |key, _| %w[placement start end position].include?(key) }
        idx = buffer.index
        resolver = SelectionResolver.new(index: idx, options: options, diagnostics: diagnostics, path: path)
        ranges = resolver.resolve(selector, within: unit).map { |match| match.start_line..match.end_line }
        diagnostics.warn("transform.target_empty", "Transform target matched no scoped content", path: path) if ranges.empty?
        ranges
      end
    end
  end
end
