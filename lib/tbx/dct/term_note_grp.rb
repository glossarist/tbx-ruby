# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::TermNoteGrp}.
    class TermNoteGrp < ::Tbx::TermNoteGrp
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true

      Dct.data_category_elements(
        self,
        term_note: :single, admin: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "termNoteGrp"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
