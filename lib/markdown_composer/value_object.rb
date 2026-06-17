# frozen_string_literal: true

module MarkdownComposer
  def self.value_object(*members, &block)
    Struct.new(*members, keyword_init: true) do
      def with(attributes)
        values = {}
        each_pair { |name, value| values[name] = value }
        self.class.new(**values.merge(attributes))
      end

      class_eval(&block) if block
    end
  end
end
