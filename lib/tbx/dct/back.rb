# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::Back} (back matter).
    class Back < ::Tbx::Back
      attribute :ref_object_sec, ::Tbx::Dct::RefObjectSec, collection: true

      xml do
        root "back"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
