RSpec.describe SourceProjectKeyinfoController do
  describe 'GET #show' do
    let(:user) { create(:confirmed_user) }

    before do
      login(user)
      allow(Backend::Api::Sources::Project).to receive(:key_info).and_return('<keyinfo/>')
    end

    context 'when the project is a remote project' do
      let(:remote_project) { create(:remote_project, name: 'RemoteProject') }

      before do
        get :show, params: { project: "#{remote_project.name}:subproject", format: :xml }
      end

      it { expect(response).to have_http_status(:success) }
      it { expect(Backend::Api::Sources::Project).to have_received(:key_info).with("#{remote_project.name}:subproject") }
    end
  end
end
