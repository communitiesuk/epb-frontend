# frozen_string_literal: true

shared_context "with feature flag" do |name, enabled: true|
  before do
    allow(Helper::Toggles).to receive(:enabled?).and_call_original
    allow(Helper::Toggles).to receive(:enabled?).with(name).and_return(enabled)
  end
end
