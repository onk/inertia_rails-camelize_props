# frozen_string_literal: true

require_relative "lib/inertia_rails/camelize_props/version"

Gem::Specification.new do |spec|
  spec.name = "inertia_rails-camelize_props"
  spec.version = InertiaRails::CamelizeProps::VERSION
  spec.authors = ["Takafumi ONAKA"]
  spec.email = ["takafumi.onaka@gmail.com"]

  spec.summary = "Server-side snake_case to camelCase prop conversion for Inertia Rails."
  spec.description = "Camelizes prop names on the server, including Inertia's protocol metadata " \
                     "and partial reload headers."
  spec.homepage = "https://github.com/onk/inertia_rails-camelize_props"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "inertia_rails", ">= 3.22.0", "< 3.23"
  spec.add_dependency "json", ">= 2.10"
end
