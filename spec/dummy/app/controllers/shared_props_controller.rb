# frozen_string_literal: true

class SharedPropsController < ApplicationController
  inertia_config(camelize_props: true)

  inertia_share do
    { current_account: { account_name: "hatena" } }
  end

  def index
    render inertia: "TestComponent", props: { media_list: [] }
  end
end
