# frozen_string_literal: true

require "spec_helper"

# Ractor contract (tbx-ruby#7): metanorma compiles documents in non-main
# Ractors, so the public API has to run there. The spec is the gate for
# class/module ivar writes and un-shareable Procs on the call path.
#
# Both parsing and XML serialization run in a worker on the leptris lane
# (the moxml default) with lutaml 0.12.45+.
RSpec.describe "Ractor conformance" do
  before do
    unless defined?(Ractor) && Ractor.respond_to?(:new)
      skip "Ractor is required"
    end
  end

  let(:tbx_path) do
    File.expand_path("../fixtures/TBX_test_files/min_good.tbx", __dir__)
  end

  # Ractor#value replaced Ractor#take in Ruby 4.0.
  def ractor_result(ractor)
    RUBY_VERSION.start_with?("3.") ? ractor.take : ractor.value
  end

  it "parses a TBX document in a non-main Ractor" do
    if RUBY_VERSION.start_with?("4.1")
      pending "lutaml#1854: Ruby 4.1 refuses class_eval on a " \
              "main-created class during a worker parse"
    end

    ractor = Ractor.new(tbx_path) do |path|
      document = Tbx::Document.from_xml(File.read(path))
      [document.class.name, document.to_hash.keys.first(3)]
    end

    class_name, keys = ractor_result(ractor)
    expect(class_name).to eq("Tbx::Document")
    expect(keys).to include("lang")
  end

  it "serializes a TBX document in a non-main Ractor" do
    if RUBY_VERSION.start_with?("4.1")
      pending "lutaml#1854: Ruby 4.1 refuses class_eval on a " \
              "main-created class during a worker parse"
    end

    ractor = Ractor.new(tbx_path) do |path|
      document = Tbx::Document.from_xml(File.read(path))
      document.to_xml(pretty: true, declaration: true, encoding: "utf-8")
    end

    expect(ractor_result(ractor)).to be_a(String)
  end
end
