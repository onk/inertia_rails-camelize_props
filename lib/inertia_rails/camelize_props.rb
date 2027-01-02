# frozen_string_literal: true

require_relative "camelize_props/version"
require_relative "camelize_props/naming"
require_relative "camelize_props/option"
require_relative "camelize_props/controller"
require_relative "camelize_props/devtools_body_capture"
require_relative "camelize_props/devtools_recorder"
require_relative "camelize_props/devtools_redaction"
require_relative "camelize_props/devtools_source_locator"
require_relative "camelize_props/flash"
require_relative "camelize_props/live_broadcast"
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
InertiaRails::CamelizeProps::DevtoolsRecorder.install
InertiaRails::CamelizeProps::DevtoolsRedaction.install
InertiaRails::CamelizeProps::DevtoolsSourceLocator.install
InertiaRails::CamelizeProps::LiveBroadcast.install
