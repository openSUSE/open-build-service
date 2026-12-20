RSpec.describe Webui::Users::SshKeysController do
  let(:user) { create(:confirmed_user) }
  let!(:ssh_key) { create(:user_ssh_key, user: user) }

  describe 'GET #index' do
    render_views

    before do
      login user
      get :index
    end

    it { expect(assigns(:ssh_keys)).to eq([ssh_key]) }
    it { expect(response.body).to include(ssh_key.fingerprint) }
  end

  describe 'GET #new' do
    render_views

    before do
      login user
      get :new
    end

    it { expect(response).to have_http_status(:success) }
  end

  describe 'GET #edit' do
    render_views

    before do
      login user
      get :edit, params: { id: ssh_key.id }
    end

    it { expect(response.body).to include(ssh_key.fingerprint) }
  end

  describe 'POST #create' do
    subject { post :create, params: { user_ssh_key: { title: 'workstation', public_key: SshSignatureHelpers::RSA_PUBLIC_KEY } } }

    it 'creates a key for the logged in user' do
      login user

      expect { subject }.to change { user.user_ssh_keys.count }.by(1)
      expect(response).to redirect_to(ssh_keys_path)
    end

    it 'refuses a request authenticated with an SSH signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        login_with_ssh_signature(user)
        expect { subject }.not_to(change { user.user_ssh_keys.count })
      end
      expect(flash[:error]).to be_present
    end
  end

  describe 'PUT #update' do
    subject { put :update, params: { id: ssh_key.id, user_ssh_key: { title: 'renamed' } } }

    it 'renames the key' do
      login user
      subject

      expect(ssh_key.reload.title).to eq('renamed')
    end
  end

  describe 'DELETE #destroy' do
    subject { delete :destroy, params: { id: ssh_key.id } }

    it 'deletes the key' do
      login user

      expect { subject }.to change { user.user_ssh_keys.count }.by(-1)
    end

    it 'refuses a request authenticated with an SSH signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        login_with_ssh_signature(user)
        expect { subject }.not_to(change { user.user_ssh_keys.count })
      end
      expect(flash[:error]).to be_present
    end
  end
end
