# frozen_string_literal: true

RSpec.describe InertiaRails::CamelizeProps::PropsResolver do
  def source_lines(method)
    path, line = method.source_location
    lines = File.readlines(path).drop(line - 1)
    indent = lines.first[/\A */]
    lines.take(lines.index("#{indent}end\n") + 1).map { |source| source.delete_prefix(indent) }
  end

  it "walks a hash with the loop of Inertia Rails, adding only the line that camelizes each key" do
    copy = InertiaRails::PropsResolver.instance_method(:resolve_entries)
    expect(copy.owner).to eq(described_class)

    added = ["    key = prop_key(key)\n"]
    expect(source_lines(copy) - added).to eq(source_lines(copy.super_method))
  end
end
