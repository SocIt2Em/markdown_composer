# frozen_string_literal: true

module MarkdownComposer
  ConditionFieldRegistryEntry = MarkdownComposer.value_object(:token, :aliases, :label, :tooltip, :meaning, :predicates, :applies_to, :source_formats, :field_take) do
    def to_h
      {
        token: token,
        aliases: aliases,
        label: label,
        tooltip: tooltip,
        meaning: meaning,
        predicates: predicates,
        applies_to: applies_to,
        source_formats: source_formats,
        field_take: field_take
      }
    end
  end

  PredicateRegistryEntry = MarkdownComposer.value_object(:token, :aliases, :label, :tooltip, :meaning, :value_type, :support) do
    def to_h
      {
        token: token,
        aliases: aliases,
        label: label,
        tooltip: tooltip,
        meaning: meaning,
        value_type: value_type,
        support: support
      }
    end
  end

  WhereGroupRegistryEntry = MarkdownComposer.value_object(:token, :aliases, :label, :tooltip, :meaning, :arity) do
    def to_h
      {
        token: token,
        aliases: aliases,
        label: label,
        tooltip: tooltip,
        meaning: meaning,
        arity: arity
      }
    end
  end

  class WhereRegistry
    attr_reader :fields, :predicates, :groups

    def initialize(fields:, predicates:, groups:)
      @fields = Registry.new(fields)
      @predicates = Registry.new(predicates)
      @groups = Registry.new(groups)
    end

    def field?(token)
      fields.key?(token)
    end

    def predicate?(token)
      predicates.key?(token)
    end

    def group?(token)
      groups.key?(token)
    end

    def predicates_for(field)
      fields[field]&.predicates || []
    end

    def condition_map
      fields.entries.to_h { |entry| [ entry.token, entry.predicates ] }
    end

    def to_h
      {
        fields: fields.to_a,
        predicates: predicates.to_a,
        groups: groups.to_a
      }
    end
  end
end
