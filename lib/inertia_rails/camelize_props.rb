# frozen_string_literal: true

require_relative "camelize_props/version"
require_relative "camelize_props/naming"
require_relative "camelize_props/key_list"
require_relative "camelize_props/metadata"
require_relative "camelize_props/option"
require_relative "camelize_props/props_resolver"
require_relative "camelize_props/renderer"

InertiaRails::CamelizeProps::Option.install
InertiaRails::CamelizeProps::PropsResolver.install
InertiaRails::CamelizeProps::Renderer.install
