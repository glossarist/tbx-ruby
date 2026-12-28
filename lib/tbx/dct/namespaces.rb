# frozen_string_literal: true

module Tbx
  module Dct
    # XML namespace of the TBX-Min module for DCT data-category elements.
    #
    # Source: Min.tbxmd `<tbxmd module="min" ns="...">`
    class MinNamespace < Lutaml::Xml::Namespace
      uri Modules::Min::NAMESPACE_URI
      prefix_default Modules::Min::NAMESPACE_PREFIX
    end

    # XML namespace of the TBX-Basic module for DCT data-category elements.
    #
    # Source: Basic.tbxmd `<tbxmd module="basic" ns="...">`
    class BasicNamespace < Lutaml::Xml::Namespace
      uri Modules::Basic::NAMESPACE_URI
      prefix_default Modules::Basic::NAMESPACE_PREFIX
    end

    # XML namespace of the TBX-Linguist module for DCT data-category
    # elements.
    #
    # Source: Linguist.tbxmd `<tbxmd module="linguist" ns="...">`
    class LinguistNamespace < Lutaml::Xml::Namespace
      uri Modules::Linguist::NAMESPACE_URI
      prefix_default Modules::Linguist::NAMESPACE_PREFIX
    end
  end
end
