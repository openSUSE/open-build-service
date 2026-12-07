require 'browser_helper'

RSpec.describe 'Reviewing a request from the changes page', :js, :vcr do
  let(:submitter) { create(:confirmed_user, login: 'changes_submitter') }
  let(:receiver) { create(:confirmed_user, login: 'changes_receiver') }
  let(:source_project) { create(:project, name: 'changes_source_project', maintainer: submitter) }
  let(:target_project) { create(:project, name: 'changes_target_project', maintainer: receiver) }
  let(:source_package) { create(:package_with_changes_file, name: 'package_a', project: source_project) }
  let(:target_package) do
    create(:package_with_changes_file, name: 'package_a', project: target_project,
                                       changes_file_content: 'Different content than the source package changes file!')
  end
  let!(:bs_request) do
    create(:bs_request_with_submit_action,
           creator: submitter,
           description: 'Update package_a changes',
           target_package: target_package,
           source_package: source_package,
           source_rev: source_package.dir_hash['srcmd5'])
  end

  before do
    login receiver
    visit request_changes_path(bs_request)

    within('#request-decision-dropdown') do
      click_button('Review')
    end
  end

  it 'accepts the request' do
    within('#request-decision-dropdown') { accept_alert { click_button('Accept request') } }

    expect(page).to have_css('span.badge.text-bg-success', text: 'accepted')
    expect(bs_request.reload.state).to eq(:accepted)
  end

  it 'declines the request with a comment' do
    within('#request-decision-dropdown') { fill_in('new_comment_body', with: 'Please fix the changes file.') }
    within('#request-decision-dropdown') { accept_alert { click_button('Decline request') } }

    expect(page).to have_css('span.badge.text-bg-danger', text: 'declined')
    expect(bs_request.reload.state).to eq(:declined)
  end
end
