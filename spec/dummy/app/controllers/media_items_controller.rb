# frozen_string_literal: true

# Named so that `ParamsWrapper` wraps a JSON body under `media_item`, the name
# the parameters arrive under once they are renamed.
class MediaItemsController < ApplicationController
  inertia_config(camelize_props: true)

  def create
    permitted = params.expect(media_item: [:media_id])

    render inertia: "TestComponent", props: { media_list: [permitted.to_h] }
  end
end
