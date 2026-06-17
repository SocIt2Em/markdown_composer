# frozen_string_literal: true

require_relative "../test_helper"

class MarkdownComposerCouplingAuditTest < Minitest::Test
  FORBIDDEN_TERMS = [
    "Ra" + "ils",
    "Active" + "Record",
    "Application" + "Record",
    "Md" + "Doc",
    "Ten" + "ant",
    "Us" + "er",
    "Pun" + "dit",
    "View" + "Component",
    "D" + "ui",
    "Block" + "Builder",
    "Liq" + "uid",
    "Md" + "Doc" + "Filter" + "Parser",
    "Chain" + "Executor",
    "DocumentSection" + "Mapper",
    "HeadingSection" + "Parser",
    "StructuredHeading" + "Content"
  ].freeze

  def test_lib_files_do_not_reference_rails_or_legacy_filter_internals
    files = Dir[File.expand_path("../../lib/**/*.rb", __dir__)]
    offenders = files.map do |file|
      matches = File.readlines(file).each_with_index.map do |line, index|
        "#{file}:#{index + 1}:#{line.strip}" if FORBIDDEN_TERMS.any? { |term| line.include?(term) }
      end.compact
      matches unless matches.empty?
    end.compact.flatten

    assert_empty offenders
  end
end
