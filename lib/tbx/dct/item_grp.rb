# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::ItemGrp} (back-matter picklist items).
    class ItemGrp < ::Tbx::ItemGrp
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true

      Dct.data_category_elements(
        self,
        admin: :collection, ref: :collection, xref: :collection,
      )

      xml do
        root "itemGrp"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
