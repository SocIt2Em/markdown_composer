# frozen_string_literal: true

module MarkdownComposer
  module ActionRegistryEntries
    private

    def action_entries
      {
        set: [ "Set", "Set the output buffer to this content.", "Set (action) the output buffer from [Source] (source) using [Select] (select), including [Include] (include).", :default, "output", true, :normal ],
        append: [ "Append", "Append this content to the output buffer.", "Append (action) to the output buffer from [Source] (source) using [Select] (select), including [Include] (include).", :default, "end", true, :normal ],
        prepend: [ "Prepend", "Prepend this content to the output buffer.", "Prepend (action) to the output buffer from [Source] (source) using [Select] (select), including [Include] (include).", :default, "start", true, :normal ],
        insert_before: [ "Insert Before", "Insert this content before a target in the output buffer.", "Insert before (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).", :required, nil, true, :normal ],
        insert_after: [ "Insert After", "Insert this content after a target in the output buffer.", "Insert after (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).", :required, nil, true, :normal ],
        insert_between: [ "Insert Between", "Insert this content between two targets in the output buffer.", "Insert between (action) [Target] (target) from [Source] (source) using [Select] (select), including [Include] (include).", :required, nil, true, :advanced ],
        replace: [ "Replace", "Replace target content in the output buffer with this content.", "Replace (action) [Target] (target) in the output buffer with content from [Source] (source) using [Select] (select), including [Include] (include).", :required, nil, true, :normal ],
        copy: [ "Copy", "Copy this content to a target in the output buffer.", "Copy (action) content from [Source] (source) to [Target] (target) using [Select] (select), including [Include] (include).", :required, nil, true, :advanced ],
        move: [ "Move", "Move selected content within the output buffer.", "Move (action) content within the output buffer using [Select] (select), including [Include] (include), to [Target] (target).", :required, nil, true, :advanced ],
        modify: [ "Modify", "Transform selected source content, then place the transformed fragment in the output buffer.", "Modify (action) content from [Source] (source) using [Select] (select), including [Include] (include), transform it with [Transform] (transform), [Mode] (mode), using [Options] (options), then place it at [Target] (target).", :default, "end", true, :normal ],
        remove_buffer_target: [ "Remove Buffer Target", "Remove target content from the output buffer.", "Remove buffer target (action) [Target] (target) from the output buffer.", :required, nil, false, :normal ],
        transform_buffer_target: [ "Transform Buffer Target", "Transform target content in the output buffer.", "Transform buffer target (action) [Target] (target) in the output buffer with [Transform] (transform), [Mode] (mode), using [Options] (options).", :required, nil, false, :advanced ]
      }.map do |token, (label, tooltip, row_sentence, target_rule, default_target, uses_selected_content, support)|
        RegistryEntry.new(token: token.to_s, aliases: [ label.downcase.tr(" ", "_") ], label: label, tooltip: tooltip, meaning: row_sentence, row_sentence: row_sentence, support: { action: support, target_rule: target_rule, default_target: default_target, uses_selected_content: uses_selected_content }, source_formats: [], condition_fields: [])
      end
    end
  end
end
