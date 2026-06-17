# frozen_string_literal: true

module MarkdownComposer
  module Transforms
    class Registry
      def self.default
        MarkdownComposer::Registries.default.transforms
      end
    end
  end
end
