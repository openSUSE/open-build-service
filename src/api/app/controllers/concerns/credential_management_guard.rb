# Guard for credential-management endpoints: creating or deleting
# tokens and SSH keys, changing password or email, and similar
# account-security actions.
#
# Only a password, web session or proxy (SSO) login may pass. A
# request authenticated with a token or an SSH signature must not
# be able to mint further credentials, so those methods are
# deliberately absent here and any future authentication method is
# refused until it is added.
module CredentialManagementGuard
  extend ActiveSupport::Concern

  CREDENTIAL_MANAGEMENT_METHODS = %i[session password proxy].freeze

  protected

  def require_password_or_session_auth
    return if User.session && CREDENTIAL_MANAGEMENT_METHODS.include?(authentication_method)

    message = 'This action requires password or session authentication.'
    if controller_path.start_with?('webui/')
      respond_to do |format|
        format.html do
          flash[:error] = message
          redirect_back_or_to root_path
        end
        format.json { render json: { errorcode: 'password_or_session_auth_required', summary: message }, status: :forbidden }
        format.js { render json: { error: message }, status: :forbidden }
      end
    else
      # API clients must never be redirected to the web UI: with the
      # default Accept: */* the HTML format would win negotiation.
      request.format = :xml
      render_error status: 403, errorcode: 'password_or_session_auth_required', message: message
    end
  end
end
