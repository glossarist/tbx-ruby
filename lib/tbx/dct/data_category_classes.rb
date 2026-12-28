# frozen_string_literal: true

module Tbx
  module Dct
    # DCT leaf models: one per module data category.
    #
    # Each class mirrors the DCA data-category element class of its kind
    # (same attributes, same content model) but its root element is the
    # data category name and its namespace is the module namespace — the
    # DCT "tag" (e.g. `Tbx::Dct::Definition` is `<basic:definition>` in
    # `http://www.tbxinfo.net/ns/basic`).
    #
    # The classes are generated from the module tables
    # ({Tbx::Dct::DataCategories}), so a module table entry is all that
    # a new data category needs. `Tbx::Dct#data_category_class` resolves
    # them; the autoload entries live in lib/tbx/dct.rb.
    #
    # The inherited `type` attribute is never written in DCT style — the
    # element name is the data category (see Tbx::Dct::Projection).
    DataCategories::ALL.each do |data_category|
      klass = Class.new(data_category.dca_class)
      klass.xml do
        root data_category.name
        mixed_content
        namespace data_category.namespace_class
      end
      const_set(data_category.class_name, klass)
    end
  end
end
