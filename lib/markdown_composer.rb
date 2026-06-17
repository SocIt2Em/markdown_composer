# frozen_string_literal: true

require "yaml"
require "json"

require_relative "markdown_composer/version"
require_relative "markdown_composer/value_object"
require_relative "markdown_composer/diagnostics"
require_relative "markdown_composer/registries"
require_relative "markdown_composer/source"
require_relative "markdown_composer/source_list_builder"
require_relative "markdown_composer/plan"
require_relative "markdown_composer/plan_builder"
require_relative "markdown_composer/result"
require_relative "markdown_composer/document_index"
require_relative "markdown_composer/take"
require_relative "markdown_composer/where"
require_relative "markdown_composer/data_path"
require_relative "markdown_composer/selection_resolver"
require_relative "markdown_composer/composition_buffer"
require_relative "markdown_composer/markdown_renderer"
require_relative "markdown_composer/transform_options"
require_relative "markdown_composer/validator"
require_relative "markdown_composer/executor"
require_relative "markdown_composer/transform_runner"
require_relative "markdown_composer/transforms/registry"
require_relative "markdown_composer/capabilities"

module MarkdownComposer
  class << self
    def compose(sources:, config: nil, plan: nil, options: {})
      plan ||= config
      raise ArgumentError, "provide config: or plan:" unless plan

      plan = plan.is_a?(Plan) ? plan : Plan.new(plan)
      Executor.new(sources: sources, plan: plan, options: options).call
    end

    def normalise(config_or_rows)
      plan = if config_or_rows.is_a?(Plan)
        config_or_rows
      elsif config_or_rows.is_a?(Array)
        Plan.from_rows(config_or_rows)
      else
        Plan.new(config_or_rows)
      end
      plan.to_h
    end
    alias normalize normalise

    def validate(config:, sources: [], options: {})
      plan = config.is_a?(Plan) ? config : Plan.new(config)
      normalized_sources = Array(sources).map { |source| Source.build(source) }
      diagnostics = Validator.new(plan, sources: normalized_sources, options: options).call
      {
        valid: !diagnostics.any_errors?,
        plan: plan.to_h,
        diagnostics: diagnostics.as_json,
        errors: diagnostics.errors.map(&:to_h)
      }
    end

    def capabilities(options: {})
      Capabilities.build(options)
    end

    def plan(&block)
      builder = PlanBuilder.new
      builder.instance_eval(&block) if block
      builder.to_plan
    end

    def source_list(&block)
      builder = SourceListBuilder.new
      builder.instance_eval(&block) if block
      builder.to_a
    end

    def parse_yaml(yaml_string)
      Plan.new(YAML.safe_load(yaml_string, permitted_classes: [ Symbol ], aliases: false) || {})
    rescue Psych::SyntaxError => e
      Plan.invalid("yaml.syntax", e.message)
    end

    def parse_json(json_string)
      Plan.new(JSON.parse(json_string))
    rescue JSON::ParserError => e
      Plan.invalid("json.syntax", e.message)
    end

    def to_yaml(plan)
      plan = Plan.new(plan) unless plan.is_a?(Plan)
      YAML.dump(plan.to_h)
    end

    def to_json(plan, pretty: true)
      plan = Plan.new(plan) unless plan.is_a?(Plan)
      pretty ? JSON.pretty_generate(plan.to_h) : JSON.generate(plan.to_h)
    end

    def parse_rows(row_hashes)
      Plan.from_rows(row_hashes)
    end

    def to_rows(plan)
      plan = Plan.new(plan) unless plan.is_a?(Plan)
      plan.steps
    end

    def registries
      Registries.default
    end
  end
end
