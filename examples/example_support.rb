# frozen_string_literal: true

module ExampleSupport
  module_function

  # Keep example scripts small: fail loudly on Composer errors and write
  # the generated Markdown beside the runnable examples.
  def write_output(root, name, result)
    abort result.errors.map(&:message).join("\n") unless result.success?

    output_dir = File.join(root, "output")
    Dir.mkdir(output_dir) unless Dir.exist?(output_dir)
    path = File.join(output_dir, "#{name}.md")
    File.write(path, result.markdown)
    puts "Wrote #{path}"
    puts result.markdown
  end
end
