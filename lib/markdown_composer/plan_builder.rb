# frozen_string_literal: true

module MarkdownComposer
  class PlanBuilder
    def initialize
      @rows = []
      @transforms = []
      @current = {}
      @output = nil
    end

    def from(source)
      @current["source"] = source
    end

    def select(selector)
      @current["select"] = selector
    end

    def include(*items)
      existing = Array(@current["include"])
      @current["include"] = existing.concat(items.flatten).compact
    end

    def target(target)
      @current["target"] = target
    end

    def output(format)
      @output = format.to_s
    end

    def set(target = nil)
      finish("set", target)
    end

    def append(target = nil)
      finish("append", target)
    end

    def prepend(target = nil)
      finish("prepend", target)
    end

    def insert_before(target)
      finish("insert_before", target)
    end

    def insert_after(target)
      finish("insert_after", target)
    end

    def insert_between(target)
      finish("insert_between", target)
    end

    def replace(target)
      finish("replace", target)
    end

    def copy(target)
      finish("copy", target)
    end

    def move(target)
      finish("move", target)
    end

    def modify(target = nil, transforms: nil)
      @current["transforms"] = Array(transforms) if transforms
      finish("modify", target)
    end

    def remove_buffer_target(target = nil)
      target ||= @current["select"]
      finish("remove_buffer_target", target)
    end

    def transform_buffer_target(target = nil, transforms: nil)
      @current["transforms"] = Array(transforms) if transforms
      finish("transform_buffer_target", target)
    end

    def transform(scope, transform, mode, options = {})
      @transforms << {
        "scope" => scope,
        "transform" => transform,
        "mode" => mode,
        "options" => options
      }
    end

    def to_plan
      config = { "compose" => @rows }
      config["transform"] = @transforms if @transforms.any?
      config["output"] = @output if @output
      Plan.new(config)
    end

    private

    def finish(action, target)
      row = @current.dup
      row["action"] = action
      row["target"] = target if target
      row["include"] = "all" if action == "remove_buffer_target" && !row.key?("include")
      @rows << row
      @current = {}
    end
  end
end
