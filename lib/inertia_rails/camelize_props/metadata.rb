# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # Camelizes the names a page carries that `PropsResolver` did not build
    # from a prop's name: the fields a prop's `match_on:`, `append:` and
    # `prepend:` name inside its value, the shared prop names, and the flash.
    module Metadata
      PATH_LISTS = %i[mergeProps prependProps matchPropsOn sharedProps].freeze

      def self.camelize(page)
        page.to_h { |name, value| [name, camelize_entry(name, value)] }
      end

      def self.camelize_entry(name, value)
        return value.map { |path| Naming.path(path) } if PATH_LISTS.include?(name)
        return Naming.deep(value) if name == :flash

        value
      end
      private_class_method :camelize_entry
    end
  end
end
