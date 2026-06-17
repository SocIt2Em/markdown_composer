# frozen_string_literal: true

module MarkdownComposer
  module UnitTokenRegistryEntries
    include RegistrySupportValues

    private

    def unit_token_entries
      base = canonical_unit_token_definitions

      (1..6).each do |level|
        base << unit_token("heading_#{level}_section", [ "h#{level}_section" ], "H#{level} Section", "Match H#{level} sections.", "Heading #{level} section.", all_normal)
        base << unit_token("heading_#{level}", [ "h#{level}" ], "H#{level} Heading", "Match H#{level} heading nodes.", "Heading #{level} node.", all_normal)
      end

      base.map do |definition|
        RegistryEntry.new(**definition.merge(row_sentence: nil, source_formats: %i[markdown html], condition_fields: condition_field_entries.map(&:token)))
      end
    end

    def canonical_unit_token_definitions
      [
        unit_token("all", [], "Whole Source / All", "Use the whole available content.", "Whole source or selected unit.", { select: :normal, include: :normal, target: :disabled, scope: :disabled }),
        unit_token("output", [], "Output", "Use the whole composed output.", "Composition buffer output.", { select: :disabled, include: :disabled, target: :normal, scope: :output_only }),
        unit_token("content", [], "Content", "Keep content inside the selected unit.", "Nested content excluding selected heading.", { select: :disabled, include: :include_only, target: :disabled, scope: :advanced }),
        unit_token("heading_title", [ "title" ], "Heading Title", "Keep only the heading title.", "Section heading node.", { select: :disabled, include: :include_only, target: :advanced, scope: :advanced }),
        unit_token("section", [ "sections" ], "Section", "Match heading-defined sections at any level.", "Heading-defined section.", all_normal),
        unit_token("heading", [ "headings" ], "Heading", "Match heading nodes at any level.", "Heading node.", all_normal),
        unit_token("paragraph", [ "p" ], "Paragraph", "Match paragraph nodes.", "Paragraph node.", all_normal),
        unit_token("link", [ "a" ], "Link", "Match links.", "Link node.", all_normal),
        unit_token("image", [ "img" ], "Image", "Match images.", "Image node.", all_normal),
        unit_token("list", [], "List", "Match list nodes.", "Ordered or unordered list.", all_normal),
        unit_token("unordered_list", [ "ul" ], "Unordered List", "Match bullet lists.", "Unordered list node.", all_normal),
        unit_token("ordered_list", [ "ol" ], "Ordered List", "Match numbered lists.", "Ordered list node.", all_normal),
        unit_token("list_item", [ "li" ], "List Item", "Match list items.", "List item node.", all_normal),
        unit_token("blockquote", [], "Blockquote", "Match blockquotes.", "Block quote node.", all_normal),
        unit_token("table", [], "Table", "Match whole tables.", "Table node.", all_normal),
        unit_token("table_head", [ "thead" ], "Table Head", "Match table header groups.", "Table header group.", all_advanced),
        unit_token("table_body", [ "tbody" ], "Table Body", "Match table body groups.", "Table body group.", all_advanced),
        unit_token("table_row", [ "tr" ], "Table Row", "Match table rows.", "Table row.", all_advanced),
        unit_token("table_header", [ "th" ], "Header Cell", "Match table header cells.", "Table header cell.", all_advanced),
        unit_token("table_cell", [ "td" ], "Table Cell", "Match table cells.", "Table cell.", all_advanced),
        unit_token("code_block", [], "Code Block", "Match fenced or block code.", "Code block.", all_normal),
        unit_token("inline_code", [], "Inline Code", "Match inline code spans.", "Inline code.", all_normal),
        unit_token("data_block", [], "Data Block", "Match structured YAML/JSON blocks.", "Structured data block.", { select: :normal, include: :normal, target: :advanced, scope: :advanced }),
        unit_token("data_path", [], "Data Path", "Keep a structured data path.", "Structured data path.", { select: :disabled, include: :include_only, target: :disabled, scope: :advanced }),
        unit_token("data_record", [], "Data Record", "Match composed data records.", "Structured output record.", { select: :disabled, include: :disabled, target: :advanced, scope: :output_only }),
        unit_token("data_value", [], "Data Value", "Match composed data values.", "Structured output value.", { select: :disabled, include: :disabled, target: :advanced, scope: :output_only }),
        unit_token("mermaid", [], "Mermaid", "Match Mermaid diagrams.", "Mermaid diagram.", all_normal),
        unit_token("math_block", [], "Math Block", "Match display math blocks.", "Display math.", all_normal),
        unit_token("inline_math", [], "Inline Math", "Match inline math spans.", "Inline math.", all_normal),
        unit_token("comment", [], "Comment", "Match comments.", "HTML comment.", all_normal),
        unit_token("raw_html", [], "Raw HTML", "Match raw HTML nodes.", "Raw HTML node.", all_adapter_policy)
      ]
    end

    def unit_token(token, aliases, label, tooltip, meaning, support)
      { token: token, aliases: aliases, label: label, tooltip: tooltip, meaning: meaning, support: support }
    end
  end
end
