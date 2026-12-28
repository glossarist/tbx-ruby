# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::TermSec}.
    class TermSec < ::Tbx::TermSec
      attribute :term_note_grp, ::Tbx::Dct::TermNoteGrp, collection: true
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :descrip_grp, ::Tbx::Dct::DescripGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true

      Dct.data_category_elements(
        self,
        term_note: :collection, admin: :collection, descrip: :collection,
        ref: :collection, xref: :collection
      )

      xml do
        root "termSec"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
