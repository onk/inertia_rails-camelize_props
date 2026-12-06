# frozen_string_literal: true

RSpec.describe InertiaRails::CamelizeProps::Naming do
  describe ".key" do
    it "camelizes a multi word name" do
      expect(described_class.key("media_list")).to eq("mediaList")
    end

    it "leaves a single word name alone" do
      expect(described_class.key("posts")).to eq("posts")
    end

    it "returns a symbol for a symbol" do
      expect(described_class.key(:media_list)).to eq(:mediaList)
    end

    it "keeps leading underscores and camelizes the rest" do
      expect(described_class.key("_record_id")).to eq("_recordId")
    end
  end

  describe ".path" do
    it "camelizes every segment" do
      expect(described_class.path("media_list.user_id")).to eq("mediaList.userId")
    end

    it "leaves array indices alone" do
      expect(described_class.path("media_list.0.user_id")).to eq("mediaList.0.userId")
    end
  end

  describe ".deep" do
    it "camelizes keys at every level" do
      expect(described_class.deep({ media_list: { created_at: 1 } })).to eq({ mediaList: { createdAt: 1 } })
    end

    it "walks arrays" do
      expect(described_class.deep({ media_list: [{ created_at: 1 }] })).to eq({ mediaList: [{ createdAt: 1 }] })
    end

    it "leaves values alone" do
      expect(described_class.deep({ media_list: "a_value" })).to eq({ mediaList: "a_value" })
    end

    it "camelizes the keys of what an object serializes to" do
      media = Struct.new(:media_id, :created_at).new(1, 2)

      expect(described_class.deep({ media_list: [media] })).to eq({ mediaList: [{ "mediaId" => 1, "createdAt" => 2 }] })
    end

    it "leaves JSON to be embedded as it is alone" do
      fragment = JSON::Fragment.new('{"media_id":1}')

      expect(described_class.deep({ media: fragment })[:media]).to be(fragment)
    end
  end
end
