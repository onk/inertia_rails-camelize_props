# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # Camelizes the names a page carries outside of `props`: the metadata the
    # client reads to decide what to merge, defer or remember, and the flash it
    # reads by key. All of them were chosen by the application and handed to
    # the client, so all of them follow the same convention.
    module Metadata
      PATH_LISTS = %i[mergeProps prependProps deepMergeProps matchPropsOn rescuedProps sharedProps].freeze

      def self.camelize(page)
        page.to_h { |name, value| [name, camelize_entry(name, value)] }
      end

      def self.camelize_entry(name, value)
        return camelize_paths(value) if PATH_LISTS.include?(name)

        case name
        when :deferredProps then camelize_grouped_paths(value)
        when :scrollProps then camelize_keyed_paths(value)
        when :onceProps then camelize_once(value)
        when :flash then Naming.deep(value)
        else value
        end
      end
      private_class_method :camelize_entry

      def self.camelize_paths(paths)
        paths.map { |path| Naming.path(path) }
      end
      private_class_method :camelize_paths

      # The group a deferred prop belongs to is named by the application and is
      # not a prop name.
      def self.camelize_grouped_paths(groups)
        groups.transform_values { |paths| camelize_paths(paths) }
      end
      private_class_method :camelize_grouped_paths

      # A scroll prop's value describes its pagination rather than any prop.
      def self.camelize_keyed_paths(paths)
        paths.transform_keys { |path| Naming.path(path) }
      end
      private_class_method :camelize_keyed_paths

      # A once key only names a prop when the application did not supply one of
      # its own, in which case it is an opaque identifier and stays as it is.
      def self.camelize_once(once_props)
        once_props.to_h do |once_key, entry|
          path = entry[:prop]
          [once_key.to_s == path.to_s ? Naming.path(once_key) : once_key, entry.merge(prop: Naming.path(path))]
        end
      end
      private_class_method :camelize_once
    end
  end
end
