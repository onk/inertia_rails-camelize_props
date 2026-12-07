# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Names the shared props the page reports in camelCase, as the props
    # themselves are named.
    module Renderer
      def self.install(renderer = ::InertiaRails::Renderer)
        renderer.prepend(self)
      end

      private

      def extract_shared_keys(shared_props)
        keys = super
        @configuration.camelize_props ? keys.map { |key| Naming.key(key) } : keys
      end
    end
  end
end
