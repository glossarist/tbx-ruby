# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::TransacGrp}.
    #
    # `<transac type="transactionType">` becomes `<basic:transactionType>`
    # and `<transacNote type="responsibility">` becomes
    # `<basic:responsibility>`; `<date>` and `<note>` are unchanged.
    class TransacGrp < ::Tbx::TransacGrp
      Dct.data_category_elements(
        self,
        transac: :single, transac_note: :collection, ref: :collection,
        xref: :collection
      )

      xml do
        root "transacGrp"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
