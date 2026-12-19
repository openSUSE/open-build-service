# Custom Rack middleware to percent-encode characters which are not allowed in the path of an URI.
# Some clients send them unencoded, like the '^' in the file names of RPMs with a caret in the version.
# Rails parses the request path in some places, for example for the per-form CSRF tokens, and raises
# URI::InvalidURIError for such paths. The router decodes the path again, so the parameters stay the same.
#
# Allowed characters in a path: https://www.rfc-editor.org/rfc/rfc3986#section-3.3
class EscapeInvalidPathCharacters
  INVALID_PATH_CHARACTERS = %r{[^A-Za-z0-9\-._~!$&'()*+,;=:@/%]}n

  def initialize(app)
    @app = app
  end

  def call(env)
    env['PATH_INFO'] = escape(env['PATH_INFO'])
    # Only the path of these, the query string is left alone
    env['REQUEST_URI'] = escape_path_of(env['REQUEST_URI'])
    env['ORIGINAL_FULLPATH'] = escape_path_of(env['ORIGINAL_FULLPATH'])
    @app.call(env)
  end

  private

  def escape(path)
    return path if path.nil? || !path.b.match?(INVALID_PATH_CHARACTERS)

    path.b.gsub(INVALID_PATH_CHARACTERS) { |character| format('%%%02X', character.ord) }
  end

  def escape_path_of(full_path)
    return full_path if full_path.nil?

    path, query = full_path.split('?', 2)
    query.nil? ? escape(path) : "#{escape(path)}?#{query}"
  end
end

OBSApi::Application.config.middleware.insert_before(0, EscapeInvalidPathCharacters)
