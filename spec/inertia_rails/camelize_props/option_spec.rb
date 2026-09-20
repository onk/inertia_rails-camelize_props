# frozen_string_literal: true

RSpec.describe InertiaRails::CamelizeProps::Option do
  it "is a known Inertia Rails option" do
    expect(InertiaRails::Configuration::OPTION_NAMES).to include(:camelize_props)
  end

  it "is off unless asked for" do
    expect(InertiaRails::Configuration.default.camelize_props).to be(false)
  end

  it "can be turned on" do
    expect(InertiaRails::Configuration.new(camelize_props: true).camelize_props).to be(true)
  end

  it "leaves the other options alone" do
    expect(InertiaRails::Configuration::DEFAULTS).to include(prop_transformer: kind_of(Proc), default_render: false)
  end

  it "can be turned on for the whole application" do
    InertiaRails.configure { |inertia| inertia.camelize_props = true }

    expect(InertiaRails.configuration.camelize_props).to be(true)
  ensure
    InertiaRails.configure { |inertia| inertia.camelize_props = false }
  end

  it "installs once" do
    expect { described_class.install }.not_to(change { InertiaRails::Configuration::OPTION_NAMES })
  end
end
