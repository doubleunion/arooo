require "spec_helper"

describe "approving applications from the admin applications page" do
  let(:admin) { create(:admin) }
  let!(:application) { create(:application, submitted_at: 1.day.ago) }

  before do
    page.set_rack_session(user_id: admin.id)
  end

  it "submits the accept form remotely and approves the application" do
    visit admin_applications_path

    expect(page).to have_selector("form.js-approve-form[data-remote='true']", visible: false)

    within("#application-#{application.id}") do
      click_button "Accept"
    end

    expect(application.reload.state).to eq("approved")
    expect(page).to have_no_selector("#application-#{application.id}")
    expect(page).to have_content "Successfully approved #{application.user.name}!"
  end

  it "submits the reject form remotely and rejects the application" do
    visit admin_applications_path

    expect(page).to have_selector("form.js-reject-form[data-remote='true']", visible: false)

    within("#application-#{application.id}") do
      click_button "Reject"
    end

    expect(application.reload.state).to eq("rejected")
    expect(page).to have_no_selector("#application-#{application.id}")
    expect(page).to have_content "Successfully rejected #{application.user.name}."
  end
end
