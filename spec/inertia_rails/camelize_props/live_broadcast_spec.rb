# frozen_string_literal: true

RSpec.describe InertiaRails::CamelizeProps::LiveBroadcast do
  let(:server) { double("ActionCable server") }

  before do
    stub_const("ActionCable", Module.new)
    allow(ActionCable).to receive(:server).and_return(server)
    allow(server).to receive(:broadcast)
  end

  around do |example|
    configuration = InertiaRails.configuration
    saved = configuration.camelize_props
    configuration.camelize_props = camelize_props
    example.run
  ensure
    configuration.camelize_props = saved
  end

  def pushed_props
    props = nil
    expect(server).to have_received(:broadcast) { |_name, message| props = message.dig("__inertia", "props") }
    props
  end

  context "when props are camelized globally" do
    let(:camelize_props) { true }

    it "pushes each prop under the path the client listens to, with the names inside camelized" do
      InertiaRails.broadcast("stats", props: { "media_list" => [{ media_id: 1 }], "current_user.first_name" => "onk" })

      expect(pushed_props).to eq("mediaList" => [{ mediaId: 1 }], "currentUser.firstName" => "onk")
    end
  end

  context "when props are not camelized globally" do
    let(:camelize_props) { false }

    it "pushes the props as they were given" do
      InertiaRails.broadcast("stats", props: { "media_list" => [{ media_id: 1 }] })

      expect(pushed_props).to eq("media_list" => [{ media_id: 1 }])
    end
  end
end
