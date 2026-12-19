RSpec.describe EscapeInvalidPathCharacters do
  let(:app) { ->(env) { [200, {}, [env]] } }
  let(:middleware) { described_class.new(app) }
  let(:path) { '/projects/home:tom/packages/veroroute/repositories/16.0/binaries/x86_64/veroroute-2.39^r660-lp160.21.1.x86_64.rpm' }
  let(:escaped_path) { '/projects/home:tom/packages/veroroute/repositories/16.0/binaries/x86_64/veroroute-2.39%5Er660-lp160.21.1.x86_64.rpm' }

  def call(env)
    middleware.call(env).last.first
  end

  it 'is the first middleware of the application' do
    expect(Rails.application.middleware.first).to eq(described_class)
  end

  context 'with characters not allowed in the path of an URI' do
    subject(:env) { call('PATH_INFO' => path, 'REQUEST_URI' => "#{path}?search=a^b", 'ORIGINAL_FULLPATH' => path) }

    it { expect(env['PATH_INFO']).to eq(escaped_path) }
    it { expect(env['REQUEST_URI']).to eq("#{escaped_path}?search=a^b") }
    it { expect(env['ORIGINAL_FULLPATH']).to eq(escaped_path) }
    it { expect { URI.parse(env['PATH_INFO']) }.not_to raise_error }
  end

  context 'with non-ASCII characters' do
    subject(:env) { call('PATH_INFO' => "/package/show/home:tom/caf\u00e9") }

    it { expect(env['PATH_INFO']).to eq('/package/show/home:tom/caf%C3%A9') }
  end

  context 'with a valid path' do
    subject(:env) { call('PATH_INFO' => valid_path, 'REQUEST_URI' => "#{valid_path}?a[]=1") }

    let(:valid_path) { '/projects/home:tom/packages/foo/files/a%20b.spec' }

    it { expect(env['PATH_INFO']).to equal(valid_path) }
    it { expect(env['REQUEST_URI']).to eq("#{valid_path}?a[]=1") }
  end
end
