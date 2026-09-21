# frozen_string_literal: true

module InertiaRails
  module CamelizeProps
    # The prop names a partial reload asked for, which arrive in camelCase
    # because that is how the client was given them. A name is looked up in
    # both forms, so that a frontend still naming props as Rails declared
    # them keeps working.
    class KeyList < Array
      def include?(name)
        super || super(Naming.path(name))
      end
    end
  end
end
