# frozen_string_literal: true

require "spec_helper"

# Seeded round-trip property gates for the DCT style (tbx-ruby#16).
#
# The generators are plain Ruby with `Random.new(seed)` — a failing
# example names its seed, and re-running with that seed rebuilds the
# same model. Every model is serialized in both styles and parsed back:
# `parse(serialize(model)) == model`.
module DctRoundTripFixtures
  module_function

  # Seeds exercised by the property examples.
  SEEDS = (1..8)

  DIALECTS = %w[TBX-Min TBX-Basic TBX-Linguist].freeze
  LANGS = %w[en es fr].freeze
  TERMS = ["open cluster", "galactic cluster", "black hole", "star"].freeze

  # Representative picklist values for the enumerated data categories.
  PICKLIST_VALUES = {
    part_of_speech: "noun",
    administrative_status: "preferredTerm-admn-sts",
    term_type: "fullForm",
    grammatical_gender: "feminine",
    register: "neutralRegister",
    grammatical_number: "singular",
  }.freeze

  def document(rng, style)
    Tbx::Document.new(
      lang: "en",
      type: DIALECTS[rng.rand(DIALECTS.length)],
      style: style.to_s,
      tbx_header: header,
      text: Tbx::TextElement.new(
        body: Tbx::Body.new(
          concept_entry: Array.new(1 + rng.rand(2)) do |index|
            concept_entry(rng, index + 1)
          end,
        ),
        back: back(rng),
      ),
    )
  end

  def header
    Tbx::TbxHeader.new(
      file_desc: Tbx::FileDesc.new(
        source_desc: Tbx::SourceDesc.new(
          p: [Tbx::P.new(content: ["Generated TBX test file"])],
        ),
      ),
    )
  end

  def back(rng)
    return nil if rng.rand(2).zero?

    Tbx::Back.new(
      ref_object_sec: [
        Tbx::RefObjectSec.new(
          type: "respPerson",
          ref_object: [
            Tbx::RefObject.new(
              id: "r1",
              item: [Tbx::Item.new(type: "fn", content: ["Tommy"])],
            ),
          ],
        ),
      ],
    )
  end

  def concept_entry(rng, index)
    Tbx::ConceptEntry.new(
      id: "c#{index}",
      admin: admins(rng),
      descrip: descrips(rng),
      xref: xrefs(rng),
      note: notes,
      transac_grp: transac_grps(rng),
      lang_sec: Array.new(1 + rng.rand(2)) do |i|
        lang_sec(rng, "#{index}-#{i}")
      end,
    )
  end

  def lang_sec(rng, suffix)
    Tbx::LangSec.new(
      lang: LANGS[rng.rand(LANGS.length)],
      admin: admins(rng),
      descrip: descrips(rng),
      note: notes,
      descrip_grp: descrip_grps(rng),
      term_sec: Array.new(1 + rng.rand(2)) do |i|
        term_sec(rng, "#{suffix}-#{i}")
      end,
    )
  end

  def term_sec(rng, suffix)
    Tbx::TermSec.new(
      id: "ts#{suffix}",
      term: Tbx::Term.new(content: [TERMS[rng.rand(TERMS.length)]]),
      term_note: term_notes(rng),
      term_note_grp: term_note_grps(rng),
      admin: admins(rng),
      descrip_grp: descrip_grps(rng),
      note: notes,
    )
  end

  def descrip_grps(rng)
    Array.new(rng.rand(2)) do
      Tbx::DescripGrp.new(
        id: "dg#{rng.rand(10_000)}",
        descrip: descrip(rng, pick(rng, :descrip)),
        admin: admins(rng),
        note: notes,
        xref: xrefs(rng),
      )
    end
  end

  def term_note_grps(rng)
    Array.new(rng.rand(2)) do
      Tbx::TermNoteGrp.new(
        id: "tg#{rng.rand(10_000)}",
        term_note: term_note(rng, pick(rng, :term_note)),
        note: notes,
      )
    end
  end

  def transac_grps(rng)
    Array.new(rng.rand(3)) do
      Tbx::TransacGrp.new(
        id: "tg#{rng.rand(10_000)}",
        transac: Tbx::Transac.new(
          type: pick(rng, :transac).name,
          content: [rng.rand(2).zero? ? "origination" : "modification"],
        ),
        date: [Tbx::DateElement.new(content: "2010-04-17")],
        transac_note: [
          Tbx::TransacNote.new(
            type: pick(rng, :transac_note).name,
            content: ["Tommy"],
          ),
        ],
      )
    end
  end

  def descrips(rng)
    data_categories(rng, :descrip).map { |dc| descrip(rng, dc) }
  end

  def descrip(_rng, data_category)
    Tbx::Descrip.new(
      type: data_category.name,
      content: ["Text for #{data_category.name}"],
    )
  end

  def admins(rng)
    data_categories(rng, :admin).map do |dc|
      Tbx::Admin.new(type: dc.name, content: ["Admin for #{dc.name}"])
    end
  end

  def term_notes(rng)
    data_categories(rng, :term_note).map { |dc| term_note(rng, dc) }
  end

  def term_note(_rng, data_category)
    Tbx::TermNote.new(
      type: data_category.name,
      content: [PICKLIST_VALUES.fetch(data_category.symbol, "value")],
    )
  end

  def xrefs(rng)
    data_categories(rng, :xref).map do |dc|
      Tbx::Xref.new(
        type: dc.name,
        target: "https://example.org/#{dc.name}",
        content: ["xref for #{dc.name}"],
      )
    end
  end

  def notes
    [Tbx::Note.new(content: ["A note"])]
  end

  # Random data categories of a kind, across all modules and in random
  # order (module choice is part of the generator).
  def data_categories(rng, kind)
    pool = Tbx::Dct.data_categories_for(kind)
    Array.new(rng.rand(3)) { pool[rng.rand(pool.length)] }
  end

  def pick(rng, kind)
    pool = Tbx::Dct.data_categories_for(kind)
    pool[rng.rand(pool.length)]
  end

  # Parsed models materialize every collection attribute (an absent one
  # is `[]`); a model built in memory leaves them nil. Give the generated
  # model the parsed shape so `model == parse(serialize(model))` compares
  # like with like.
  def normalize_collections(value)
    case value
    when Array then value.map { |item| normalize_collections(item) }
    when Lutaml::Model::Serializable then normalize_model(value)
    else value
    end
  end

  def normalize_model(model)
    model.class.attributes.each do |name, attribute|
      normalize_model_attribute(model, name, attribute)
    end
    model
  end

  def normalize_model_attribute(model, name, attribute)
    value = model.public_send(name)
    value = value || [] if attribute.collection?
    model.public_send(:"#{name}=", normalize_collections(value))
  end
end

RSpec.describe "TBX round-trip property tests" do
  %i[dca dct].each do |style|
    describe "#{style.to_s.upcase} style" do
      DctRoundTripFixtures::SEEDS.each do |seed|
        it "round-trips a seeded random model (seed #{seed})" do
          rng = Random.new(seed)
          model = DctRoundTripFixtures.normalize_collections(
            DctRoundTripFixtures.document(rng, style),
          )

          xml = model.to_xml(style: style)
          parsed = Tbx::Document.from_xml(xml)

          expect(parsed).to eq(model),
                            "round-trip mismatch: seed=#{seed} style=#{style}"
        end
      end
    end
  end

  describe "seeded generation in DCT style" do
    let(:model) { DctRoundTripFixtures.document(Random.new(42), :dct) }

    it "emits module-namespaced data-category elements" do
      xml = model.to_xml
      expect(xml).to match(/<(min|basic|linguist):[A-Za-z]+/)
    end

    it "does not emit DCA @type-classified data-category elements" do
      xml = model.to_xml
      expect(xml).not_to match(/<descrip\b/)
      expect(xml).not_to match(/<termNote\b/)
      expect(xml).not_to match(/<transac\b/)
    end

    it "is deterministic for a given seed" do
      first = DctRoundTripFixtures.document(Random.new(7), :dct).to_xml
      second = DctRoundTripFixtures.document(Random.new(7), :dct).to_xml
      expect(first).to eq(second)
    end
  end

  describe "fuzz loop over bundled TBX examples" do
    example_files = Dir.glob(
      File.expand_path("../fixtures/TBX_test_files/*_good.tbx", __dir__),
    ) + Dir.glob(
      File.expand_path("../../reference-docs/schemas/**/*.tbx", __dir__),
    )

    example_files.sort.each do |file|
      label = file.sub("#{File.expand_path('../..', __dir__)}/", "")

      it "round-trips #{label} in its own style, DCA and DCT" do
        doc = Tbx::Document.from_xml(File.read(file))

        # The file's own style round-trips exactly.
        reparsed = Tbx::Document.from_xml(doc.to_xml)
        expect(reparsed).to eq(doc), "own-style round-trip failed for #{file}"

        # DCA form: the @style attribute records the emitted style, so
        # normalise it before comparing the model.
        dca = Tbx::Document.from_xml(doc.to_xml(style: :dca))
        dca.style = doc.style
        expect(dca).to eq(doc), "DCA round-trip failed for #{file}"

        # DCT form, where every data category is a module data category.
        begin
          dct = Tbx::Document.from_xml(doc.to_xml(style: :dct))
          dct.style = doc.style
          expect(dct).to eq(doc), "DCT round-trip failed for #{file}"
        rescue Tbx::Dct::UnsupportedDataCategoryError => e
          # TBX-Min/TBX-Basic test files carry a custom `usageStatus`
          # termNote type that no module defines; DCT has no element
          # name for it.
          expect(e.message).to include("usageStatus")
        end
      end
    end
  end

  describe "DCT serialization of non-module data categories" do
    let(:doc) do
      Tbx::Document.from_xml(
        File.read(fixtures_path("TBX_test_files/min_good.tbx")),
      )
    end

    it "raises UnsupportedDataCategoryError naming the data category" do
      expect { doc.to_xml(style: :dct) }
        .to raise_error(Tbx::Dct::UnsupportedDataCategoryError, /usageStatus/)
    end
  end
end
