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

      # The fields a prop's `match_on:`, `append:` and `prepend:` name inside
      # its value are joined to its path as they were written.
      FIELD_PATHS = %i[mergeProps prependProps matchPropsOn].freeze

      # `resolve_entries` below reads these private constants of Inertia Rails
      # by their bare names.
      PLAIN_CLASSES = ::InertiaRails::PropsResolver.const_get(:PLAIN_CLASSES)
      SKIP = ::InertiaRails::PropsResolver.const_get(:SKIP)

      # The walk passes some values over: an array holding only plain data goes
      # out as it is, and an object the walk does not resolve, such as a record,
      # as its `as_json`. The names inside them are camelized here.
      def resolve
        props, metadata = super
        return [props, metadata] unless camelize_props?

        [Naming.deep(props), camelize_field_paths(metadata)]
      end

      private

      def camelize_field_paths(metadata)
        metadata.to_h do |name, paths|
          [name, FIELD_PATHS.include?(name) ? paths.map { |path| Naming.path(path) } : paths]
        end
      end

      # Each key of a hash is both the name its prop is sent under and a part
      # of its path, so camelizing the key before its first use names the
      # props, the paths in the metadata, the props a partial reload selects
      # and the paths DevTools lists alike.
      #
      # This is `resolve_entries` of Inertia Rails with the `prop_key` line
      # added.
      def resolve_entries(hash, selection)
        plain_leaves = @recorder.nil? && selection == :all
        props = {}
        hash.each do |key, value|
          key = prop_key(key)
          # With only=rows.0.name, rows[1] still appears as {} unless it has a direct InertiaRails.always prop.
          next if selection == :none && !value.is_a?(AlwaysProp)

          next props[key] = value if plain_leaves && PLAIN_CLASSES[value.class]

          prop = at(key) { resolve_prop(value) }
          props[key] = prop unless prop.equal?(SKIP)
        end
        props
      end

      def prop_key(key)
        camelize_props? ? Naming.key(key) : key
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
