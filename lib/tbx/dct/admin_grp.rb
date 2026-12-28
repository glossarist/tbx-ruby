# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::AdminGrp}.
    class AdminGrp < ::Tbx::AdminGrp
      Dct.data_category_elements(
        self,
        admin: :single, admin_note: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "adminGrp"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
