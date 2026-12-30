RSpec.describe 'webui/package/side_links/_show_scmsync.html.haml' do
  let(:package) { build(:package, scmsync: 'https://src.opensuse.org/pool/hello?subdir=hello#factory') }

  before do
    render partial: 'webui/package/side_links/show_scmsync', locals: { package: package }
  end

  it 'links to the synced branch and directory instead of the raw scmsync URL' do
    expect(Nokogiri::HTML.fragment(rendered).at('a')['href'])
      .to eq('https://src.opensuse.org/pool/hello/src/branch/factory/hello')
  end
end
