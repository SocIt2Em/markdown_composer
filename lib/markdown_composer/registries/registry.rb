# frozen_string_literal: true

module MarkdownComposer
  RegistryEntry = MarkdownComposer.value_object(:token, :aliases, :label, :tooltip, :meaning, :row_sentence, :support, :source_formats, :condition_fields) do
    def supports?(consumer, options = {})
      value = support.fetch(consumer.to_sym, :disabled).to_sym
      return true if %i[normal advanced output_only include_only].include?(value)
      return options.fetch(:optional_tokens, false) if value == :optional
      return options.fetch(:adapter_policy_tokens, false) if value == :adapter_policy

      false
    end

    def to_h
      {
        token: token,
        aliases: aliases,
        label: label,
        tooltip: tooltip,
        meaning: meaning,
        row_sentence: row_sentence,
        support: support,
        source_formats: source_formats,
        condition_fields: condition_fields
      }
    end
  end

  class Registry
    attr_reader :entries

    def initialize(entries)
      @entries = entries
      @by_token = entries.to_h { |entry| [ entry.token, entry ] }
      @aliases = entries.each_with_object({}) do |entry, map|
        entry.aliases.each { |alias_token| map[alias_token] = entry.token }
      end
    end

    def [](token)
      @by_token[normalise(token)]
    end

    def key?(token)
      !self[token].nil?
    end

    def fetch(token, default = nil)
      self[token] || default
    end

    def normalise(token)
      value = token.to_s
      @by_token.key?(value) ? value : @aliases[value]
    end

    def keys
      tokens
    end

    def tokens
      @by_token.keys
    end

    def to_a
      @entries.map(&:to_h)
    end
  end
end
