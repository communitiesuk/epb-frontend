# frozen_string_literal: true

describe Helper::Toggles do
  context "with a known feature toggle" do
    it "feature test-enabled-feature is active" do
      expect(described_class.enabled?("test-enabled-feature")).to be true
    end

    it "feature test-disabled-feature is not active" do
      expect(described_class.enabled?("test-disabled-feature")).to be false
    end
  end

  context "with an unknown feature toggle" do
    it "feature test-unknown-feature is not active" do
      expect(described_class.enabled?("test-unknown-feature")).to be(false)
    end

    it "feature test-unknown-feature is active if given true default" do
      expect(described_class.enabled?("test-unknown-feature", default: true)).to be true
    end
  end
end
