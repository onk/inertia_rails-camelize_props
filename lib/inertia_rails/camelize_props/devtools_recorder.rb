# frozen_string_literal: true

require "delegate"
require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Records where each prop is declared under its camelCase name, as the props
    # DevTools lists are named.
    module DevtoolsRecorder
      def self.install(recorder = ::InertiaRails::Devtools::Recorder)
        recorder.prepend(self)
      end

      def share_resolved(data, result)
        result = result.transform_keys { |name| Naming.key(name) } if camelize_props? && result.is_a?(Hash)
        super
      end

      def serializer_found(serializer, path = nil)
        if camelize_props? && serializer.respond_to?(:inertia_prop_sources)
          serializer = CamelizedSources.new(serializer)
        end
        super
      end

      private

      def camelize_props?
        controller.send(:inertia_configuration).camelize_props
      end

      # A serializer reports its prop sources by the names written in it.
      class CamelizedSources < SimpleDelegator
        def inertia_prop_sources
          __getobj__.inertia_prop_sources.transform_keys { |path| Naming.path(path) }
        end
      end
    end
  end
end
