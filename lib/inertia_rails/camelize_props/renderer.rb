# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Camelizes the names around the props once the renderer has finished
    # building the page. Every way a page leaves Rails is covered from here,
    # because the response body, the `data-page` of the initial HTML and the
    # payload posted to the SSR server are all built from this one hash.
    module Renderer
      def self.install(renderer = ::InertiaRails::Renderer)
        renderer.prepend(self)
      end

      private

      def page
        page = super
        return page unless @configuration.camelize_props
        return page if @camelized

        @camelized = true
        @page = Metadata.camelize(page)
      end
    end
  end
end
