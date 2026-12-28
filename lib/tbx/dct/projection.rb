# frozen_string_literal: true

module Tbx
  module Dct
    # Projects a DCA-shaped model onto its DCT twin model and back.
    #
    # The DCT twin classes (`Tbx::Dct::*`) mirror the DCA model classes
    # (`Tbx::*`) with the same attributes, and their XML mapping replaces
    # the DCA data-category elements (`<descrip type="definition">`) by
    # the module-namespaced DCT data-category elements
    # (`<basic:definition>`). The projection is model-to-model only —
    # lutaml-model still does all XML serialization.
    #
    # Document order across data-category elements is carried through
    # the model's `element_order`: entries naming a DCA element are
    # re-labelled with the value's data category name going to DCT and
    # with the DCA element name coming back. A model without an element
    # order (built in memory, not parsed) gets a synthesized order from
    # its attribute values so the order across data categories is kept.
    class Projection
      class << self
        # Project a DCA-shaped model onto its DCT twin model.
        #
        # @param node [Object] DCA model (or value)
        # @return [Object] the DCT twin model (or the value unchanged)
        def to_dct(node)
          return node unless model_node?(node)

          twin_class = Tbx::Dct.twin_class(node.class)
          twin_class ? build_twin(node, twin_class) : node
        end

        # Project a DCT twin model back onto the DCA-shaped model.
        #
        # @param node [Object] DCT twin model (or value)
        # @return [Object] the DCA model (or the value unchanged)
        def to_dca(node)
          return node unless model_node?(node)

          dca_class = Tbx::Dct.dca_class(node.class)
          dca_class ? build_dca(node, dca_class) : node
        end

        private

        def model_node?(node)
          node.is_a?(Lutaml::Model::Serializable)
        end

        def build_twin(node, twin_class)
          twin = twin_class.new
          node.class.attributes.each_key do |attr_name|
            value = node.public_send(attr_name)
            copy_to_twin(twin, attr_name, value) if value
          end
          finish(twin, order_to_dct(node), node)
        end

        def build_dca(node, dca_class)
          result = dca_class.new
          copy_plain_attributes(node, result, dca_class)
          gather_data_categories(node, result)
          initialize_collections(result)
          finish(result, order_to_dca(node), node)
        end

        def finish(model, order, source)
          model.element_order = order
          copy_document_state(source, model)
          model
        end

        def copy_plain_attributes(node, result, dca_class)
          dca_class.attributes.each_key do |attr_name|
            next if DataCategory::KIND_BY_ATTRIBUTE[attr_name]

            value = node.public_send(attr_name)
            assign(result, attr_name, convert(value, :to_dca)) if value
          end
        end

        def copy_to_twin(twin, attr_name, value)
          kind = DataCategory::KIND_BY_ATTRIBUTE[attr_name]
          if kind
            distribute_to_twin(twin, kind, value)
          else
            assign(twin, attr_name, convert(value, :to_dct))
          end
        end

        # Convert a value (array or single) in the given projection
        # direction.
        def convert(value, direction)
          if value.is_a?(Array)
            return value.map { |item| convert(item, direction) }
          end

          direction == :to_dct ? to_dct(value) : to_dca(value)
        end

        def assign(model, attr_name, value)
          model.public_send(:"#{attr_name}=", value)
        end

        def list(value)
          value.is_a?(Array) ? value : [value]
        end

        # Move the DCA values of one kind (e.g. every `descrip`) onto the
        # twin's per-data-category attributes, choosing the DCT leaf
        # class (module namespace) from the value's `@type`.
        def distribute_to_twin(twin, kind, value)
          list(value).each do |item|
            category = data_category_for(item, kind)
            append_attribute(twin, category.symbol, leaf_to_dct(item, category))
          end
        end

        # The data category a DCA data-category element carries.
        #
        # DCT has one element name per module data category, so a value
        # whose `@type` no module defines cannot be expressed in DCT.
        def data_category_for(item, kind)
          type = item.respond_to?(:type) ? item.type : nil
          category = type && Tbx::Dct.data_category(type)
          return category if category && category.kind == kind

          raise UnsupportedDataCategoryError,
                "data category #{type.inspect} on #{item.class} is not a " \
                "#{kind} data category defined by a TBX module; DCT style " \
                "requires every data category to come from a module table"
        end

        def append_attribute(model, attribute, value)
          if model.class.attributes[attribute].collection?
            current = model.public_send(attribute) || []
            model.public_send(:"#{attribute}=", current + [value])
          else
            model.public_send(:"#{attribute}=", value)
          end
        end

        # Copy a DCA data-category element on its DCT leaf class.
        #
        # The `type` attribute is not copied: in DCT the element name
        # itself carries the data category.
        def leaf_to_dct(item, category)
          leaf = Tbx::Dct.data_category_class(category).new
          copy_leaf_attributes(item, leaf)
          leaf.element_order = item.element_order
          leaf
        end

        def copy_leaf_attributes(item, leaf)
          item.class.attributes.each_key do |attr_name|
            next if attr_name == :type

            value = item.public_send(attr_name)
            leaf.public_send(:"#{attr_name}=", value) unless value.nil?
          end
        end

        # Gather the twin's per-data-category values into the DCA
        # element/collection attributes, in document order.
        def gather_data_categories(twin, result)
          consumed = gather_ordered(twin, result)
          gather_remaining(twin, result, consumed)
        end

        def gather_ordered(twin, result)
          state = { cursors: Hash.new(0), consumed: Hash.new(0) }
          twin.element_order.to_a.each do |entry|
            category = data_category_of_entry(entry)
            next unless category && twin.class.attributes.key?(category.symbol)

            consume_entry(twin, result, category, state)
          end
          state[:consumed]
        end

        def consume_entry(twin, result, category, state)
          value = next_value(twin, category, state)
          return unless value

          append_attribute(result, category.attribute_name,
                           leaf_to_dca(value, category))
        end

        def next_value(twin, category, state)
          state[:consumed][category.symbol] += 1
          index = state[:cursors][category.symbol]
          state[:cursors][category.symbol] = index + 1
          nth_value(twin.public_send(category.symbol), index)
        end

        def gather_remaining(twin, result, consumed)
          Tbx::Dct.data_categories.each do |category|
            next unless twin.class.attributes.key?(category.symbol)

            append_remaining(twin, result, category, consumed[category.symbol])
          end
        end

        def append_remaining(twin, result, category, consumed_count)
          values = remaining(twin.public_send(category.symbol), consumed_count)
          values.each do |value|
            append_attribute(result, category.attribute_name,
                             leaf_to_dca(value, category))
          end
        end

        def remaining(value, consumed_count)
          return [] if value.nil?

          list(value).drop(consumed_count)
        end

        # The data category named by an element-order entry, if any.
        def data_category_of_entry(entry)
          return nil if entry.text? || !entry.element?

          Tbx::Dct.data_category(entry.name)
        end

        def nth_value(value, index)
          value.is_a?(Array) ? value[index] : value
        end

        # Copy a DCT leaf on its DCA data-category element class, with
        # the `@type` the element name implied.
        def leaf_to_dca(leaf, category)
          leaf_class = category.dca_class
          dca_leaf = leaf_class.new
          copy_leaf_attributes(leaf, dca_leaf)
          dca_leaf.type = category.name
          initialize_collections(dca_leaf)
          dca_leaf.element_order = leaf.element_order
          dca_leaf
        end

        # Parsing materializes empty collections as `[]`; make projected
        # models comparable to parsed ones.
        def initialize_collections(model)
          model.class.attributes.each do |name, attribute|
            next unless attribute.collection?
            next unless model.public_send(name).nil?

            model.public_send(:"#{name}=", [])
          end
        end

        # Element order for the DCT twin: DCA data-category entries are
        # re-labelled with the data category name of the value they
        # stand for; everything else is carried over.
        def order_to_dct(node)
          order = node.element_order
          return synthesized_order_to_dct(node) if order.nil? || order.empty?

          cursors = Hash.new(0)
          order.filter_map do |entry|
            translate_entry_to_dct(node, entry, cursors)
          end
        end

        def translate_entry_to_dct(node, entry, cursors)
          return entry if entry.text? || !entry.element?
          return entry if Tbx::Dct.data_category(entry.name)

          kind = DataCategory::KIND_BY_ELEMENT[entry.name.to_s]
          kind ? data_category_entry(node, kind, cursors) : entry
        end

        def data_category_entry(node, kind, cursors)
          attribute = DataCategory::KIND_ATTRIBUTE.fetch(kind)
          index = cursors[attribute]
          cursors[attribute] = index + 1
          value = nth_value(node.public_send(attribute), index)
          type = value.respond_to?(:type) ? value.type : nil
          category = type && Tbx::Dct.data_category(type)
          category ? element_entry(category.name) : nil
        end

        # Element order for a model built in memory: attribute values in
        # declaration order, collections in their own order.
        def synthesized_order_to_dct(node)
          node.class.attributes.each_key.flat_map do |attr_name|
            value = node.public_send(attr_name)
            if missing_value?(value)
              []
            else
              synthesized_entries(node, attr_name, value)
            end
          end
        end

        def missing_value?(value)
          value.nil? || (value.is_a?(Array) && value.empty?)
        end

        def synthesized_entries(node, attr_name, value)
          kind = DataCategory::KIND_BY_ATTRIBUTE[attr_name]
          kind ? kind_entries(value) : element_entries(node, attr_name)
        end

        def kind_entries(value)
          list(value).filter_map do |item|
            type = item.respond_to?(:type) ? item.type : nil
            category = type && Tbx::Dct.data_category(type)
            element_entry(category.name) if category
          end
        end

        def element_entries(node, attr_name)
          rule = node.class.mappings_for(:xml).elements.find do |candidate|
            candidate.to.to_s == attr_name.to_s
          end
          rule ? [element_entry(rule.name)] : []
        end

        # Element order for the DCA model: DCT data-category entries are
        # re-labelled with their DCA element name; everything else is
        # carried over.
        def order_to_dca(node)
          order = node.element_order
          return nil if order.nil? || order.empty?

          order.filter_map { |entry| translate_entry_to_dca(entry) }
        end

        def translate_entry_to_dca(entry)
          return entry if entry.text? || !entry.element?

          category = Tbx::Dct.data_category(entry.name)
          category ? element_entry(category.dca_element_name) : entry
        end

        def element_entry(name)
          Lutaml::Xml::Element.new(
            "Element", name.to_s,
            node_type: :element,
            namespace_uri: nil,
            namespace_prefix: nil
          )
        end

        # Carry the document-level parse state — processing instructions
        # (the complement), XML declaration, encoding, doctype — from the
        # source document onto the projected one, so a round-trip keeps
        # them.
        def copy_document_state(source, target)
          return unless target.is_a?(::Tbx::Document)

          copy_complement(source, target)
          copy_declaration_state(source, target)
        end

        def copy_complement(source, target)
          return unless source.respond_to?(:complement)

          target.complement = source.complement
        end

        def copy_declaration_state(source, target)
          if source.respond_to?(:xml_declaration)
            target.xml_declaration = source.xml_declaration
          end
          target.encoding = source.encoding if source.respond_to?(:encoding)
          target.doctype = source.doctype if source.respond_to?(:doctype)
        end
      end
    end
  end
end
