require "spec_helper"

describe "Members home" do
  before do
    page.set_rack_session(user_id: member.id)
  end

  context "when logged in as a key member with a door code" do
    let(:member) { create :key_member }

    before do
      create :door_code, code: "123456", user: member
    end

    it "shows their door code" do
      visit members_root_path
      expect(page).to have_content "Your door code is 123456"
    end
  end

  context "navigation" do
    let(:member) { create :member }

    it "highlights Home when the address has no query string" do
      visit "/members"
      expect(page).to have_css "#member-nav li.active", text: "Home"
    end

    it "gives the logo link a name for screen readers" do
      visit "/members"
      expect(page).to have_css "a.navbar-brand[aria-label='Double Union']"
    end
  end

  context "WiFi details" do
    let(:member) { create :member }

    before do
      allow(ENV).to receive(:[]).and_call_original
    end

    it "shows them when the network name is configured" do
      allow(ENV).to receive(:[]).with("WIFI_NETWORK_NAME").and_return("test-network")
      allow(ENV).to receive(:[]).with("WIFI_NETWORK_PASSWORD").and_return("test-password")
      visit members_root_path
      expect(page).to have_content "test-network"
      expect(page).to have_content "test-password"
    end

    it "hides the card when it is not configured" do
      allow(ENV).to receive(:[]).with("WIFI_NETWORK_NAME").and_return(nil)
      visit members_root_path
      expect(page).to_not have_content "WiFi Access"
    end
  end

  context "when logged in as a non-key-member" do
    let(:member) { create :member }

    it "shows a button to become a key member" do
      visit members_root_path
      expect(page).to have_link "Become a key member"
    end

    it "does not show a door code" do
      visit members_root_path
      expect(page).to_not have_content "Your door code is"
    end
  end
end
