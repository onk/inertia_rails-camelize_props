# frozen_string_literal: true

class CamelizedPropsController < ApplicationController
  inertia_config(camelize_props: true)

  def plain
    render inertia: "TestComponent", props: {
      media_list: [{ media_id: 1, created_at: "2026-09-21" }],
      current_user: { first_name: "onk" },
      posts: []
    }
  end

  def meta_tagged
    inertia_meta.add(name: "description", content: "the media you are watching")

    render inertia: "TestComponent", props: { media_list: [] }
  end
end
