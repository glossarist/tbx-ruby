# frozen_string_literal: true

module Tbx
  module Dct
    # DCT twin of {Tbx::TextElement}: `<text>` is unchanged in DCT style;
    # its `body` and `back` hold the DCT twin tree.
    class TextElement < ::Tbx::TextElement
      attribute :body, ::Tbx::Dct::Body
      attribute :back, ::Tbx::Dct::Back

      xml do
        root "text"
        mixed_content
        namespace ::Tbx::Namespace
      end
    end
  end
end
