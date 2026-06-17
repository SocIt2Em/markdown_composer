# frozen_string_literal: true

module MarkdownComposer
  module DefaultTransformEntries
    private

    def transform_entries
      {
        heading_numbers: %w[keep strip add rebuild],
        replace_text: %w[literal word regex],
        links: %w[keep unwrap remove rewrite_url nofollow target_blank],
        heading_levels: %w[promote demote normalise],
        remove_empty: %w[remove],
        insert_before: %w[insert],
        insert_after: %w[insert],
        prepend_content: %w[insert],
        append_content: %w[insert],
        replace_content: %w[replace],
        remove_content: %w[remove],
        dedupe: %w[source_node_id normalised_text],
        order: %w[action_order source_order target_order],
        sanitise: %w[block_safe text_only links_unwrapped strict],
        adapter: []
      }.map do |token, modes|
        support = %i[order sanitise adapter].include?(token) ? :advanced : :normal
        support = :adapter_policy if %i[sanitise adapter].include?(token)
        RegistryEntry.new(token: token.to_s, aliases: [], label: token.to_s.split("_").map(&:capitalize).join(" "), tooltip: "Run #{token} transform.", meaning: token.to_s, row_sentence: nil, support: { transform: support, modes: modes }, source_formats: [], condition_fields: [])
      end
    end
  end
end
