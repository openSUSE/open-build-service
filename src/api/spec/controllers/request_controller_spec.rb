require 'webmock/rspec'

RSpec.describe RequestController, :vcr do
  render_views # NOTE: This is required otherwise Suse::Validator.validate will fail

  describe '#request_command (cmd=diff)' do
    let(:user) { create(:confirmed_user) }
    let(:bs_request) { create(:set_bugowner_request) }

    before do
      login user
    end

    context 'successful' do
      before do
        post :request_command, params: { id: bs_request.number, cmd: :diff, format: :xml }
      end

      it { expect(response).to have_http_status(:success) }
    end

    context 'with diff_to_superseded parameter' do
      let(:another_bs_request) { create(:set_bugowner_request) }

      context 'of a not superseded request' do
        before do
          post :request_command, params: { id: bs_request.number, cmd: :diff, format: :xml, diff_to_superseded: another_bs_request }
        end

        it { expect(response).to have_http_status(:not_found) }
      end

      context 'of a superseded request' do
        before do
          another_bs_request.update(state: :superseded, superseded_by: bs_request.number)
          post :request_command, params: { id: bs_request.number, cmd: :diff, format: :xml, diff_to_superseded: another_bs_request }
        end

        it { expect(response).to have_http_status(:success) }
      end
    end

    context 'with filelimit parameter' do
      let(:action) { bs_request.bs_request_actions.first }

      before do
        allow(BsRequest).to receive(:find_by_number!).with(bs_request.number.to_s).and_return(bs_request)
        allow(bs_request).to receive(:bs_request_actions).and_return([action])
        allow(action).to receive(:sourcediff).and_return('')
      end

      it 'forwards filelimit=0 to sourcediff to allow full diffs' do
        post :request_command, params: { id: bs_request.number, cmd: :diff, format: :xml, filelimit: '0' }

        expect(action).to have_received(:sourcediff).with(hash_including(filelimit: '0'))
        expect(response).to have_http_status(:success)
      end

      # Blank query values (e.g. ?filelimit=) must not become 0 via "".to_i and bypass the default limit
      it 'passes nil when filelimit is blank so the default limit is preserved' do
        post :request_command, params: { id: bs_request.number, cmd: :diff, format: :xml, filelimit: '' }

        expect(action).to have_received(:sourcediff).with(hash_including(filelimit: nil))
        expect(response).to have_http_status(:success)
      end
    end
  end

  describe '#create (cmd=create)' do
    context 'requesting creation of a source project that has a project link that is not owned by the requester' do
      include_context 'a BsRequest that has a project link'

      it 'prohibits creation of request', :vcr do
        expect { post :create, params: { cmd: :create }, body: xml, format: :xml }.not_to change(BsRequest, :count)
        expect(response).to have_http_status(:forbidden)
        expect(response.body).to have_css('status[code=lacking_maintainership] > summary',
                                          text: 'Creating a submit request action with options requires maintainership in source package')
      end
    end
  end
end
