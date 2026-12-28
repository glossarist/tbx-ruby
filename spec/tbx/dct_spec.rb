# frozen_string_literal: true

require "spec_helper"

RSpec.describe Tbx::Dct do
  let(:basic_dct_path) do
    File.expand_path(
      "../../reference-docs/schemas/TBX-Basic_dialect_v1/DCT/" \
      "Example_Astronomy_DCT_VALID.tbx", __dir__
    )
  end
  let(:basic_dca_path) do
    File.expand_path(
      "../../reference-docs/schemas/TBX-Basic_dialect_v1/DCA/" \
      "Example_Astronomy_DCA_VALID.tbx", __dir__
    )
  end
  let(:linguist_dct_path) do
    File.expand_path(
      "../../reference-docs/schemas/TBX-Linguist_dialect/DCT/" \
      "Example_Astronomy_DCT_VALID.tbx", __dir__
    )
  end

  describe "data category registry" do
    it "exposes every module data category" do
      names = described_class.data_categories.map(&:name)
      expect(names).to include(
        "subjectField", "definition", "context", "partOfSpeech",
        "administrativeStatus", "termType", "transactionType",
        "responsibility", "source", "xGraphic", "reading",
        "readingNote", "grammaticalNumber", "register"
      )
    end

    it "resolves a data category to its module namespace" do
      definition = described_class.data_category("definition")
      expect(definition.kind).to eq(:descrip)
      expect(definition.symbol).to eq(:definition)
      expect(definition.namespace_class).to eq(Tbx::Dct::BasicNamespace)
      expect(definition.namespace_class.uri)
        .to eq("http://www.tbxinfo.net/ns/basic")
      expect(definition.namespace_class.prefix_default).to eq("basic")
    end

    it "resolves Min data categories to the min namespace" do
      expect(described_class.data_category("subjectField").namespace_class)
        .to eq(Tbx::Dct::MinNamespace)
      expect(described_class.data_category("partOfSpeech").namespace_class)
        .to eq(Tbx::Dct::MinNamespace)
    end

    it "resolves Linguist data categories to the linguist namespace" do
      expect(described_class.data_category("register").namespace_class)
        .to eq(Tbx::Dct::LinguistNamespace)
    end

    it "derives data categories from the module tables" do
      expected = Tbx::Modules::Min::ADMIN_TYPES.values +
        Tbx::Modules::Basic::ADMIN_TYPES.values +
        Tbx::Modules::Linguist::ADMIN_TYPES.values
      expect(described_class.data_categories_for(:admin).map(&:name))
        .to eq(expected.uniq)
    end
  end

  describe "reading DCT documents" do
    let(:doc) { Tbx::Document.from_xml(File.read(basic_dct_path)) }

    it "returns the DCA-shaped model with the DCT style" do
      expect(doc).to be_a(Tbx::Document)
      expect(doc.type).to eq("TBX-Basic")
      expect(doc.style).to eq("dct")
      expect(doc.lang).to eq("en")
    end

    it "maps a module-namespaced element onto the data-category element" do
      lang_sec = doc.text.body.concept_entry.first.lang_sec.first
      definition = lang_sec.descrip_grp.first.descrip
      expect(definition).to be_a(Tbx::Descrip)
      expect(definition.type).to eq("definition")
      expect(definition.content.join).to include("group of stars")
    end

    it "implies the type from the element name" do
      lang_sec = doc.text.body.concept_entry.first.lang_sec.first
      source = lang_sec.descrip_grp.first.admin.first
      expect(source.type).to eq("source")

      entry = doc.text.body.concept_entry.first
      subject_field = entry.descrip.first
      expect(subject_field.type).to eq("subjectField")

      term_sec = lang_sec.term_sec.first
      expect(term_sec.term_note.map(&:type))
        .to include("partOfSpeech", "administrativeStatus")
    end

    it "maps the transaction elements" do
      transac_grp = doc.text.body.concept_entry.first.transac_grp.first
      expect(transac_grp.transac).to be_a(Tbx::Transac)
      expect(transac_grp.transac.type).to eq("transactionType")
      expect(transac_grp.transac.content).to eq(["origination"])
      expect(transac_grp.transac_note.first.type).to eq("responsibility")
      expect(transac_grp.transac_note.first.content).to eq(["Tommy"])
    end

    it "maps the xref element" do
      xref = doc.text.body.concept_entry.first.xref.first
      expect(xref).to be_a(Tbx::Xref)
      expect(xref.type).to eq("xGraphic")
      expect(xref.target).to include("wikipedia.org")
    end

    it "reads every concept entry" do
      expect(doc.text.body.concept_entry.length).to eq(45)
      expect(doc.text.body.concept_entry.first.id).to eq("c1")
    end

    it "reads the back matter" do
      ref_object_sec = doc.text.back.ref_object_sec.first
      expect(ref_object_sec.type).to eq("respPerson")
      expect(ref_object_sec.ref_object.first.item.first.content)
        .to eq(["Tommy Tomolonis"])
    end
  end

  describe "writing DCT documents" do
    let(:doc) { Tbx::Document.from_xml(File.read(basic_dct_path)) }

    it "round-trips a DCT document back to DCT by default" do
      generated = doc.to_xml(pretty: true, declaration: true, encoding: "utf-8")
      original = File.read(basic_dct_path)
      expect(generated).to be_xml_equivalent_to(original)
    end

    it "emits the module namespaces on the root element" do
      generated = doc.to_xml(pretty: true)
      expect(generated).to include('xmlns:basic="http://www.tbxinfo.net/ns/basic"')
      expect(generated).to include('xmlns:min="http://www.tbxinfo.net/ns/min"')
    end

    it "writes the style option :dct" do
      dca_doc = Tbx::Document.from_xml(File.read(basic_dca_path))
      generated = dca_doc.to_xml(style: :dct)
      expect(generated).to include("<basic:definition>")
      expect(generated).to include("<min:subjectField>")
      expect(generated).not_to include('<descrip type="definition">')
    end

    it "writes DCA when style is :dca" do
      generated = doc.to_xml(style: :dca)
      expect(generated).to include('<descrip type="definition">')
      expect(generated).not_to include("<basic:definition>")
    end
  end

  describe "linguist DCT example" do
    let(:doc) { Tbx::Document.from_xml(File.read(linguist_dct_path)) }

    it "round-trips to DCT" do
      generated = doc.to_xml(pretty: true, declaration: true, encoding: "utf-8")
      expect(generated).to be_xml_equivalent_to(File.read(linguist_dct_path))
    end
  end
end
