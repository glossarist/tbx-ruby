# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::Body}: `<body>` is unchanged in DCT style; its
    # concept entries are the DCT twin tree.
    class Body < ::Tbx::Body
      attribute :concept_entry, ::Tbx::Dct::ConceptEntry, collection: true

      xml do
        root "body"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
