# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # Names the keys the client reads the flash by in camelCase.
    module Flash
      def self.install(controller = ::ActionController::Base)
        controller.prepend(self)
      end

      private

      def inertia_collect_flash_data
        data = super
        inertia_configuration.camelize_props ? Naming.deep(data) : data
      end
    end
  end
end
