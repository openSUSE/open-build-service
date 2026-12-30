module Authenticator
  extend ActiveSupport::Concern

  include CredentialManagementGuard

  included do
    before_action :set_anonymous_user
    before_action :extract_user
    before_action :check_user_state
    before_action :check_anonymous_access
    before_action :track_user_login
  end

  # How the current user authenticated: :session, :password,
  # :proxy, :ssh_signature, :token, or nil when anonymous.
  attr_reader :authentication_method

  def set_anonymous_user
    User.session = User.find_nobody!
  end

  def extract_user
    user, @authentication_method = RequestAuthenticator.new(request).call

    return unless user

    User.session = user
    Rails.logger.debug { "User.session set to #{User.possibly_nobody.login}" }
  end

  def check_user_state
    return unless User.session
    return if User.session.state == 'confirmed'

    error_message = case User.session.state
                    when 'unconfirmed'
                      'Your account is not yet approved. Talk to your OBS Admin.'
                    else
                      'Your account is not active. Talk to your OBS Admin.'
                    end

    error_code = case User.session.state
                 when 'unconfirmed'
                   'unconfirmed_user'
                 else
                   'inactive_user'
                 end

    set_anonymous_user
    reset_session

    respond_to do |format|
      format.html do
        if request.path == root_path
          flash.now[:error] = error_message
        else
          redirect_to root_path, error: error_message
        end
      end
      format.xml do
        render_error status: 403, errorcode: error_code, message: error_message
      end
    end
  end

  def check_anonymous_access
    return if ::Configuration.anonymous

    require_login
  end

  def track_user_login
    return unless User.session

    User.session.mark_login!
  end

  protected

  attr_writer :authentication_method
end
