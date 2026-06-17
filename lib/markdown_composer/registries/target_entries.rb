# frozen_string_literal: true

module MarkdownComposer
  module TargetRegistryEntries
    private

    def target_entries
      %w[output start end selector before after between in_place].map do |token|
        RegistryEntry.new(
          token: token,
          aliases: target_aliases(token),
          label: token.split("_").map(&:capitalize).join(" "),
          tooltip: target_tooltip(token),
          meaning: token,
          row_sentence: nil,
          support: { target: target_support(token) },
          source_formats: [],
          condition_fields: []
        )
      end
    end

    def target_aliases(token)
      return [ "whole output", "whole_output" ] if token == "output"
      return [ "in place" ] if token == "in_place"

      []
    end

    def target_support(token)
      %w[between in_place].include?(token) ? :advanced : :normal
    end

    def target_tooltip(token)
      return "Replace the selected included buffer content inline. Only valid with action modify and source buffer." if token == "in_place"

      "Target #{token}."
    end
  end
end
