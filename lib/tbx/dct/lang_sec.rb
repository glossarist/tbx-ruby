# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::LangSec}.
    #
    # Same element (`<langSec xml:lang=...>`); data-category children
    # become module-namespaced DCT elements.
    class LangSec < ::Tbx::LangSec
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :descrip_grp, ::Tbx::Dct::DescripGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true
      attribute :term_sec, ::Tbx::Dct::TermSec, collection: true

      Dct.data_category_elements(
        self,
        admin: :collection, descrip: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "langSec"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
