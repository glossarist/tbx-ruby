# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::ItemSet} (back-matter picklist items).
    class ItemSet < ::Tbx::ItemSet
      attribute :item_grp, ::Tbx::Dct::ItemGrp, collection: true

      xml do
        root "itemSet"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
