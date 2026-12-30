# Authenticates a request and reports how: returns
# [user, method] where method is :proxy, :session, :password,
# :ssh_signature, :token or nil. The user is nil when the request
# carries no valid credentials; tokens never establish a session.
class RequestAuthenticator
  def initialize(request)
    @request = request
  end

  def call
    if ::Configuration.proxy_auth_mode_enabled?
      [find_or_create_proxy_user, :proxy]
    elsif @request.session[:login] # Webui Session Auth
      [User.find_by!(login: @request.session[:login]), :session]
    elsif authorization_header.present?
      authenticate_authorization_header
    else
      [nil, nil]
    end
  end

  private

  def authenticate_authorization_header
    case authorization_scheme
    when 'basic'
      login, password = basic_credentials
      [User.find_with_credentials(login, password), :password]
    when 'signature'
      [ssh_signature_user, :ssh_signature]
    when 'token'
      # Tokens only authenticate the trigger endpoints, which skip
      # extract_user. They never establish a user session.
      [nil, :token]
    else
      Rails.logger.debug { "Unsupported authentication string '#{authorization_scheme}' received." }
      [nil, nil]
    end
  end

  def ssh_signature_user
    parsed = SshSignature.parse_authorization(authorization_header)
    return unless parsed

    UserSshKey.authenticate(parsed[:login], parsed[:created], parsed[:signature])&.user
  end

  # In proxy_auth_mode there is no need to authenticate the user from the credentials, the proxy did that.
  # If the proxy passes the X_USERNAME header we just find_or_create the User.
  def find_or_create_proxy_user
    return unless @request.env['HTTP_X_USERNAME']

    user = User.for_ichain_username(@request.env['HTTP_X_USERNAME'],
                                    { email: @request.env['HTTP_X_EMAIL'],
                                      firstname: @request.env['HTTP_X_FIRSTNAME'],
                                      lastname: @request.env['HTTP_X_LASTNAME'] })
    raise RegistrationDisabledError unless user

    user
  end

  def basic_credentials
    Base64.decode64(authorization_header.split(/\s+/, 2).last.to_s).split(':', 2)[0..1]
  end

  def authorization_scheme
    authorization_header.to_s.split(/\s+/, 2).first.to_s.downcase
  end

  def authorization_header
    # 1. try to get it where mod_rewrite might have put it
    # 2. for Apache/mod_fastcgi with -pass-header Authorization
    # 3. regular location
    %w[X-HTTP_AUTHORIZATION Authorization HTTP_AUTHORIZATION].each do |header|
      return @request.env[header].to_s if @request.env.key?(header)
    end
    Rails.logger.debug 'No authentication header was received.'

    nil
  end
end
