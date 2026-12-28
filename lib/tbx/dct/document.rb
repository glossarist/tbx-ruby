# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::Document}: the same document model serialized in
    # DCT style.
    #
    # The header is shared with DCA style ({Tbx::TbxHeader}); the text
    # body is the DCT twin tree. The module namespaces
    # (`xmlns:min`, `xmlns:basic`, `xmlns:linguist`) are declared on the
    # root `<tbx>` element, as in the LTAC-Global DCT examples.
    class Document < ::Tbx::Document
      attribute :text, ::Tbx::Dct::TextElement

      xml do
        root "tbx"
        mixed_content
        namespace ::Tbx::Namespace

        namespace_scope [
          { namespace: ::Tbx::Namespace, declare: :always },
          { namespace: ::Tbx::Dct::MinNamespace, declare: :always },
          { namespace: ::Tbx::Dct::BasicNamespace, declare: :always },
          { namespace: ::Tbx::Dct::LinguistNamespace, declare: :always },
        ]

        w3c_attributes :lang
        map_attribute "type", to: :type
        map_attribute "style", to: :style
        map_element "tbxHeader", to: :tbx_header
        map_element "text", to: :text
      end
    end
  end
end
