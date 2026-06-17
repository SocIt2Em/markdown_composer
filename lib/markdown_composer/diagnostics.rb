# frozen_string_literal: true

module MarkdownComposer
  Diagnostic = MarkdownComposer.value_object(:severity, :code, :message, :path, :details) do
    def to_h
      {
        severity: severity,
        code: code,
        message: message,
        path: path,
        details: details
      }.compact
    end
  end

  class Diagnostics
    attr_reader :items

    def initialize(items = [])
      @items = items
    end

    def info(code, message, path: nil, details: nil)
      add(:info, code, message, path: path, details: details)
    end

    def warn(code, message, path: nil, details: nil)
      add(:warning, code, message, path: path, details: details)
    end

    def error(code, message, path: nil, details: nil)
      add(:error, code, message, path: path, details: details)
    end

    def concat(other)
      @items.concat(other.to_a)
      self
    end

    def errors
      @items.select { |item| item.severity == :error }
    end

    def any_errors?
      errors.any?
    end

    def to_a
      @items
    end

    def as_json
      @items.map(&:to_h)
    end

    private

    def add(severity, code, message, path:, details:)
      @items << Diagnostic.new(severity: severity, code: code, message: message, path: path, details: details)
      self
    end
  end
end
