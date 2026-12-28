# frozen_string_literal: true

module Tbx
  # DCT (Data Category Tagging) style support for TBX documents.
  #
  # In DCT style every data category is an element in its module's XML
  # namespace, named after the data category itself (for example
  # `<basic:definition>` in `http://www.tbxinfo.net/ns/basic`) instead of
  # a core-namespace element whose `@type` carries the data category
  # (DCA style: `<descrip type="definition">`).
  #
  # Everything in this module is derived from the module tables in
  # `Tbx::Modules::*`: the `*_TYPES` constants name the data categories
  # (and the kind of data-category element each one classifies) and the
  # `NAMESPACE_URI` / `NAMESPACE_PREFIX` constants name the module
  # namespace. Adding a module to {MODULES} extends DCT support without
  # touching any mapping code here.
  module Dct
    autoload :DataCategory, "#{__dir__}/dct/data_category"
    autoload :DataCategories, "#{__dir__}/dct/data_categories"
    autoload :Projection, "#{__dir__}/dct/projection"

    # Module namespace classes (DCT data-category element namespaces).
    autoload :BasicNamespace, "#{__dir__}/dct/namespaces"
    autoload :LinguistNamespace, "#{__dir__}/dct/namespaces"
    autoload :MinNamespace, "#{__dir__}/dct/namespaces"

    # DCT twin models — the DCA model shape mapped to the DCT wire form.
    autoload :AdminGrp, "#{__dir__}/dct/admin_grp"
    autoload :Back, "#{__dir__}/dct/back"
    autoload :Body, "#{__dir__}/dct/body"
    autoload :ConceptEntry, "#{__dir__}/dct/concept_entry"
    autoload :DescripGrp, "#{__dir__}/dct/descrip_grp"
    autoload :Document, "#{__dir__}/dct/document"
    autoload :ItemGrp, "#{__dir__}/dct/item_grp"
    autoload :ItemSet, "#{__dir__}/dct/item_set"
    autoload :LangSec, "#{__dir__}/dct/lang_sec"
    autoload :RefObject, "#{__dir__}/dct/ref_object"
    autoload :RefObjectSec, "#{__dir__}/dct/ref_object_sec"
    autoload :TermNoteGrp, "#{__dir__}/dct/term_note_grp"
    autoload :TermSec, "#{__dir__}/dct/term_sec"
    autoload :TextElement, "#{__dir__}/dct/text_element"
    autoload :TransacGrp, "#{__dir__}/dct/transac_grp"

    # Data category modules whose tables drive DCT support.
    MODULES = [Modules::Min, Modules::Basic, Modules::Linguist].freeze

    # Namespace class for each module namespace.
    NAMESPACE_CLASSES = {
      Modules::Min => MinNamespace,
      Modules::Basic => BasicNamespace,
      Modules::Linguist => LinguistNamespace,
    }.freeze

    # Short class names of the DCT twin models. Each twin has the same
    # short name as the DCA model class it mirrors (Tbx::ConceptEntry has
    # the twin Tbx::Dct::ConceptEntry, and so on).
    TWIN_NAMES = %w[
      AdminGrp Back Body ConceptEntry DescripGrp Document ItemGrp ItemSet
      LangSec RefObject RefObjectSec TermNoteGrp TermSec TextElement
      TransacGrp
    ].freeze

    # Raised when a model cannot be expressed in DCT style because a
    # data-category element carries a `@type` that no module defines
    # (DCT has one element name per module data category).
    class UnsupportedDataCategoryError < StandardError; end

    class << self
      # All data categories across the module tables, in module order.
      #
      # @return [Array<DataCategory>]
      def data_categories
        DataCategories.all
      end

      # Resolve a data category by its TBX name (e.g. "definition").
      #
      # @return [DataCategory, nil]
      def data_category(name)
        DataCategories.by_name(name.to_s)
      end

      # Data categories of one kind (e.g. :descrip, :term_note).
      #
      # @return [Array<DataCategory>]
      def data_categories_for(kind)
        DataCategories.for_kind(kind)
      end

      # Iterate the data categories of the given kinds in module order.
      def each_data_category(*kinds, &block)
        return enum_for(:each_data_category, *kinds) unless block

        kinds.each { |kind| DataCategories.for_kind(kind).each(&block) }
      end

      # The generated DCT leaf model class for a data category.
      #
      # @param data_category [DataCategory, String] data category or name
      # @return [Class] subclass of the DCA leaf model
      def data_category_class(data_category)
        const_get(coerce_data_category(data_category).class_name)
      end

      # Namespace class of the module a data category belongs to.
      def namespace_class(module_class)
        NAMESPACE_CLASSES.fetch(module_class)
      end

      # Twin model class for the given DCA model class, if any.
      #
      # @return [Class, nil]
      def twin_class(dca_class)
        short = short_name(dca_class)
        return nil if short.nil? || !TWIN_NAMES.include?(short)

        const_get(short)
      end

      # DCA model class the given twin model class stands in for.
      #
      # @return [Class, nil]
      def dca_class(twin_class)
        name = twin_class.name.to_s
        prefix = "Tbx::Dct::"
        return nil unless name.start_with?(prefix)

        short = name.delete_prefix(prefix)
        return nil unless TWIN_NAMES.include?(short)

        ::Tbx.const_get(short)
      end

      # True when the XML text is a DCT-styled TBX document.
      #
      # Reads the root `<tbx>` start tag only — the `style` attribute is
      # the document's declaration of its serialization style.
      def dct_xml?(xml)
        return false unless xml.respond_to?(:to_str)

        tag = xml.to_str[/<(?:[A-Za-z_][\w.-]*:)?tbx\b[^>]*>/m]
        !tag.nil? && !tag.match(/\bstyle\s*=\s*["']dct["']/).nil?
      end

      # Declare the DCT data-category attributes and element mapping
      # rules of the given kinds on a twin model class.
      #
      # @param klass [Class] the DCT twin model class
      # @param cardinalities [Hash{Symbol => Symbol}] kind => :single or
      #   :collection, mirroring the DCA attribute's cardinality
      def data_category_elements(klass, **cardinalities)
        declare_data_category_attributes(klass, cardinalities)
        map_data_category_elements(klass, cardinalities.keys)
        klass
      end

      # Add one attribute per data category of the given kinds to a twin
      # model class.
      def declare_data_category_attributes(klass, cardinalities)
        cardinalities.each do |kind, cardinality|
          each_data_category(kind) do |data_category|
            klass.attribute data_category.symbol,
                            data_category_class(data_category),
                            collection: cardinality == :collection
          end
        end
      end

      # Add one element rule per data category of the given kinds to a
      # twin model class: `<basic:definition>` maps to the data
      # category's attribute.
      def map_data_category_elements(klass, kinds)
        klass.xml do
          kinds.each do |kind|
            Dct.each_data_category(kind) do |data_category|
              map_element data_category.name, to: data_category.symbol
            end
          end
        end
      end

      private

      def short_name(klass)
        name = klass.name.to_s
        return nil unless name.start_with?("Tbx::")
        return nil if name.start_with?("Tbx::Dct::")

        name.delete_prefix("Tbx::")
      end

      def coerce_data_category(data_category)
        return data_category if data_category.is_a?(DataCategory)

        data_category(data_category) || raise(
          ArgumentError,
          "unknown data category: #{data_category.inspect}",
        )
      end
    end

    # DCT leaf model classes, one per module data category (e.g.
    # `Tbx::Dct::Definition` for `definition`). Defined together in
    # data_category_classes.rb from the module tables.
    DataCategories::ALL.each do |data_category|
      autoload data_category.class_name.to_sym,
               "#{__dir__}/dct/data_category_classes"
    end
  end
end
