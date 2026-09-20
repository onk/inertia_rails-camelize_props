# frozen_string_literal: true

class PropsController < ApplicationController
  def plain
    render inertia: "TestComponent", props: { media_list: [] }
  end
end
