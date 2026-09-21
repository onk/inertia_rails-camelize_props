# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Matches the names a partial reload asked for against the props. The
    # requested names are in camelCase, the paths here are not, so each path is
    # offered in both forms and Inertia Rails' own matching decides.
    module PropsResolver
      def self.install(resolver = ::InertiaRails::PropsResolver)
        resolver.prepend(self)
      end

      private

      def explicitly_requested?(path)
        candidates(path).any? { |candidate| super(candidate) }
      end

      # A prop survives an `only` filter as soon as one of its names was asked
      # for, so it is excluded only when every one of them was left out.
      def excluded_by_only_partial_keys?(path)
        candidates(path).all? { |candidate| super(candidate) }
      end

      def excluded_by_except_partial_keys?(path)
        candidates(path).any? { |candidate| super(candidate) }
      end

      def candidates(path)
        return [path] unless partial_keys.is_a?(KeyList)

        [path, Naming.path(path)].uniq
      end
    end
  end
end
