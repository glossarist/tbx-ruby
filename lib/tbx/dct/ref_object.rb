# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::RefObject} (back-matter reference objects).
    class RefObject < ::Tbx::RefObject
      attribute :item_set, ::Tbx::Dct::ItemSet, collection: true
      attribute :item_grp, ::Tbx::Dct::ItemGrp, collection: true

      xml do
        root "refObject"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
