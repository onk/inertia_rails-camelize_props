# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Names the props a broadcast pushes, and the names inside their values,
    # as the client knows them, so that the client writes each value into the
    # prop it listens to, with the names the page gave.
    #
    # A broadcast does not read a controller's `inertia_config`, even when
    # called from one, so it follows the global setting.
    module LiveBroadcast
      def self.install(broadcast = ::InertiaRails::LiveBroadcast)
        broadcast.singleton_class.prepend(self)
      end

      private

      def pushed(props)
        pushed = super
        return pushed unless ::InertiaRails.configuration.camelize_props

        pushed.to_h { |path, value| [Naming.path(path), Naming.deep(value)] }
      end
    end
  end
end
