# frozen_string_literal: true

require "json"
require "active_support/core_ext/object/json"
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
        camelized = camelize(name.to_s)
        name.is_a?(Symbol) ? camelized.to_sym : camelized
      end

      # Prop paths are dot separated ("user.first_name"), and each segment is a
      # name in its own right. Array indices camelize to themselves.
      def self.path(path)
        path.to_s.split(".").map { |segment| camelize(segment) }.join(".")
      end

      # Other objects reach the client as their `as_json`, so that is what gets
      # camelized. A JSON::Fragment is JSON to be embedded as it is.
      def self.deep(value)
        case value
        when Hash
          value.each_with_object({}) { |(name, nested), result| result[key(name)] = deep(nested) }
        when Array
          value.map { |item| deep(item) }
        when String, Symbol, Numeric, true, false, nil, JSON::Fragment
          value
        else
          deep(value.as_json)
        end
      end

      # `camelize` drops leading underscores and capitalizes what follows, so
      # `_destroy` would go out as `Destroy` and come back as `destroy`.
      def self.camelize(name)
        prefix = name[/\A_*/]
        prefix + name.delete_prefix(prefix).camelize(:lower)
      end
      private_class_method :camelize
    end
  end
end
