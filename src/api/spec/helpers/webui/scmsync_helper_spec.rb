RSpec.describe Webui::ScmsyncHelper do
  describe '#scmsync_web_url' do
    it 'links to the branch and subdirectory on a Gitea instance' do
      expect(scmsync_web_url('https://src.opensuse.org/pool/python-redis.git?subdir=pkg#factory'))
        .to eq('https://src.opensuse.org/pool/python-redis/src/branch/factory/pkg')
    end

    it 'links to the commit on a Gitea instance' do
      sha = 'a' * 64
      expect(scmsync_web_url("https://src.opensuse.org/pool/python-redis##{sha}"))
        .to eq("https://src.opensuse.org/pool/python-redis/src/commit/#{sha}")
    end

    it 'uses the tracking branch when there is no fragment' do
      expect(scmsync_web_url('https://src.opensuse.org/pool/python-redis?trackingbranch=slfo-main'))
        .to eq('https://src.opensuse.org/pool/python-redis/src/branch/slfo-main')
    end

    it 'links to the repository when Gitea gets no branch' do
      expect(scmsync_web_url('https://src.opensuse.org/pool/python-redis?subdir=pkg'))
        .to eq('https://src.opensuse.org/pool/python-redis')
    end

    it 'links to the ref and subdirectory on GitHub' do
      expect(scmsync_web_url('https://github.com/openSUSE/obs-example.git?subdir=pkg/a#main'))
        .to eq('https://github.com/openSUSE/obs-example/tree/main/pkg/a')
    end

    it 'links to the default branch on GitHub when only a subdirectory is given' do
      expect(scmsync_web_url('https://github.com/openSUSE/obs-example?subdir=pkg'))
        .to eq('https://github.com/openSUSE/obs-example/tree/HEAD/pkg')
    end

    it 'links to the ref on GitLab' do
      expect(scmsync_web_url('https://gitlab.com/group/project#v1.0'))
        .to eq('https://gitlab.com/group/project/-/tree/v1.0')
    end

    it 'escapes the path segments' do
      expect(scmsync_web_url('https://github.com/o/r?subdir=a%20b#feature/x'))
        .to eq('https://github.com/o/r/tree/feature/x/a%20b')
    end

    it 'keeps the URL of an unknown forge as it is' do
      url = 'https://git.example.com/foo/bar.git?subdir=pkg#main'
      expect(scmsync_web_url(url)).to eq(url)
    end

    it 'keeps a URL it cannot parse as it is' do
      expect(scmsync_web_url('git@github.com:o/r.git')).to eq('git@github.com:o/r.git')
    end
  end
end
