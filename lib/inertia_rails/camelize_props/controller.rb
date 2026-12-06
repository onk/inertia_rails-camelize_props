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
        controller.prepend(self)
      end

      # Runs ahead of `ParamsWrapper`, which wraps a JSON body in its own
      # `process_action` under the name the application declared, so that it
      # wraps the renamed parameters.
      def self.rename(request)
        request.request_parameters = underscore(request.request_parameters)
        request.set_header("action_dispatch.request.parameters", underscore(request.parameters))
        request.delete_header("action_dispatch.request.filtered_parameters")
      end

      def self.underscore(parameters)
        parameters.deep_transform_keys { |key| key.to_s.underscore }
      end
      private_class_method :underscore

      private

      def process_action(...)
        Controller.rename(request) if inertia_configuration.camelize_props && request.inertia?
        super
      end
    end
  end
end
