# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::DescripGrp}.
    class DescripGrp < ::Tbx::DescripGrp
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true

      Dct.data_category_elements(
        self,
        descrip: :single, admin: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "descripGrp"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
