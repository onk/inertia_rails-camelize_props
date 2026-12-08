# frozen_string_literal: true

require "inertia_rails"

module InertiaRails
  module CamelizeProps
    # Finds the line a key is written on by its camelCase name too, which is the
    # name a camelizing controller looks it up by.
    module DevtoolsSourceLocator
      def self.install(source_locator = ::InertiaRails::Devtools::SourceLocator)
        source_locator.singleton_class.prepend(self)
      end

      private

      # A name as it is written wins over a camelCase name it collides with.
      def key_lines(source)
        lines = super
        lines.each_with_object(lines.dup) { |(path, line), named| named[Naming.path(path)] ||= line }
      end
    end
  end
end
