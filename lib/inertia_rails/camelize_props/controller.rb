# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # Renames the body a request arrived with to the names the application
    # declared, so that everything downstream — `permit`, `expect`, a nested
    # form, a gem that reads `params` — sees what it expects.
    #
    # Only requests that are part of the Inertia conversation are renamed. The
    # convention holds between this application and the frontend it handed its
    # names to, and nowhere else.
    module Controller
      # The request parameters before renaming, for whatever records the
      # request as it was sent.
      ORIGINAL_REQUEST_PARAMETERS = "inertia_rails_camelize_props.original_request_parameters"

      def self.install(controller = ::ActionController::Base)
        controller.prepend(self)
      end

      # The query string is left alone, since the client writes it into the
      # address bar and the same URL comes back from a bookmark without
      # `X-Inertia`. Path parameters are named by the routes.
      def self.rename(request)
        original = request.request_parameters
        request.set_header(ORIGINAL_REQUEST_PARAMETERS, original)
        request.request_parameters = underscore(original)
        # `parameters` merges the body with the query string and the path
        # parameters once, and keeps the result.
        request.delete_header("action_dispatch.request.parameters")
      rescue ActionDispatch::Http::Parameters::ParseError
        # Left to be raised again inside `ActionController::Rescue`, which runs
        # the `rescue_from` handlers.
      end

      # A name that is not camelCase is dropped, so the action is reached under
      # one name only.
      def self.underscore(parameters)
        parameters.each_with_object(parameters.class.new) do |(name, value), renamed|
          snake = name.to_s.underscore
          if Naming.key(snake) == name.to_s
            renamed[snake] = underscore_value(value)
          else
            Rails.logger&.warn(
              "[inertia_rails-camelize_props] Dropped the parameter #{name}; send it as #{Naming.key(snake)}"
            )
          end
        end
      end
      private_class_method :underscore

      def self.underscore_value(value)
        case value
        when Hash then underscore(value)
        when Array then value.map { |item| underscore_value(item) }
        else value
        end
      end
      private_class_method :underscore_value

      private

      # Renames before `ParamsWrapper` reads the parameters.
      def process_action(...)
        Controller.rename(request) if inertia_configuration.camelize_props && request.inertia?
        super
      end
    end
  end
end
