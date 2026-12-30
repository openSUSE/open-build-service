RSpec.describe Person::SshKeysController do
  let(:user) { create(:confirmed_user) }
  let(:other_user) { create(:confirmed_user) }
  let!(:ssh_key) { create(:user_ssh_key, user: user) }

  describe '#index' do
    it 'lists the keys of the authorized user' do
      login user
      get :index, params: { login: user.login }, format: :xml

      expect(response).to have_http_status(:success)
      expect(assigns(:list)).to eq([ssh_key])
    end

    it 'does not list keys for another user' do
      login other_user
      get :index, params: { login: user.login }, format: :xml

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe '#create' do
    subject { post :create, params: { login: user.login, title: 'workstation', public_key: SshSignatureHelpers::RSA_PUBLIC_KEY }, format: :xml }

    it 'creates a key for the authorized user' do
      login user

      expect { subject }.to change { user.user_ssh_keys.count }.by(1)
      expect(response).to have_http_status(:success)
    end

    it 'rejects a malformed key' do
      login user
      post :create, params: { login: user.login, title: 'broken', public_key: 'ssh-rsa garbage' }, format: :xml

      expect(response).to have_http_status(:bad_request)
    end

    it 'does not create a key for another user' do
      login other_user

      expect { subject }.not_to(change { user.user_ssh_keys.count })
      expect(response).to have_http_status(:forbidden)
    end

    it 'refuses a request authenticated with an SSH signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        login_with_ssh_signature(user)
        expect { subject }.not_to(change { user.user_ssh_keys.count })
      end
      expect(response).to have_http_status(:forbidden)
    end

    context 'with a signature and the default Accept header' do
      before do
        request.headers['Accept'] = '*/*'
        travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
          login_with_ssh_signature(user)
          post :create, params: { login: user.login, title: 'workstation', public_key: SshSignatureHelpers::RSA_PUBLIC_KEY }
        end
      end

      it 'refuses as XML, not a redirect' do
        expect(response).to have_http_status(:forbidden)
        expect(response.media_type).to eq('application/xml')
      end

      it 'does not create a key' do
        expect(user.user_ssh_keys.count).to eq(1)
      end

      it 'sets the guard error code' do
        expect(response.header['X-Opensuse-Errorcode']).to eq('password_or_session_auth_required')
      end
    end

    it 'refuses a request authenticated with a token' do
      token = create(:service_token, executor: user)
      request.headers['HTTP_AUTHORIZATION'] = "Token #{token.string}"

      expect { subject }.not_to(change { user.user_ssh_keys.count })
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe '#update' do
    subject { put :update, params: { login: user.login, id: ssh_key.id, title: 'renamed' }, format: :xml }

    it 'renames the key' do
      login user
      subject

      expect(response).to have_http_status(:success)
      expect(ssh_key.reload.title).to eq('renamed')
    end

    it 'refuses a request authenticated with an SSH signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        login_with_ssh_signature(user)
        expect { subject }.not_to(change { ssh_key.reload.title })
      end
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe '#delete' do
    subject { delete :delete, params: { login: user.login, id: ssh_key.id }, format: :xml }

    it 'deletes the key' do
      login user

      expect { subject }.to change { user.user_ssh_keys.count }.by(-1)
      expect(response).to have_http_status(:success)
    end

    it 'refuses a request authenticated with an SSH signature' do
      travel_to Time.zone.at(SshSignatureHelpers::SSH_SIGNATURE_CREATED) do
        login_with_ssh_signature(user)
        expect { subject }.not_to(change { user.user_ssh_keys.count })
      end
      expect(response).to have_http_status(:forbidden)
    end
  end
end
