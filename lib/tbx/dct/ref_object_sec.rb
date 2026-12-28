# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::RefObjectSec} (back-matter reference objects).
    class RefObjectSec < ::Tbx::RefObjectSec
      attribute :ref_object, ::Tbx::Dct::RefObject, collection: true

      xml do
        root "refObjectSec"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
