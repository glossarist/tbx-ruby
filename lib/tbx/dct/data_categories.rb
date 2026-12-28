# frozen_string_literal: true

module Tbx
  module Dct
    # Registry of the data categories declared by the TBX module tables.
    #
    # Built from the `*_TYPES` constants of every module in
    # {Tbx::Dct::MODULES}: the constant name gives the kind
    # (`TERM_NOTE_TYPES` -> `:term_note`) and its entries give the TBX
    # data category names and their Ruby symbols. The module's
    # `NAMESPACE_URI` / `NAMESPACE_PREFIX` give the DCT element namespace.
    #
    # A data category declared by more than one module (e.g.
    # `externalCrossReference`, defined by Min and Basic) resolves to the
    # first module in {Tbx::Dct::MODULES} order.
    module DataCategories
      # Collect the data categories of one module in kind order.
      def self.module_entries(mod, seen)
        DataCategory::KINDS.flat_map do |kind|
          table_entries(mod, kind, seen)
        end
      end

      # Data categories of one module table, skipping names already
      # registered by an earlier module.
      def self.table_entries(mod, kind, seen)
        table = module_table(mod, kind)
        return [] unless table

        table.filter_map do |symbol, name|
          next if seen[name]

          seen[name] = true
          DataCategory.new(
            name: name, symbol: symbol, kind: kind, module_class: mod,
          )
        end
      end

      # The `*_TYPES` constant of a module for a kind, if it has one.
      def self.module_table(mod, kind)
        const_name = "#{kind.to_s.upcase}_TYPES"
        return nil unless mod.const_defined?(const_name, false)

        mod.const_get(const_name)
      end

      ALL = begin
        seen = {}
        Tbx::Dct::MODULES.flat_map { |mod| module_entries(mod, seen) }.freeze
      end

      BY_NAME = ALL.to_h { |category| [category.name, category] }.freeze

      BY_KIND = ALL.group_by(&:kind).transform_values(&:freeze).freeze

      # All data categories, in module then table order.
      def self.all
        ALL
      end

      # Look up a data category by its TBX name.
      def self.by_name(name)
        BY_NAME[name]
      end

      # Data categories of one kind, in module then table order.
      def self.for_kind(kind)
        BY_KIND.fetch(kind, [])
      end
    end
  end
end
