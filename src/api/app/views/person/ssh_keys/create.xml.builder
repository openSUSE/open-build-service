xml.status(code: 'ok') do |status|
  status.summary 'Ok'
  status.data(@ssh_key.id, name: 'id')
  status.data(@ssh_key.fingerprint, name: 'fingerprint')
end
