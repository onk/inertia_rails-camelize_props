# frozen_string_literal: true

Rails.application.routes.draw do
  get "props/plain" => "props#plain"
  get "camelized_props/plain" => "camelized_props#plain"
  get "camelized_props/meta_tagged" => "camelized_props#meta_tagged"
end
