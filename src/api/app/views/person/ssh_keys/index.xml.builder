xml.directory(count: @list.length) do |dir|
  @list.each do |ssh_key|
    dir.entry(id: ssh_key.id, title: ssh_key.title, fingerprint: ssh_key.fingerprint,
              public_key: ssh_key.public_key, last_used_at: ssh_key.last_used_at)
  end
end
