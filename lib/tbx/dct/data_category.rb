# frozen_string_literal: true

module Tbx
  module Dct
    # A TBX data category expressed in DCT style: one module-namespaced
    # element named after the data category (e.g. `<basic:definition>`).
    #
    # Instances are immutable and derived from the module tables in
    # `Tbx::Modules::*` — see {Tbx::Dct::DataCategories}.
    class DataCategory
      # DCA kinds: the data-category element classes of the TBX core
      # structure (TBXcoreStructV03.rng) that module data categories
      # classify. Order is the canonical DCT mention order.
      KINDS = %i[
        admin admin_note descrip descrip_note term_note ref transac
        transac_note xref
      ].freeze

      # DCA attribute name that holds values of each kind.
      KIND_ATTRIBUTE = {
        admin: :admin,
        admin_note: :admin_note,
        descrip: :descrip,
        descrip_note: :descrip_note,
        term_note: :term_note,
        ref: :ref,
        transac: :transac,
        transac_note: :transac_note,
        xref: :xref,
      }.freeze

      # DCA element name for each kind (TBXcoreStructV03.rng).
      KIND_ELEMENT = {
        admin: "admin",
        admin_note: "adminNote",
        descrip: "descrip",
        descrip_note: "descripNote",
        term_note: "termNote",
        ref: "ref",
        transac: "transac",
        transac_note: "transacNote",
        xref: "xref",
      }.freeze

      # DCA model class name for each kind (Tbx:: namespace).
      KIND_CLASS = {
        admin: "Admin",
        admin_note: "AdminNote",
        descrip: "Descrip",
        descrip_note: "DescripNote",
        term_note: "TermNote",
        ref: "Ref",
        transac: "Transac",
        transac_note: "TransacNote",
        xref: "Xref",
      }.freeze

      # DCA attribute name -> kind.
      KIND_BY_ATTRIBUTE = KIND_ATTRIBUTE.invert.freeze

      # DCA element name -> kind.
      KIND_BY_ELEMENT = KIND_ELEMENT.invert.freeze

      attr_reader :name, :symbol, :kind, :module_class

      def initialize(name:, symbol:, kind:, module_class:)
        @name = name
        @symbol = symbol
        @kind = kind
        @module_class = module_class
        freeze
      end

      # Class name of the DCT leaf model ("definition" -> "Definition").
      def class_name
        "#{@name[0].upcase}#{@name[1..]}"
      end

      # Module namespace class the element lives in.
      def namespace_class
        Tbx::Dct.namespace_class(@module_class)
      end

      # DCA attribute name that holds values of this data category.
      def attribute_name
        KIND_ATTRIBUTE.fetch(@kind)
      end

      # DCA element name for this data category's kind.
      def dca_element_name
        KIND_ELEMENT.fetch(@kind)
      end

      # DCA model class for this data category's kind.
      def dca_class
        ::Tbx.const_get(KIND_CLASS.fetch(@kind))
      end
    end
  end
end
