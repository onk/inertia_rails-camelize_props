# frozen_string_literal: true

require "active_support/core_ext/string/inflections"

module InertiaRails
  module CamelizeProps
    # The mapping this gem owns. Every conversion goes through a single name at
    # a time, so the same mapping serves prop keys, the paths in the protocol
    # metadata, and the matching of names arriving in partial reload headers.
    module Naming
      # Preserves the String/Symbol type of the original, so that keys Inertia
      # Rails looks up by symbol keep matching after conversion.
      def self.key(name)
        camelized = name.to_s.camelize(:lower)
        name.is_a?(Symbol) ? camelized.to_sym : camelized
      end

      # Prop paths are dot separated ("user.first_name"), and each segment is a
      # name in its own right. Array indices camelize to themselves.
      def self.path(path)
        path.to_s.split(".").map { |segment| segment.camelize(:lower) }.join(".")
      end

      def self.deep(value)
        case value
        when Hash
          value.each_with_object({}) { |(name, nested), result| result[key(name)] = deep(nested) }
        when Array
          value.map { |item| deep(item) }
        else
          value
        end
      end
    end
  end
end
