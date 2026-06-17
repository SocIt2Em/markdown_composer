# frozen_string_literal: true

module MarkdownComposer
  module RegistrySupportValues
    private

    def all_normal
      { select: :normal, include: :normal, target: :normal, scope: :normal }
    end

    def all_advanced
      { select: :advanced, include: :advanced, target: :advanced, scope: :advanced }
    end

    def all_optional
      { select: :optional, include: :optional, target: :optional, scope: :optional }
    end

    def all_adapter_policy
      { select: :adapter_policy, include: :adapter_policy, target: :adapter_policy, scope: :adapter_policy }
    end
  end
end
