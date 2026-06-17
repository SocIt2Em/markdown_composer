# frozen_string_literal: true

module MarkdownComposer
  class Result
    attr_reader :output, :buffer, :markdown, :html, :diagnostics, :errors, :stages

    def initialize(output:, buffer:, markdown:, html:, diagnostics:, errors:, stages: {})
      @output = output
      @buffer = buffer
      @markdown = markdown
      @html = html
      @diagnostics = diagnostics
      @errors = errors
      @stages = stages
    end

    def success?
      errors.empty?
    end

    def to_h
      {
        success: success?,
        output: output,
        buffer: buffer&.to_h,
        markdown: markdown,
        html: html,
        diagnostics: diagnostics.map(&:to_h),
        errors: errors.map(&:to_h),
        stages: stages
      }
    end
  end
end
