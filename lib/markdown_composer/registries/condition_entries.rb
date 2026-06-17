# frozen_string_literal: true

module MarkdownComposer
  module WhereRegistryEntries
    private

    def condition_field_entries
      @condition_field_entries ||= [
        [ "title", "Title", "Match heading title text.", %w[contains starts_with ends_with equals matches], :text, true ],
        [ "text", "Text", "Match visible text content.", %w[contains starts_with ends_with equals matches], :text, true ],
        [ "source_text", "Source Text", "Match retained source representation.", %w[contains starts_with ends_with equals matches], :text, true ],
        [ "position", "Position", "Match by 1-based position or inclusive range.", %w[equals range], :ordered, false ],
        [ "language", "Code Language", "Match fenced code language.", %w[equals], :code, false ],
        [ "diagram_type", "Diagram Type", "Match normalised Mermaid diagram type.", %w[equals], :mermaid, false ],
        [ "format", "Data Format", "Match structured data format.", %w[equals], :data, false ],
        [ "location", "Data Location", "Match where structured data came from.", %w[equals], :data, false ],
        [ "links", "Has Links", "Match units containing links.", %w[exists], :nested, false ],
        [ "images", "Has Images", "Match units containing images.", %w[exists], :nested, false ],
        [ "code", "Has Code", "Match units containing code.", %w[exists], :nested, false ],
        [ "numbers", "Has Numbers", "Match text containing digits.", %w[exists], :text, false ],
        [ "empty", "Empty", "Match empty or non-empty units.", %w[equals], :node, false ],
        [ "length", "Text Length", "Match by character length.", %w[min max range], :text, false ],
        [ "word_count", "Word Count", "Match by word count.", %w[min max range], :text, false ],
        [ "child", "Has Child", "Match units with nested child sections.", %w[exists], :section, false ]
      ].map do |token, label, tooltip, predicates, applies_to, field_take|
        ConditionFieldRegistryEntry.new(token: token, aliases: [], label: label, tooltip: tooltip, meaning: tooltip, predicates: predicates, applies_to: applies_to, source_formats: %i[markdown html], field_take: field_take)
      end
    end

    def predicate_entries
      @predicate_entries ||= [
        [ "contains", "Contains", "Match when the field includes this text.", :text, :normal ],
        [ "starts_with", "Starts With", "Match when the field starts with this text.", :text, :normal ],
        [ "ends_with", "Ends With", "Match when the field ends with this text.", :text, :normal ],
        [ "equals", "Equals", "Match exact normalised value.", :scalar, :normal ],
        [ "range", "Range", "Match values inside an inclusive range.", :range, :normal ],
        [ "exists", "Exists", "Match when this content exists.", :none, :normal ],
        [ "min", "Minimum", "Match values at or above this minimum.", :number, :normal ],
        [ "max", "Maximum", "Match values at or below this maximum.", :number, :normal ],
        [ "matches", "Matches Regex", "Match with a host-approved regular expression.", :regex, :advanced ]
      ].map do |token, label, tooltip, value_type, support|
        PredicateRegistryEntry.new(token: token, aliases: [], label: label, tooltip: tooltip, meaning: tooltip, value_type: value_type, support: { predicate: support })
      end
    end

    def where_group_entries
      @where_group_entries ||= [
        [ "all", "All", "Every child condition must match.", :many ],
        [ "any", "Any", "At least one child condition must match.", :many ],
        [ "none", "None", "No child condition may match.", :many ],
        [ "not", "Not", "Negate one condition or group.", :one ],
        [ "xor", "Exactly One", "Exactly one child condition must match.", :many ]
      ].map do |token, label, tooltip, arity|
        WhereGroupRegistryEntry.new(token: token, aliases: [], label: label, tooltip: tooltip, meaning: tooltip, arity: arity)
      end
    end
  end
end
