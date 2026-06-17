# frozen_string_literal: true

module MarkdownComposer
  TakeRegistryEntry = MarkdownComposer.value_object(:token, :aliases, :label, :tooltip, :meaning, :support, :value_type, :deterministic) do
    def to_h
      {
        token: token,
        aliases: aliases,
        label: label,
        tooltip: tooltip,
        meaning: meaning,
        support: support,
        value_type: value_type,
        deterministic: deterministic
      }
    end
  end
end
