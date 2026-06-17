# frozen_string_literal: true

module MarkdownComposer
  class SelectionResolver
    attr_reader :index, :options, :diagnostics, :path

    def initialize(index:, options: {}, diagnostics: Diagnostics.new, path: nil)
      @index = index
      @options = options
      @diagnostics = diagnostics
      @path = path
    end

    def resolve(selector, within: nil)
      selector ||= { "type" => "all" }
      matches = if selector["types"]
        selector["types"].flat_map { |type| matches_for(type, within: within) }.uniq(&:id)
      else
        matches_for(selector["type"] || "all", within: within)
      end
      matches = apply_where(matches, selector["where"]) if selector["where"]
      matches = Take.apply(matches, selector["take"], diagnostics: diagnostics, path: path, seed: options.fetch(:seed, 0)) if selector["take"]
      diagnostics.warn("selection.empty", "Selection matched no content", path: path) if matches.empty?
      matches
    end

    def resolve_with_includes(selector, include_config)
      resolve(selector).flat_map do |unit|
        include_units(unit, include_config || [ { "type" => "all" } ])
      end.uniq(&:id).sort_by(&:source_position)
    end

    def include_units(unit, include_config)
      included = []
      excluded = []

      Array(include_config).each do |item|
        if item["exclude"]
          excluded.concat(resolve_nested(unit, item["exclude"]))
        else
          included.concat(resolve_nested(unit, item))
        end
      end

      (included - excluded).uniq(&:id).sort_by(&:source_position)
    end

    private

    def resolve_nested(unit, item)
      type = item["type"] || "all"
      matches = case type
      when "all"
        emit_all(unit)
      when "content"
        nested_nodes(unit, include_heading: false)
      when "heading_title"
        unit.respond_to?(:heading_node) ? [ unit.heading_node ].compact : []
      when "data_path"
        DataPath.resolve(unit, item["path"], diagnostics: diagnostics, diagnostic_path: path)
      else
        matches_for(type, within: unit)
      end
      matches = apply_where(matches, item["where"]) if item["where"]
      matches = Take.apply(matches, item["take"], diagnostics: diagnostics, path: path, seed: options.fetch(:seed, 0)) if item["take"]

      if item["include"]
        matches.flat_map { |match| include_units(match, item["include"]) }
      else
        matches.flat_map { |match| expand_unit(match) }
      end
    end

    def matches_for(type, within:)
      type = Registries.default.unit_tokens.normalise(type) || type.to_s
      if type == "all"
        return within ? emit_all(within) : [ *index.root.body_nodes, *index.root.child_sections ]
      end

      collection = within ? nested_candidates(within) : all_candidates
      if type == "section"
        section_candidates(within)
      elsif type == "heading"
        heading_candidates(within)
      elsif section_token?(type)
        level = type[/heading_(\d)_section/, 1].to_i
        collection.select { |unit| unit.respond_to?(:heading_node) && unit.level == level }
      elsif heading_token?(type)
        level = type[/heading_(\d)/, 1].to_i
        collection.select { |unit| unit.is_a?(ComposerNode) && unit.type == "heading_#{level}" }
      elsif type == "list"
        collection.select { |unit| unit.is_a?(ComposerNode) && %w[ordered_list unordered_list].include?(unit.type) }
      else
        collection.select { |unit| unit.is_a?(ComposerNode) && unit.type == type }
      end
    end

    def all_candidates
      [ *index.sections, *index.nodes, *index.nodes.flat_map(&:children) ].flatten
    end

    def section_candidates(within)
      sections = if within.nil?
        index.sections
      elsif within.respond_to?(:child_sections)
        descendant_sections(within)
      else
        []
      end

      sections.compact.uniq(&:id).sort_by(&:source_position)
    end

    def descendant_sections(section)
      section.child_sections.flat_map { |child| [ child, *descendant_sections(child) ] }
    end

    def heading_candidates(within)
      nodes = if within.nil?
        index.nodes
      elsif within.respond_to?(:heading_node)
        [ *within.all_nodes, *within.all_nodes.flat_map(&:children) ].flatten
      elsif within.is_a?(ComposerNode)
        [ within, *within.children ]
      else
        []
      end

      nodes.compact.uniq(&:id).select { |unit| unit.is_a?(ComposerNode) && unit.heading? }.sort_by(&:source_position)
    end

    def nested_candidates(unit)
      return all_candidates unless unit
      return unit.children if unit.is_a?(ComposerNode) && unit.children.any?
      return [] unless unit.respond_to?(:heading_node)

      [ *unit.child_sections, *unit.body_nodes, *unit.all_nodes, *unit.all_nodes.flat_map(&:children) ].flatten.compact.uniq(&:id)
    end

    def nested_nodes(unit, include_heading:)
      if unit.respond_to?(:heading_node)
        nodes = []
        nodes << unit.heading_node if include_heading && unit.heading_node
        nodes.concat(unit.body_nodes.reject { |node| derived_node?(node) })
        unit.child_sections.each { |child| nodes.concat(nested_nodes(child, include_heading: true)) }
        nodes.compact.uniq(&:id).sort_by(&:source_position)
      elsif unit.is_a?(ComposerNode)
        [ unit ]
      else
        []
      end
    end

    def emit_all(unit)
      expand_unit(unit)
    end

    def expand_unit(unit)
      nested_nodes(unit, include_heading: true)
    end

    def derived_node?(node)
      node.respond_to?(:attributes) && node.attributes["derived"]
    end

    def apply_where(matches, where)
      total = matches.length
      matches.each_with_index.select do |(unit, index)|
        Where.match?(unit, where, position: index + 1, total: total, options: options)
      end.map(&:first)
    end

    def section_token?(type)
      type.match?(/\Aheading_[1-6]_section\z/)
    end

    def heading_token?(type)
      type.match?(/\Aheading_[1-6]\z/)
    end
  end
end
