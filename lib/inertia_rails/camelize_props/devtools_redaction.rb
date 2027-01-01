# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Masks a value whose name matches a filter once it is underscored, since
    # `redact_keys` and `filter_parameters` are written in snake_case while the
    # client sends and is given camelCase names.
    module DevtoolsRedaction
      def self.install(redaction = ::InertiaRails::Devtools::Redaction)
        redaction.singleton_class.prepend(self)
      end

      private

      # Filtering the underscored copy with the same filter keeps what it
      # matches on, including the parent path a dotted key names.
      def redact(value, filter)
        mask(super, super(underscore_keys(value), filter))
      end

      def underscore_keys(value)
        case value
        when Hash
          value.each_with_object({}) do |(name, nested), renamed|
            renamed[name.to_s.underscore] ||= underscore_keys(nested)
          end
        when Array then value.map { |item| underscore_keys(item) }
        else value
        end
      end

      def mask(redacted, underscored)
        return underscored if underscored == ::InertiaRails::Devtools::Redaction::REDACTED

        case redacted
        when Hash then mask_hash(redacted, underscored)
        when Array then mask_array(redacted, underscored)
        else redacted
        end
      end

      # Two names that underscore alike share one entry in the copy, which may
      # not be shaped like either value.
      def mask_hash(redacted, underscored)
        others = underscored.is_a?(Hash) ? underscored : {}
        redacted.to_h { |name, nested| [name, mask(nested, others[name.to_s.underscore])] }
      end

      def mask_array(redacted, underscored)
        others = underscored.is_a?(Array) ? underscored : []
        redacted.each_with_index.map { |item, index| mask(item, others[index]) }
      end
    end
  end
end
