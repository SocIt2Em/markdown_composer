# frozen_string_literal: true

module MarkdownComposer
  module SourceRegistryEntries
    private

    def source_entries
      [
        [ "current", [], "Current Source", "Use the main source attached to this composer context." ],
        [ "explicit", [ "md_doc" ], "Explicit Source", "Use a selected source resolved by the host." ],
        [ "inherited", [ "effective_md_doc", "block_md_doc", "region_md_doc", "page_md_doc" ], "Inherited Source", "Use a host-resolved inherited source." ],
        [ "previous", [ "previous_source", "same_source" ], "Previous Source", "Use the effective source reference from the previous Composer row." ],
        [ "buffer", [ "output", "current_output", "composed_output" ], "Previous Output", "Use the current composition buffer." ],
        [ "inline", [], "Inline Source", "Use inline content stored in this config." ]
      ].map { |token, aliases, label, tooltip| RegistryEntry.new(token: token, aliases: aliases, label: label, tooltip: tooltip, meaning: label, row_sentence: nil, support: { source: :normal }, source_formats: %i[markdown html], condition_fields: []) }
    end
  end
end
