module Webui::ScmsyncHelper
  SCMSYNC_GITEA_HOSTS = ['src.opensuse.org', 'src.suse.de', 'codeberg.org', 'gitea.com'].freeze
  SCMSYNC_COMMIT_SHA = /\A(\h{40}|\h{64})\z/

  # The scmsync URL is meant for the backend: the branch or commit is in the
  # fragment and the package directory in the 'subdir' query parameter. Forges
  # ignore both, so linking to it opens the default branch. This returns a link
  # to the synced sources in the forge's web UI instead, e.g.
  # https://src.opensuse.org/pool/foo?subdir=bar#factory
  #   => https://src.opensuse.org/pool/foo/src/branch/factory/bar
  # URLs of unknown forges are returned as they are.
  def scmsync_web_url(scmsync)
    uri = scmsync_uri(scmsync)
    forge = uri && scmsync_forge(uri.host)
    return scmsync unless forge

    query = uri.query_values || {}
    ref = uri.fragment.presence || query['trackingbranch'].presence
    segments = scmsync_web_segments(forge, ref, query['subdir'].presence)
    scmsync_join(scmsync_repository(uri), segments)
  end

  private

  def scmsync_uri(scmsync)
    uri = Addressable::URI.parse(scmsync)
    uri if uri&.host && uri.scheme&.match?(/\Ahttps?\z/)
  rescue Addressable::URI::InvalidURIError
    nil
  end

  def scmsync_forge(host)
    return :github if host == 'github.com'
    return :gitlab if host == 'gitlab.com' || host.start_with?('gitlab.')

    :gitea if SCMSYNC_GITEA_HOSTS.include?(host)
  end

  def scmsync_web_segments(forge, ref, subdir)
    return scmsync_gitea_segments(ref, subdir) if forge == :gitea

    scmsync_tree_segments(forge, ref, subdir)
  end

  # Gitea has no URL for "the default branch", so without a ref we can only link the repository
  def scmsync_gitea_segments(ref, subdir)
    return [] unless ref

    ['src', ref.match?(SCMSYNC_COMMIT_SHA) ? 'commit' : 'branch', ref, subdir]
  end

  # GitHub and GitLab resolve HEAD to the default branch
  def scmsync_tree_segments(forge, ref, subdir)
    return [] unless ref || subdir

    [forge == :gitlab ? '-' : nil, 'tree', ref || 'HEAD', subdir]
  end

  def scmsync_repository(uri)
    port = ":#{uri.port}" if uri.port
    "#{uri.scheme}://#{uri.host}#{port}#{uri.path.delete_suffix('/').delete_suffix('.git')}"
  end

  def scmsync_join(repository, parts)
    segments = parts.compact.flat_map { |part| part.split('/') }.compact_blank
    ([repository] + segments.map { |segment| ERB::Util.url_encode(segment) }).join('/')
  end
end
