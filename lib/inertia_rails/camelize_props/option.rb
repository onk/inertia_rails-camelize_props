# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Registers `camelize_props` as an Inertia Rails option, so that it can be
    # set globally or per controller like any other one.
    #
    # Inertia Rails builds its option list into frozen constants as it loads,
    # and rejects any option it does not recognize, so adding one means
    # replacing those constants rather than adding to them.
    module Option
      NAME = :camelize_props

      def self.install(configuration = ::InertiaRails::Configuration)
        return if configuration::OPTION_NAMES.include?(NAME)

        defaults = configuration::DEFAULTS.merge(NAME => false).freeze
        replace_constant(configuration, :DEFAULTS, defaults)
        replace_constant(configuration, :OPTION_NAMES, defaults.keys.freeze)
        define_accessors(configuration)
      end

      def self.replace_constant(configuration, name, value)
        configuration.send(:remove_const, name)
        configuration.const_set(name, value)
      end
      private_class_method :replace_constant

      # Inertia Rails defines an accessor for each option it knows about while
      # it loads, which has already happened by now.
      def self.define_accessors(configuration)
        configuration.define_method(NAME) { evaluate_option(options[NAME]) }
        configuration.define_method(:"#{NAME}=") { |value| @options[NAME] = value }
      end
      private_class_method :define_accessors
    end
  end
end
