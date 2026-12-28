# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::ConceptEntry}.
    #
    # Same element (`<conceptEntry>`) and child order; its `admin`,
    # `descrip`, `ref` and `xref` children become module-namespaced data
    # category elements (`<min:subjectField>`, `<basic:definition>`, …).
    class ConceptEntry < ::Tbx::ConceptEntry
      attribute :admin_grp, ::Tbx::Dct::AdminGrp, collection: true
      attribute :descrip_grp, ::Tbx::Dct::DescripGrp, collection: true
      attribute :transac_grp, ::Tbx::Dct::TransacGrp, collection: true
      attribute :lang_sec, ::Tbx::Dct::LangSec, collection: true

      Dct.data_category_elements(
        self,
        admin: :collection, descrip: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "conceptEntry"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
