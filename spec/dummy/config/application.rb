# frozen_string_literal: true

require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
# require "active_job/railtie"
# require "active_record/railtie"
# require "active_storage/engine"
require "action_controller/railtie"
# require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
# require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

# Inertia Rails installs itself through its engine, so requiring it here is the
# whole integration: the middleware, the controller module and the `inertia`
# renderer are added while the application initializes.
require "inertia_rails"
require "inertia_rails/camelize_props"

module Dummy
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Rails locates the root by searching upwards for `config.ru`, which this
    # application has no use for, so point at it directly instead.
    config.root = File.expand_path("..", __dir__)

    # Keeps each response in the specs to the props its example declares.
    InertiaRails.configure { |inertia| inertia.always_include_errors_hash = false }
  end
end
