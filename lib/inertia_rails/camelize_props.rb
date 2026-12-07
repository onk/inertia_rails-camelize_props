# frozen_string_literal: true

require_relative "camelize_props/version"
require_relative "camelize_props/naming"
require_relative "camelize_props/option"
require_relative "camelize_props/controller"
require_relative "camelize_props/devtools_body_capture"
require_relative "camelize_props/flash"
require_relative "camelize_props/props_resolver"
require_relative "camelize_props/renderer"

InertiaRails::CamelizeProps::Option.install
ActiveSupport.on_load(:action_controller_base) do
  InertiaRails::CamelizeProps::Controller.install(self)
  InertiaRails::CamelizeProps::Flash.install(self)
end

InertiaRails::CamelizeProps::PropsResolver.install
InertiaRails::CamelizeProps::Renderer.install
InertiaRails::CamelizeProps::DevtoolsBodyCapture.install
