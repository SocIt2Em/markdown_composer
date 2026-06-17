# frozen_string_literal: true

require_relative "registries/registry"
require_relative "registries/take_registry"
require_relative "registries/where_registry"
require_relative "registries/support_values"
require_relative "registries/unit_token_entries"
require_relative "registries/source_entries"
require_relative "registries/action_entries"
require_relative "registries/target_entries"
require_relative "registries/take_entries"
require_relative "registries/condition_entries"
require_relative "transforms/default_entries"

module MarkdownComposer
  class Registries
    include UnitTokenRegistryEntries
    include SourceRegistryEntries
    include ActionRegistryEntries
    include TargetRegistryEntries
    include TakeRegistryEntries
    include WhereRegistryEntries
    include DefaultTransformEntries

    attr_reader :unit_tokens, :sources, :actions, :targets, :transforms, :take,
      :where, :condition_fields, :predicates, :where_groups, :conditions

    def self.default
      @default ||= new
    end

    def initialize
      @unit_tokens = Registry.new(unit_token_entries)
      @sources = Registry.new(source_entries)
      @actions = Registry.new(action_entries)
      @targets = Registry.new(target_entries)
      @transforms = Registry.new(transform_entries)
      @take = Registry.new(take_entries)
      @condition_fields = Registry.new(condition_field_entries)
      @predicates = Registry.new(predicate_entries)
      @where_groups = Registry.new(where_group_entries)
      @where = WhereRegistry.new(fields: condition_field_entries, predicates: predicate_entries, groups: where_group_entries)
      @conditions = @where.condition_map
    end
  end
end
