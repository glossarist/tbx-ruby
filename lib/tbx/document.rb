# frozen_string_literal: true

module Tbx
  # Root element of a TBX (Termbase Exchange) document per ISO 30042:2019.
  #
  # The `type` attribute declares the dialect (e.g. "TBX-Basic", "TBX-Min",
  # "TBX-Core", "TBX-Linguist"), and `style` declares the serialization
  # style ("dca" for Data Category Archive or "dct" for Data Category Tagging).
  #
  # @example Parsing a TBX file
  #   doc = Tbx::Document.from_xml(File.read("glossary.tbx"))
  #   doc.type   # => "TBX-Basic"
  #   doc.style  # => "dca"
  #
  # Schema source: TBXcoreStructV03.rng `<define name="tbx">`
  class Document < Lutaml::Model::Serializable
    attribute :lang, Lutaml::Xml::W3c::XmlLangType
    attribute :type, :string
    attribute :style, :string
    attribute :tbx_header, ::Tbx::TbxHeader
    attribute :text, ::Tbx::TextElement

    xml do
      root "tbx"
      mixed_content
      namespace ::Tbx::Namespace

      w3c_attributes :lang
      map_attribute "type", to: :type
      map_attribute "style", to: :style
      map_element "tbxHeader", to: :tbx_header
      map_element "text", to: :text
    end

    class << self
      # Parse a TBX document in either style.
      #
      # A DCT-styled document (`<tbx style="dct">`, module-namespaced
      # data-category elements) is parsed through the DCT twin model and
      # projected onto the DCA-shaped model, so callers always get the
      # same model — the data category of a DCT element is carried by
      # the DCA element's `@type` attribute.
      #
      # @param data [String] TBX XML
      # @param options [Hash] parse options passed through
      # @return [Tbx::Document]
      def from_xml(data, options = {})
        return super unless Tbx::Document.equal?(self)
        return super unless Tbx::Dct.dct_xml?(data)

        Tbx::Dct::Projection.to_dca(
          Tbx::Dct::Document.from_xml(data, options),
        )
      end
    end

    # Serialize the document.
    #
    # @param options [Hash] lutaml-model XML options (`pretty:`,
    #   `declaration:`, `encoding:`, ...)
    # @option options [Symbol, String] :style (:dct or :dca)
    #   serialization style. `:dct` writes module-namespaced data-category
    #   elements (`xmlns:basic="http://www.tbxinfo.net/ns/basic"`,
    #   `<basic:definition>`); `:dca` writes the `@type`-classified core
    #   elements. Defaults to the document's own `style` attribute — the
    #   style the document was parsed from.
    # @return [String] TBX XML
    def to_xml(options = {})
      return super if is_a?(::Tbx::Dct::Document)

      options = options.dup
      requested = options.delete(:style)
      style = (requested || self.style).to_s
      render_style(style, requested, options) || super
    end

    private

    def render_style(style, requested, options)
      if style == "dct"
        dct_twin(requested).to_xml(options)
      elsif requested
        dca_copy(requested).to_xml(options)
      end
    end

    # The DCT twin of this document, emitting the requested style.
    def dct_twin(requested)
      ::Tbx::Dct::Projection.to_dct(self).tap do |twin|
        twin.style = requested.to_s if requested
      end
    end

    # The `@style` attribute declares the serialized style; emit it on a
    # shallow copy so the document itself is left untouched.
    def dca_copy(requested)
      dup.tap { |copy| copy.style = requested.to_s }
    end
  end
end
