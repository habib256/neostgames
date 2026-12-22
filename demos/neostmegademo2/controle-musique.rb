# Vérifier après compilation les flux lus en interruption, y compris les
# silences programmés et les décalages signés du lecteur de dictionnaires.
require 'digest'
Dir.chdir(File.join(__dir__,'out'))
def verifie(trame)
  a,b,c,bruit,mix,*volumes=trame.unpack('v3C5')
  raise 'Invalid tone' unless [a,b,c].all? { |p| p.between?(1,4095) }
  raise 'Invalid mixer' unless bruit<32 && mix<64 && volumes.max<16
end

{'ballade'=>2304,'frappe'=>2048,'givre'=>2048}.each do |nom,duree|
  son=File.binread("#{nom}.ym")
  raise nom unless son.size==duree*11
  duree.times { |t| verifie(son[t*11,11]) }
end
orbite=File.binread('orbite.bin').unpack('n*')
raise 'Invalid Vibe score' unless orbite.size==512 && orbite.all? { |p| p.between?(1,4095) }

# Les deux banques de Néon doivent rester identiques au disque d'origine.
raise 'Neon notes changed' unless Digest::SHA256.file('neon.notes').hexdigest==
  '07ef305565eea1d21f2eb11a60cf9beb5b03400932b5a9f3f424fb9c0fdf0d5f'
raise 'Neon score changed' unless Digest::SHA256.file('neon.ym').hexdigest==
  '87f6e5160c10997062d263a291b3ca2612ceecb26cbf7980958fe9a454ff3e2e'
notes=File.binread('notes')
score=File.binread('partition2')
raise 'Invalid score size' unless score.size==File.read("../spectacle.h")[/^#define DATES (.*)$/,1].split(",").last.to_i/6*8 && notes.size<=32768
score.unpack('n*').each_slice(4) do |a,b,c,d|
  6.times do |t|
    tons=[a,b,c].map { |pos| notes[pos+2*t,2] }.join
    verifie(tons+notes[d+6*t,5])
  end
end
puts 'YM scores OK, Neon unchanged'
