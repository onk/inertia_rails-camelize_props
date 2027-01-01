# frozen_string_literal: true

class RecordedPropsController < ApplicationController
  inertia_config(camelize_props: true)

  inertia_share account_name: "hatena"

  class ProfileCardSerializer
    def to_inertia = { display_name: InertiaRails.always { "onk" } }
    def inertia_prop_sources = { "display_name" => [__FILE__, 9] }
  end

  def show
    render inertia: "TestComponent", props: {
      user_profile: { first_name: InertiaRails.always { "onk" } },
      profile_card: ProfileCardSerializer.new,
      api_key: "a secret"
    }
  end
end
