# frozen_string_literal: true

require "delegate"
require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Records the body of a renamed request as it was sent, as DevTools records
    # every other request.
    module DevtoolsBodyCapture
      def self.install(body_capture = ::InertiaRails::Devtools::BodyCapture)
        body_capture.prepend(self)
      end

      def initialize(request, controller:)
        original = request.get_header(Controller::ORIGINAL_REQUEST_PARAMETERS)
        super(original ? OriginalRequest.new(request, original) : request, controller: controller)
      end

      # A request whose body is read as it was sent.
      class OriginalRequest < SimpleDelegator
        attr_reader :request_parameters

        def initialize(request, request_parameters)
          super(request)
          @request_parameters = request_parameters
        end
      end
    end
  end
end
