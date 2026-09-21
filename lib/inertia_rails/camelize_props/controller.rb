# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # Renames the parameters a request arrived with to the names the
    # application declared, so that everything downstream — `permit`, `expect`,
    # a nested form, a gem that reads `params` — sees what it expects.
    #
    # Only requests that are part of the Inertia conversation are renamed. The
    # convention holds between this application and the frontend it handed its
    # names to, and nowhere else.
    module Controller
      def self.install(controller = ::ActionController::Base)
        controller.before_action do
          next unless inertia_configuration.camelize_props && request.inertia?

          params.deep_transform_keys! { |key| key.to_s.underscore }
        end
      end
    end
  end
end
