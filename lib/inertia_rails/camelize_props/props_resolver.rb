# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Names a prop in camelCase from the moment it is read, so that every path
    # is built from the name the client is given, and a partial reload is
    # matched against the names it was given.
    module PropsResolver
      def self.install(resolver = ::InertiaRails::PropsResolver)
        resolver.prepend(self)
      end

      # A value is not walked into once it is evaluated, such as the hash a
      # deferred prop returns, so the names inside it are camelized here.
      def resolve
        props, metadata = super
        camelize_props? ? [Naming.deep(props), metadata] : [props, metadata]
      end

      private

      def deep_transform_props(props, prefix = "", **)
        props = props.transform_keys { |name| Naming.key(name) } if camelize_props?
        super
      end

      # Inertia Rails builds the resolver without its configuration, so the
      # setting is read from the controller the evaluator runs props in.
      def camelize_props?
        return @camelize_props if defined?(@camelize_props)

        @camelize_props = @evaluator.instance_variable_get(:@controller).send(:inertia_configuration).camelize_props
      end
    end
  end
end
