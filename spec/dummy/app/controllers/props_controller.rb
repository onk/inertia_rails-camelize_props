# frozen_string_literal: true

class PropsController < ApplicationController
  def plain
    render inertia: "TestComponent", props: {
      media_list: [{ media_id: 1, created_at: "2026-09-21" }],
      current_user: { first_name: "onk" },
      posts: []
    }
  end
end
