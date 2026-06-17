# frozen_string_literal: true

module MarkdownComposer
  module TakeRegistryEntries
    private

    def take_entries
      @take_entries ||= [
        [ "all", [], "All", "Keep every matching unit.", "Keep all matches.", :normal, :none, true ],
        [ "first", [], "First", "Keep the first N matches.", "Keep first matches.", :normal, :positive_integer, true ],
        [ "last", [], "Last", "Keep the last N matches.", "Keep last matches.", :normal, :positive_integer, true ],
        [ "position", [], "Position", "Keep one or more 1-based positions.", "Keep selected positions.", :normal, :integer_list, true ],
        [ "ranges", [ "range" ], "Range", "Keep one or more inclusive ranges.", "Keep selected ranges.", :normal, :range_list, true ],
        [ "skip", [], "Skip First", "Ignore the first N matches.", "Skip first matches.", :normal, :positive_integer, true ],
        [ "skip_last", [], "Skip Last", "Ignore the last N matches.", "Skip last matches.", :normal, :positive_integer, true ],
        [ "every", [], "Every Nth", "Keep every Nth match.", "Keep periodic matches.", :normal, :positive_integer, true ],
        [ "odd", [], "Odd", "Keep odd 1-based positions.", "Keep odd positions.", :normal, :none, true ],
        [ "even", [], "Even", "Keep even 1-based positions.", "Keep even positions.", :normal, :none, true ],
        [ "except", [], "Except", "Keep all except selected positions.", "Exclude selected positions.", :normal, :integer_list, true ],
        [ "top_percent", [], "Top Percent", "Keep a percentage from the start.", "Keep top percentage.", :advanced, :percent, true ],
        [ "bottom_percent", [], "Bottom Percent", "Keep a percentage from the end.", "Keep bottom percentage.", :advanced, :percent, true ],
        [ "middle", [], "Middle", "Keep N matches from the middle.", "Keep middle matches.", :advanced, :positive_integer, true ],
        [ "middle_percent", [], "Middle Percent", "Keep a percentage from the middle.", "Keep middle percentage.", :advanced, :percent, true ],
        [ "alternate", [], "Alternate", "Keep alternating groups of matches.", "Keep alternating groups.", :advanced, :positive_integer, true ],
        [ "random", [], "Random", "Keep N seeded random matches.", "Keep seeded random matches.", :advanced, :positive_integer, true ]
      ].map do |token, aliases, label, tooltip, meaning, support, value_type, deterministic|
        TakeRegistryEntry.new(token: token, aliases: aliases, label: label, tooltip: tooltip, meaning: meaning, support: { take: support }, value_type: value_type, deterministic: deterministic)
      end
    end
  end
end
