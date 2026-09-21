# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Camelizes the page once the renderer has finished building it. Every way a
    # page leaves Rails is covered from here, because the response body, the
    # `data-page` of the initial HTML and the payload posted to the SSR server
    # are all built from this one hash.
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
        @page = Metadata.camelize(page).merge(props: camelize_page_props(page[:props]))
      end

      # The names a partial reload asked for are matched against the props by
      # the resolver, which recognizes this list as holding client-side names.
      def parse_header(name)
        keys = super
        return keys unless @configuration.camelize_props

        KeyList.new(keys || [])
      end

      # The meta prop carries serialized meta tags rather than props, under a
      # name Inertia Rails and the client both address directly.
      def camelize_page_props(props)
        Naming.deep(props.except(:_inertia_meta)).merge(props.slice(:_inertia_meta))
      end
    end
  end
end
